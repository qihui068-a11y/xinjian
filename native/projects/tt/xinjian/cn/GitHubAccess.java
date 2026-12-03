package tt.xinjian.cn;

import android.app.Activity;
import android.content.Intent;
import android.content.SharedPreferences;
import android.net.Uri;
import android.os.SystemClock;
import android.security.keystore.KeyGenParameterSpec;
import android.security.keystore.KeyProperties;
import android.util.Base64;
import org.json.JSONArray;
import org.json.JSONObject;

import javax.crypto.Cipher;
import javax.crypto.KeyGenerator;
import javax.crypto.SecretKey;
import javax.crypto.spec.GCMParameterSpec;
import javax.net.ssl.HttpsURLConnection;
import java.io.*;
import java.net.URL;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.security.KeyStore;

/** GitHub device flow and REST. Only public fields and device user codes cross the bridge. */
final class GitHubAccess {
    private static final String DEVICE = "https://github.com/login/device";
    private static final String TOKEN = "https://github.com/login/oauth/access_token";
    private static final String API = "https://api.github.com";
    private static final String KEY = "xinjian-github-device";
    private final Activity activity;
    private final SharedPreferences settings;
    private String pendingClient, pendingCode;
    private long expires, nextPoll, interval;

    GitHubAccess(Activity activity) {
        this.activity = activity;
        settings = activity.getSharedPreferences("xj_github_v1", Activity.MODE_PRIVATE);
    }

    Object dispatch(String operation, JSONObject options) throws Exception {
        switch (operation) {
            case "githubAccount": return account();
            case "githubBegin": return begin(options.getString("clientId"));
            case "githubPoll": return poll();
            case "githubCancel": pendingCode = null; pendingClient = null; return true;
            case "githubOpen": return open(options.optString("url"));
            case "githubLogout": return logout();
            case "githubSearch": return repositories(options, false);
            case "githubRepositories": return repositories(options, true);
            case "githubReadme": return readme(options);
            default: throw new IOException("未知 GitHub 操作。");
        }
    }

    private Object account() throws Exception {
        String token = token();
        JSONObject result = new JSONObject().put("signedIn", token != null);
        if (token == null) return result;
        JSONObject user = (JSONObject) http(API + "/user", null, token);
        String avatar = user.optString("avatar_url");
        return result.put("login", user.optString("login")).put("avatar", avatar.matches("https://avatars\\.githubusercontent\\.com/[^\\s]{1,160}") ? avatar : "")
                .put("permissions", "按 GitHub App 安装所选仓库及其权限");
    }

    private Object begin(String client) throws Exception {
        client = client.trim();
        if (!client.matches("[A-Za-z0-9_-]{12,100}")) throw new IOException("请填写负责人提供的 GitHub App Client ID。");
        JSONObject response = (JSONObject) http(DEVICE + "/code", "client_id=" + form(client), null);
        if (!response.has("device_code") || !response.has("user_code")) throw new IOException("授权初始化失败，请检查应用是否启用 Device Flow。");
        interval = Math.max(5, response.optInt("interval", 5)) * 1000L;
        long current = SystemClock.elapsedRealtime();
        expires = current + Math.min(1800, response.optInt("expires_in", 900)) * 1000L;
        nextPoll = current + interval;
        pendingClient = client;
        pendingCode = response.getString("device_code");
        return new JSONObject().put("code", response.getString("user_code")).put("url", DEVICE).put("interval", interval);
    }

    private Object poll() throws Exception {
        long now = SystemClock.elapsedRealtime();
        if (pendingCode == null || now >= expires) {
            pendingCode = pendingClient = null;
            throw new IOException("授权码已失效，请重新授权。");
        }
        if (now < nextPoll) return pending(nextPoll - now);
        nextPoll = now + interval;
        JSONObject response = (JSONObject) http(TOKEN, "client_id=" + form(pendingClient) + "&device_code=" + form(pendingCode)
                + "&grant_type=urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Adevice_code", null);
        String error = response.optString("error");
        if ("authorization_pending".equals(error)) return pending(interval);
        if ("slow_down".equals(error)) {
            interval += 5000;
            nextPoll = now + interval;
            return pending(interval);
        }
        String client = pendingClient;
        pendingClient = pendingCode = null;
        if (!response.has("access_token")) throw new IOException("GitHub 未完成授权，请重新尝试。");
        persist(tokenResponse(response, client));
        return new JSONObject().put("pending", false).put("account", account());
    }

    private static JSONObject pending(long delay) throws Exception {
        return new JSONObject().put("pending", true).put("interval", delay);
    }

    String token() throws Exception {
        String blob = settings.getString("ciphertext", "");
        if (blob.isEmpty()) return null;
        JSONObject state;
        try {
            byte[] ciphertext = Base64.decode(blob, Base64.NO_WRAP);
            byte[] iv = Base64.decode(settings.getString("iv", ""), Base64.NO_WRAP);
            Cipher cipher = Cipher.getInstance("AES/GCM/NoPadding");
            cipher.init(Cipher.DECRYPT_MODE, key(false), new GCMParameterSpec(128, iv));
            state = new JSONObject(new String(cipher.doFinal(ciphertext), StandardCharsets.UTF_8));
        } catch (Exception corrupted) {
            logout();
            throw new IOException("本机授权无法读回，请重新登录。");
        }
        long expiration = state.optLong("expires");
        if (expiration <= 0 || expiration > System.currentTimeMillis() + 30000L) return state.getString("access");
        if (!state.has("refresh")) return null;
        String client = state.getString("client");
        JSONObject response = (JSONObject) http(TOKEN, "client_id=" + form(client) + "&grant_type=refresh_token&refresh_token="
                + form(state.getString("refresh")), null);
        if (!response.has("access_token")) {
            logout();
            throw new IOException("GitHub 授权已过期，请重新登录。");
        }
        state = tokenResponse(response, client);
        persist(state);
        return state.getString("access");
    }

    private static JSONObject tokenResponse(JSONObject response, String client) throws Exception {
        long now = System.currentTimeMillis(), valid = response.optLong("expires_in");
        JSONObject state = new JSONObject().put("access", response.getString("access_token")).put("client", client)
                .put("expires", valid <= 0 ? 0 : now + valid * 1000L);
        if (response.has("refresh_token")) state.put("refresh", response.getString("refresh_token"));
        return state;
    }

    private void persist(JSONObject secret) throws Exception {
        Cipher cipher = Cipher.getInstance("AES/GCM/NoPadding");
        cipher.init(Cipher.ENCRYPT_MODE, key(true));
        byte[] encrypted = cipher.doFinal(secret.toString().getBytes(StandardCharsets.UTF_8));
        if (!settings.edit().putString("iv", Base64.encodeToString(cipher.getIV(), Base64.NO_WRAP))
                .putString("ciphertext", Base64.encodeToString(encrypted, Base64.NO_WRAP)).commit()) {
            throw new IOException("无法保存本机授权。");
        }
    }

    private static SecretKey key(boolean create) throws Exception {
        KeyStore store = KeyStore.getInstance("AndroidKeyStore");
        store.load(null);
        if (store.containsAlias(KEY)) return (SecretKey) store.getKey(KEY, null);
        if (!create) throw new IOException("授权密钥不可用。");
        KeyGenerator generator = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, "AndroidKeyStore");
        generator.init(new KeyGenParameterSpec.Builder(KEY, KeyProperties.PURPOSE_ENCRYPT | KeyProperties.PURPOSE_DECRYPT)
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM).setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE).build());
        return generator.generateKey();
    }

    private boolean logout() throws Exception {
        pendingClient = pendingCode = null;
        if (!settings.edit().clear().commit()) throw new IOException("无法清除本机授权。");
        KeyStore store = KeyStore.getInstance("AndroidKeyStore");
        store.load(null);
        store.deleteEntry(KEY);
        return true;
    }

    private Object repositories(JSONObject options, boolean own) throws Exception {
        int page = Math.max(1, Math.min(50, options.optInt("page", 1)));
        String suffix = "&per_page=20&page=" + page;
        String token = own ? token() : null;
        JSONArray data;
        if (own) {
            if (token == null) throw new IOException("请先授权 GitHub。");
            data = (JSONArray) http(API + "/user/repos?sort=updated" + suffix, null, token);
        } else {
            String query = options.getString("query").trim();
            if (query.isEmpty() || query.length() > 120) throw new IOException("请输入 1 到 120 字的仓库关键词。");
            data = ((JSONObject) http(API + "/search/repositories?q=" + form(query + " is:public") + suffix, null, null))
                    .getJSONArray("items");
        }
        JSONArray rows = new JSONArray();
        for (int i = 0; i < data.length(); i++) {
            JSONObject item = data.getJSONObject(i);
            String path = item.getString("full_name");
            if (!repositoryName(path)) continue;
            rows.put(new JSONObject().put("path", path).put("name", item.optString("name")).put("private", item.optBoolean("private"))
                    .put("updated", item.optString("updated_at")).put("branch", item.optString("default_branch"))
                    .put("description", item.isNull("description") ? "" : item.optString("description")));
        }
        return new JSONObject().put("repos", rows).put("more", data.length() == 20);
    }

    private Object readme(JSONObject options) throws Exception {
        String path = options.getString("path");
        if (!repositoryName(path)) throw new IOException("仓库名称无效。");
        JSONObject result = (JSONObject) http(API + "/repos/" + path + "/readme", null, options.optBoolean("private") ? token() : null);
        int size = result.optInt("size");
        if (size < 0 || size > 128 * 1024 || !"base64".equals(result.optString("encoding"))) throw new IOException("README 不支持在面板内预览。");
        return new String(Base64.decode(result.getString("content"), Base64.DEFAULT), StandardCharsets.UTF_8);
    }

    private boolean open(String url) throws Exception {
        if (!DEVICE.equals(url) && !"https://github.com/settings/apps/authorizations".equals(url) &&
                !(url.startsWith("https://github.com/") && repositoryName(url.substring("https://github.com/".length())))) {
            throw new IOException("GitHub 地址无效。");
        }
        activity.runOnUiThread(() -> {
            try { activity.startActivity(new Intent(Intent.ACTION_VIEW, Uri.parse(url))); }
            catch (RuntimeException error) {
                android.widget.Toast.makeText(activity, "无法打开系统浏览器", android.widget.Toast.LENGTH_SHORT).show();
            }
        });
        return true;
    }

    private static boolean repositoryName(String path) { return path.matches("[A-Za-z0-9-]{1,39}/[A-Za-z0-9_.-]{1,100}") && !path.endsWith("/.") && !path.endsWith("/.."); }
    private static String form(String text) throws Exception { return URLEncoder.encode(text, "UTF-8"); }

    private static Object http(String address, String form, String token) throws Exception {
        HttpsURLConnection fetch = (HttpsURLConnection) new URL(address).openConnection();
        try {
            fetch.setInstanceFollowRedirects(false);
            fetch.setConnectTimeout(12000);
            fetch.setReadTimeout(18000);
            fetch.setRequestProperty("User-Agent", "XinJian-Android");
            fetch.setRequestProperty("Accept", "application/json");
            if (address.startsWith(API + "/")) fetch.setRequestProperty("X-GitHub-Api-Version", "2022-11-28");
            if (token != null && address.startsWith(API + "/")) fetch.setRequestProperty("Authorization", "Bearer " + token);
            if (form != null) {
                fetch.setRequestMethod("POST");
                fetch.setDoOutput(true);
                byte[] body = form.getBytes(StandardCharsets.UTF_8);
                fetch.setFixedLengthStreamingMode(body.length);
                fetch.setRequestProperty("Content-Type", "application/x-www-form-urlencoded");
                try (OutputStream stream = fetch.getOutputStream()) { stream.write(body); }
            }
            int status = fetch.getResponseCode();
            if (status < 200 || status >= 300) {
                if (status == 403 || status == 429) throw new IOException("GitHub 权限不足或请求次数达到限制。");
                throw new IOException("GitHub 请求失败（HTTP " + status + "）。");
            }
            try (InputStream stream = fetch.getInputStream(); ByteArrayOutputStream bytes = new ByteArrayOutputStream()) {
                byte[] buffer = new byte[8192];
                int count;
                while ((count = stream.read(buffer)) > 0) {
                    if (bytes.size() + count > 1024 * 1024) throw new IOException("GitHub 响应过大。");
                    bytes.write(buffer, 0, count);
                }
                String text = bytes.toString("UTF-8").trim();
                return text.startsWith("[") ? new JSONArray(text) : new JSONObject(text);
            }
        } finally { fetch.disconnect(); }
    }
}
