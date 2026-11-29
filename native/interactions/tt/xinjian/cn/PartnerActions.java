package tt.xinjian.cn;

import android.app.Activity;
import android.content.ClipData;
import android.content.ClipboardManager;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.net.Uri;
import android.webkit.JavascriptInterface;
import android.webkit.WebView;
import android.widget.Toast;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.Map;

/** The bridge accepts a catalog ID. Android destinations come from the APK's own assets. */
public final class PartnerActions {
    private final Activity activity;
    private final WebView web;
    private final Map<String, JSONObject> entries;

    public PartnerActions(Activity activity, WebView web) {
        this.activity = activity;
        this.web = web;
        entries = load(activity);
    }

    private static Map<String, JSONObject> load(Context context) {
        try (InputStream source = context.getAssets().open("www/partners.json");
             ByteArrayOutputStream data = new ByteArrayOutputStream()) {
            byte[] buffer = new byte[2048];
            for (int read; (read = source.read(buffer)) != -1;) {
                if (data.size() + read > 65536) return Collections.emptyMap();
                data.write(buffer, 0, read);
            }
            JSONArray catalog = new JSONArray(new String(data.toByteArray(), StandardCharsets.UTF_8));
            Map<String, JSONObject> records = new LinkedHashMap<>();
            for (int i = 0; i < catalog.length(); i++) {
                JSONObject item = catalog.getJSONObject(i);
                String id = item.getString("id");
                if (!id.matches("[a-z0-9][a-z0-9-]{0,39}") || records.containsKey(id)) {
                    return Collections.emptyMap();
                }
                records.put(id, item);
            }
            return Collections.unmodifiableMap(records);
        } catch (Exception error) {
            return Collections.emptyMap();
        }
    }

    @JavascriptInterface public boolean launch(String id, int request) {
        JSONObject partner = entries.get(id);
        if (partner == null) return false;
        String packageName = partner.optString("packageName", "");
        if (!packageName.matches("[A-Za-z][A-Za-z0-9_]*(\\.[A-Za-z][A-Za-z0-9_]*)+")) return false;
        activity.runOnUiThread(() -> {
            String status = "failed";
            try {
                PackageManager manager = activity.getPackageManager();
                Intent intent = manager.getLaunchIntentForPackage(packageName);
                if (intent != null) {
                    activity.startActivity(intent);
                    status = "opened";
                } else {
                    try { manager.getPackageInfo(packageName, 0); }
                    catch (PackageManager.NameNotFoundException missing) { status = "missing"; }
                }
            } catch (RuntimeException ignored) {}
            result(request, status);
        });
        return true;
    }

    @JavascriptInterface public boolean website(String id, int request) {
        JSONObject partner = entries.get(id);
        if (partner == null) return false;
        String raw = partner.optString("downloadUrl", "");
        Uri address = Uri.parse(raw);
        if (!"https".equals(address.getScheme()) || address.getHost() == null || address.getUserInfo() != null ||
                !raw.matches("https://[^\\s]+")) return false;
        activity.runOnUiThread(() -> {
            String status = "failed";
            try {
                Intent browser = new Intent(Intent.ACTION_VIEW, address).addCategory(Intent.CATEGORY_BROWSABLE);
                browser.setSelector(new Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_APP_BROWSER));
                activity.startActivity(browser);
                status = "opened";
            } catch (RuntimeException ignored) {}
            result(request, status);
        });
        return true;
    }

    private String authorQQ(String id) {
        JSONObject partner = entries.get(id);
        if (partner == null) return "";
        String number = partner.optString("qq", "");
        return number.matches("[0-9]{5,15}") ? number : "";
    }

    @JavascriptInterface public boolean copy(String id, int request) {
        String number = authorQQ(id);
        if (number.isEmpty()) return false;
        activity.runOnUiThread(() -> {
            String status = "failed";
            try {
                ClipboardManager clipboard = (ClipboardManager) activity.getSystemService(Context.CLIPBOARD_SERVICE);
                if (clipboard != null) {
                    clipboard.setPrimaryClip(ClipData.newPlainText("作者 QQ", number));
                    status = "copied";
                }
            } catch (RuntimeException ignored) {}
            result(request, status);
        });
        return true;
    }

    @JavascriptInterface public boolean contact(String id, int request) {
        String number = authorQQ(id);
        if (number.isEmpty()) return false;
        activity.runOnUiThread(() -> {
            String status = "failed";
            try {
                Intent qq = activity.getPackageManager().getLaunchIntentForPackage("com.tencent.mobileqq");
                if (qq != null) {
                    activity.startActivity(qq);
                    Toast.makeText(activity, "请在 QQ 中搜索作者账号 " + number, Toast.LENGTH_LONG).show();
                    status = "opened";
                }
            } catch (RuntimeException ignored) {}
            result(request, status);
        });
        return true;
    }

    private void result(int request, String status) {
        if (!activity.isDestroyed()) {
            web.evaluateJavascript("window.__xjPartnerResult&&window.__xjPartnerResult(" +
                    request + "," + JSONObject.quote(status) + ")", null);
        }
    }
}
