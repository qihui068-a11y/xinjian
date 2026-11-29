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
    private static final String ZIP_METADATA = ".xinjian-project.json";
    private final Activity activity;
    private final WebView web;
    private final File root;
    private File importZip;
    private int importLength;
    private File exportZip;

    public ProjectFiles(Activity activity, WebView web) {
        this.activity = activity;
        this.web = web;
        root = new File(activity.getFilesDir(), "projects-v1");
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
        switch (operation) {
            case "list": return list();
            case "create": return create(path, null);
            case "importBegin": return begin(path);
            case "importChunk": return append(id, path, value);
            case "importFinish": return finish(id, path);
            case "importCancel": cancel(id); return true;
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
        if ("export".equals(operation)) return export(files, info);
        File file = resolve(files, path);
        switch (operation) {
            case "mkdir":
                requireParent(file);
                requireRoom(files, 1);
                return file.mkdir() || fail("名称已存在。");
            case "make":
                requireParent(file);
                requireRoom(files, 1);
                if (!file.createNewFile()) throw new ProjectError("名称已存在。");
                return true;
            case "read":
                String contents = text(file, MAX_TEXT);
                if (contents.indexOf('\0') >= 0) throw new ProjectError("这个文件含有二进制内容，可以随工程原样导出。");
                return contents;
            case "write":
                if (!file.isFile()) throw new ProjectError("文件已不存在。");
                byte[] utf8 = value.getBytes(StandardCharsets.UTF_8);
                if (utf8.length > MAX_TEXT) throw new ProjectError("可编辑文本最大为 8 MiB。");
                File pending = File.createTempFile(".write-", ".tmp", project);
                try {
                    try (FileOutputStream out = new FileOutputStream(pending)) { out.write(utf8); out.getFD().sync(); }
                    if (!pending.renameTo(file)) throw new IOException();
                } finally { pending.delete(); }
                return true;
            case "entry":
                if (!file.isFile()) throw new ProjectError("入口必须是工程中的文件。");
                info.put("entry", path);
                save(project, info);
                return true;
            case "delete":
                return relocate(project, files, info, file, path, "", false);
            case "move":
                if (value.isEmpty()) throw new ProjectError("请填写目标路径。");
                return relocate(project, files, info, file, path, value, false);
            case "copy":
                if (value.isEmpty()) throw new ProjectError("请填写目标路径。");
                return relocate(project, files, info, file, path, value, true);
            default: throw new ProjectError("未知工程操作。");
        }
    }

    private JSONArray list() throws Exception {
        JSONArray out = new JSONArray();
        for (File candidate : children(root)) {
            if (!candidate.getName().matches("[a-f0-9-]{36}")) continue;
            try { out.put(metadata(candidate)); } catch (IOException | JSONException ignored) {}
        }
        return out;
    }

    private JSONObject create(String name, File zip) throws Exception {
        component(name);
        JSONArray existing = list();
        for (int i = 0; i < existing.length(); i++) {
            if (name.equalsIgnoreCase(existing.getJSONObject(i).getString("name"))) {
                throw new ProjectError("已有同名工程，请换一个工程名称。");
            }
        }
        String id = UUID.randomUUID().toString();
        File stage = new File(root, ".stage-" + id), files = new File(stage, "files");
        try {
            directory(files);
            String entry = zip == null ? "" : unpack(zip, files);
            JSONObject info = new JSONObject().put("id", id).put("name", name).put("entry", entry)
                    .put("opened", System.currentTimeMillis());
            save(stage, info);
            if (!stage.renameTo(new File(root, id))) throw new IOException();
            return info;
        } finally { erase(stage); }
    }

    private File project(String id) throws Exception {
        if (!id.matches("[a-f0-9]{8}(-[a-f0-9]{4}){3}-[a-f0-9]{12}")) throw new ProjectError("工程不存在。");
        File file = new File(root, id);
        if (!file.isDirectory()) throw new ProjectError("工程不存在。");
        return file;
    }

    private static void component(String part) throws ProjectError {
        if (part.isEmpty() || part.length() > 160 || !part.equals(part.trim()) || part.equals(".") || part.equals("..") ||
                part.matches("(?s).*[\\\\/:*?\"<>|\\p{Cntrl}].*")) throw new ProjectError("文件或文件夹名称无效。");
    }

    private static File resolve(File parent, String path) throws Exception {
        validatePath(path);
        File target = new File(parent, path);
        if (!target.getCanonicalPath().equals(parent.getCanonicalPath() + File.separator + path)) {
            throw new ProjectError("文件路径超出工程目录。");
        }
        return target;
    }

    private static void validatePath(String path) throws ProjectError {
        if (path.length() > 800 || path.equals(ZIP_METADATA)) throw new ProjectError("文件路径无效。");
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

    private static void erase(File file) {
        File[] children = file.listFiles();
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
        try { return create(name, importZip); } finally { cancel(token); }
    }

    private boolean tokenMatches(String token) { return importZip != null && importZip.getName().equals(token); }
    private void cancel(String token) {
        if (tokenMatches(token)) { importZip.delete(); importZip = null; }
    }

    private static String unpack(File zip, File files) throws Exception {
        int entries = 0;
        long bytes = 0;
        String entry = "";
        java.util.HashSet<String> seen = new java.util.HashSet<>();
        int expected;
        try (ZipFile directory = new ZipFile(zip)) { expected = directory.size(); }
        if (expected > MAX_ENTRIES + 1) throw new ProjectError("ZIP 内有过多文件。");
        try (ZipInputStream stream = new ZipInputStream(new BufferedInputStream(new FileInputStream(zip)))) {
            for (ZipEntry item; (item = stream.getNextEntry()) != null;) {
                String path = item.getName();
                if (path.endsWith("/")) path = path.substring(0, path.length() - 1);
                if (++entries > MAX_ENTRIES + 1) throw new ProjectError("ZIP 内有过多文件。");
                if (!seen.add(path)) throw new ProjectError("ZIP 内含重复路径。");
                if (path.equals(ZIP_METADATA) && !item.isDirectory()) {
                    ByteArrayOutputStream data = new ByteArrayOutputStream();
                    transfer(stream, data, 16 * 1024);
                    entry = new JSONObject(new String(data.toByteArray(), StandardCharsets.UTF_8)).optString("entry");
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
        return !entry.isEmpty() && resolve(files, entry).isFile() ? entry : "";
    }

    private boolean export(File files, JSONObject info) throws Exception {
        if (exportZip != null) throw new ProjectError("请先完成正在进行的工程导出。");
        File zip = File.createTempFile("xj-export-", ".zip", activity.getCacheDir());
        boolean ready = false;
        try {
            JSONArray nodes = tree(files);
            long total = 0;
            try (ZipOutputStream out = new ZipOutputStream(new BufferedOutputStream(new FileOutputStream(zip)))) {
                out.putNextEntry(new ZipEntry(ZIP_METADATA));
                out.write(new JSONObject().put("entry", info.getString("entry")).toString().getBytes(StandardCharsets.UTF_8));
                out.closeEntry();
                for (int i = 0; i < nodes.length(); i++) {
                    JSONObject node = nodes.getJSONObject(i);
                    String path = node.getString("path");
                    boolean folder = node.getBoolean("directory");
                    out.putNextEntry(new ZipEntry(folder ? path + "/" : path));
                    if (!folder) {
                        try (InputStream input = new FileInputStream(resolve(files, path))) {
                            total += transfer(input, out, MAX_CONTENT - total);
                        }
                    }
                    out.closeEntry();
                }
            }
            if (zip.length() > MAX_ZIP) throw new ProjectError("ZIP 超过 32 MiB。");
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
