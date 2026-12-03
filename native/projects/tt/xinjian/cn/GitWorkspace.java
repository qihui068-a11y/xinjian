package tt.xinjian.cn;

import android.app.Activity;
import android.os.Build;
import org.eclipse.jgit.api.Git;
import org.eclipse.jgit.api.MergeCommand;
import org.eclipse.jgit.api.MergeResult;
import org.eclipse.jgit.api.ResetCommand;
import org.eclipse.jgit.api.Status;
import org.eclipse.jgit.diff.DiffEntry;
import org.eclipse.jgit.diff.DiffFormatter;
import org.eclipse.jgit.dircache.DirCache;
import org.eclipse.jgit.dircache.DirCacheCheckout;
import org.eclipse.jgit.dircache.DirCacheEntry;
import org.eclipse.jgit.dircache.DirCacheIterator;
import org.eclipse.jgit.lib.*;
import org.eclipse.jgit.revwalk.RevCommit;
import org.eclipse.jgit.revwalk.RevWalk;
import org.eclipse.jgit.storage.file.FileBasedConfig;
import org.eclipse.jgit.storage.file.FileRepositoryBuilder;
import org.eclipse.jgit.transport.*;
import org.eclipse.jgit.transport.http.HttpConnection;
import org.eclipse.jgit.transport.http.HttpConnectionFactory;
import org.eclipse.jgit.transport.http.JDKHttpConnectionFactory;
import org.eclipse.jgit.treewalk.*;
import org.eclipse.jgit.treewalk.filter.PathFilter;
import org.eclipse.jgit.util.FS;
import org.eclipse.jgit.util.SystemReader;
import org.json.JSONArray;
import org.json.JSONObject;

import java.io.*;
import java.net.URI;
import java.net.InetAddress;
import java.net.Proxy;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.util.*;
import java.util.concurrent.Executors;
import java.util.concurrent.ExecutorService;

/** Owns queued Git jobs. ProjectFiles reserves each working tree until its job finishes. */
final class GitWorkspace {
    private static final int API = 30;
    private static final int MAX_FILES = 4096;
    private static final long MAX_TREE = 64L << 20;
    private static final long MAX_BLOB = 8L << 20;
    private static final long MAX_PACK = 128L << 20;
    private static final ExecutorService WORK = Executors.newSingleThreadExecutor();
    private static boolean configured;
    private final ProjectFiles projects;
    private final File privateRoot;
    private final GitHubAccess github;
    private final Map<String, Job> jobs = new LinkedHashMap<>();

    GitWorkspace(ProjectFiles projects, Activity activity) {
        this.projects = projects;
        this.privateRoot = activity.getFilesDir();
        github = new GitHubAccess(activity);
    }

    static boolean available() { return Build.VERSION.SDK_INT >= API; }

    private static synchronized void configure(File root) {
        if (configured) return;
        SystemReader.setInstance(new SystemReader.Delegate(SystemReader.getInstance()) {
            @Override public String getenv(String key) {
                return Constants.GIT_CONFIG_NOSYSTEM_KEY.equals(key) ? "1" : null;
            }
            @Override public FileBasedConfig openSystemConfig(Config parent, FS fs) {
                return new FileBasedConfig(parent, new File(root, "system.gitconfig"), fs);
            }
            @Override public FileBasedConfig openUserConfig(Config parent, FS fs) {
                return new FileBasedConfig(parent, new File(root, "user.gitconfig"), fs);
            }
            @Override public FileBasedConfig openJGitConfig(Config parent, FS fs) {
                return new FileBasedConfig(parent, new File(root, "jgit.config"), fs);
            }
        });
        configured = true;
    }

    private static final class Job implements ProgressMonitor {
        final String operation;
        final String project;
        final File files;
        volatile boolean cancelled, sealed, done;
        volatile String phase = "等待运行";
        volatile int completed, total;
        volatile Object result;
        volatile String error;
        long lastSizeCheck;
        volatile boolean oversized;
        Job(String operation, String project, File files) {
            this.operation = operation;
            this.project = project;
            this.files = files;
        }
        @Override public void start(int tasks) {}
        @Override public void beginTask(String name, int count) { phase = name; completed = 0; total = count; }
        @Override public void update(int count) { completed += count; }
        @Override public void endTask() {}
        @Override public void showDuration(boolean enabled) {}
        @Override public boolean isCancelled() {
            if (!sealed && files != null && System.nanoTime() - lastSizeCheck > 350_000_000L) {
                lastSizeCheck = System.nanoTime();
                File objects = new File(files, ".git/objects");
                long bytes = packBytes(new File(objects, "pack")) + packBytes(objects);
                oversized = oversized || bytes > MAX_PACK;
            }
            return !sealed && (cancelled || oversized);
        }
        synchronized boolean cancel() {
            if (sealed || done) return false;
            cancelled = true;
            return true;
        }
        synchronized void seal() throws IOException {
            check();
            sealed = true;
        }
        void check() throws IOException {
            if (oversized) throw failure("Git 对象超过 128 MiB 限制。");
            if (isCancelled()) throw failure("操作已取消。");
        }
        private static long packBytes(File directory) {
            long bytes = 0;
            File[] entries = directory.listFiles();
            if (entries != null) for (File file : entries) {
                if (file.isFile()) bytes += file.length();
            }
            return bytes;
        }
    }

    synchronized boolean busy(String id) {
        return jobs.values().stream().anyMatch(job -> !job.done && job.project.equals(id));
    }

    synchronized boolean locksProject(String id) {
        return jobs.values().stream().anyMatch(job -> !job.done && job.project.equals(id) &&
                Arrays.asList("init", "checkout", "pull", "merge", "resolve", "abortMerge").contains(job.operation));
    }

    synchronized String start(String operation, String id, JSONObject options) throws Exception {
        if (!available()) throw failure("工程 Git 需要 Android 11 或更新版本。");
        if (busy(id)) throw failure("工程已有 Git 操作正在执行。");
        jobs.entrySet().removeIf(entry -> jobs.size() > 24 && entry.getValue().done);
        if (jobs.size() >= 32) throw failure("Git 队列已满。");
        boolean incoming = operation.equals("clone") || operation.equals("bundle");
        File files = operation.startsWith("github") && "@github".equals(id) ? null :
                incoming ? projects.stageClone(options.getString("name")) : projects.gitFiles(id);
        String token = UUID.randomUUID().toString();
        Job job = new Job(operation, id, files);
        jobs.put(token, job);
        WORK.execute(() -> {
            try {
                configure(privateRoot);
                job.check();
                job.result = run(job, options);
            } catch (Exception | LinkageError error) {
                job.error = message(job, error);
            } finally {
                if (incoming) ProjectFiles.erase(files.getParentFile());
                job.done = true;
            }
        });
        return token;
    }

    synchronized JSONObject poll(String token) throws Exception {
        Job job = jobs.get(token);
        if (job == null) throw failure("Git 任务已失效。");
        JSONObject result = new JSONObject().put("done", job.done).put("phase", job.phase)
                .put("completed", job.completed).put("total", job.total).put("cancellable", !job.sealed && !job.done);
        if (job.done) {
            result.put("result", job.result).put("error", job.error);
            jobs.remove(token);
        }
        return result;
    }

    synchronized boolean cancel(String token) {
        Job job = jobs.get(token);
        return job != null && job.cancel();
    }

    private static IOException failure(String text) { return new IOException(text); }

    private static String message(Job job, Throwable error) {
        if (job.oversized) return "Git 对象超过 128 MiB 限制。";
        if (job.cancelled) return "操作已取消。";
        if (error instanceof LinkageError) return "当前 Android 缺少 Git 引擎所需组件：" + error.getMessage();
        String detail = error.getMessage();
        if (detail == null) return "Git 操作失败。";
        Throwable cause = error.getCause();
        if (cause instanceof java.net.UnknownHostException) return "无法解析远程主机，请检查网络。";
        if (cause instanceof javax.net.ssl.SSLException) return "无法验证远程 HTTPS 连接。";
        if (cause instanceof java.net.SocketTimeoutException) return "远程 Git 连接超时。";
        detail = detail.replaceAll("(?i)https?://[^\\s]+", "[远程地址]")
                .replaceAll("\\b(?:github_pat_[\\w]{20,}|gh[pousr]_[A-Za-z0-9]{24,})", "[凭据]")
                .replaceAll("[\\r\\n\\p{Cntrl}]", " ");
        return detail.substring(0, Math.min(240, detail.length()));
    }

    private Object run(Job job, JSONObject options) throws Exception {
        if (job.files == null) return github.dispatch(job.operation, options);
        if ("clone".equals(job.operation)) return cloneProject(job, options, null);
        if ("bundle".equals(job.operation)) {
            File bundle = projects.takeBundle(options.getString("token"));
            try {
                try (BufferedInputStream stream = new BufferedInputStream(new FileInputStream(bundle))) {
                    byte[] lead = new byte[16];
                    if (stream.read(lead) != lead.length || !new String(lead, StandardCharsets.US_ASCII).matches("# v[23] git bundle\\n")) {
                        throw failure("请选择标准 Git Bundle 文件。");
                    }
                }
                return cloneProject(job, options, bundle);
            } finally { bundle.delete(); }
        }
        if ("search".equals(job.operation)) return search(job, options);
        File file = new File(job.files, ".git");
        if (file.exists() && (!file.isDirectory() || !file.getCanonicalFile().equals(file.getAbsoluteFile()))) {
            throw failure("Git 元数据目录无效。");
        }
        if ("init".equals(job.operation)) return init(job, options, file);
        if (!file.isDirectory() && "status".equals(job.operation)) return new JSONObject().put("initialized", false);
        try (Repository repo = new FileRepositoryBuilder().setGitDir(file).setWorkTree(job.files).setMustExist(true).build()) {
            Git git = new Git(repo);
            switch (job.operation) {
                case "status": return status(git);
                case "log": return history(git, options);
                case "diff": return diff(repo, options);
                case "branches": return branches(repo);
                case "conflict": return conflict(repo, path(options));
                default: return mutate(git, options, job);
            }
        }
    }

    private static JSONObject search(Job job, JSONObject options) throws Exception {
        String term = options.getString("query");
        if (term.isEmpty() || term.length() > 128 || term.contains("\n")) throw failure("请输入 1 到 128 字的搜索词。");
        String folder = options.optString("folder");
        if (!folder.isEmpty()) ProjectFiles.validatePath(folder);
        File root = job.files, directory = new File(root, folder);
        if (!directory.isDirectory() || !directory.getCanonicalFile().equals(directory.getAbsoluteFile())) {
            throw failure("搜索目录不存在。");
        }
        int flags = options.optBoolean("caseSensitive") ? 0 :
                java.util.regex.Pattern.CASE_INSENSITIVE | java.util.regex.Pattern.UNICODE_CASE;
        String quoted = java.util.regex.Pattern.quote(term);
        if (options.optBoolean("whole")) quoted = "(?<![\\p{L}\\p{N}_])" + quoted + "(?![\\p{L}\\p{N}_])";
        java.util.regex.Pattern needle = java.util.regex.Pattern.compile(quoted, flags);
        String filter = options.optString("file").toLowerCase(Locale.ROOT);
        Deque<File> pending = new ArrayDeque<>();
        pending.add(directory);
        JSONArray matches = new JSONArray();
        int visited = 0;
        long scanned = 0;
        job.beginTask("搜索工程文件", 0);
        while (!pending.isEmpty() && matches.length() < 500 && visited < MAX_FILES && scanned <= 32L << 20) {
            job.check();
            File file = pending.removeFirst();
            if (++visited > 1 && (!file.getCanonicalFile().equals(file.getAbsoluteFile()) ||
                    file.getName().matches("(?i)(\\.git|node_modules|dist|build|target|\\.gradle|\\.venv|__pycache__)"))) continue;
            if (file.isDirectory()) {
                File[] children = file.listFiles();
                if (children != null) {
                    Arrays.sort(children, Comparator.comparing(File::getName));
                    for (File child : children) if (pending.size() < MAX_FILES) pending.addLast(child);
                }
                continue;
            }
            if (file.length() > 1024 * 1024 || !file.getName().toLowerCase(Locale.ROOT).contains(filter)) continue;
            String path = root.toPath().relativize(file.toPath()).toString();
            if (sensitive(path)) continue;
            try { ProjectFiles.validatePath(path); } catch (IOException badPath) { continue; }
            scanned += file.length();
            job.update(1);
            JSONArray rows = new JSONArray();
            try (BufferedReader reader = new BufferedReader(new InputStreamReader(new FileInputStream(file),
                    StandardCharsets.UTF_8.newDecoder()))) {
                String line;
                int number = 0;
                boolean binary = false;
                while ((line = reader.readLine()) != null) {
                    if (++number % 128 == 0) job.check();
                    if (line.indexOf('\0') >= 0) { binary = true; break; }
                    java.util.regex.Matcher hit = needle.matcher(line);
                    if (hit.find() && rows.length() + matches.length() < 500) {
                        int offset = Math.max(0, hit.start() - 44);
                        rows.put(new JSONObject().put("path", path).put("line", number).put("column", hit.start() + 1)
                                .put("text", shortText(line.substring(offset), 200)));
                    }
                }
                if (!binary) for (int i = 0; i < rows.length(); i++) matches.put(rows.get(i));
            } catch (java.nio.charset.CharacterCodingException binary) { /* Only UTF-8 text is searched. */ }
        }
        return new JSONObject().put("matches", matches).put("truncated", !pending.isEmpty());
    }

    private static Object init(Job job, JSONObject options, File gitDirectory) throws Exception {
        if (gitDirectory.exists()) throw failure("工程已包含 Git 仓库。");
        String name = branch(options.optString("branch", "main"));
        job.seal();
        try (Git git = Git.init().setDirectory(job.files).setInitialBranch(name).call()) {
            configureRepository(git.getRepository());
            setIdentity(git.getRepository(), options);
            if (options.optBoolean("readme")) {
                createText(new File(job.files, "README.md"), "# " + options.optString("title", "工程").replaceAll("[\\r\\n]", " ") + "\n");
            }
            if (options.optBoolean("ignore")) {
                createText(new File(job.files, ".gitignore"),
                        ".DS_Store\n.env\n.env.*\n!.env.example\n*.jks\n*.keystore\n*.p12\n*.pfx\n*.pem\n*.key\n"
                        + "node_modules/\n__pycache__/\n.venv/\n*.pyc\n*.class\n.gradle/\nbuild/\ndist/\n");
            }
            return status(git);
        }
    }

    private static void createText(File file, String text) throws IOException {
        if (!file.createNewFile()) return;
        try (FileOutputStream stream = new FileOutputStream(file)) { stream.write(text.getBytes(StandardCharsets.UTF_8)); }
    }

    private Object cloneProject(Job job, JSONObject options, File bundle) throws Exception {
        String url = bundle == null ? remoteUrl(options.getString("url")) : bundle.toURI().toASCIIString();
        org.eclipse.jgit.api.CloneCommand command = Git.cloneRepository().setURI(url).setDirectory(job.files)
                .setProgressMonitor(job).setNoCheckout(true).setCloneSubmodules(false).setTimeout(25)
                .setTransportConfigCallback(bundle == null ? GitWorkspace::network : transport -> {
                    if (!(transport instanceof TransportBundle)) throw new IllegalArgumentException("Git Bundle 格式无效。");
                    transport.setCheckFetchedObjects(true);
                });
        String ref = options.optString("branch").trim();
        if (!ref.isEmpty()) command.setBranch(Constants.R_HEADS + branch(ref));
        if (bundle == null && options.optBoolean("shallow")) command.setDepth(1);
        if (bundle == null && options.optBoolean("authenticated")) command.setCredentialsProvider(credentials(url));
        try (Git git = command.call()) {
            Repository repo = git.getRepository();
            configureRepository(repo);
            if (bundle != null) {
                StoredConfig config = repo.getConfig();
                config.unsetSection("remote", "origin");
                for (String name : config.getSubsections("branch")) {
                    config.unset("branch", name, "remote");
                    config.unset("branch", name, "merge");
                }
                config.save();
            }
            ObjectId tree = repo.resolve(Constants.HEAD + "^{tree}");
            if (tree != null) {
                validateTree(repo, tree);
                job.check();
                DirCacheCheckout checkout = new DirCacheCheckout(repo, repo.lockDirCache(), tree);
                checkout.setFailOnConflict(true);
                checkout.checkout();
            }
        }
        job.seal();
        return projects.publishClone(job.files.getParentFile(), options.getString("name"));
    }

    private static void configureRepository(Repository repo) throws IOException {
        StoredConfig config = repo.getConfig();
        config.setString("core", null, "hooksPath", "/dev/null");
        config.setBoolean("core", null, "symlinks", false);
        config.setBoolean("core", null, "filemode", false);
        config.setInt("gc", null, "auto", 0);
        config.setString("http", null, "followRedirects", "false");
        config.setBoolean("http", null, "sslVerify", true);
        config.save();
    }

    private static void network(Transport transport) {
        transport.setCheckFetchedObjects(true);
        if (!(transport instanceof TransportHttp)) throw new IllegalArgumentException("仅允许 HTTPS Git 连接。");
        String host = transport.getURI().getHost();
        JDKHttpConnectionFactory delegate = new JDKHttpConnectionFactory();
        ((TransportHttp) transport).setHttpConnectionFactory(new HttpConnectionFactory() {
            @Override public HttpConnection create(URL url) throws IOException { return create(url, null); }
            @Override public HttpConnection create(URL url, Proxy proxy) throws IOException {
                if (!"https".equalsIgnoreCase(url.getProtocol()) || !host.equalsIgnoreCase(url.getHost()) ||
                        url.getUserInfo() != null || url.getPort() != -1 && url.getPort() != 443) {
                    throw failure("远程 Git 重定向到未经授权的地址。");
                }
                for (InetAddress address : InetAddress.getAllByName(host)) {
                    if (address.isAnyLocalAddress() || address.isLoopbackAddress() || address.isLinkLocalAddress() ||
                            address.isSiteLocalAddress() || address.isMulticastAddress() ||
                            address.getAddress().length == 16 && (address.getAddress()[0] & 0xfe) == 0xfc) {
                        throw failure("远程仓库地址指向本地网络。");
                    }
                }
                return proxy == null ? delegate.create(url) : delegate.create(url, proxy);
            }
        });
    }

    private CredentialsProvider credentials(String url) throws Exception {
        if (!"github.com".equalsIgnoreCase(new URI(url).getHost())) return null;
        String token = github.token();
        return token == null ? null : new UsernamePasswordCredentialsProvider("x-access-token", token);
    }

    static String remoteUrl(String raw) throws Exception {
        URI uri = new URI(raw.trim());
        String host = uri.getHost();
        String path = uri.getRawPath();
        if (!"https".equalsIgnoreCase(uri.getScheme()) || host == null || !host.contains(".") ||
                host.matches("[0-9.]+") || host.endsWith(".local") || host.endsWith(".localhost") ||
                host.endsWith(".internal") || uri.getPort() != -1 && uri.getPort() != 443 ||
                uri.getRawUserInfo() != null || uri.getRawQuery() != null || uri.getRawFragment() != null ||
                path == null || !path.matches("/[A-Za-z0-9_.~/-]{1,500}") || path.contains("//") ||
                !uri.normalize().getRawPath().equals(path) || path.endsWith("/.")) {
            throw failure("请输入不含账号、令牌或参数的 HTTPS Git 仓库地址。");
        }
        return uri.toASCIIString();
    }

    private static String branch(String name) throws IOException {
        if (name.length() > 120 || name.startsWith("-") || !Repository.isValidRefName(Constants.R_HEADS + name)) {
            throw failure("分支名称无效。");
        }
        return name;
    }

    private static String path(JSONObject options) throws Exception {
        String path = options.getString("path");
        ProjectFiles.validatePath(path);
        return path;
    }

    private static void validateTree(Repository repo, ObjectId tree) throws Exception {
        long bytes = 0;
        int files = 0;
        Map<String, String> seen = new HashMap<>();
        try (TreeWalk walk = new TreeWalk(repo)) {
            walk.addTree(tree);
            walk.setRecursive(true);
            while (walk.next()) {
                String path = walk.getPathString();
                ProjectFiles.validatePath(path);
                FileMode mode = walk.getFileMode(0);
                if (mode != FileMode.REGULAR_FILE && mode != FileMode.EXECUTABLE_FILE) {
                    throw failure("仓库包含符号链接或子模块，无法检出。");
                }
                ProjectFiles.rejectCaseConflict(seen, path);
                long size = repo.open(walk.getObjectId(0), Constants.OBJ_BLOB).getSize();
                if (size > MAX_BLOB || (bytes += size) > MAX_TREE || ++files > MAX_FILES || seen.size() > MAX_FILES) {
                    throw failure("工作区限 4096 项、64 MiB，单文件限 8 MiB。");
                }
            }
        }
    }

    private static boolean sensitive(String path) {
        for (String segment : path.toLowerCase(Locale.ROOT).split("/")) {
            if (segment.equals(".local") || segment.equals(".env") ||
                    segment.startsWith(".env.") && !segment.equals(".env.example") ||
                    segment.matches(".*\\.(jks|keystore|p12|pfx|pem|key)") ||
                    segment.equals("id_rsa") || segment.equals("id_ed25519")) return true;
        }
        return false;
    }

    private static JSONArray array(Collection<String> values) {
        return new JSONArray(new TreeSet<>(values));
    }

    private static Set<String> staged(Status status) {
        Set<String> paths = new TreeSet<>(status.getAdded());
        paths.addAll(status.getChanged());
        paths.addAll(status.getRemoved());
        return paths;
    }

    private static String stageSignature(Repository repo) throws Exception {
        byte[] data = Files.readAllBytes(repo.getIndexFile().toPath());
        byte[] digest = java.security.MessageDigest.getInstance("SHA-256").digest(data);
        return android.util.Base64.encodeToString(digest, android.util.Base64.NO_WRAP);
    }

    private static JSONObject status(Git git) throws Exception {
        Repository repo = git.getRepository();
        Status status = git.status().call();
        String branch = repo.getBranch();
        BranchTrackingStatus tracking = BranchTrackingStatus.of(repo, branch);
        Set<String> flagged = new TreeSet<>();
        DirCache index = repo.readDirCache();
        for (int i = 0; i < index.getEntryCount(); i++) {
            String path = index.getEntry(i).getPathString();
            if (sensitive(path)) flagged.add(path);
        }
        return new JSONObject().put("initialized", true).put("branch", branch).put("clean", status.isClean())
                .put("mode", repo.getRepositoryState().name()).put("remote", repo.getConfig().getString("remote", "origin", "url"))
                .put("tracking", tracking == null ? "" : tracking.getRemoteTrackingBranch())
                .put("ahead", tracking == null ? 0 : tracking.getAheadCount())
                .put("behind", tracking == null ? 0 : tracking.getBehindCount())
                .put("added", array(status.getAdded())).put("changed", array(status.getChanged()))
                .put("removed", array(status.getRemoved())).put("modified", array(status.getModified()))
                .put("missing", array(status.getMissing())).put("untracked", array(status.getUntracked()))
                .put("ignored", array(status.getIgnoredNotInIndex())).put("conflicts", array(status.getConflicting()))
                .put("sensitive", array(flagged))
                .put("signature", staged(status).isEmpty() ? "" : stageSignature(repo));
    }

    private static void setIdentity(Repository repo, JSONObject options) throws Exception {
        String author = options.optString("author").trim(), email = options.optString("email").trim();
        if (author.isEmpty() && email.isEmpty()) return;
        if (author.length() > 120 || author.isEmpty() || author.matches("(?s).*[<>\\p{Cntrl}].*") ||
                email.length() > 200 || !email.matches("[^\\s<>@]+@[^\\s<>@]+")) throw failure("请填写有效的提交姓名和邮箱。");
        StoredConfig config = repo.getConfig();
        config.setString("user", null, "name", author);
        config.setString("user", null, "email", email);
        config.save();
    }

    private static JSONArray history(Git git, JSONObject options) throws Exception {
        JSONArray rows = new JSONArray();
        Repository repo = git.getRepository();
        if (repo.resolve(Constants.HEAD) == null) return rows;
        int offset = Math.max(0, Math.min(10000, options.optInt("offset")));
        int limit = Math.max(1, Math.min(30, options.optInt("limit", 20)));
        try (RevWalk walk = new RevWalk(repo)) {
            walk.markStart(walk.parseCommit(repo.resolve(Constants.HEAD)));
            for (RevCommit item : walk) {
                if (offset-- > 0) continue;
                PersonIdent author = item.getAuthorIdent();
                rows.put(new JSONObject().put("id", item.getName())
                        .put("subject", shortText(item.getShortMessage(), 240))
                        .put("author", shortText(author.getName(), 120))
                        .put("date", author.getWhenAsInstant().toEpochMilli()));
                if (rows.length() == limit) break;
            }
        }
        return rows;
    }

    private static String shortText(String text, int length) {
        return text.substring(0, Math.min(length, text.length()));
    }

    private static JSONArray branches(Repository repo) throws Exception {
        JSONArray list = new JSONArray();
        for (Ref ref : repo.getRefDatabase().getRefsByPrefix(Constants.R_HEADS, Constants.R_REMOTES)) {
            if (ref.isSymbolic()) continue;
            list.put(new JSONObject().put("ref", ref.getName()).put("name", Repository.shortenRefName(ref.getName()))
                    .put("current", ref.getName().equals(repo.getFullBranch())).put("remote", ref.getName().startsWith(Constants.R_REMOTES)));
        }
        return list;
    }

    private static AbstractTreeIterator tree(Repository repo, ObjectId id) throws Exception {
        if (id == null) return new EmptyTreeIterator();
        CanonicalTreeParser parser = new CanonicalTreeParser();
        try (ObjectReader reader = repo.newObjectReader()) { parser.reset(reader, id); }
        return parser;
    }

    private static RevCommit commit(RevWalk walk, String id) throws Exception {
        if (!ObjectId.isId(id)) throw failure("提交 SHA 无效。");
        return walk.parseCommit(ObjectId.fromString(id));
    }

    private static JSONObject diff(Repository repo, JSONObject options) throws Exception {
        String mode = options.optString("mode", "work");
        try (RevWalk walk = new RevWalk(repo)) {
            AbstractTreeIterator from, to;
            JSONObject result = new JSONObject();
            if ("commit".equals(mode)) {
                RevCommit head = commit(walk, options.getString("commit"));
                String base = options.optString("base");
                RevCommit parent = base.isEmpty() ? head.getParentCount() == 0 ? null : walk.parseCommit(head.getParent(0))
                        : commit(walk, base);
                from = tree(repo, parent == null ? null : parent.getTree());
                to = tree(repo, head.getTree());
                result.put("message", shortText(head.getFullMessage(), 4096));
            } else if ("index".equals(mode)) {
                from = tree(repo, repo.resolve(Constants.HEAD + "^{tree}"));
                to = new DirCacheIterator(repo.readDirCache());
            } else if ("work".equals(mode) || "head".equals(mode)) {
                from = "head".equals(mode) ? tree(repo, repo.resolve(Constants.HEAD + "^{tree}"))
                        : new DirCacheIterator(repo.readDirCache());
                to = new FileTreeIterator(repo);
            } else throw failure("未知差异来源。");

            ByteArrayOutputStream bytes = new ByteArrayOutputStream();
            try (DiffFormatter formatter = new DiffFormatter(bytes)) {
                formatter.setRepository(repo);
                formatter.setContext(options.optBoolean("expanded") ? 16 : 3);
                formatter.setBinaryFileThreshold(512 * 1024);
                String file = options.optString("path");
                if (!file.isEmpty()) {
                    ProjectFiles.validatePath(file);
                    formatter.setPathFilter(PathFilter.create(file));
                }
                List<DiffEntry> files = formatter.scan(from, to);
                JSONArray changed = new JSONArray();
                for (DiffEntry entry : files) {
                    String path = entry.getChangeType() == DiffEntry.ChangeType.DELETE ? entry.getOldPath() : entry.getNewPath();
                    changed.put(new JSONObject().put("path", path).put("kind", entry.getChangeType().name()));
                }
                if (!file.isEmpty()) for (DiffEntry entry : files) {
                    if (bytes.size() > 160 * 1024) break;
                    if (entry.getOldMode() != FileMode.SYMLINK && entry.getNewMode() != FileMode.SYMLINK) formatter.format(entry);
                }
                return result.put("files", changed)
                        .put("patch", shortText(bytes.toString("UTF-8"), 160 * 1024))
                        .put("truncated", bytes.size() > 160 * 1024);
            }
        }
    }

    private static JSONObject conflict(Repository repo, String path) throws Exception {
        DirCache index = repo.readDirCache();
        JSONObject values = new JSONObject();
        for (int i = 0; i < index.getEntryCount(); i++) {
            DirCacheEntry file = index.getEntry(i);
            if (!path.equals(file.getPathString()) || file.getStage() == 0) continue;
            byte[] blob = repo.open(file.getObjectId()).getBytes(256 * 1024);
            String text = new String(blob, StandardCharsets.UTF_8);
            if (text.indexOf('\0') >= 0) throw failure("二进制冲突可在选择解决方式时处理。");
            values.put(String.valueOf(file.getStage()), text);
        }
        return values;
    }

    private Object mutate(Git git, JSONObject options, Job job) throws Exception {
        Repository repo = git.getRepository();
        String name;
        if ("fetch".equals(job.operation) || "pull".equals(job.operation) || "push".equals(job.operation)) {
            return sync(git, options, job);
        }
        job.seal();
        switch (job.operation) {
            case "add":
                stage(git, path(options));
                break;
            case "addAll": {
                Status status = git.status().call();
                Set<String> paths = new TreeSet<>(status.getModified());
                paths.addAll(status.getMissing());
                paths.addAll(status.getUntracked());
                paths.removeIf(GitWorkspace::sensitive);
                for (String path : paths) {
                    ProjectFiles.validatePath(path);
                    stage(git, path);
                }
                break;
            }
            case "unstage":
                String path = path(options);
                if (git.status().call().getConflicting().contains(path)) throw failure("请先解决该文件的合并冲突。");
                if (repo.resolve(Constants.HEAD) == null) git.rm().setCached(true).addFilepattern(path).call();
                else git.reset().setRef(Constants.HEAD).addPath(path).call();
                break;
            case "identity":
                setIdentity(repo, options);
                break;
            case "commit":
                return makeCommit(git, options);
            case "createBranch":
                name = branch(options.getString("branch"));
                String start = options.optString("start");
                if (!start.isEmpty() && !ObjectId.isId(start) && !allowedRef(repo, start)) throw failure("找不到起始引用。");
                if (start.isEmpty()) git.branchCreate().setName(name).call();
                else git.branchCreate().setName(name).setStartPoint(start).call();
                break;
            case "renameBranch":
                git.branchRename().setOldName(branch(options.getString("branch"))).setNewName(branch(options.getString("target"))).call();
                break;
            case "deleteBranch":
                git.branchDelete().setBranchNames(branch(options.getString("branch"))).setForce(false).call();
                break;
            case "checkout":
                clean(git);
                name = branch(options.getString("branch"));
                Ref target = repo.exactRef(Constants.R_HEADS + name);
                if (target == null) throw failure("本地分支不存在。");
                validateTree(repo, repo.resolve(target.getName() + "^{tree}"));
                git.checkout().setName(name).call();
                break;
            case "merge":
                clean(git);
                return merge(git, options.getString("ref"), false);
            case "remote":
                setRemote(repo, remoteUrl(options.getString("url")));
                break;
            case "resolve":
                resolveConflict(git, options);
                break;
            case "abortMerge":
                if (!options.optBoolean("confirmed") || !isMerging(repo)) throw failure("请确认中止当前合并。");
                // A merge begins from a clean tree; abort is explicit and resets tracked paths only.
                git.reset().setMode(ResetCommand.ResetType.HARD).setRef(Constants.HEAD).call();
                break;
            default: throw failure("未知 Git 操作。");
        }
        return status(git);
    }

    private static void stage(Git git, String path) throws Exception {
        File source = new File(git.getRepository().getWorkTree(), path);
        if (source.exists() && sensitive(path)) throw failure("文件可能含密钥或本地配置，信笺暂存操作已跳过。");
        if (source.isDirectory() || !source.getCanonicalFile().equals(source.getAbsoluteFile())) throw failure("仅支持暂存工程中的普通文件。");
        git.add().setUpdate(!source.exists()).addFilepattern(path).call();
    }

    private static JSONObject makeCommit(Git git, JSONObject options) throws Exception {
        Repository repo = git.getRepository();
        Status status = git.status().call();
        Set<String> paths = staged(status);
        if (!status.getConflicting().isEmpty()) throw failure("仍有未解决的冲突。");
        if (paths.isEmpty() && repo.getRepositoryState() != RepositoryState.MERGING_RESOLVED) throw failure("请先暂存希望提交的文件。");
        if (!paths.isEmpty() && !stageSignature(repo).equals(options.optString("signature"))) throw failure("暂存区已变化，请重新检查提交范围。");
        for (String path : paths) if (sensitive(path) && !status.getRemoved().contains(path)) throw failure("暂存区含敏感文件。请先取消暂存。");
        String text = options.getString("message").trim();
        if (text.isEmpty() || text.length() > 4000 || text.indexOf('\0') >= 0) throw failure("请输入 1 到 4000 字的提交说明。");
        setIdentity(repo, options);
        StoredConfig config = repo.getConfig();
        String name = config.getString("user", null, "name"), email = config.getString("user", null, "email");
        if (name == null || email == null) throw failure("请先配置提交姓名和邮箱。");
        PersonIdent who = new PersonIdent(name, email);
        RevCommit commit = git.commit().setMessage(text).setAuthor(who).setCommitter(who).call();
        return status(git).put("commit", commit.getName());
    }

    private static void clean(Git git) throws Exception {
        if (!git.status().call().isClean() || git.getRepository().getRepositoryState() != RepositoryState.SAFE) {
            throw failure("当前工作区有未提交修改或合并任务，请先处理。");
        }
    }

    private static boolean allowedRef(Repository repo, String ref) throws Exception {
        return (ref.startsWith(Constants.R_HEADS) || ref.startsWith(Constants.R_REMOTES))
                && Repository.isValidRefName(ref) && repo.exactRef(ref) != null;
    }

    private static JSONObject merge(Git git, String ref, boolean fastForwardOnly) throws Exception {
        Repository repo = git.getRepository();
        if (!allowedRef(repo, ref)) throw failure("目标分支不存在。");
        ObjectId tree = repo.resolve(ref + "^{tree}");
        validateTree(repo, tree);
        MergeResult result = git.merge().include(repo.exactRef(ref))
                .setFastForward(fastForwardOnly ? MergeCommand.FastForwardMode.FF_ONLY : MergeCommand.FastForwardMode.FF)
                .setCommit(false).call();
        return status(git).put("mergeResult", result.getMergeStatus().name());
    }

    private static boolean isMerging(Repository repo) {
        return repo.getRepositoryState() == RepositoryState.MERGING || repo.getRepositoryState() == RepositoryState.MERGING_RESOLVED;
    }

    private static void resolveConflict(Git git, JSONObject options) throws Exception {
        String path = path(options);
        if (!git.status().call().getConflicting().contains(path)) throw failure("该文件没有合并冲突。");
        String side = options.optString("side", "manual");
        if ("manual".equals(side)) {
            stage(git, path);
            return;
        }
        if (sensitive(path)) throw failure("此文件可能含有密钥，请在确认安全后手动处理。");
        int stage;
        if ("ours".equals(side)) stage = DirCacheEntry.STAGE_2;
        else if ("theirs".equals(side)) stage = DirCacheEntry.STAGE_3;
        else throw failure("未知冲突解决方式。");
        DirCache index = git.getRepository().readDirCache();
        for (int i = 0; i < index.getEntryCount(); i++) {
            DirCacheEntry entry = index.getEntry(i);
            if (entry.getPathString().equals(path) && entry.getStage() == stage) {
                git.checkout().setStage(stage == DirCacheEntry.STAGE_2 ? org.eclipse.jgit.api.CheckoutCommand.Stage.OURS
                        : org.eclipse.jgit.api.CheckoutCommand.Stage.THEIRS).addPath(path).call();
                stage(git, path);
                return;
            }
        }
        git.rm().addFilepattern(path).call();
    }

    private static void setRemote(Repository repo, String url) throws IOException {
        StoredConfig config = repo.getConfig();
        config.setString("remote", "origin", "url", url);
        config.setString("remote", "origin", "fetch", "+refs/heads/*:refs/remotes/origin/*");
        config.save();
    }

    private JSONObject sync(Git git, JSONObject options, Job job) throws Exception {
        Repository repo = git.getRepository();
        String url = repo.getConfig().getString("remote", "origin", "url");
        if (url == null) throw failure("请先设置 origin 远程地址。");
        remoteUrl(url);
        CredentialsProvider auth = credentials(url);
        if ("push".equals(job.operation)) {
            String branch = repo.getBranch();
            if (!url.equals(options.optString("url")) || !branch.equals(options.optString("branch")) ||
                    !repo.getFullBranch().equals(Constants.R_HEADS + branch) || repo.resolve(Constants.HEAD) == null) {
                throw failure("推送目标有变化或当前分支还没有提交，请重新确认。");
            }
            job.seal();
            String ref = Constants.R_HEADS + branch;
            for (PushResult result : git.push().setRemote("origin").setRefSpecs(new RefSpec(ref + ":" + ref))
                    .setCredentialsProvider(auth)
                    .setTimeout(25).setProgressMonitor(job).setTransportConfigCallback(GitWorkspace::network).call()) {
                for (RemoteRefUpdate item : result.getRemoteUpdates()) {
                    if (item.getStatus() != RemoteRefUpdate.Status.OK && item.getStatus() != RemoteRefUpdate.Status.UP_TO_DATE) {
                        throw failure("远程拒绝推送：" + item.getStatus().name());
                    }
                }
            }
            if (options.optBoolean("upstream")) {
                repo.getConfig().setString("branch", branch, "remote", "origin");
                repo.getConfig().setString("branch", branch, "merge", ref);
                repo.getConfig().save();
            }
            return status(git);
        }
        if ("pull".equals(job.operation)) clean(git);
        git.fetch().setRemote("origin").setTimeout(25).setProgressMonitor(job)
                .setCredentialsProvider(auth)
                .setTransportConfigCallback(GitWorkspace::network).call();
        if (!"pull".equals(job.operation)) { job.check(); return status(git); }
        job.seal();
        String branch = repo.getBranch();
        BranchTrackingStatus upstream = BranchTrackingStatus.of(repo, branch);
        String tracking = upstream == null ? Constants.R_REMOTES + "origin/" + branch : upstream.getRemoteTrackingBranch();
        if (!tracking.startsWith(Constants.R_REMOTES + "origin/") || repo.exactRef(tracking) == null) {
            throw failure("没有可快进的 origin 跟踪分支。");
        }
        JSONObject merged = merge(git, tracking, true);
        if (upstream == null && Arrays.asList("ALREADY_UP_TO_DATE", "FAST_FORWARD").contains(merged.optString("mergeResult"))) {
            repo.getConfig().setString("branch", branch, "remote", "origin");
            repo.getConfig().setString("branch", branch, "merge", Constants.R_HEADS + branch);
            repo.getConfig().save();
            return status(git).put("mergeResult", merged.optString("mergeResult"));
        }
        return merged;
    }
}

