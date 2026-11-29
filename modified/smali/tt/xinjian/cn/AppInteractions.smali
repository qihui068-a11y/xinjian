.class public final Ltt/xinjian/cn/AppInteractions;
.super Ljava/lang/Object;
.source "AppInteractions.java"


# static fields
.field private static final HOME:Ljava/lang/String; = "xinjian://open?tab=home"

.field private static final QQ:Ljava/lang/String; = "com.tencent.mobileqq"

.field private static final QQ_NUMBER:Ljava/lang/String; = "1104441634"

.field private static final QR_ASSET:Ljava/lang/String; = "www/community/qq-qr.jpg"

.field private static final QR_NAME:Ljava/lang/String; = "\u4fe1\u7b3a\u5b98\u65b9QQ\u7fa4-1104441634.jpg"

.field private static final SAVE_PERMISSION:I = 0x42f

.field private static final WORLD_WEAVE_HOME_TAB:Ljava/lang/String; = ""

.field private static final WORLD_WEAVE_PACKAGE:Ljava/lang/String; = ""


# instance fields
.field private final activity:Landroid/app/Activity;

.field private capturedVolume:I

.field private oldBrightness:F

.field private pendingHome:Z

.field private reading:Z

.field private ready:Z

.field private volume:Z

.field private final web:Landroid/webkit/WebView;


# direct methods
.method public constructor <init>(Landroid/app/Activity;Landroid/webkit/WebView;)V
    .locals 0

    .line 49
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 50
    iput-object p1, p0, Ltt/xinjian/cn/AppInteractions;->activity:Landroid/app/Activity;

    .line 51
    iput-object p2, p0, Ltt/xinjian/cn/AppInteractions;->web:Landroid/webkit/WebView;

    .line 52
    invoke-virtual {p1}, Landroid/app/Activity;->getIntent()Landroid/content/Intent;

    move-result-object p1

    invoke-virtual {p0, p1}, Ltt/xinjian/cn/AppInteractions;->accept(Landroid/content/Intent;)V

    .line 53
    return-void
.end method

.method public static allowsInitialIntent(Landroid/content/Intent;)Z
    .locals 2

    .line 60
    const/4 v0, 0x1

    if-eqz p0, :cond_3

    invoke-static {p0}, Ltt/xinjian/cn/AppInteractions;->isHome(Landroid/content/Intent;)Z

    move-result v1

    if-eqz v1, :cond_0

    goto :goto_1

    .line 61
    :cond_0
    invoke-virtual {p0}, Landroid/content/Intent;->getAction()Ljava/lang/String;

    move-result-object v1

    .line 62
    invoke-virtual {p0}, Landroid/content/Intent;->getData()Landroid/net/Uri;

    move-result-object p0

    if-nez p0, :cond_2

    if-eqz v1, :cond_1

    const-string p0, "android.intent.action.MAIN"

    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_2

    :cond_1
    goto :goto_0

    :cond_2
    const/4 v0, 0x0

    :goto_0
    return v0

    .line 60
    :cond_3
    :goto_1
    return v0
.end method

.method private copyImage(Ljava/io/OutputStream;)V
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 244
    if-eqz p1, :cond_5

    .line 245
    :try_start_0
    iget-object v0, p0, Ltt/xinjian/cn/AppInteractions;->activity:Landroid/app/Activity;

    invoke-virtual {v0}, Landroid/app/Activity;->getAssets()Landroid/content/res/AssetManager;

    move-result-object v0

    const-string v1, "www/community/qq-qr.jpg"

    invoke-virtual {v0, v1}, Landroid/content/res/AssetManager;->open(Ljava/lang/String;)Ljava/io/InputStream;

    move-result-object v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    .line 246
    const/16 v1, 0x2000

    :try_start_1
    new-array v1, v1, [B

    .line 248
    :goto_0
    invoke-virtual {v0, v1}, Ljava/io/InputStream;->read([B)I

    move-result v2

    const/4 v3, -0x1

    if-eq v2, v3, :cond_0

    const/4 v3, 0x0

    invoke-virtual {p1, v1, v3, v2}, Ljava/io/OutputStream;->write([BII)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    goto :goto_0

    .line 249
    :cond_0
    if-eqz v0, :cond_1

    :try_start_2
    invoke-virtual {v0}, Ljava/io/InputStream;->close()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    :cond_1
    if-eqz p1, :cond_2

    invoke-virtual {p1}, Ljava/io/OutputStream;->close()V

    .line 250
    :cond_2
    return-void

    .line 245
    :catchall_0
    move-exception v1

    if-eqz v0, :cond_3

    :try_start_3
    invoke-virtual {v0}, Ljava/io/InputStream;->close()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_1

    goto :goto_1

    :catchall_1
    move-exception v0

    :try_start_4
    invoke-virtual {v1, v0}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_3
    :goto_1
    throw v1
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_2

    :catchall_2
    move-exception v0

    if-eqz p1, :cond_4

    :try_start_5
    invoke-virtual {p1}, Ljava/io/OutputStream;->close()V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_3

    goto :goto_2

    :catchall_3
    move-exception p1

    invoke-virtual {v0, p1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_4
    :goto_2
    throw v0

    .line 244
    :cond_5
    new-instance p1, Ljava/io/IOException;

    const-string v0, "Cannot open image"

    invoke-direct {p1, v0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private deliverHome()V
    .locals 1

    .line 79
    iget-boolean v0, p0, Ltt/xinjian/cn/AppInteractions;->ready:Z

    if-eqz v0, :cond_0

    iget-boolean v0, p0, Ltt/xinjian/cn/AppInteractions;->pendingHome:Z

    if-eqz v0, :cond_0

    .line 80
    const/4 v0, 0x0

    iput-boolean v0, p0, Ltt/xinjian/cn/AppInteractions;->pendingHome:Z

    .line 81
    const-string v0, "window.__xjExternalHome()"

    invoke-direct {p0, v0}, Ltt/xinjian/cn/AppInteractions;->evaluate(Ljava/lang/String;)V

    .line 83
    :cond_0
    return-void
.end method

.method private evaluate(Ljava/lang/String;)V
    .locals 2

    .line 253
    iget-object v0, p0, Ltt/xinjian/cn/AppInteractions;->activity:Landroid/app/Activity;

    invoke-virtual {v0}, Landroid/app/Activity;->isDestroyed()Z

    move-result v0

    if-nez v0, :cond_0

    iget-object v0, p0, Ltt/xinjian/cn/AppInteractions;->web:Landroid/webkit/WebView;

    const/4 v1, 0x0

    invoke-virtual {v0, p1, v1}, Landroid/webkit/WebView;->evaluateJavascript(Ljava/lang/String;Landroid/webkit/ValueCallback;)V

    .line 254
    :cond_0
    return-void
.end method

.method private static isHome(Landroid/content/Intent;)Z
    .locals 2

    .line 56
    if-eqz p0, :cond_0

    const-string v0, "android.intent.action.VIEW"

    invoke-virtual {p0}, Landroid/content/Intent;->getAction()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    const-string v0, "xinjian://open?tab=home"

    invoke-virtual {p0}, Landroid/content/Intent;->getDataString()Ljava/lang/String;

    move-result-object p0

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_0

    const/4 p0, 0x1

    goto :goto_0

    :cond_0
    const/4 p0, 0x0

    :goto_0
    return p0
.end method

.method private saveInBackground()V
    .locals 3

    .line 192
    new-instance v0, Ljava/lang/Thread;

    new-instance v1, Ltt/xinjian/cn/AppInteractions$$ExternalSyntheticLambda4;

    invoke-direct {v1, p0}, Ltt/xinjian/cn/AppInteractions$$ExternalSyntheticLambda4;-><init>(Ltt/xinjian/cn/AppInteractions;)V

    const-string v2, "xj-qq-qr"

    invoke-direct {v0, v1, v2}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;Ljava/lang/String;)V

    .line 203
    invoke-virtual {v0}, Ljava/lang/Thread;->start()V

    .line 204
    return-void
.end method

.method private saveToPictures()V
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 228
    new-instance v0, Ljava/io/File;

    sget-object v1, Landroid/os/Environment;->DIRECTORY_PICTURES:Ljava/lang/String;

    invoke-static {v1}, Landroid/os/Environment;->getExternalStoragePublicDirectory(Ljava/lang/String;)Ljava/io/File;

    move-result-object v1

    const-string v2, "\u4fe1\u7b3a"

    invoke-direct {v0, v1, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 229
    invoke-virtual {v0}, Ljava/io/File;->mkdirs()Z

    move-result v1

    if-nez v1, :cond_1

    invoke-virtual {v0}, Ljava/io/File;->isDirectory()Z

    move-result v1

    if-eqz v1, :cond_0

    goto :goto_0

    :cond_0
    new-instance v0, Ljava/io/IOException;

    const-string v1, "Cannot create directory"

    invoke-direct {v0, v1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 230
    :cond_1
    :goto_0
    new-instance v1, Ljava/io/File;

    const-string v2, "\u4fe1\u7b3a\u5b98\u65b9QQ\u7fa4-1104441634.jpg"

    invoke-direct {v1, v0, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 231
    invoke-virtual {v1}, Ljava/io/File;->createNewFile()Z

    move-result v0

    .line 232
    if-eqz v0, :cond_2

    .line 234
    :try_start_0
    new-instance v0, Ljava/io/FileOutputStream;

    invoke-direct {v0, v1}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V

    invoke-direct {p0, v0}, Ltt/xinjian/cn/AppInteractions;->copyImage(Ljava/io/OutputStream;)V
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_0

    .line 238
    goto :goto_1

    .line 235
    :catch_0
    move-exception v0

    .line 236
    invoke-virtual {v1}, Ljava/io/File;->delete()Z

    .line 237
    throw v0

    .line 240
    :cond_2
    :goto_1
    iget-object v0, p0, Ltt/xinjian/cn/AppInteractions;->activity:Landroid/app/Activity;

    invoke-virtual {v1}, Ljava/io/File;->getAbsolutePath()Ljava/lang/String;

    move-result-object v1

    filled-new-array {v1}, [Ljava/lang/String;

    move-result-object v1

    const-string v2, "image/jpeg"

    filled-new-array {v2}, [Ljava/lang/String;

    move-result-object v2

    const/4 v3, 0x0

    invoke-static {v0, v1, v2, v3}, Landroid/media/MediaScannerConnection;->scanFile(Landroid/content/Context;[Ljava/lang/String;[Ljava/lang/String;Landroid/media/MediaScannerConnection$OnScanCompletedListener;)V

    .line 241
    return-void
.end method

.method private saveWithMediaStore()V
    .locals 8
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 207
    iget-object v0, p0, Ltt/xinjian/cn/AppInteractions;->activity:Landroid/app/Activity;

    invoke-virtual {v0}, Landroid/app/Activity;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v0

    .line 208
    new-instance v1, Landroid/content/ContentValues;

    invoke-direct {v1}, Landroid/content/ContentValues;-><init>()V

    .line 209
    const-string v2, "_display_name"

    const-string v3, "\u4fe1\u7b3a\u5b98\u65b9QQ\u7fa4-1104441634.jpg"

    invoke-virtual {v1, v2, v3}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 210
    const-string v2, "mime_type"

    const-string v3, "image/jpeg"

    invoke-virtual {v1, v2, v3}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 211
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    sget-object v3, Landroid/os/Environment;->DIRECTORY_PICTURES:Ljava/lang/String;

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, "/\u4fe1\u7b3a"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    const-string v3, "relative_path"

    invoke-virtual {v1, v3, v2}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/String;)V

    .line 212
    const/4 v2, 0x1

    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v3

    const-string v4, "is_pending"

    invoke-virtual {v1, v4, v3}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Integer;)V

    .line 213
    sget-object v3, Landroid/provider/MediaStore$Images$Media;->EXTERNAL_CONTENT_URI:Landroid/net/Uri;

    invoke-virtual {v0, v3, v1}, Landroid/content/ContentResolver;->insert(Landroid/net/Uri;Landroid/content/ContentValues;)Landroid/net/Uri;

    move-result-object v3

    .line 214
    if-eqz v3, :cond_4

    .line 215
    nop

    .line 217
    const/4 v5, 0x0

    const/4 v6, 0x0

    :try_start_0
    const-string v7, "w"

    invoke-virtual {v0, v3, v7}, Landroid/content/ContentResolver;->openOutputStream(Landroid/net/Uri;Ljava/lang/String;)Ljava/io/OutputStream;

    move-result-object v7

    invoke-direct {p0, v7}, Ltt/xinjian/cn/AppInteractions;->copyImage(Ljava/io/OutputStream;)V

    .line 218
    invoke-virtual {v1}, Landroid/content/ContentValues;->clear()V

    .line 219
    invoke-static {v5}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v7

    invoke-virtual {v1, v4, v7}, Landroid/content/ContentValues;->put(Ljava/lang/String;Ljava/lang/Integer;)V

    .line 220
    invoke-virtual {v0, v3, v1, v6, v6}, Landroid/content/ContentResolver;->update(Landroid/net/Uri;Landroid/content/ContentValues;Ljava/lang/String;[Ljava/lang/String;)I

    move-result v1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_1

    if-ne v1, v2, :cond_0

    goto :goto_0

    :cond_0
    const/4 v2, 0x0

    .line 221
    :goto_0
    if-eqz v2, :cond_2

    .line 223
    if-nez v2, :cond_1

    invoke-virtual {v0, v3, v6, v6}, Landroid/content/ContentResolver;->delete(Landroid/net/Uri;Ljava/lang/String;[Ljava/lang/String;)I

    .line 225
    :cond_1
    return-void

    .line 221
    :cond_2
    :try_start_1
    new-instance v1, Ljava/io/IOException;

    const-string v4, "Cannot publish image"

    invoke-direct {v1, v4}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 223
    :catchall_0
    move-exception v1

    move v5, v2

    goto :goto_1

    :catchall_1
    move-exception v1

    :goto_1
    if-nez v5, :cond_3

    invoke-virtual {v0, v3, v6, v6}, Landroid/content/ContentResolver;->delete(Landroid/net/Uri;Ljava/lang/String;[Ljava/lang/String;)I

    .line 224
    :cond_3
    throw v1

    .line 214
    :cond_4
    new-instance v0, Ljava/io/IOException;

    const-string v1, "Cannot create image"

    invoke-direct {v0, v1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method private setBrightness(F)V
    .locals 3

    .line 106
    iget-object v0, p0, Ltt/xinjian/cn/AppInteractions;->activity:Landroid/app/Activity;

    invoke-virtual {v0}, Landroid/app/Activity;->getWindow()Landroid/view/Window;

    move-result-object v0

    .line 107
    invoke-virtual {v0}, Landroid/view/Window;->getAttributes()Landroid/view/WindowManager$LayoutParams;

    move-result-object v1

    .line 108
    iget v2, v1, Landroid/view/WindowManager$LayoutParams;->screenBrightness:F

    cmpl-float v2, v2, p1

    if-nez v2, :cond_0

    return-void

    .line 109
    :cond_0
    iput p1, v1, Landroid/view/WindowManager$LayoutParams;->screenBrightness:F

    .line 110
    invoke-virtual {v0, v1}, Landroid/view/Window;->setAttributes(Landroid/view/WindowManager$LayoutParams;)V

    .line 111
    return-void
.end method


# virtual methods
.method public accept(Landroid/content/Intent;)V
    .locals 0

    .line 66
    invoke-static {p1}, Ltt/xinjian/cn/AppInteractions;->isHome(Landroid/content/Intent;)Z

    move-result p1

    if-nez p1, :cond_0

    return-void

    .line 67
    :cond_0
    const/4 p1, 0x1

    iput-boolean p1, p0, Ltt/xinjian/cn/AppInteractions;->pendingHome:Z

    .line 68
    invoke-direct {p0}, Ltt/xinjian/cn/AppInteractions;->deliverHome()V

    .line 69
    return-void
.end method

.method public copyQQNumber()V
    .locals 2
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 145
    iget-object v0, p0, Ltt/xinjian/cn/AppInteractions;->activity:Landroid/app/Activity;

    new-instance v1, Ltt/xinjian/cn/AppInteractions$$ExternalSyntheticLambda5;

    invoke-direct {v1, p0}, Ltt/xinjian/cn/AppInteractions$$ExternalSyntheticLambda5;-><init>(Ltt/xinjian/cn/AppInteractions;)V

    invoke-virtual {v0, v1}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 157
    return-void
.end method

.method public endReader()V
    .locals 2
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 97
    iget-object v0, p0, Ltt/xinjian/cn/AppInteractions;->activity:Landroid/app/Activity;

    new-instance v1, Ltt/xinjian/cn/AppInteractions$$ExternalSyntheticLambda8;

    invoke-direct {v1, p0}, Ltt/xinjian/cn/AppInteractions$$ExternalSyntheticLambda8;-><init>(Ltt/xinjian/cn/AppInteractions;)V

    invoke-virtual {v0, v1}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 103
    return-void
.end method

.method synthetic lambda$copyQQNumber$4$tt-xinjian-cn-AppInteractions()V
    .locals 4

    .line 146
    nop

    .line 148
    const/4 v0, 0x0

    :try_start_0
    iget-object v1, p0, Ltt/xinjian/cn/AppInteractions;->activity:Landroid/app/Activity;

    const-string v2, "clipboard"

    invoke-virtual {v1, v2}, Landroid/app/Activity;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Landroid/content/ClipboardManager;

    .line 149
    if-eqz v1, :cond_0

    .line 150
    const-string v2, "\u4fe1\u7b3a\u5b98\u65b9QQ\u7fa4"

    const-string v3, "1104441634"

    invoke-static {v2, v3}, Landroid/content/ClipData;->newPlainText(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Landroid/content/ClipData;

    move-result-object v2

    invoke-virtual {v1, v2}, Landroid/content/ClipboardManager;->setPrimaryClip(Landroid/content/ClipData;)V
    :try_end_0
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_0

    .line 151
    const/4 v0, 0x1

    .line 154
    :cond_0
    goto :goto_0

    .line 153
    :catch_0
    move-exception v1

    .line 155
    :goto_0
    if-eqz v0, :cond_1

    const-string v0, "window.__xjQQCopied(true)"

    goto :goto_1

    :cond_1
    const-string v0, "window.__xjQQCopied(false)"

    :goto_1
    invoke-direct {p0, v0}, Ltt/xinjian/cn/AppInteractions;->evaluate(Ljava/lang/String;)V

    .line 156
    return-void
.end method

.method synthetic lambda$endReader$2$tt-xinjian-cn-AppInteractions()V
    .locals 1

    .line 98
    iget-boolean v0, p0, Ltt/xinjian/cn/AppInteractions;->reading:Z

    if-nez v0, :cond_0

    return-void

    .line 99
    :cond_0
    const/4 v0, 0x0

    iput-boolean v0, p0, Ltt/xinjian/cn/AppInteractions;->reading:Z

    .line 100
    iput-boolean v0, p0, Ltt/xinjian/cn/AppInteractions;->volume:Z

    .line 101
    iget v0, p0, Ltt/xinjian/cn/AppInteractions;->oldBrightness:F

    invoke-direct {p0, v0}, Ltt/xinjian/cn/AppInteractions;->setBrightness(F)V

    .line 102
    return-void
.end method

.method synthetic lambda$openQQ$5$tt-xinjian-cn-AppInteractions()V
    .locals 3

    .line 162
    :try_start_0
    iget-object v0, p0, Ltt/xinjian/cn/AppInteractions;->activity:Landroid/app/Activity;

    invoke-virtual {v0}, Landroid/app/Activity;->getPackageManager()Landroid/content/pm/PackageManager;

    move-result-object v0

    const-string v1, "com.tencent.mobileqq"

    invoke-virtual {v0, v1}, Landroid/content/pm/PackageManager;->getLaunchIntentForPackage(Ljava/lang/String;)Landroid/content/Intent;

    move-result-object v0

    .line 163
    if-eqz v0, :cond_0

    .line 164
    iget-object v1, p0, Ltt/xinjian/cn/AppInteractions;->activity:Landroid/app/Activity;

    invoke-virtual {v1, v0}, Landroid/app/Activity;->startActivity(Landroid/content/Intent;)V

    .line 165
    iget-object v0, p0, Ltt/xinjian/cn/AppInteractions;->activity:Landroid/app/Activity;

    const-string v1, "\u8bf7\u5728 QQ \u641c\u7d22\u7fa4\u53f7 1104441634"

    const/4 v2, 0x1

    invoke-static {v0, v1, v2}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object v0

    invoke-virtual {v0}, Landroid/widget/Toast;->show()V
    :try_end_0
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_0

    .line 166
    return-void

    .line 169
    :cond_0
    goto :goto_0

    .line 168
    :catch_0
    move-exception v0

    .line 170
    :goto_0
    const-string v0, "window.__xjQQOpened(false)"

    invoke-direct {p0, v0}, Ltt/xinjian/cn/AppInteractions;->evaluate(Ljava/lang/String;)V

    .line 171
    return-void
.end method

.method synthetic lambda$openWorldWeaveHome$3$tt-xinjian-cn-AppInteractions()V
    .locals 5

    .line 133
    new-instance v0, Landroid/net/Uri$Builder;

    invoke-direct {v0}, Landroid/net/Uri$Builder;-><init>()V

    const-string v1, "worldweave"

    invoke-virtual {v0, v1}, Landroid/net/Uri$Builder;->scheme(Ljava/lang/String;)Landroid/net/Uri$Builder;

    move-result-object v0

    const-string v1, "open"

    invoke-virtual {v0, v1}, Landroid/net/Uri$Builder;->authority(Ljava/lang/String;)Landroid/net/Uri$Builder;

    move-result-object v0

    .line 134
    const-string v1, "tab"

    const-string v2, ""

    invoke-virtual {v0, v1, v2}, Landroid/net/Uri$Builder;->appendQueryParameter(Ljava/lang/String;Ljava/lang/String;)Landroid/net/Uri$Builder;

    move-result-object v0

    invoke-virtual {v0}, Landroid/net/Uri$Builder;->build()Landroid/net/Uri;

    move-result-object v0

    .line 136
    :try_start_0
    iget-object v1, p0, Ltt/xinjian/cn/AppInteractions;->activity:Landroid/app/Activity;

    new-instance v3, Landroid/content/Intent;

    const-string v4, "android.intent.action.VIEW"

    invoke-direct {v3, v4, v0}, Landroid/content/Intent;-><init>(Ljava/lang/String;Landroid/net/Uri;)V

    invoke-virtual {v3, v2}, Landroid/content/Intent;->setPackage(Ljava/lang/String;)Landroid/content/Intent;

    move-result-object v0

    invoke-virtual {v1, v0}, Landroid/app/Activity;->startActivity(Landroid/content/Intent;)V
    :try_end_0
    .catch Landroid/content/ActivityNotFoundException; {:try_start_0 .. :try_end_0} :catch_1
    .catch Ljava/lang/SecurityException; {:try_start_0 .. :try_end_0} :catch_0

    .line 139
    goto :goto_1

    .line 137
    :catch_0
    move-exception v0

    goto :goto_0

    :catch_1
    move-exception v0

    .line 138
    :goto_0
    const-string v0, "window.__xjWorldWeaveUnavailable()"

    invoke-direct {p0, v0}, Ltt/xinjian/cn/AppInteractions;->evaluate(Ljava/lang/String;)V

    .line 140
    :goto_1
    return-void
.end method

.method synthetic lambda$reading$1$tt-xinjian-cn-AppInteractions(ZI)V
    .locals 2

    .line 87
    iget-object v0, p0, Ltt/xinjian/cn/AppInteractions;->activity:Landroid/app/Activity;

    invoke-virtual {v0}, Landroid/app/Activity;->getWindow()Landroid/view/Window;

    move-result-object v0

    .line 88
    iget-boolean v1, p0, Ltt/xinjian/cn/AppInteractions;->reading:Z

    if-nez v1, :cond_0

    invoke-virtual {v0}, Landroid/view/Window;->getAttributes()Landroid/view/WindowManager$LayoutParams;

    move-result-object v0

    iget v0, v0, Landroid/view/WindowManager$LayoutParams;->screenBrightness:F

    iput v0, p0, Ltt/xinjian/cn/AppInteractions;->oldBrightness:F

    .line 89
    :cond_0
    const/4 v0, 0x1

    iput-boolean v0, p0, Ltt/xinjian/cn/AppInteractions;->reading:Z

    .line 90
    iput-boolean p1, p0, Ltt/xinjian/cn/AppInteractions;->volume:Z

    .line 91
    if-gez p2, :cond_1

    const/high16 p1, -0x40800000    # -1.0f

    goto :goto_0

    .line 92
    :cond_1
    const/16 p1, 0x64

    invoke-static {p1, p2}, Ljava/lang/Math;->min(II)I

    move-result p1

    invoke-static {v0, p1}, Ljava/lang/Math;->max(II)I

    move-result p1

    int-to-float p1, p1

    const/high16 p2, 0x42c80000    # 100.0f

    div-float/2addr p1, p2

    .line 91
    :goto_0
    invoke-direct {p0, p1}, Ltt/xinjian/cn/AppInteractions;->setBrightness(F)V

    .line 93
    return-void
.end method

.method synthetic lambda$ready$0$tt-xinjian-cn-AppInteractions()V
    .locals 1

    .line 73
    const/4 v0, 0x1

    iput-boolean v0, p0, Ltt/xinjian/cn/AppInteractions;->ready:Z

    .line 74
    invoke-direct {p0}, Ltt/xinjian/cn/AppInteractions;->deliverHome()V

    .line 75
    return-void
.end method

.method synthetic lambda$saveInBackground$7$tt-xinjian-cn-AppInteractions(Ljava/lang/String;)V
    .locals 0

    .line 202
    invoke-direct {p0, p1}, Ltt/xinjian/cn/AppInteractions;->evaluate(Ljava/lang/String;)V

    return-void
.end method

.method synthetic lambda$saveInBackground$8$tt-xinjian-cn-AppInteractions()V
    .locals 3

    .line 195
    :try_start_0
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x1d

    if-lt v0, v1, :cond_0

    invoke-direct {p0}, Ltt/xinjian/cn/AppInteractions;->saveWithMediaStore()V

    goto :goto_0

    .line 196
    :cond_0
    invoke-direct {p0}, Ltt/xinjian/cn/AppInteractions;->saveToPictures()V
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_1
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_0

    .line 197
    :goto_0
    nop

    .line 200
    const/4 v0, 0x1

    goto :goto_2

    .line 198
    :catch_0
    move-exception v0

    goto :goto_1

    :catch_1
    move-exception v0

    .line 199
    :goto_1
    const/4 v0, 0x0

    .line 201
    :goto_2
    if-eqz v0, :cond_1

    const-string v0, "window.__xjQQSaved(true)"

    goto :goto_3

    :cond_1
    const-string v0, "window.__xjQQSaved(false)"

    .line 202
    :goto_3
    iget-object v1, p0, Ltt/xinjian/cn/AppInteractions;->activity:Landroid/app/Activity;

    new-instance v2, Ltt/xinjian/cn/AppInteractions$$ExternalSyntheticLambda0;

    invoke-direct {v2, p0, v0}, Ltt/xinjian/cn/AppInteractions$$ExternalSyntheticLambda0;-><init>(Ltt/xinjian/cn/AppInteractions;Ljava/lang/String;)V

    invoke-virtual {v1, v2}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 203
    return-void
.end method

.method synthetic lambda$saveQQImage$6$tt-xinjian-cn-AppInteractions()V
    .locals 3

    .line 176
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x17

    if-lt v0, v1, :cond_0

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x1d

    if-ge v0, v1, :cond_0

    iget-object v0, p0, Ltt/xinjian/cn/AppInteractions;->activity:Landroid/app/Activity;

    .line 177
    const-string v1, "android.permission.WRITE_EXTERNAL_STORAGE"

    invoke-virtual {v0, v1}, Landroid/app/Activity;->checkSelfPermission(Ljava/lang/String;)I

    move-result v0

    if-eqz v0, :cond_0

    .line 178
    iget-object v0, p0, Ltt/xinjian/cn/AppInteractions;->activity:Landroid/app/Activity;

    filled-new-array {v1}, [Ljava/lang/String;

    move-result-object v1

    const/16 v2, 0x42f

    invoke-virtual {v0, v1, v2}, Landroid/app/Activity;->requestPermissions([Ljava/lang/String;I)V

    .line 179
    return-void

    .line 181
    :cond_0
    invoke-direct {p0}, Ltt/xinjian/cn/AppInteractions;->saveInBackground()V

    .line 182
    return-void
.end method

.method public onPermission(I[I)V
    .locals 1

    .line 186
    const/16 v0, 0x42f

    if-eq p1, v0, :cond_0

    return-void

    .line 187
    :cond_0
    array-length p1, p2

    if-lez p1, :cond_1

    const/4 p1, 0x0

    aget p1, p2, p1

    if-nez p1, :cond_1

    invoke-direct {p0}, Ltt/xinjian/cn/AppInteractions;->saveInBackground()V

    goto :goto_0

    .line 188
    :cond_1
    const-string p1, "window.__xjQQSaved(false)"

    invoke-direct {p0, p1}, Ltt/xinjian/cn/AppInteractions;->evaluate(Ljava/lang/String;)V

    .line 189
    :goto_0
    return-void
.end method

.method public openQQ()V
    .locals 2
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 160
    iget-object v0, p0, Ltt/xinjian/cn/AppInteractions;->activity:Landroid/app/Activity;

    new-instance v1, Ltt/xinjian/cn/AppInteractions$$ExternalSyntheticLambda3;

    invoke-direct {v1, p0}, Ltt/xinjian/cn/AppInteractions$$ExternalSyntheticLambda3;-><init>(Ltt/xinjian/cn/AppInteractions;)V

    invoke-virtual {v0, v1}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 172
    return-void
.end method

.method public openWorldWeaveHome()Ljava/lang/String;
    .locals 2
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 131
    const-string v0, ""

    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v1

    if-nez v1, :cond_1

    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_0

    .line 132
    :cond_0
    iget-object v0, p0, Ltt/xinjian/cn/AppInteractions;->activity:Landroid/app/Activity;

    new-instance v1, Ltt/xinjian/cn/AppInteractions$$ExternalSyntheticLambda7;

    invoke-direct {v1, p0}, Ltt/xinjian/cn/AppInteractions$$ExternalSyntheticLambda7;-><init>(Ltt/xinjian/cn/AppInteractions;)V

    invoke-virtual {v0, v1}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 141
    const-string v0, "pending"

    return-object v0

    .line 131
    :cond_1
    :goto_0
    const-string v0, "unconfigured"

    return-object v0
.end method

.method public reading(IZ)V
    .locals 2
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 86
    iget-object v0, p0, Ltt/xinjian/cn/AppInteractions;->activity:Landroid/app/Activity;

    new-instance v1, Ltt/xinjian/cn/AppInteractions$$ExternalSyntheticLambda2;

    invoke-direct {v1, p0, p2, p1}, Ltt/xinjian/cn/AppInteractions$$ExternalSyntheticLambda2;-><init>(Ltt/xinjian/cn/AppInteractions;ZI)V

    invoke-virtual {v0, v1}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 94
    return-void
.end method

.method public ready()V
    .locals 2
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 72
    iget-object v0, p0, Ltt/xinjian/cn/AppInteractions;->activity:Landroid/app/Activity;

    new-instance v1, Ltt/xinjian/cn/AppInteractions$$ExternalSyntheticLambda6;

    invoke-direct {v1, p0}, Ltt/xinjian/cn/AppInteractions$$ExternalSyntheticLambda6;-><init>(Ltt/xinjian/cn/AppInteractions;)V

    invoke-virtual {v0, v1}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 76
    return-void
.end method

.method public saveQQImage()V
    .locals 2
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    .line 175
    iget-object v0, p0, Ltt/xinjian/cn/AppInteractions;->activity:Landroid/app/Activity;

    new-instance v1, Ltt/xinjian/cn/AppInteractions$$ExternalSyntheticLambda1;

    invoke-direct {v1, p0}, Ltt/xinjian/cn/AppInteractions$$ExternalSyntheticLambda1;-><init>(Ltt/xinjian/cn/AppInteractions;)V

    invoke-virtual {v0, v1}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 183
    return-void
.end method

.method public volumeKey(Landroid/view/KeyEvent;)Z
    .locals 6

    .line 114
    invoke-virtual {p1}, Landroid/view/KeyEvent;->getKeyCode()I

    move-result v0

    .line 115
    const/4 v1, 0x0

    const/16 v2, 0x18

    if-eq v0, v2, :cond_0

    const/16 v3, 0x19

    if-eq v0, v3, :cond_0

    return v1

    .line 116
    :cond_0
    invoke-virtual {p1}, Landroid/view/KeyEvent;->getAction()I

    move-result v3

    const/4 v4, 0x2

    const/4 v5, 0x1

    if-ne v3, v5, :cond_3

    .line 117
    if-ne v0, v2, :cond_1

    const/4 v4, 0x1

    .line 118
    :cond_1
    iget p1, p0, Ltt/xinjian/cn/AppInteractions;->capturedVolume:I

    and-int/2addr p1, v4

    if-eqz p1, :cond_2

    const/4 v1, 0x1

    .line 119
    :cond_2
    iget p1, p0, Ltt/xinjian/cn/AppInteractions;->capturedVolume:I

    not-int v0, v4

    and-int/2addr p1, v0

    iput p1, p0, Ltt/xinjian/cn/AppInteractions;->capturedVolume:I

    .line 120
    return v1

    .line 122
    :cond_3
    iget-boolean v3, p0, Ltt/xinjian/cn/AppInteractions;->reading:Z

    if-eqz v3, :cond_8

    iget-boolean v3, p0, Ltt/xinjian/cn/AppInteractions;->volume:Z

    if-eqz v3, :cond_8

    invoke-virtual {p1}, Landroid/view/KeyEvent;->getAction()I

    move-result v3

    if-eqz v3, :cond_4

    goto :goto_1

    .line 123
    :cond_4
    invoke-virtual {p1}, Landroid/view/KeyEvent;->getRepeatCount()I

    move-result p1

    if-nez p1, :cond_7

    .line 124
    iget p1, p0, Ltt/xinjian/cn/AppInteractions;->capturedVolume:I

    if-ne v0, v2, :cond_5

    const/4 v4, 0x1

    :cond_5
    or-int/2addr p1, v4

    iput p1, p0, Ltt/xinjian/cn/AppInteractions;->capturedVolume:I

    .line 125
    if-ne v0, v2, :cond_6

    const-string p1, "window.__xjReaderVolume(-1)"

    goto :goto_0

    :cond_6
    const-string p1, "window.__xjReaderVolume(1)"

    :goto_0
    invoke-direct {p0, p1}, Ltt/xinjian/cn/AppInteractions;->evaluate(Ljava/lang/String;)V

    .line 127
    :cond_7
    return v5

    .line 122
    :cond_8
    :goto_1
    return v1
.end method
