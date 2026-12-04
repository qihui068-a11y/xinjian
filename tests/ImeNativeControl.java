package tt.xinjian.cn.imecontrol;

import android.app.Activity;
import android.os.Bundle;
import android.util.Log;
import android.view.KeyEvent;
import android.view.ViewGroup;
import android.view.WindowManager;
import android.view.inputmethod.EditorInfo;
import android.view.inputmethod.InputConnection;
import android.view.inputmethod.InputConnectionWrapper;
import android.widget.EditText;

/** Native control for Fcitx comparisons. Logs the input operation and length only. */
public final class ImeNativeControl extends Activity {
    @Override public void onCreate(Bundle saved) {
        super.onCreate(saved);
        EditText field = new EditText(this) {
            @Override public InputConnection onCreateInputConnection(EditorInfo info) {
                InputConnection base = super.onCreateInputConnection(info);
                if (base == null) return null;
                return new InputConnectionWrapper(base, true) {
                    private void event(String operation) {
                        Log.i("XinJianImeControl", operation + " length=" + length());
                    }
                    @Override public boolean setComposingText(CharSequence text, int cursor) {
                        event("setComposingText");
                        return super.setComposingText(text, cursor);
                    }
                    @Override public boolean finishComposingText() {
                        event("finishComposingText");
                        return super.finishComposingText();
                    }
                    @Override public boolean commitText(CharSequence text, int cursor) {
                        event("commitText");
                        return super.commitText(text, cursor);
                    }
                    @Override public boolean deleteSurroundingText(int before, int after) {
                        event("deleteSurroundingText");
                        return super.deleteSurroundingText(before, after);
                    }
                    @Override public boolean deleteSurroundingTextInCodePoints(int before, int after) {
                        event("deleteSurroundingTextInCodePoints");
                        return super.deleteSurroundingTextInCodePoints(before, after);
                    }
                    @Override public boolean sendKeyEvent(KeyEvent key) {
                        if (key.getKeyCode() == KeyEvent.KEYCODE_DEL) event("sendKeyEvent:DELETE");
                        return super.sendKeyEvent(key);
                    }
                };
            }
        };
        field.setGravity(android.view.Gravity.TOP | android.view.Gravity.START);
        field.setHint("Native EditText control");
        field.setInputType(android.text.InputType.TYPE_CLASS_TEXT | android.text.InputType.TYPE_TEXT_FLAG_MULTI_LINE);
        field.setPadding(32,32,32,32);
        setContentView(field, new ViewGroup.LayoutParams(-1, -1));
        getWindow().setSoftInputMode(WindowManager.LayoutParams.SOFT_INPUT_ADJUST_RESIZE |
                WindowManager.LayoutParams.SOFT_INPUT_STATE_ALWAYS_VISIBLE);
        field.requestFocus();
    }
}
