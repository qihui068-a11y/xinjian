package tt.xinjian.cn;

import java.io.IOException;
import org.json.JSONArray;
import org.json.JSONObject;

final class UpdateReleaseTest {
    private static JSONObject release(String tag, String digits) throws Exception {
        return release(tag, digits, "");
    }

    private static JSONObject release(String tag, String digits, String channel) throws Exception {
        String name = "xinjian-run-" + digits + channel + ".apk";
        String link = "https://github.com/" + UpdateRelease.REPOSITORY + "/releases/download/" + tag + "/" + name;
        JSONObject file = new JSONObject().put("name", name).put("state", "uploaded")
                .put("browser_download_url", link).put("size", 1024)
                .put("digest", "sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa");
        return new JSONObject().put("tag_name", tag).put("assets", new JSONArray().put(file));
    }

    private static void check(String tag, String digits, String installed, String expected) throws Exception {
        UpdateRelease update = UpdateRelease.read(release(tag, digits), installed, "");
        String version = update == null ? null : update.version;
        if (expected == null ? version != null : !expected.equals(version)) {
            throw new AssertionError("Unexpected target version: " + version + ", compared " + installed + " to " + tag);
        }
    }

    public static void main(String[] args) throws Exception {
        check("v0.7.19", "0.7.19", "0.7.18-run", "0.7.19");
        check("v0.8.0", "0.8.0", "0.7.19", "0.8.0");
        check("v0.8.1", "0.8.1", "0.8.0", "0.8.1");
        UpdateRelease first = UpdateRelease.read(release("v0.8.0", "0.8.0"), "0.7.19", "");
        UpdateRelease second = UpdateRelease.read(release("v0.8.1", "0.8.1"), "0.8.0", "");
        JSONObject replaced = release("v0.8.1", "0.8.1");
        replaced.getJSONArray("assets").getJSONObject(0).put("digest",
                "sha256:bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb");
        UpdateRelease rebuilt = UpdateRelease.read(replaced, "0.8.0", "");
        if (first.cacheName().equals(second.cacheName()) || second.cacheName().equals(rebuilt.cacheName()) ||
                !UpdateRelease.isCacheName(second.cacheName()) || UpdateRelease.isCacheName("update.apk") ||
                UpdateRelease.isCacheName("../" + second.cacheName()) ||
                !UpdateRelease.isCacheName(UpdateRelease.read(release("v0.7.18-run", "0.7.18"), "0.7.17", "").cacheName())) {
            throw new AssertionError("APK cache names must identify a specific version and digest");
        }
        System.out.println("PASS versioned SHA-256 APK cache names");
        check("v0.7.18-run", "0.7.18", "0.7.17", "0.7.18-run");
        check("v0.7.19", "0.7.19", "0.7.19-run", null);
        check("v0.7.18-run", "0.7.18", "0.7.19", null);
        try {
            UpdateRelease.read(release("v0.7.19-beta", "0.7.19"), "0.7.18", "");
            throw new AssertionError("Preview suffix unexpectedly accepted");
        } catch (IOException expected) {
            System.out.println("PASS numbered releases with and without the legacy suffix");
        }
        check("v0.9.3", "0.9.3", "0.9.2", "0.9.3");
        check("v1.0", "1.0", "0.9.13", "1.0");
        check("v1.0", "1.0", "1.0", null);
        check("v1.0", "1.0", "1.0.1", null);
        for (String appId : new String[]{"tt.xinjian.cn.dev", "tt.xinjian.cn.dshreader"}) {
            String channel = UpdateRelease.channel(appId);
            UpdateRelease update = UpdateRelease.read(release("v0.9.3", "0.9.3", channel), "0.9.2", channel);
            if (!update.url.endsWith("/xinjian-run-0.9.3" + channel + ".apk")) {
                throw new AssertionError("Test channel selected the wrong APK for " + appId);
            }
        }
        System.out.println("PASS 0.9.3 update channels");
        JSONObject renamed = release("v0.9.5", "0.9.5");
        String canonical = "https://github.com/qihui068-a11y/xinjian/releases/download/v0.9.5/xinjian-run-0.9.5.apk";
        if (!canonical.equals(UpdateRelease.read(renamed, "0.9.4", "").url)) {
            throw new AssertionError("Current GitHub repository must provide the update");
        }
        JSONObject asset = renamed.getJSONArray("assets").getJSONObject(0);
        asset.put("browser_download_url", canonical.replace("/xinjian/", "/xinjian-run/"));
        if (!canonical.equals(UpdateRelease.read(renamed, "0.9.4", "").url)) {
            throw new AssertionError("Legacy update URL should resolve to the current repository");
        }
        asset.put("browser_download_url", canonical.replace("/xinjian/", "/xinjian-mirror/"));
        try {
            UpdateRelease.read(renamed, "0.9.4", "");
            throw new AssertionError("Unrecognized repository should be rejected");
        } catch (IOException expected) {
            System.out.println("PASS current and legacy repository URLs, mirror rejected");
        }
    }
}
