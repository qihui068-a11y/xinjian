# 信笺主页跳转

| 项目 | 值 |
| --- | --- |
| Android 应用包名 | `tt.xinjian.cn.codeedit.run` |
| 支持版本 | 信笺 0.9.3 起（版本代码 41） |
| Android Intent action | `android.intent.action.VIEW` |
| 唯一支持的 URI | `xinjian://open?tab=home` |

外部应用可唤起正式版信笺主页。信笺复用已有 Activity，等待 WebView 初始化后执行导航。阅读位置在离开阅读器前保存。编辑器保存失败时会保留当前页面和未保存的内容，并提示重试。

URI 按完整字符串校验。路径、额外或重复的参数、不同的页签、片段以及编码变体均不会触发导航。无效请求在冷启动时会在页面初始化前结束，在热启动时会保留已有页面。信笺未提供可由外部调用的文件访问、执行代码或其它页面接口。

## Java

```java
import android.app.Activity;
import android.content.ActivityNotFoundException;
import android.content.Intent;
import android.net.Uri;
import android.widget.Toast;

static void openXinJianHome(Activity activity) {
    Intent request = new Intent(Intent.ACTION_VIEW, Uri.parse("xinjian://open?tab=home"));
    request.setPackage("tt.xinjian.cn.codeedit.run");
    try {
        activity.startActivity(request);
    } catch (ActivityNotFoundException | SecurityException error) {
        Toast.makeText(activity, "请安装或更新信笺至 0.9.3", Toast.LENGTH_SHORT).show();
    }
}
```

## Kotlin

```kotlin
import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.widget.Toast

fun Activity.openXinJianHome() {
    val request = Intent(Intent.ACTION_VIEW, Uri.parse("xinjian://open?tab=home"))
        .setPackage("tt.xinjian.cn.codeedit.run")
    try {
        startActivity(request)
    } catch (error: ActivityNotFoundException) {
        Toast.makeText(this, "请安装或更新信笺至 0.9.3", Toast.LENGTH_SHORT).show()
    } catch (error: SecurityException) {
        Toast.makeText(this, "当前无法打开信笺", Toast.LENGTH_SHORT).show()
    }
}
```

若调用方需要先用 `PackageManager` 查询正式版是否可见，请在调用方的 Manifest 中声明 `<queries><package android:name="tt.xinjian.cn.codeedit.run"/></queries>`。也可直接启动并处理异常。

## ADB 验证

```sh
adb shell am force-stop tt.xinjian.cn.codeedit.run
adb shell "am start -W -a android.intent.action.VIEW -d 'xinjian://open?tab=home' -p tt.xinjian.cn.codeedit.run"
adb shell input keyevent KEYCODE_HOME
adb shell "am start -W -a android.intent.action.VIEW -d 'xinjian://open?tab=home' -p tt.xinjian.cn.codeedit.run"
# 先打开书架，以下请求应保留书架页面。
adb shell "am start -W -a android.intent.action.VIEW -d 'xinjian://open?tab=home&extra=1' -p tt.xinjian.cn.codeedit.run"
```

在信笺处于前台时重复合法请求，验证复用现有 Activity 并切回主页。测试并存包时，用实际的测试包名替换上面的正式包名。

## WorldWeave

信笺预留了 WorldWeave 的主页调用入口。对方提供的协议前缀为 `worldweave://open?tab=`。主页参数和包名待对方确认，目前入口会提示尚未启用。确认后可在原生层启用指定包名的跳转，并向用户提示无法打开的情况。
