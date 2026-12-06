package tt.xinjian.cn;

import android.app.Activity;
import android.app.Dialog;
import android.graphics.Color;
import android.net.Uri;
import android.util.Log;
import android.view.Gravity;
import android.view.View;
import android.webkit.ConsoleMessage;
import android.webkit.WebChromeClient;
import android.webkit.WebResourceRequest;
import android.webkit.WebResourceResponse;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.FrameLayout;
import android.widget.TextView;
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
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.concurrent.atomic.AtomicInteger;

/** A separate, bridge-free WebView serving a bounded immutable project snapshot. */
final class ProjectPreview {
    private static final int LIMIT = 16 * 1024 * 1024;
    private static final String TRACE_TAG = "XinJianPreview";
    private static final String UTF8 = "UTF-8";
    private static final String POLICY = "default-src 'none'; script-src 'self' 'unsafe-inline';"
            + " style-src 'self' 'unsafe-inline'; img-src 'self' data: blob:; font-src 'self' data:;"
            + " media-src 'self' blob:; connect-src 'self'; frame-src 'none'; worker-src 'none';"
            + " frame-ancestors 'none'; form-action 'none'; base-uri 'none'; object-src 'none'";
    private final Map<String, Asset> assets = new HashMap<>();
    private final String host = "preview-" + UUID.randomUUID().toString() + ".xinjian.invalid";
    private final AtomicInteger resourceTrace = new AtomicInteger(96);
    private final AtomicInteger consoleTrace = new AtomicInteger(32);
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
            FrameLayout content = new FrameLayout(activity);
            content.addView(view, new FrameLayout.LayoutParams(-1, -1));
            TextView warning = new TextView(activity);
            int padding = Math.round(12 * activity.getResources().getDisplayMetrics().density);
            warning.setPadding(padding, padding, padding, padding);
            warning.setBackgroundColor(0xff202020);
            warning.setTextColor(Color.WHITE);
            warning.setTextSize(14);
            warning.setAccessibilityLiveRegion(View.ACCESSIBILITY_LIVE_REGION_POLITE);
            warning.setVisibility(View.GONE);
            warning.setOnClickListener(ignored -> warning.setVisibility(View.GONE));
            content.addView(warning, new FrameLayout.LayoutParams(-1, -2, Gravity.BOTTOM));
            AtomicBoolean reportedMissingScript = new AtomicBoolean();
            WebSettings settings = view.getSettings();
            settings.setJavaScriptEnabled(true);
            settings.setDomStorageEnabled(false);
            settings.setAllowFileAccess(false);
            settings.setAllowContentAccess(false);
            settings.setJavaScriptCanOpenWindowsAutomatically(false);
            settings.setSupportMultipleWindows(false);
            settings.setMixedContentMode(WebSettings.MIXED_CONTENT_NEVER_ALLOW);
            settings.setBlockNetworkLoads(true);
            view.setWebChromeClient(new WebChromeClient() {
                @Override public boolean onConsoleMessage(ConsoleMessage message) {
                    if (!Log.isLoggable(TRACE_TAG, Log.DEBUG)) return super.onConsoleMessage(message);
                    if (consoleTrace.getAndDecrement() > 0) {
                        String source = message.sourceId();
                        Log.d(TRACE_TAG, host + " console " + message.messageLevel() + " "
                                + tracePath(source == null ? Uri.EMPTY : Uri.parse(source)) + ":" + message.lineNumber() + " "
                                + shortLine(message.message()));
                    }
                    return true;
                }
            });
            view.setWebViewClient(new WebViewClient() {
                @Override public boolean shouldOverrideUrlLoading(WebView ignored, String url) { return !local(Uri.parse(url)); }
                @Override public boolean shouldOverrideUrlLoading(WebView ignored, WebResourceRequest request) { return !local(request.getUrl()); }
                @Override public WebResourceResponse shouldInterceptRequest(WebView ignored, WebResourceRequest request) {
                    Uri url = request.getUrl();
                    WebResourceResponse response = intercept(url, request.getMethod());
                    String path = url.getPath();
                    if (response.getStatusCode() == 404 && local(url) && "GET".equals(request.getMethod())
                            && !request.isForMainFrame() && path != null && "text/javascript".equals(type(path))
                            && reportedMissingScript.compareAndSet(false, true)) {
                        String text = missingScriptMessage(path);
                        warning.post(() -> {
                            if (!dialog.isShowing()) return;
                            warning.setText(text);
                            warning.setVisibility(View.VISIBLE);
                        });
                    }
                    return response;
                }
                @Override public WebResourceResponse shouldInterceptRequest(WebView ignored, String url) {
                    return intercept(Uri.parse(url), "GET");
                }
            });
            dialog.setContentView(content);
            dialog.setOnDismissListener(ignored -> { view.stopLoading(); view.destroy(); });
            dialog.show();
            Uri.Builder path = new Uri.Builder().scheme("https").authority(host);
            for (String segment : entry.split("/")) path.appendPath(segment);
            if (Log.isLoggable(TRACE_TAG, Log.DEBUG)) {
                Log.d(TRACE_TAG, host + " snapshot " + shortLine(entry) + " assets=" + assets.size() + " bytes=" + total);
            }
            view.loadUrl(path.build().toString());
        } catch (RuntimeException error) {
            Toast.makeText(activity, "无法打开工程预览", Toast.LENGTH_SHORT).show();
        }
    }

    private String missingScriptMessage(String path) {
        String name = path.substring(path.lastIndexOf('/') + 1);
        String match = null;
        for (String asset : assets.keySet()) {
            String leaf = asset.substring(asset.lastIndexOf('/') + 1);
            if (!leaf.equalsIgnoreCase(name)) continue;
            if (match != null) {
                match = null;
                break;
            }
            match = asset;
        }
        String hint = match == null ? "请检查 script 的 src 和文件名大小写。"
                : "工程内找到 " + shortLine(match) + "，请按 HTML 文件所在目录修改 src。";
        return "找不到脚本 " + shortLine(path) + "（HTTP 404）\n" + hint + "\n点按关闭";
    }

    private boolean local(Uri url) {
        return "https".equals(url.getScheme()) && host.equals(url.getAuthority());
    }

    private String tracePath(Uri url) {
        return local(url) ? shortLine(url.getPath()) : "(outside preview)";
    }

    private static String shortLine(String message) {
        if (message == null) return "";
        return message.substring(0, Math.min(message.length(), 480)).replace('\n', ' ').replace('\r', ' ');
    }

    private WebResourceResponse intercept(Uri url, String method) {
        String path = local(url) ? url.getPath() : null;
        Asset asset = "GET".equals(method) && path != null && path.length() > 1 && path.charAt(0) == '/'
                ? assets.get(path.substring(1)) : null;
        String mime = asset == null ? "text/plain" : asset.type;
        String charset = mime.startsWith("text/") || "application/json".equals(mime) || "image/svg+xml".equals(mime)
                ? UTF8 : null;
        int status = asset == null ? 404 : 200;
        byte[] bytes = asset == null ? new byte[0] : asset.bytes;
        Map<String, String> headers = new HashMap<>();
        headers.put("Content-Security-Policy", POLICY);
        headers.put("X-Content-Type-Options", "nosniff");
        headers.put("Cache-Control", "no-store");
        String contentType = mime;
        String webViewMime = mime;
        if ("text/javascript".equals(mime)) {
            // Chromium versions such as WebView 110 append both sources of Content-Type.
            // Use the HTTP header alone for scripts so the browser sees one media type with a charset.
            contentType = mime + "; charset=" + UTF8;
            headers.put("Content-Type", contentType);
            webViewMime = null;
        }
        if (Log.isLoggable(TRACE_TAG, Log.DEBUG) && resourceTrace.getAndDecrement() > 0) {
            Log.d(TRACE_TAG, host + " " + method + " " + tracePath(url) + " " + status + " " + contentType + " bytes=" + bytes.length);
        }
        return new WebResourceResponse(webViewMime, charset, status, status == 200 ? "OK" : "Not Found", headers,
                new ByteArrayInputStream(bytes));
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
