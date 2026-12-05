package tt.xinjian.cn;

import android.app.Activity;
import android.content.Intent;
import android.net.Uri;
import android.util.AtomicFile;
import android.util.Base64;
import android.webkit.JavascriptInterface;
import android.webkit.WebView;

import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

import java.io.*;
import java.nio.ByteBuffer;
import java.nio.charset.CodingErrorAction;
import java.nio.charset.StandardCharsets;
import java.util.Arrays;
import java.util.HashMap;
import java.util.Locale;
import java.util.Map;
import java.util.UUID;
import java.util.zip.ZipEntry;
import java.util.zip.ZipFile;
import java.util.zip.ZipInputStream;
import java.util.zip.ZipOutputStream;

/** Native storage for projects. The flat bookshelf is not part of this directory. */
public final class ProjectFiles {
    private static final int EXPORT = 1082;
    private static final int CHUNK = 256 * 1024;
    private static final int MAX_TEXT = 8 * 1024 * 1024;
    private static final int MAX_ZIP = 32 * 1024 * 1024;
    private static final int MAX_CONTENT = 64 * 1024 * 1024;
    private static final int MAX_ENTRIES = 4096;
    private static final long BACKUP_INTERVAL = 24L * 60 * 60 * 1000;
    private static final String ZIP_METADATA = ".xinjian-project.json";
    private static final String ZIP_HISTORY = ".xinjian-history.bundle";
    private static final java.util.regex.Pattern CREDENTIAL = java.util.regex.Pattern.compile(
            "-----BEGIN (?:[A-Z0-9]+ )*PRIVATE KEY-----|gh[pousr]_[A-Za-z0-9]{24,}|github_pat_[A-Za-z0-9_]{30,}|(?:AKIA|ASIA)[A-Z0-9]{16}");
    private final Activity activity;
    private final WebView web;
    private final File root;
    private final File backups;
    private final GitWorkspace git;
    private static boolean recoveredStaging;
    private File importZip;
    private int importLength;
    private File exportZip;

    public ProjectFiles(Activity activity, WebView web) {
        this.activity = activity;
        this.web = web;
        root = new File(activity.getFilesDir(), "projects-v1");
        backups = new File(activity.getFilesDir(), "project-backups-v1");
        git = new GitWorkspace(this, activity);
    }

    @JavascriptInterface public synchronized String request(String operation, String id, String path, String value) {
        try {
            return new JSONObject().put("data", run(operation, id, path, value)).toString();
        } catch (Exception error) {
            return "{\"error\":" + JSONObject.quote(error instanceof ProjectError ? error.getMessage() : "工程文件操作失败。") + "}";
        }
    }

    private Object run(String operation, String id, String path, String value) throws Exception {
        directory(root);
        recoverStaging();
        switch (operation) {
            case "gitAvailable": return GitWorkspace.available();
            case "gitStart":
                if (value.length() > 32 * 1024) throw new ProjectError("Git 参数过多。");
                try { return git.start(path, id, new JSONObject(value)); }
                catch (IOException error) { throw new ProjectError(error.getMessage()); }
            case "gitPoll":
                try { return git.poll(id); }
                catch (IOException error) { throw new ProjectError(error.getMessage()); }
            case "gitCancel": return git.cancel(id);
            case "githubCancelFlow": return git.cancelDeviceFlow(id);
            case "githubOpenUrl":
                try { return git.openGithub(path); }
                catch (IOException error) { throw new ProjectError(error.getMessage()); }
            case "list": return list();
            case "create": return create(path, null, null);
            case "createTemplate":
                if (value.length() > 65536) throw new ProjectError("工程模板过大。");
                return create(path, null, new JSONObject(value));
            case "importBegin": return begin(path);
            case "importChunk": return append(id, path, value);
            case "importFinish": return finish(id, path);
            case "importCancel": cancel(id); return true;
            case "backupList": return backupList();
            case "backupInspect": return inspectBackup(id);
            case "backupRestore": return restoreBackup(id, path);
            case "backupDelete": return deleteBackup(id);
        }
        if (git.locksProject(id) || "deleteProject".equals(operation) && git.busy(id)) {
            throw new ProjectError("工程正在执行 Git 操作，请稍候。");
        }
        File project = project(id);
        File files = new File(project, "files");
        JSONObject info = metadata(project);
        if ("tree".equals(operation)) return info.put("nodes", tree(files));
        if ("open".equals(operation)) {
            info.put("opened", System.currentTimeMillis());
            save(project, info);
            return info;
        }
        if ("export".equals(operation) || "backupCreate".equals(operation)) {
            if (git.busy(id)) throw new ProjectError("工程正在执行 Git 操作，请稍候。");
            boolean history = "history".equals(path);
            return "export".equals(operation) ? export(files, info, history) : createBackup(files, info, history, false);
        }
        if ("backupPolicy".equals(operation)) {
            info.put("autoBackup", Boolean.parseBoolean(value));
            save(project, info);
            return info;
        }
        if ("backupAuto".equals(operation)) {
            long now = System.currentTimeMillis();
            long last = info.optLong("autoBackupChecked");
            if (!info.optBoolean("autoBackup") || last > 0 && now >= last && now - last < BACKUP_INTERVAL ||
                    git.busy(id)) return new JSONObject().put("created", false);
            JSONObject backup = createBackup(files, info, false, true);
            info.put("autoBackupChecked", now);
            save(project, info);
            return new JSONObject().put("created", backup != null);
        }
        if ("favorite".equals(operation)) {
            info.put("favorite", Boolean.parseBoolean(value));
            save(project, info);
            return info;
        }
        if ("renameProject".equals(operation)) {
            uniqueName(path, id);
            info.put("name", path);
            save(project, info);
            return info;
        }
        if ("deleteProject".equals(operation)) {
            File removed = new File(root, ".deleted-" + UUID.randomUUID());
            if (!project.renameTo(removed)) throw new IOException();
            erase(removed);
            return true;
        }
        if ("entry".equals(operation) && path.isEmpty()) {
            info.put("entry", "");
            save(project, info);
            return true;
        }
        File file = resolve(files, path);
        switch (operation) {
            case "mkdir":
                requireParent(file);
                requireRoom(files, 1);
                if (!file.mkdir()) return fail("名称已存在。");
                markEdited(files);
                return true;
            case "make":
                requireParent(file);
                requireRoom(files, 1);
                if (!file.createNewFile()) throw new ProjectError("名称已存在。");
                markEdited(files);
                return true;
            case "read":
                String contents = text(file, MAX_TEXT);
                if (contents.indexOf('\0') >= 0) throw new ProjectError("这个文件含有二进制内容，可以随工程原样导出。");
                return contents;
            case "bytes":
                if (!file.isFile() || file.length() > MAX_TEXT) throw new ProjectError("运行快照单个文件最大为 8 MiB。");
                try (FileInputStream in = new FileInputStream(file); ByteArrayOutputStream bytes = new ByteArrayOutputStream()) {
                    transfer(in, bytes, MAX_TEXT);
                    return Base64.encodeToString(bytes.toByteArray(), Base64.NO_WRAP);
                }
            case "importAsset":
                requireParent(file);
                requireRoom(files, 1);
                if (value.length() > 5592410) throw new ProjectError("导入文件最多 4 MiB。");
                byte[] asset = Base64.decode(value, Base64.DEFAULT);
                if (asset.length > 4 * 1024 * 1024 || file.exists()) throw new ProjectError("文件过大或目标已存在。");
                File staging = File.createTempFile(".import-", ".tmp", project);
                try {
                    try (FileOutputStream out = new FileOutputStream(staging)) { out.write(asset); out.getFD().sync(); }
                    if (!staging.renameTo(file)) throw new IOException();
                } finally { staging.delete(); }
                markEdited(files);
                return true;
            case "preview":
                if (!file.isFile() || !ProjectPreview.isDocument(path)) throw new ProjectError("请选择工程中的 HTML 文件。");
                ProjectPreview preview;
                try { preview = ProjectPreview.freeze(files); }
                catch (IOException error) { throw new ProjectError(error.getMessage()); }
                if (!preview.contains(path)) throw new ProjectError("预览入口不在可访问的静态资源中。");
                activity.runOnUiThread(() -> preview.show(activity, path));
                return true;
            case "write":
                return write(project, file, value);
            case "writeExpected":
                if (value.length() > MAX_TEXT * 12 + 1024) throw new ProjectError("保存请求过大。");
                JSONObject edit = new JSONObject(value);
                String desired = edit.getString("text");
                String onDisk = text(file, MAX_TEXT);
                if (onDisk.equals(desired)) return true;
                if (!onDisk.equals(edit.getString("expected"))) throw new ProjectError("磁盘文件已变化。");
                return write(project, file, desired);
            case "entry":
                if (!file.isFile()) throw new ProjectError("入口必须是工程中的文件。");
                info.put("entry", path);
                save(project, info);
                return true;
            case "delete":
            case "move":
            case "copy":
                boolean removing = "delete".equals(operation);
                if (!removing && value.isEmpty()) throw new ProjectError("请填写目标路径。");
                boolean relocated = relocate(project, files, info, file, path, removing ? "" : value, "copy".equals(operation));
                if (relocated) markEdited(files);
                return relocated;
            default: throw new ProjectError("未知工程操作。");
        }
    }

    private JSONArray list() throws Exception {
        JSONArray out = new JSONArray();
        for (File candidate : children(root)) {
            if (!candidate.getName().matches("[a-f0-9-]{36}")) continue;
            try {
                JSONObject info = metadata(candidate);
                File files = new File(candidate, "files");
                File gitDirectory = new File(files, ".git");
                boolean managed = gitDirectory.isDirectory() && direct(gitDirectory);
                info.put("git", managed).put("modifiedAt", files.lastModified())
                        .put("location", "projects-v1/" + candidate.getName() + "/files");
                if (managed) {
                    try {
                        String head = text(new File(gitDirectory, "HEAD"), 1024).trim();
                        if (head.startsWith("ref: refs/heads/")) info.put("branch", head.substring(16));
                        String config = text(new File(gitDirectory, "config"), 16384);
                        info.put("remoteConfigured", config.contains("[remote \"origin\"]"));
                    } catch (Exception ignored) { /* The engineer can recover the project through its Git panel. */ }
                }
                out.put(info);
            } catch (IOException | JSONException ignored) {}
        }
        return out;
    }

    private static void markEdited(File files) {
        files.setLastModified(System.currentTimeMillis());
    }

    private static boolean write(File project, File file, String value) throws Exception {
        if (!file.isFile()) throw new ProjectError("文件已不存在。");
        byte[] utf8 = value.getBytes(StandardCharsets.UTF_8);
        if (utf8.length > MAX_TEXT) throw new ProjectError("可编辑文本最大为 8 MiB。");
        File pending = File.createTempFile(".write-", ".tmp", project);
        try {
            try (FileOutputStream out = new FileOutputStream(pending)) { out.write(utf8); out.getFD().sync(); }
            if (!pending.renameTo(file)) throw new IOException();
            markEdited(new File(project, "files"));
        } finally { pending.delete(); }
        return true;
    }

    private void uniqueName(String name, String current) throws Exception {
        component(name);
        JSONArray existing = list();
        for (int i = 0; i < existing.length(); i++) {
            JSONObject item = existing.getJSONObject(i);
            if (!current.equals(item.getString("id")) && name.equalsIgnoreCase(item.getString("name"))) {
                throw new ProjectError("已有同名工程，请换一个工程名称。");
            }
        }
    }

    private JSONObject create(String name, File zip, JSONObject template) throws Exception {
        uniqueName(name, "");
        String id = UUID.randomUUID().toString();
        File stage = new File(root, ".stage-" + id), files = new File(stage, "files");
        try {
            directory(files);
            String entry;
            if (zip == null) entry = template == null ? "" : seed(files, template);
            else {
                File bundle = new File(stage, "history.bundle");
                JSONObject archive = unpack(zip, files, bundle);
                entry = archive.optString("entry");
                if (bundle.isFile()) {
                    if (!GitWorkspace.available()) throw new ProjectError("恢复 Git 历史需要 Android 11 或更新版本。");
                    git.restoreHistory(files, bundle, archive.optString("branch"));
                    if (!bundle.delete()) throw new IOException("无法清理临时历史文件。");
                }
            }
            JSONObject info = new JSONObject().put("id", id).put("name", name).put("entry", entry)
                    .put("opened", System.currentTimeMillis());
            save(stage, info);
            if (!stage.renameTo(new File(root, id))) throw new IOException();
            return info;
        } finally { erase(stage); }
    }

    private static String seed(File folder, JSONObject template) throws Exception {
        JSONArray entries = template.getJSONArray("files");
        if (entries.length() > 32) throw new ProjectError("工程模板文件过多。");
        Map<String, String> seen = new HashMap<>();
        for (int i = 0; i < entries.length(); i++) {
            JSONObject item = entries.getJSONObject(i);
            String path = item.getString("path");
            File file = resolve(folder, path);
            rejectCaseConflict(seen, path);
            directory(file.getParentFile());
            if (file.exists()) throw new ProjectError("模板含重复文件。");
            try (FileOutputStream out = new FileOutputStream(file)) {
                out.write(item.getString("text").getBytes(StandardCharsets.UTF_8));
            }
        }
        String entry = template.optString("entry");
        if (!entry.isEmpty() && !resolve(folder, entry).isFile()) throw new ProjectError("模板入口不存在。");
        return entry;
    }

    static void rejectCaseConflict(Map<String, String> seen, String path) throws ProjectError {
        int end = 0;
        do {
            int next = path.indexOf('/', end);
            end = next < 0 ? path.length() : next;
            String prefix = path.substring(0, end);
            String prior = seen.put(prefix.toLowerCase(Locale.ROOT), prefix);
            if (prior != null && !prior.equals(prefix)) throw new ProjectError("路径存在大小写冲突。");
            if (end == path.length()) return;
            end++;
        } while (end < path.length());
    }

    private File project(String id) throws Exception {
        if (!id.matches("[a-f0-9]{8}(-[a-f0-9]{4}){3}-[a-f0-9]{12}")) throw new ProjectError("工程不存在。");
        File file = new File(root, id);
        if (!file.isDirectory() || !direct(file)) throw new ProjectError("工程不存在。");
        return file;
    }

    File gitFiles(String id) throws Exception {
        File files = new File(project(id), "files");
        if (!files.isDirectory() || !direct(files)) throw new ProjectError("工程目录无效。");
        return files.getCanonicalFile();
    }

    File stageClone(String name) throws Exception {
        uniqueName(name, "");
        File stage = new File(root, ".git-clone-" + UUID.randomUUID());
        if (!stage.mkdir()) throw new IOException("无法创建克隆临时目录。");
        return new File(stage.getCanonicalFile(), "files");
    }

    synchronized JSONObject publishClone(File stage, String name) throws Exception {
        uniqueName(name, "");
        String id = UUID.randomUUID().toString();
        File files = new File(stage, "files");
        String entry = "";
        for (String candidate : Arrays.asList("index.html", "main.py", "main.js", "Main.java", "main.c", "main.cpp")) {
            if (new File(files, candidate).isFile()) { entry = candidate; break; }
        }
        JSONObject info = new JSONObject().put("id", id).put("name", name).put("entry", entry)
                .put("opened", System.currentTimeMillis());
        save(stage, info);
        if (!stage.renameTo(new File(root, id))) throw new IOException("无法保存克隆的工程。");
        return info;
    }

    private static void component(String part) throws ProjectError {
        if (part.isEmpty() || part.length() > 160 || !part.equals(part.trim()) || part.equals(".") || part.equals("..") ||
                gitMetadata(part) ||
                part.matches("(?s).*[\\\\/:*?\"<>|\\p{Cntrl}].*")) throw new ProjectError("文件或文件夹名称无效。");
    }

    private static boolean gitMetadata(String name) {
        return name.matches("(?i)(?:\\.git[ .]*|git~[1-9][0-9]*)");
    }

    private static boolean direct(File file) throws IOException {
        return file.getCanonicalFile().equals(new File(file.getParentFile().getCanonicalFile(), file.getName()));
    }

    private static File resolve(File parent, String path) throws Exception {
        validatePath(path);
        File target = new File(parent, path);
        if (!target.getCanonicalPath().equals(parent.getCanonicalPath() + File.separator + path)) {
            throw new ProjectError("文件路径超出工程目录。");
        }
        return target;
    }

    static void validatePath(String path) throws ProjectError {
        if (path.length() > 800 || path.equalsIgnoreCase(ZIP_METADATA) || path.equalsIgnoreCase(ZIP_HISTORY)) {
            throw new ProjectError("文件路径无效。");
        }
        String[] parts = path.split("/", -1);
        if (parts.length > 32) throw new ProjectError("目录层级超过限制。");
        for (String part : parts) component(part);
    }

    private static void requireParent(File file) throws ProjectError {
        if (!file.getParentFile().isDirectory()) throw new ProjectError("目标文件夹不存在。");
    }

    private static File[] children(File directory) throws IOException {
        File[] files = directory.listFiles();
        if (files == null) throw new IOException();
        Arrays.sort(files, (a, b) -> a.getName().compareTo(b.getName()));
        return files;
    }

    private static void directory(File file) throws IOException {
        if (!file.isDirectory() && !file.mkdirs()) throw new IOException();
    }

    private static boolean fail(String message) throws ProjectError { throw new ProjectError(message); }

    private static String text(File file, int limit) throws Exception {
        if (!file.isFile()) throw new ProjectError("文件不存在。");
        try (FileInputStream input = new FileInputStream(file); ByteArrayOutputStream bytes = new ByteArrayOutputStream()) {
            transfer(input, bytes, limit);
            try {
                return StandardCharsets.UTF_8.newDecoder().onMalformedInput(CodingErrorAction.REPORT)
                        .onUnmappableCharacter(CodingErrorAction.REPORT).decode(ByteBuffer.wrap(bytes.toByteArray())).toString();
            } catch (java.nio.charset.CharacterCodingException error) {
                throw new ProjectError("这个文件不是 UTF-8 文本，可以随工程原样导出。");
            }
        }
    }

    private static JSONObject metadata(File project) throws Exception {
        AtomicFile atomic = new AtomicFile(new File(project, "info.json"));
        try (InputStream in = atomic.openRead(); ByteArrayOutputStream out = new ByteArrayOutputStream()) {
            transfer(in, out, 16 * 1024);
            return new JSONObject(new String(out.toByteArray(), StandardCharsets.UTF_8));
        }
    }

    private static void save(File project, JSONObject info) throws Exception {
        AtomicFile atomic = new AtomicFile(new File(project, "info.json"));
        FileOutputStream output = atomic.startWrite();
        try {
            output.write(info.toString().getBytes(StandardCharsets.UTF_8));
            atomic.finishWrite(output);
        } catch (IOException error) { atomic.failWrite(output); throw error; }
    }

    private static JSONArray tree(File files) throws Exception {
        JSONArray result = new JSONArray();
        collect(files, "", result);
        return result;
    }

    private static void requireRoom(File files, int incoming) throws Exception {
        if (tree(files).length() + incoming > MAX_ENTRIES) throw new ProjectError("工程最多包含 4096 项。");
    }

    private static void collect(File directory, String prefix, JSONArray out) throws Exception {
        for (File file : children(directory)) {
            if (gitMetadata(file.getName()) || !direct(file)) continue;
            if (out.length() >= MAX_ENTRIES) throw new ProjectError("工程文件数超过 4096。");
            String path = prefix + file.getName();
            boolean folder = file.isDirectory();
            out.put(new JSONObject().put("path", path).put("directory", folder).put("size", folder ? 0 : file.length()));
            if (folder) collect(file, path + "/", out);
        }
    }

    private boolean relocate(File project, File files, JSONObject info, File source, String path,
                             String destination, boolean copy) throws Exception {
        if (!source.exists()) throw new ProjectError("文件或文件夹已不存在。");
        File target = destination.isEmpty() ? new File(project, ".trash-" + UUID.randomUUID()) : resolve(files, destination);
        requireParent(target);
        if (target.exists()) throw new ProjectError("目标已有同名文件或文件夹。");
        if (target.getCanonicalPath().startsWith(source.getCanonicalPath() + File.separator)) {
            throw new ProjectError("不能移到自己的子目录。");
        }
        JSONArray descendants = source.isDirectory() && !destination.isEmpty() ? tree(source) : new JSONArray();
        for (int i = 0; i < descendants.length(); i++) {
            validatePath(destination + "/" + descendants.getJSONObject(i).getString("path"));
        }
        if (copy) {
            requireRoom(files, descendants.length() + 1);
            File stage = new File(project, ".copy-" + UUID.randomUUID());
            try {
                copy(source, stage, MAX_CONTENT);
                if (!stage.renameTo(target)) throw new IOException();
            } finally { erase(stage); }
            return true;
        }
        String entry = info.getString("entry");
        if (!source.renameTo(target)) throw new IOException();
        try {
            if (entry.equals(path) || entry.startsWith(path + "/")) {
                info.put("entry", destination.isEmpty() ? "" : destination + entry.substring(path.length()));
                save(project, info);
            }
        } catch (Exception error) {
            if (!target.renameTo(source)) throw new IOException("Rollback failed", error);
            throw error;
        }
        if (destination.isEmpty()) erase(target);
        return true;
    }

    private static long copy(File source, File destination, long limit) throws Exception {
        if (source.isDirectory()) {
            directory(destination);
            long bytes = 0;
            for (File file : children(source)) bytes += copy(file, new File(destination, file.getName()), limit - bytes);
            return bytes;
        }
        try (InputStream in = new FileInputStream(source); OutputStream out = new FileOutputStream(destination)) {
            return transfer(in, out, limit);
        }
    }

    static void erase(File file) {
        File[] children;
        try { children = direct(file) ? file.listFiles() : null; }
        catch (IOException error) { children = null; }
        if (children != null) for (File child : children) erase(child);
        file.delete();
    }

    private String begin(String length) throws Exception {
        int size = Integer.parseInt(length);
        if (size < 4 || size > MAX_ZIP) throw new ProjectError("ZIP 最大为 32 MiB。");
        if (importZip != null) importZip.delete();
        importZip = File.createTempFile("xj-import-", ".zip", activity.getCacheDir());
        importLength = size;
        return importZip.getName();
    }

    private boolean append(String token, String offset, String encoded) throws Exception {
        if (!tokenMatches(token) || encoded.length() > (CHUNK + 2) / 3 * 4) throw new ProjectError("ZIP 导入已取消。");
        byte[] data = Base64.decode(encoded, Base64.DEFAULT);
        long start = Long.parseLong(offset);
        if (data.length > CHUNK || start != importZip.length() || start + data.length > importLength) throw new IOException();
        try (FileOutputStream out = new FileOutputStream(importZip, true)) { out.write(data); }
        return true;
    }

    private Object finish(String token, String name) throws Exception {
        if (!tokenMatches(token) || importZip.length() != importLength) throw new ProjectError("ZIP 未完整读取。");
        try { return create(name, importZip, null); } finally { cancel(token); }
    }

    synchronized File takeBundle(String token) throws Exception {
        if (!tokenMatches(token) || importZip.length() != importLength) throw new ProjectError("Git Bundle 未完整读取。");
        File bundle = importZip;
        importZip = null;
        return bundle;
    }

    private boolean tokenMatches(String token) { return importZip != null && importZip.getName().equals(token); }
    private void cancel(String token) {
        if (tokenMatches(token)) { importZip.delete(); importZip = null; }
    }

    private static JSONObject unpack(File zip, File files, File bundle) throws Exception {
        int entries = 0;
        long bytes = 0;
        JSONObject metadata = new JSONObject();
        java.util.HashSet<String> seen = new java.util.HashSet<>();
        Map<String, String> cases = new HashMap<>();
        int expected;
        try (ZipFile directory = new ZipFile(zip)) { expected = directory.size(); }
        if (expected > MAX_ENTRIES + 2) throw new ProjectError("ZIP 内有过多文件。");
        rejectZipLinks(zip, expected);
        try (ZipInputStream stream = new ZipInputStream(new BufferedInputStream(new FileInputStream(zip)))) {
            for (ZipEntry item; (item = stream.getNextEntry()) != null;) {
                String path = item.getName();
                if (path.endsWith("/")) path = path.substring(0, path.length() - 1);
                if (++entries > MAX_ENTRIES + 2) throw new ProjectError("ZIP 内有过多文件。");
                if (!seen.add(path)) throw new ProjectError("ZIP 内含重复路径。");
                rejectCaseConflict(cases, path);
                if (path.equals(ZIP_METADATA) && !item.isDirectory()) {
                    ByteArrayOutputStream data = new ByteArrayOutputStream();
                    transfer(stream, data, 16 * 1024);
                    metadata = new JSONObject(new String(data.toByteArray(), StandardCharsets.UTF_8));
                } else if (path.equals(ZIP_HISTORY) && !item.isDirectory()) {
                    try (OutputStream target = new FileOutputStream(bundle)) { transfer(stream, target, MAX_ZIP); }
                } else {
                    File output = resolve(files, path);
                    if (item.isDirectory()) { directory(output); transfer(stream, new ByteArrayOutputStream(), 0); }
                    else {
                        directory(output.getParentFile());
                        if (output.exists()) throw new ProjectError("ZIP 内文件与目录重名。");
                        try (OutputStream target = new FileOutputStream(output)) { bytes += transfer(stream, target, MAX_CONTENT - bytes); }
                    }
                }
                stream.closeEntry();
            }
        }
        if (expected != entries) throw new ProjectError("ZIP 文件不完整。");
        tree(files);
        if (metadata.optBoolean("history") != bundle.isFile()) throw new ProjectError("ZIP 的 Git 历史与目录清单不符。");
        String entry = metadata.optString("entry");
        return metadata.put("entry", !entry.isEmpty() && resolve(files, entry).isFile() ? entry : "");
    }

    private static int shortLE(RandomAccessFile file) throws IOException {
        return Short.reverseBytes(file.readShort()) & 0xffff;
    }

    private static long intLE(RandomAccessFile file) throws IOException {
        return Integer.reverseBytes(file.readInt()) & 0xffffffffL;
    }

    /** ZIP unix mode is stored in the central directory rather than the local file header. */
    private static void rejectZipLinks(File archive, int entries) throws IOException {
        try (RandomAccessFile file = new RandomAccessFile(archive, "r")) {
            byte[] tail = new byte[(int) Math.min(file.length(), 65557)];
            file.seek(file.length() - tail.length);
            file.readFully(tail);
            ByteBuffer bytes = ByteBuffer.wrap(tail).order(java.nio.ByteOrder.LITTLE_ENDIAN);
            for (int at = tail.length - 22; at >= 0; at--) {
                if (bytes.getInt(at) != 0x06054b50 || at + 22 + (bytes.getShort(at + 20) & 0xffff) != tail.length) continue;
                if (bytes.getShort(at + 4) != 0 || bytes.getShort(at + 6) != 0 ||
                        (bytes.getShort(at + 10) & 0xffff) != entries) break;
                long position = bytes.getInt(at + 16) & 0xffffffffL;
                long finish = position + (bytes.getInt(at + 12) & 0xffffffffL);
                if (finish != file.length() - tail.length + at) break;
                for (int i = 0; i < entries; i++) {
                    if (position + 46 > finish) throw new ProjectError("ZIP 目录不完整。");
                    file.seek(position);
                    if (intLE(file) != 0x02014b50) throw new ProjectError("ZIP 目录不完整。");
                    file.seek(position + 28);
                    int extra = shortLE(file) + shortLE(file) + shortLE(file);
                    file.seek(position + 38);
                    long attrs = intLE(file);
                    if (((attrs >>> 16) & 0170000) == 0120000) throw new ProjectError("ZIP 含不安全的符号链接。");
                    position += 46L + extra;
                }
                if (position == finish) return;
                break;
            }
        }
        throw new ProjectError("ZIP 目录格式无效。");
    }

    static boolean secretPath(String path) {
        for (String part : path.toLowerCase(java.util.Locale.ROOT).split("/")) {
            if (part.matches("(?:\\.local|\\.ssh|\\.aws|\\.git-credentials|\\.netrc|\\.npmrc|\\.pypirc|id_rsa|id_ed25519|.*\\.(?:jks|keystore|p12|pfx|pem|key))") ||
                    part.equals(".env") || part.startsWith(".env.") && !part.equals(".env.example")) return true;
        }
        return false;
    }

    private static void cleanStages(File directory, String prefixes) {
        File[] staged = directory.listFiles((parent, name) ->
                name.matches(prefixes + "[a-f0-9]{8}(-[a-f0-9]{4}){3}-[a-f0-9]{12}"));
        if (staged != null) for (File item : staged) erase(item);
    }

    private void recoverStaging() {
        synchronized (ProjectFiles.class) {
            if (recoveredStaging) return;
            cleanStages(root, "(?:\\.stage-|\\.git-clone-|\\.deleted-)");
            cleanStages(backups, "(?:\\.pending-|\\.deleted-)");
            recoveredStaging = true;
        }
    }

    static boolean privateArchivePath(String path) {
        if (secretPath(path)) return true;
        for (String part : path.toLowerCase(java.util.Locale.ROOT).split("/")) {
            if (part.matches("(?:\\.cache|__pycache__|\\.gradle|\\.idea|.*\\.tmp)")) return true;
        }
        return false;
    }

    static boolean containsCredential(InputStream in) throws IOException {
        byte[] bytes = new byte[8192 + 384];
        int tail = 0;
        for (int count; (count = in.read(bytes, tail, bytes.length - tail)) != -1;) {
            if (count == 0) continue;
            int length = tail + count;
            if (CREDENTIAL.matcher(new String(bytes, 0, length, StandardCharsets.ISO_8859_1)).find()) return true;
            tail = Math.min(384, length);
            System.arraycopy(bytes, length - tail, bytes, 0, tail);
        }
        return false;
    }

    private static ZipEntry archiveEntry(String path) {
        ZipEntry entry = new ZipEntry(path);
        entry.setTime(0);
        return entry;
    }

    private JSONObject archive(File files, JSONObject info, File zip, boolean history) throws Exception {
        File bundle = null;
        try {
            JSONObject manifest = new JSONObject().put("entry", info.optString("entry")).put("history", history);
            if (history) {
                if (!GitWorkspace.available()) throw new ProjectError("导出 Git 历史需要 Android 11 或更新版本。");
                bundle = File.createTempFile("xj-history-", ".bundle", activity.getCacheDir());
                manifest.put("branch", git.exportHistory(files, bundle, MAX_ZIP));
            }
            JSONArray nodes = tree(files);
            int saved = 0, omitted = 0;
            long total = 0;
            try (FileOutputStream file = new FileOutputStream(zip);
                 ZipOutputStream out = new ZipOutputStream(new BufferedOutputStream(file))) {
                for (int i = 0; i < nodes.length(); i++) {
                    JSONObject node = nodes.getJSONObject(i);
                    String path = node.getString("path");
                    boolean folder = node.getBoolean("directory");
                    if (privateArchivePath(path)) { omitted++; continue; }
                    File item = resolve(files, path);
                    if (!folder) {
                        if (item.length() > MAX_CONTENT - total) throw new ProjectError("工程内容超过 64 MiB。");
                        try (InputStream input = new BufferedInputStream(new FileInputStream(item))) {
                            if (containsCredential(input)) { omitted++; continue; }
                        }
                    }
                    out.putNextEntry(archiveEntry(folder ? path + "/" : path));
                    if (!folder) {
                        try (InputStream input = new FileInputStream(item)) { total += transfer(input, out, MAX_CONTENT - total); }
                        saved++;
                    }
                    out.closeEntry();
                }
                if (bundle != null) {
                    out.putNextEntry(archiveEntry(ZIP_HISTORY));
                    try (InputStream input = new FileInputStream(bundle)) { transfer(input, out, MAX_ZIP); }
                    out.closeEntry();
                }
                out.putNextEntry(archiveEntry(ZIP_METADATA));
                out.write(manifest.toString().getBytes(StandardCharsets.UTF_8));
                out.closeEntry();
                out.finish();
                out.flush();
                file.getFD().sync();
            }
            if (zip.length() > MAX_ZIP) throw new ProjectError("ZIP 超过 32 MiB。");
            return manifest.put("fileCount", saved).put("omitted", omitted);
        } finally { if (bundle != null) bundle.delete(); }
    }

    private static String sha256(File file) throws Exception {
        java.security.MessageDigest digest = java.security.MessageDigest.getInstance("SHA-256");
        try (InputStream in = new FileInputStream(file)) {
            byte[] chunk = new byte[8192];
            for (int size; (size = in.read(chunk)) != -1;) digest.update(chunk, 0, size);
        }
        return android.util.Base64.encodeToString(digest.digest(), android.util.Base64.NO_WRAP);
    }

    private File backup(String id) throws Exception {
        if (!id.matches("[a-f0-9]{8}(-[a-f0-9]{4}){3}-[a-f0-9]{12}")) throw new ProjectError("备份不存在。");
        File file = new File(backups, id);
        if (!file.isDirectory() || !direct(file)) throw new ProjectError("备份不存在。");
        return file;
    }

    private JSONArray backupList() throws Exception {
        directory(backups);
        JSONArray result = new JSONArray();
        for (File item : children(backups)) {
            if (!item.getName().matches("[a-f0-9-]{36}") || !item.isDirectory() || !direct(item)) continue;
            try { result.put(metadata(item)); }
            catch (IOException | JSONException damaged) { /* Partial and damaged backups are never offered for restore. */ }
        }
        return result;
    }

    private JSONObject createBackup(File files, JSONObject info, boolean history, boolean automatic) throws Exception {
        directory(backups);
        JSONArray listed = backupList();
        if (listed.length() >= 16) throw new ProjectError("最多保留 16 份本机工程备份。");
        long used = 0;
        for (int i = 0; i < listed.length(); i++) used += listed.getJSONObject(i).optLong("size");
        String id = UUID.randomUUID().toString();
        File stage = new File(backups, ".pending-" + id), zip = new File(stage, "project.zip");
        try {
            directory(stage);
            JSONObject record = archive(files, info, zip, history).put("id", id).put("source", info.getString("id"))
                    .put("name", info.getString("name")).put("created", System.currentTimeMillis())
                    .put("size", zip.length()).put("digest", sha256(zip)).put("automatic", automatic);
            if (automatic) {
                for (int i = 0; i < listed.length(); i++) {
                    JSONObject existing = listed.getJSONObject(i);
                    if (existing.optBoolean("automatic") &&
                            existing.optString("source").equals(record.getString("source")) &&
                            existing.optString("digest").equals(record.getString("digest"))) {
                        try { inspectBackup(existing.getString("id")); return null; }
                        catch (IOException | JSONException damaged) { /* Preserve the damaged copy and write a fresh snapshot. */ }
                    }
                }
            }
            if (used + zip.length() > 128L << 20) throw new ProjectError("本机工程备份总量最多为 128 MiB。");
            save(stage, record);
            if (!stage.renameTo(new File(backups, id))) throw new ProjectError("无法发布工程备份。");
            return record;
        } finally { erase(stage); }
    }

    private JSONObject inspectBackup(String id) throws Exception {
        File file = backup(id), zip = new File(file, "project.zip");
        JSONObject record = metadata(file);
        if (!zip.isFile() || !direct(zip) || zip.length() != record.getLong("size") || zip.length() > MAX_ZIP ||
                !sha256(zip).equals(record.getString("digest"))) throw new ProjectError("备份校验失败，原工程已保留。");
        return record;
    }

    private JSONObject restoreBackup(String id, String name) throws Exception {
        inspectBackup(id);
        return create(name, new File(backup(id), "project.zip"), null);
    }

    private boolean deleteBackup(String id) throws Exception {
        File file = backup(id), removed = new File(backups, ".deleted-" + UUID.randomUUID());
        if (!file.renameTo(removed)) throw new ProjectError("无法移除备份。");
        erase(removed);
        return true;
    }

    private boolean export(File files, JSONObject info, boolean history) throws Exception {
        if (exportZip != null) throw new ProjectError("请先完成正在进行的工程导出。");
        File zip = File.createTempFile("xj-export-", ".zip", activity.getCacheDir());
        boolean ready = false;
        try {
            archive(files, info, zip, history);
            String name = info.getString("name");
            exportZip = zip;
            activity.runOnUiThread(() -> {
                Intent save = new Intent(Intent.ACTION_CREATE_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE)
                        .setType("application/zip").putExtra(Intent.EXTRA_TITLE, name + ".zip");
                try { activity.startActivityForResult(save, EXPORT); }
                catch (RuntimeException error) { result(EXPORT, Activity.RESULT_OK, null); }
            });
            ready = true;
            return true;
        } finally { if (!ready) zip.delete(); }
    }

    public synchronized boolean result(int request, int code, Intent data) {
        if (request != EXPORT) return false;
        File zip = exportZip;
        exportZip = null;
        if (zip == null) return true;
        if (code != Activity.RESULT_OK || data == null || data.getData() == null) {
            zip.delete();
            notifyExport(code == Activity.RESULT_CANCELED ? "cancel" : "error");
            return true;
        }
        Uri uri = data.getData();
        new Thread(() -> {
            String outcome = "error";
            try (InputStream in = new FileInputStream(zip); OutputStream out = activity.getContentResolver().openOutputStream(uri, "w")) {
                if (out != null) { transfer(in, out, MAX_ZIP); outcome = "saved"; }
            } catch (Exception error) { outcome = "error"; }
            finally { zip.delete(); }
            notifyExport(outcome);
        }, "xj-project-export").start();
        return true;
    }

    private void notifyExport(String status) {
        activity.runOnUiThread(() -> {
            if (!activity.isDestroyed()) web.evaluateJavascript("window.__xjProjectExport(" + JSONObject.quote(status) + ")", null);
        });
    }

    private static long transfer(InputStream in, OutputStream out, long limit) throws IOException {
        byte[] buffer = new byte[8192];
        long total = 0;
        for (int count; (count = in.read(buffer)) != -1;) {
            total += count;
            if (total > limit) throw new ProjectError("文件或解压后的内容超过大小限制。");
            out.write(buffer, 0, count);
        }
        return total;
    }

    private static final class ProjectError extends IOException {
        ProjectError(String message) { super(message); }
    }
}
