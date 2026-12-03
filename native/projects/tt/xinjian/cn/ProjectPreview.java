package tt.xinjian.cn;

import android.app.Activity;
import android.app.Dialog;
import android.graphics.Color;
import android.net.Uri;
import android.webkit.WebResourceRequest;
import android.webkit.WebResourceResponse;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.Toast;

import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.util.HashMap;
import java.util.Locale;
import java.util.Map;
import java.util.UUID;

/** A separate, bridge-free WebView serving a bounded immutable project snapshot. */
final class ProjectPreview {
    private static final int LIMIT = 16 * 1024 * 1024;
    private static final String POLICY = "default-src 'none'; script-src 'self' 'unsafe-inline';"
            + " style-src 'self' 'unsafe-inline'; img-src 'self' data: blob:; font-src 'self' data:;"
            + " media-src 'self' blob:; connect-src 'self'; frame-src 'none'; worker-src 'none';"
            + " frame-ancestors 'none'; form-action 'none'; base-uri 'none'; object-src 'none'";
    private final Map<String, Asset> assets = new HashMap<>();
    private final String host = "preview-" + UUID.randomUUID().toString() + ".xinjian.invalid";
    private int total;

    private static final class Asset {
        final String type;
        final byte[] bytes;
        Asset(String type, byte[] bytes) { this.type = type; this.bytes = bytes; }
    }

    static boolean isDocument(String path) { return "text/html".equals(type(path)); }

    static ProjectPreview freeze(File root) throws IOException {
        ProjectPreview preview = new ProjectPreview();
        preview.read(root, root, "");
        return preview;
    }

    private void read(File root, File directory, String prefix) throws IOException {
        File[] children = directory.listFiles();
        if (children == null) throw new IOException("无法读取预览目录");
        String base = root.getCanonicalPath() + File.separator;
        for (File child : children) {
            String name = child.getName();
            if (name.startsWith(".") || !child.getCanonicalPath().equals(base + prefix + name)) continue;
            String path = prefix + name;
            if (child.isDirectory()) {
                read(root, child, path + '/');
                continue;
            }
            String type = type(name);
            if (type == null || !child.isFile()) continue;
            if (assets.size() >= 512 || child.length() + total > LIMIT) throw new IOException("预览资源超过 16 MiB 或 512 项");
            try (FileInputStream in = new FileInputStream(child); ByteArrayOutputStream out = new ByteArrayOutputStream()) {
                byte[] buffer = new byte[16384];
                int count;
                while ((count = in.read(buffer)) >= 0) {
                    if (count == 0) continue;
                    total += count;
                    if (total > LIMIT) throw new IOException("预览资源超过 16 MiB");
                    out.write(buffer, 0, count);
                }
                assets.put(path, new Asset(type, out.toByteArray()));
            }
        }
    }

    boolean contains(String entry) { return assets.containsKey(entry); }

    void show(Activity activity, String entry) {
        if (activity.isFinishing() || !contains(entry)) return;
        try {
            Dialog dialog = new Dialog(activity, android.R.style.Theme_Material_Light_NoActionBar);
            WebView view = new WebView(activity);
            view.setBackgroundColor(Color.WHITE);
            WebSettings settings = view.getSettings();
            settings.setJavaScriptEnabled(true);
            settings.setDomStorageEnabled(false);
            settings.setAllowFileAccess(false);
            settings.setAllowContentAccess(false);
            settings.setJavaScriptCanOpenWindowsAutomatically(false);
            settings.setSupportMultipleWindows(false);
            settings.setMixedContentMode(WebSettings.MIXED_CONTENT_NEVER_ALLOW);
            settings.setBlockNetworkLoads(true);
            view.setWebViewClient(new WebViewClient() {
                @Override public boolean shouldOverrideUrlLoading(WebView ignored, String url) { return !local(Uri.parse(url)); }
                @Override public boolean shouldOverrideUrlLoading(WebView ignored, WebResourceRequest request) { return !local(request.getUrl()); }
                @Override public WebResourceResponse shouldInterceptRequest(WebView ignored, WebResourceRequest request) {
                    if (!"GET".equals(request.getMethod())) return response(null);
                    return intercept(request.getUrl());
                }
                @Override public WebResourceResponse shouldInterceptRequest(WebView ignored, String url) { return intercept(Uri.parse(url)); }
            });
            dialog.setContentView(view);
            dialog.setOnDismissListener(ignored -> { view.stopLoading(); view.destroy(); });
            dialog.show();
            Uri.Builder path = new Uri.Builder().scheme("https").authority(host);
            for (String segment : entry.split("/")) path.appendPath(segment);
            view.loadUrl(path.build().toString());
        } catch (RuntimeException error) {
            Toast.makeText(activity, "无法打开工程预览", Toast.LENGTH_SHORT).show();
        }
    }

    private boolean local(Uri url) {
        return "https".equals(url.getScheme()) && host.equals(url.getAuthority());
    }

    private WebResourceResponse intercept(Uri url) {
        if (!local(url)) return response(null);
        String path = url.getPath();
        if (path == null || !path.startsWith("/") || path.length() < 2) return response(null);
        return response(assets.get(path.substring(1)));
    }

    private static WebResourceResponse response(Asset asset) {
        Map<String, String> headers = new HashMap<>();
        headers.put("Content-Security-Policy", POLICY);
        headers.put("X-Content-Type-Options", "nosniff");
        headers.put("Cache-Control", "no-store");
        return asset == null ?
                new WebResourceResponse("text/plain", "UTF-8", 404, "Not Found", headers, new ByteArrayInputStream(new byte[0])) :
                new WebResourceResponse(asset.type, "UTF-8", 200, "OK", headers, new ByteArrayInputStream(asset.bytes));
    }

    private static String type(String name) {
        int dot = name.lastIndexOf('.');
        if (dot < 0) return null;
        switch (name.substring(dot + 1).toLowerCase(Locale.ROOT)) {
            case "html": case "htm": return "text/html";
            case "js": case "mjs": return "text/javascript";
            case "css": return "text/css";
            case "json": return "application/json";
            case "txt": return "text/plain";
            case "png": return "image/png";
            case "jpg": case "jpeg": return "image/jpeg";
            case "gif": return "image/gif";
            case "webp": return "image/webp";
            case "svg": return "image/svg+xml";
            case "ico": return "image/x-icon";
            case "woff": return "font/woff";
            case "woff2": return "font/woff2";
            case "ttf": return "font/ttf";
            case "mp3": return "audio/mpeg";
            case "mp4": return "video/mp4";
            default: return null;
        }
    }
}
