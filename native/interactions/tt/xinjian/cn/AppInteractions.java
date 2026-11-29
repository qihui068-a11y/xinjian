package tt.xinjian.cn;

import android.Manifest;
import android.app.Activity;
import android.content.ActivityNotFoundException;
import android.content.ClipData;
import android.content.ClipboardManager;
import android.content.ContentResolver;
import android.content.ContentValues;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.media.MediaScannerConnection;
import android.net.Uri;
import android.os.Build;
import android.os.Environment;
import android.provider.MediaStore;
import android.view.KeyEvent;
import android.view.Window;
import android.view.WindowManager;
import android.webkit.JavascriptInterface;
import android.webkit.WebView;
import android.widget.Toast;

import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;

public final class AppInteractions {
    private static final String HOME = "xinjian://open?tab=home";
    private static final String QQ = "com.tencent.mobileqq";
    private static final String QQ_NUMBER = "1104441634";
    private static final String WORLD_WEAVE_PACKAGE = "";
    private static final String WORLD_WEAVE_HOME_TAB = "";
    private static final String QR_ASSET = "www/community/qq-qr.jpg";
    private static final String QR_NAME = "信笺官方QQ群-1104441634.jpg";
    private static final int SAVE_PERMISSION = 1071;
    private final Activity activity;
    private final WebView web;
    private boolean ready;
    private boolean pendingHome;
    private boolean reading;
    private boolean volume;
    private int capturedVolume;
    private float oldBrightness;

    public AppInteractions(Activity activity, WebView web) {
        this.activity = activity;
        this.web = web;
        accept(activity.getIntent());
    }

    private static boolean isHome(Intent intent) {
        return intent != null && Intent.ACTION_VIEW.equals(intent.getAction()) && HOME.equals(intent.getDataString());
    }

    public static boolean allowsInitialIntent(Intent intent) {
        if (intent == null || isHome(intent)) return true;
        String action = intent.getAction();
        return intent.getData() == null && (action == null || Intent.ACTION_MAIN.equals(action));
    }

    public void accept(Intent intent) {
        if (!isHome(intent)) return;
        pendingHome = true;
        deliverHome();
    }

    @JavascriptInterface public void ready() {
        activity.runOnUiThread(() -> {
            ready = true;
            deliverHome();
        });
    }

    private void deliverHome() {
        if (ready && pendingHome) {
            pendingHome = false;
            evaluate("window.__xjExternalHome()");
        }
    }

    @JavascriptInterface public void reading(int brightness, boolean volumeKeys) {
        activity.runOnUiThread(() -> {
            Window window = activity.getWindow();
            if (!reading) oldBrightness = window.getAttributes().screenBrightness;
            reading = true;
            volume = volumeKeys;
            setBrightness(brightness < 0 ? WindowManager.LayoutParams.BRIGHTNESS_OVERRIDE_NONE :
                    Math.max(1, Math.min(100, brightness)) / 100f);
        });
    }

    @JavascriptInterface public void endReader() {
        activity.runOnUiThread(() -> {
            if (!reading) return;
            reading = false;
            volume = false;
            setBrightness(oldBrightness);
        });
    }

    private void setBrightness(float brightness) {
        Window window = activity.getWindow();
        WindowManager.LayoutParams params = window.getAttributes();
        if (params.screenBrightness == brightness) return;
        params.screenBrightness = brightness;
        window.setAttributes(params);
    }

    public boolean volumeKey(KeyEvent event) {
        int key = event.getKeyCode();
        if (key != KeyEvent.KEYCODE_VOLUME_UP && key != KeyEvent.KEYCODE_VOLUME_DOWN) return false;
        if (event.getAction() == KeyEvent.ACTION_UP) {
            int bit = key == KeyEvent.KEYCODE_VOLUME_UP ? 1 : 2;
            boolean handled = (capturedVolume & bit) != 0;
            capturedVolume &= ~bit;
            return handled;
        }
        if (!reading || !volume || event.getAction() != KeyEvent.ACTION_DOWN) return false;
        if (event.getRepeatCount() == 0) {
            capturedVolume |= key == KeyEvent.KEYCODE_VOLUME_UP ? 1 : 2;
            evaluate(key == KeyEvent.KEYCODE_VOLUME_UP ? "window.__xjReaderVolume(-1)" : "window.__xjReaderVolume(1)");
        }
        return true;
    }

    @JavascriptInterface public String openWorldWeaveHome() {
        if (WORLD_WEAVE_PACKAGE.isEmpty() || WORLD_WEAVE_HOME_TAB.isEmpty()) return "unconfigured";
        activity.runOnUiThread(() -> {
            Uri home = new Uri.Builder().scheme("worldweave").authority("open")
                    .appendQueryParameter("tab", WORLD_WEAVE_HOME_TAB).build();
            try {
                activity.startActivity(new Intent(Intent.ACTION_VIEW, home).setPackage(WORLD_WEAVE_PACKAGE));
            } catch (ActivityNotFoundException | SecurityException error) {
                evaluate("window.__xjWorldWeaveUnavailable()");
            }
        });
        return "pending";
    }

    @JavascriptInterface public void copyQQNumber() {
        activity.runOnUiThread(() -> {
            boolean copied = false;
            try {
                ClipboardManager clipboard = (ClipboardManager) activity.getSystemService(Context.CLIPBOARD_SERVICE);
                if (clipboard != null) {
                    clipboard.setPrimaryClip(ClipData.newPlainText("信笺官方QQ群", QQ_NUMBER));
                    copied = true;
                }
            } catch (RuntimeException ignored) {
            }
            evaluate(copied ? "window.__xjQQCopied(true)" : "window.__xjQQCopied(false)");
        });
    }

    @JavascriptInterface public void openQQ() {
        activity.runOnUiThread(() -> {
            try {
                Intent launch = activity.getPackageManager().getLaunchIntentForPackage(QQ);
                if (launch != null) {
                    activity.startActivity(launch);
                    Toast.makeText(activity, "请在 QQ 搜索群号 " + QQ_NUMBER, Toast.LENGTH_LONG).show();
                    return;
                }
            } catch (RuntimeException ignored) {
            }
            evaluate("window.__xjQQOpened(false)");
        });
    }

    @JavascriptInterface public void saveQQImage() {
        activity.runOnUiThread(() -> {
            if (Build.VERSION.SDK_INT >= 23 && Build.VERSION.SDK_INT < 29 &&
                    activity.checkSelfPermission(Manifest.permission.WRITE_EXTERNAL_STORAGE) != PackageManager.PERMISSION_GRANTED) {
                activity.requestPermissions(new String[]{Manifest.permission.WRITE_EXTERNAL_STORAGE}, SAVE_PERMISSION);
                return;
            }
            saveInBackground();
        });
    }

    public void onPermission(int request, int[] grants) {
        if (request != SAVE_PERMISSION) return;
        if (grants.length > 0 && grants[0] == PackageManager.PERMISSION_GRANTED) saveInBackground();
        else evaluate("window.__xjQQSaved(false)");
    }

    private void saveInBackground() {
        new Thread(() -> {
            boolean saved;
            try {
                if (Build.VERSION.SDK_INT >= 29) saveWithMediaStore();
                else saveToPictures();
                saved = true;
            } catch (IOException | RuntimeException error) {
                saved = false;
            }
            final String callback = saved ? "window.__xjQQSaved(true)" : "window.__xjQQSaved(false)";
            activity.runOnUiThread(() -> evaluate(callback));
        }, "xj-qq-qr").start();
    }

    private void saveWithMediaStore() throws IOException {
        ContentResolver resolver = activity.getContentResolver();
        ContentValues values = new ContentValues();
        values.put(MediaStore.Images.Media.DISPLAY_NAME, QR_NAME);
        values.put(MediaStore.Images.Media.MIME_TYPE, "image/jpeg");
        values.put(MediaStore.Images.Media.RELATIVE_PATH, Environment.DIRECTORY_PICTURES + "/信笺");
        values.put(MediaStore.Images.Media.IS_PENDING, 1);
        Uri image = resolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, values);
        if (image == null) throw new IOException("Cannot create image");
        boolean complete = false;
        try {
            copyImage(resolver.openOutputStream(image, "w"));
            values.clear();
            values.put(MediaStore.Images.Media.IS_PENDING, 0);
            complete = resolver.update(image, values, null, null) == 1;
            if (!complete) throw new IOException("Cannot publish image");
        } finally {
            if (!complete) resolver.delete(image, null, null);
        }
    }

    private void saveToPictures() throws IOException {
        File directory = new File(Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_PICTURES), "信笺");
        if (!directory.mkdirs() && !directory.isDirectory()) throw new IOException("Cannot create directory");
        File image = new File(directory, QR_NAME);
        boolean created = image.createNewFile();
        if (created) {
            try {
                copyImage(new FileOutputStream(image));
            } catch (IOException error) {
                image.delete();
                throw error;
            }
        }
        MediaScannerConnection.scanFile(activity, new String[]{image.getAbsolutePath()}, new String[]{"image/jpeg"}, null);
    }

    private void copyImage(OutputStream output) throws IOException {
        if (output == null) throw new IOException("Cannot open image");
        try (OutputStream destination = output; InputStream source = activity.getAssets().open(QR_ASSET)) {
            byte[] bytes = new byte[8192];
            int count;
            while ((count = source.read(bytes)) != -1) destination.write(bytes, 0, count);
        }
    }

    private void evaluate(String code) {
        if (!activity.isDestroyed()) web.evaluateJavascript(code, null);
    }
}
