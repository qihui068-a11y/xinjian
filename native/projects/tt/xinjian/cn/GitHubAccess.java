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
import java.net.SocketTimeoutException;
import java.nio.charset.StandardCharsets;
import java.security.KeyStore;
import java.util.UUID;

/** GitHub device flow and REST. Only public fields and device user codes cross the bridge. */
final class GitHubAccess {
    private static final String DEVICE = "https://github.com/login/device";
    private static final String TOKEN = "https://github.com/login/oauth/access_token";
    private static final String API = "https://api.github.com";
    private static final String KEY = "xinjian-github-device";
    private final Activity activity;
    private final SharedPreferences settings;
    private final SharedPreferences preferences;
    private Flow pending;

    private static final class Flow {
        final String id = UUID.randomUUID().toString();
        final String client;
        final String deviceCode;
        final long expires;
        long nextPoll;
        long interval;
        Flow(String client, String deviceCode, long now, int seconds, int pollSeconds) {
            this.client = client;
            this.deviceCode = deviceCode;
            expires = now + seconds * 1000L;
            interval = pollSeconds * 1000L;
            nextPoll = now + interval;
        }
    }

    static final class HttpError extends IOException {
        final int status;
        final long retry;
        HttpError(int status, String message, long retry) { super(message); this.status = status; this.retry = retry; }
    }

    GitHubAccess(Activity activity) {
        this.activity = activity;
        settings = activity.getSharedPreferences("xj_github_v1", Activity.MODE_PRIVATE);
        preferences = activity.getSharedPreferences("xj_github_preferences", Activity.MODE_PRIVATE);
    }

    Object dispatch(String operation, JSONObject options) throws Exception {
        switch (operation) {
            case "githubAccount": return account();
            case "githubBegin": return begin(options.optString("clientId"));
            case "githubPoll": return poll(options.optString("flow"));
            case "githubCancel": return cancel(options.optString("flow"));
            case "githubOpen": return open(options.optString("url"));
            case "githubLogout": return logout();
            case "githubSearch": return repositories(options, false);
            case "githubInstallations": return installations(options);
            case "githubRepositories": return repositories(options, true);
            case "githubReadme": return readme(options);
            default: throw new IOException("未知 GitHub 操作。");
        }
    }

    private Object account() throws Exception {
        String token = token();
        JSONObject result = new JSONObject().put("signedIn", token != null).put("clientId", clientId());
        if (token == null) return result;
        JSONObject user = (JSONObject) api("/user");
        String avatar = user.optString("avatar_url");
        return result.put("login", user.optString("login")).put("avatar", avatar.matches("https://avatars\\.githubusercontent\\.com/[^\\s]{1,160}") ? avatar : "")
                .put("permissions", "按 GitHub App 安装所选仓库及其权限");
    }

    private String clientId() {
        String configured = preferences.getString("clientId", "");
        if (!configured.isEmpty()) return configured;
        try (InputStream resource = activity.getAssets().open("xj-github-client-id.txt")) {
            byte[] buffer = new byte[129];
            int length = new DataInputStream(resource).read(buffer);
            if (length <= 0 || length >= buffer.length || resource.read() != -1) return "";
            String id = new String(buffer, 0, length, StandardCharsets.US_ASCII).trim();
            return id.matches("[A-Za-z0-9_-]{12,100}") ? id : "";
        } catch (IOException unavailable) { return ""; }
    }

    synchronized boolean cancel(String id) {
        if (pending == null || !pending.id.equals(id)) return false;
        pending = null;
        return true;
    }

    private Object begin(String client) throws Exception {
        client = client.trim();
        if (client.isEmpty()) client = clientId();
        if (!client.matches("[A-Za-z0-9_-]{12,100}")) throw new IOException("请填写负责人提供的 GitHub App Client ID。");
        JSONObject response = (JSONObject) http(DEVICE + "/code", "client_id=" + form(client), null);
        if (!response.has("device_code") || !response.has("user_code")) throw new IOException("授权初始化失败，请检查应用是否启用 Device Flow。");
        String userCode = response.optString("user_code"), deviceCode = response.optString("device_code");
        if (!userCode.matches("[A-Z0-9-]{4,20}") || !deviceCode.matches("[A-Za-z0-9_-]{12,256}")) {
            throw new IOException("GitHub 返回的授权码无效。");
        }
        int seconds = Math.max(1, Math.min(1800, response.optInt("expires_in", 900)));
        Flow flow = new Flow(client, deviceCode, SystemClock.elapsedRealtime(), seconds,
                Math.max(5, Math.min(120, response.optInt("interval", 5))));
        synchronized (this) { pending = flow; }
        preferences.edit().putString("clientId", client).apply();
        return new JSONObject().put("flow", flow.id).put("code", userCode).put("url", DEVICE)
                .put("interval", flow.interval).put("remaining", seconds * 1000L);
    }

    private Object poll(String id) throws Exception {
        Flow flow;
        synchronized (this) {
            flow = pending;
            long now = SystemClock.elapsedRealtime();
            if (flow == null || !flow.id.equals(id)) return terminal("cancelled", "授权已取消。");
            if (now >= flow.expires) { pending = null; return terminal("expired", "授权码已过期，请重新获取。"); }
            if (now < flow.nextPoll) return waiting(flow, "waiting", "等待在 GitHub 确认授权。", flow.nextPoll - now);
        }
        JSONObject response;
        try {
            response = (JSONObject) http(TOKEN, "client_id=" + form(flow.client) + "&device_code=" + form(flow.deviceCode)
                    + "&grant_type=urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Adevice_code", null);
        } catch (HttpError error) {
            if (error.retry > 0 || error.status >= 500) {
                return waiting(flow, "network", error.getMessage(), Math.max(flow.interval, error.retry));
            }
            cancel(id);
            return terminal("failed", error.getMessage());
        } catch (javax.net.ssl.SSLException invalid) {
            cancel(id);
            return terminal("failed", "GitHub HTTPS 证书无法验证。");
        } catch (IOException disconnected) {
            return waiting(flow, "network", disconnected instanceof SocketTimeoutException ?
                    "GitHub 连接超时，稍后重试。" : "GitHub 网络连接中断，稍后重试。", Math.max(flow.interval, 10000));
        }
        switch (response.optString("error")) {
            case "authorization_pending": return waiting(flow, "waiting", "等待在 GitHub 确认授权。", flow.interval);
            case "slow_down":
                flow.interval = Math.max(flow.interval + 5000, response.optInt("interval") * 1000L);
                return waiting(flow, "limited", "GitHub 请求过快，已延长检查间隔。", flow.interval);
            case "expired_token": cancel(id); return terminal("expired", "授权码已过期，请重新获取。");
            case "access_denied": cancel(id); return terminal("denied", "已在 GitHub 拒绝授权。");
        }
        if (!response.has("access_token")) { cancel(id); return terminal("failed", "GitHub 未完成授权，请检查 App 配置。"); }
        synchronized (this) {
            if (pending != flow) return terminal("cancelled", "授权已取消。");
            if (SystemClock.elapsedRealtime() >= flow.expires) {
                pending = null;
                return terminal("expired", "授权码已过期，请重新获取。");
            }
            persist(tokenResponse(response, flow.client));
            pending = null;
        }
        // The authorization survives a transient failure fetching the profile.
        try { return terminal("authorized", "授权完成。").put("account", account()); }
        catch (IOException unavailable) { return terminal("authorized", "授权已保存，稍后刷新账号信息。"); }
    }

    private synchronized JSONObject waiting(Flow flow, String state, String message, long delay) throws Exception {
        if (pending != flow) return terminal("cancelled", "授权已取消。");
        long now = SystemClock.elapsedRealtime();
        if (now >= flow.expires) { pending = null; return terminal("expired", "授权码已过期，请重新获取。"); }
        flow.nextPoll = now + delay;
        return terminal(state, message).put("pending", true).put("interval", Math.min(delay, flow.expires - now))
                .put("remaining", flow.expires - now);
    }

    private static JSONObject terminal(String state, String message) throws Exception {
        return new JSONObject().put("pending", false).put("state", state).put("message", message);
    }

    String token() throws Exception { return token(false); }

    private String token(boolean refresh) throws Exception {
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
        long now = System.currentTimeMillis();
        if (!refresh && (expiration <= 0 || expiration > now + 30000L)) return state.getString("access");
        if (!state.has("refresh") || state.optLong("refreshExpires", Long.MAX_VALUE) <= now) {
            logout();
            throw new IOException("GitHub 授权已过期，请重新登录。");
        }
        String client = state.getString("client");
        JSONObject response = (JSONObject) http(TOKEN, "client_id=" + form(client) + "&grant_type=refresh_token&refresh_token="
                + form(state.getString("refresh")), null);
        if (!response.has("access_token")) {
            switch (response.optString("error")) {
                case "bad_refresh_token": case "expired_token": case "invalid_grant": case "incorrect_client_credentials":
                    logout();
                    throw new IOException("GitHub 授权已失效，请重新登录。");
                default: throw new IOException("暂时无法续期 GitHub 授权，请稍后重试。");
            }
        }
        state = tokenResponse(response, client);
        persist(state);
        return state.getString("access");
    }

    private static JSONObject tokenResponse(JSONObject response, String client) throws Exception {
        long now = System.currentTimeMillis(), valid = response.optLong("expires_in"), renewal = response.optLong("refresh_token_expires_in");
        if (valid < 0 || valid > 366 * 86400L || renewal < 0 || renewal > 366 * 86400L) {
            throw new IOException("GitHub 返回的授权期限无效。");
        }
        JSONObject state = new JSONObject().put("access", readToken(response, "access_token")).put("client", client)
                .put("expires", valid == 0 ? 0 : now + valid * 1000L);
        if (response.has("refresh_token")) {
            state.put("refresh", readToken(response, "refresh_token"));
            if (renewal != 0) state.put("refreshExpires", now + renewal * 1000L);
        }
        return state;
    }

    private static String readToken(JSONObject response, String field) throws IOException {
        String value = response.optString(field);
        if (!value.matches("[A-Za-z0-9_]{20,512}")) throw new IOException("GitHub 返回的授权格式无效。");
        return value;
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

    private synchronized boolean logout() throws Exception {
        pending = null;
        if (!settings.edit().clear().commit()) throw new IOException("无法清除本机授权。");
        KeyStore store = KeyStore.getInstance("AndroidKeyStore");
        store.load(null);
        store.deleteEntry(KEY);
        return true;
    }

    private Object api(String path) throws Exception {
        String token = token();
        if (token == null) throw new IOException("请先授权 GitHub。");
        try { return http(API + path, null, token); }
        catch (HttpError error) {
            if (error.status != 401) throw error;
            try { return http(API + path, null, token(true)); }
            catch (HttpError retry) {
                if (retry.status != 401) throw retry;
                logout();
                throw new IOException("GitHub 已撤销授权，请重新登录。");
            }
        }
    }

    private static int page(JSONObject options) { return Math.max(1, Math.min(50, options.optInt("page", 1))); }

    private Object installations(JSONObject options) throws Exception {
        int page = page(options);
        JSONObject result = (JSONObject) api("/user/installations?per_page=20&page=" + page);
        JSONArray data = result.getJSONArray("installations"), rows = new JSONArray();
        for (int i = 0; i < data.length(); i++) {
            JSONObject item = data.getJSONObject(i), owner = item.optJSONObject("account"), rights = item.optJSONObject("permissions");
            long id = item.optLong("id");
            if (id <= 0 || owner == null) continue;
            rows.put(new JSONObject().put("id", Long.toString(id)).put("owner", owner.optString("login"))
                    .put("contents", rights == null ? "" : rights.optString("contents")));
        }
        return new JSONObject().put("installations", rows).put("more", page < 50 && page * 20 < result.optInt("total_count"));
    }

    private Object repositories(JSONObject options, boolean own) throws Exception {
        int page = page(options);
        String suffix = "&per_page=20&page=" + page;
        JSONArray data;
        int total;
        if (own) {
            String id = options.optString("installation");
            if (!id.matches("[1-9][0-9]{0,17}")) throw new IOException("请选择已授权的 GitHub App 安装范围。");
            JSONObject result = (JSONObject) api("/user/installations/" + id + "/repositories?" + suffix.substring(1));
            data = result.getJSONArray("repositories");
            total = result.optInt("total_count");
        } else {
            String query = options.getString("query").trim();
            if (query.isEmpty() || query.length() > 120) throw new IOException("请输入 1 到 120 字的仓库关键词。");
            JSONObject result = (JSONObject) http(API + "/search/repositories?q=" + form(query + " is:public") + suffix, null, null);
            data = result.getJSONArray("items");
            total = Math.min(1000, result.optInt("total_count"));
        }
        JSONArray rows = new JSONArray();
        for (int i = 0; i < data.length(); i++) {
            JSONObject item = data.getJSONObject(i);
            String path = item.getString("full_name");
            if (!repositoryName(path)) continue;
            rows.put(new JSONObject().put("path", path).put("name", item.optString("name")).put("private", item.optBoolean("private"))
                    .put("updated", item.optString("updated_at")).put("branch", item.optString("default_branch"))
                    .put("language", item.isNull("language") ? "" : item.optString("language"))
                    .put("description", item.isNull("description") ? "" : item.optString("description")));
        }
        return new JSONObject().put("repos", rows).put("more", page < 50 && page * 20 < total);
    }

    private Object readme(JSONObject options) throws Exception {
        String path = options.getString("path");
        if (!repositoryName(path)) throw new IOException("仓库名称无效。");
        String address = "/repos/" + path + "/readme";
        JSONObject result = (JSONObject) (options.optBoolean("private") ? api(address) : http(API + address, null, null));
        int size = result.optInt("size");
        if (size < 0 || size > 128 * 1024 || !"base64".equals(result.optString("encoding"))) throw new IOException("README 不支持在面板内预览。");
        return new String(Base64.decode(result.getString("content"), Base64.DEFAULT), StandardCharsets.UTF_8);
    }

    boolean open(String url) throws Exception {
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
                long retry = -1;
                try { retry = Math.min(600, Long.parseLong(fetch.getHeaderField("Retry-After"))) * 1000L; }
                catch (NumberFormatException ignored) {}
                if (status == 429 || status == 403 && (retry > 0 || "0".equals(fetch.getHeaderField("X-RateLimit-Remaining")))) {
                    throw new HttpError(status, "GitHub 请求达到限流，稍后重试。", retry > 0 ? retry : 60000);
                }
                if (status == 401) throw new HttpError(status, "GitHub 授权无效，请重新登录。", 0);
                if (status == 403) throw new HttpError(status, "GitHub 拒绝访问，请核对 App 和仓库权限。", 0);
                if (status == 404) throw new HttpError(status, "仓库、文件或安装范围不可访问。", 0);
                throw new HttpError(status, "GitHub 请求失败（HTTP " + status + "）。", 0);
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
