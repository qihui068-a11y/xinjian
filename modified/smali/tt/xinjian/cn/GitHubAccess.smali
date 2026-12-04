.class final Ltt/xinjian/cn/GitHubAccess;
.super Ljava/lang/Object;
.source "GitHubAccess.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Ltt/xinjian/cn/GitHubAccess$Flow;,
        Ltt/xinjian/cn/GitHubAccess$HttpError;
    }
.end annotation


# static fields
.field private static final API:Ljava/lang/String; = "https://api.github.com"

.field private static final DEVICE:Ljava/lang/String; = "https://github.com/login/device"

.field private static final KEY:Ljava/lang/String; = "xinjian-github-device"

.field private static final TOKEN:Ljava/lang/String; = "https://github.com/login/oauth/access_token"


# instance fields
.field private final activity:Landroid/app/Activity;

.field private pending:Ltt/xinjian/cn/GitHubAccess$Flow;

.field private final preferences:Landroid/content/SharedPreferences;

.field private final settings:Landroid/content/SharedPreferences;


# direct methods
.method constructor <init>(Landroid/app/Activity;)V
    .locals 2

    .line 60
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 61
    iput-object p1, p0, Ltt/xinjian/cn/GitHubAccess;->activity:Landroid/app/Activity;

    .line 62
    const-string v0, "xj_github_v1"

    const/4 v1, 0x0

    invoke-virtual {p1, v0, v1}, Landroid/app/Activity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    iput-object v0, p0, Ltt/xinjian/cn/GitHubAccess;->settings:Landroid/content/SharedPreferences;

    .line 63
    const-string v0, "xj_github_preferences"

    invoke-virtual {p1, v0, v1}, Landroid/app/Activity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object p1

    iput-object p1, p0, Ltt/xinjian/cn/GitHubAccess;->preferences:Landroid/content/SharedPreferences;

    .line 64
    return-void
.end method

.method private account()Ljava/lang/Object;
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 83
    invoke-virtual {p0}, Ltt/xinjian/cn/GitHubAccess;->token()Ljava/lang/String;

    move-result-object v0

    .line 84
    new-instance v1, Lorg/json/JSONObject;

    invoke-direct {v1}, Lorg/json/JSONObject;-><init>()V

    if-eqz v0, :cond_0

    const/4 v2, 0x1

    goto :goto_0

    :cond_0
    const/4 v2, 0x0

    :goto_0
    const-string v3, "signedIn"

    invoke-virtual {v1, v3, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v1

    const-string v2, "clientId"

    invoke-direct {p0}, Ltt/xinjian/cn/GitHubAccess;->clientId()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v1, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    .line 85
    if-nez v0, :cond_1

    return-object v1

    .line 86
    :cond_1
    const-string v0, "/user"

    invoke-direct {p0, v0}, Ltt/xinjian/cn/GitHubAccess;->api(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Lorg/json/JSONObject;

    .line 87
    const-string v2, "avatar_url"

    invoke-virtual {v0, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    .line 88
    const-string v3, "login"

    invoke-virtual {v0, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v1, v3, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    const-string v1, "https://avatars\\.githubusercontent\\.com/[^\\s]{1,160}"

    invoke-virtual {v2, v1}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_2

    goto :goto_1

    :cond_2
    const-string v2, ""

    :goto_1
    const-string v1, "avatar"

    invoke-virtual {v0, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    .line 89
    const-string v1, "permissions"

    const-string v2, "\u6309 GitHub App \u5b89\u88c5\u6240\u9009\u4ed3\u5e93\u53ca\u5176\u6743\u9650"

    invoke-virtual {v0, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    .line 88
    return-object v0
.end method

.method private api(Ljava/lang/String;)Ljava/lang/Object;
    .locals 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 281
    const-string v0, "https://api.github.com"

    invoke-virtual {p0}, Ltt/xinjian/cn/GitHubAccess;->token()Ljava/lang/String;

    move-result-object v1

    .line 282
    if-eqz v1, :cond_2

    .line 283
    const/4 v2, 0x0

    :try_start_0
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-static {v3, v2, v1}, Ltt/xinjian/cn/GitHubAccess;->http(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p1
    :try_end_0
    .catch Ltt/xinjian/cn/GitHubAccess$HttpError; {:try_start_0 .. :try_end_0} :catch_0

    return-object p1

    .line 284
    :catch_0
    move-exception v1

    .line 285
    iget v3, v1, Ltt/xinjian/cn/GitHubAccess$HttpError;->status:I

    const/16 v4, 0x191

    if-ne v3, v4, :cond_1

    .line 286
    :try_start_1
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const/4 v0, 0x1

    invoke-direct {p0, v0}, Ltt/xinjian/cn/GitHubAccess;->token(Z)Ljava/lang/String;

    move-result-object v0

    invoke-static {p1, v2, v0}, Ltt/xinjian/cn/GitHubAccess;->http(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p1
    :try_end_1
    .catch Ltt/xinjian/cn/GitHubAccess$HttpError; {:try_start_1 .. :try_end_1} :catch_1

    return-object p1

    .line 287
    :catch_1
    move-exception p1

    .line 288
    iget v0, p1, Ltt/xinjian/cn/GitHubAccess$HttpError;->status:I

    if-eq v0, v4, :cond_0

    throw p1

    .line 289
    :cond_0
    invoke-direct {p0}, Ltt/xinjian/cn/GitHubAccess;->logout()Z

    .line 290
    new-instance p1, Ljava/io/IOException;

    const-string v0, "GitHub \u5df2\u64a4\u9500\u6388\u6743\uff0c\u8bf7\u91cd\u65b0\u767b\u5f55\u3002"

    invoke-direct {p1, v0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 285
    :cond_1
    throw v1

    .line 282
    :cond_2
    new-instance p1, Ljava/io/IOException;

    const-string v0, "\u8bf7\u5148\u6388\u6743 GitHub\u3002"

    invoke-direct {p1, v0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private begin(Ljava/lang/String;)Ljava/lang/Object;
    .locals 10
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 111
    invoke-virtual {p1}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p1

    .line 112
    invoke-virtual {p1}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_0

    invoke-direct {p0}, Ltt/xinjian/cn/GitHubAccess;->clientId()Ljava/lang/String;

    move-result-object p1

    .line 113
    :cond_0
    const-string v0, "[A-Za-z0-9_-]{12,100}"

    invoke-virtual {p1, v0}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_3

    .line 114
    const-string v0, "https://github.com/login/device/code"

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "client_id="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-static {p1}, Ltt/xinjian/cn/GitHubAccess;->form(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    const/4 v2, 0x0

    invoke-static {v0, v1, v2}, Ltt/xinjian/cn/GitHubAccess;->http(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Lorg/json/JSONObject;

    .line 115
    const-string v1, "device_code"

    invoke-virtual {v0, v1}, Lorg/json/JSONObject;->has(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_2

    const-string v1, "user_code"

    invoke-virtual {v0, v1}, Lorg/json/JSONObject;->has(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_2

    .line 116
    const-string v1, "user_code"

    invoke-virtual {v0, v1}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    const-string v1, "device_code"

    invoke-virtual {v0, v1}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    .line 117
    const-string v1, "[A-Z0-9-]{4,20}"

    invoke-virtual {v7, v1}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_1

    const-string v1, "[A-Za-z0-9_-]{12,256}"

    invoke-virtual {v2, v1}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_1

    .line 120
    const-string v1, "expires_in"

    const/16 v3, 0x384

    invoke-virtual {v0, v1, v3}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I

    move-result v1

    const/16 v3, 0x708

    invoke-static {v3, v1}, Ljava/lang/Math;->min(II)I

    move-result v1

    const/4 v3, 0x1

    invoke-static {v3, v1}, Ljava/lang/Math;->max(II)I

    move-result v8

    .line 121
    new-instance v9, Ltt/xinjian/cn/GitHubAccess$Flow;

    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v3

    const-string v1, "interval"

    .line 122
    const/4 v5, 0x5

    invoke-virtual {v0, v1, v5}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I

    move-result v0

    const/16 v1, 0x78

    invoke-static {v1, v0}, Ljava/lang/Math;->min(II)I

    move-result v0

    invoke-static {v5, v0}, Ljava/lang/Math;->max(II)I

    move-result v6

    move-object v0, v9

    move-object v1, p1

    move v5, v8

    invoke-direct/range {v0 .. v6}, Ltt/xinjian/cn/GitHubAccess$Flow;-><init>(Ljava/lang/String;Ljava/lang/String;JII)V

    .line 123
    monitor-enter p0

    :try_start_0
    iput-object v9, p0, Ltt/xinjian/cn/GitHubAccess;->pending:Ltt/xinjian/cn/GitHubAccess$Flow;

    monitor-exit p0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 124
    iget-object v0, p0, Ltt/xinjian/cn/GitHubAccess;->preferences:Landroid/content/SharedPreferences;

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    const-string v1, "clientId"

    invoke-interface {v0, v1, p1}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object p1

    invoke-interface {p1}, Landroid/content/SharedPreferences$Editor;->apply()V

    .line 125
    new-instance p1, Lorg/json/JSONObject;

    invoke-direct {p1}, Lorg/json/JSONObject;-><init>()V

    const-string v0, "flow"

    iget-object v1, v9, Ltt/xinjian/cn/GitHubAccess$Flow;->id:Ljava/lang/String;

    invoke-virtual {p1, v0, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p1

    const-string v0, "code"

    invoke-virtual {p1, v0, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p1

    const-string v0, "url"

    const-string v1, "https://github.com/login/device"

    invoke-virtual {p1, v0, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p1

    const-string v0, "interval"

    iget-wide v1, v9, Ltt/xinjian/cn/GitHubAccess$Flow;->interval:J

    .line 126
    invoke-virtual {p1, v0, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object p1

    const-string v0, "remaining"

    int-to-long v1, v8

    const-wide/16 v3, 0x3e8

    mul-long v1, v1, v3

    invoke-virtual {p1, v0, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object p1

    .line 125
    return-object p1

    .line 123
    :catchall_0
    move-exception p1

    :try_start_1
    monitor-exit p0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw p1

    .line 118
    :cond_1
    new-instance p1, Ljava/io/IOException;

    const-string v0, "GitHub \u8fd4\u56de\u7684\u6388\u6743\u7801\u65e0\u6548\u3002"

    invoke-direct {p1, v0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 115
    :cond_2
    new-instance p1, Ljava/io/IOException;

    const-string v0, "\u6388\u6743\u521d\u59cb\u5316\u5931\u8d25\uff0c\u8bf7\u68c0\u67e5\u5e94\u7528\u662f\u5426\u542f\u7528 Device Flow\u3002"

    invoke-direct {p1, v0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 113
    :cond_3
    new-instance p1, Ljava/io/IOException;

    const-string v0, "\u8bf7\u586b\u5199\u8d1f\u8d23\u4eba\u63d0\u4f9b\u7684 GitHub App Client ID\u3002"

    invoke-direct {p1, v0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private clientId()Ljava/lang/String;
    .locals 7

    .line 93
    iget-object v0, p0, Ltt/xinjian/cn/GitHubAccess;->preferences:Landroid/content/SharedPreferences;

    const-string v1, "clientId"

    const-string v2, ""

    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 94
    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v1

    if-nez v1, :cond_0

    return-object v0

    .line 95
    :cond_0
    :try_start_0
    iget-object v0, p0, Ltt/xinjian/cn/GitHubAccess;->activity:Landroid/app/Activity;

    invoke-virtual {v0}, Landroid/app/Activity;->getAssets()Landroid/content/res/AssetManager;

    move-result-object v0

    const-string v1, "xj-github-client-id.txt"

    invoke-virtual {v0, v1}, Landroid/content/res/AssetManager;->open(Ljava/lang/String;)Ljava/io/InputStream;

    move-result-object v0
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_0

    .line 96
    const/16 v1, 0x81

    :try_start_1
    new-array v3, v1, [B

    .line 97
    new-instance v4, Ljava/io/DataInputStream;

    invoke-direct {v4, v0}, Ljava/io/DataInputStream;-><init>(Ljava/io/InputStream;)V

    invoke-virtual {v4, v3}, Ljava/io/DataInputStream;->read([B)I

    move-result v4

    .line 98
    if-lez v4, :cond_4

    if-ge v4, v1, :cond_4

    invoke-virtual {v0}, Ljava/io/InputStream;->read()I

    move-result v1

    const/4 v5, -0x1

    if-eq v1, v5, :cond_1

    goto :goto_1

    .line 99
    :cond_1
    new-instance v1, Ljava/lang/String;

    sget-object v5, Ljava/nio/charset/StandardCharsets;->US_ASCII:Ljava/nio/charset/Charset;

    const/4 v6, 0x0

    invoke-direct {v1, v3, v6, v4, v5}, Ljava/lang/String;-><init>([BIILjava/nio/charset/Charset;)V

    invoke-virtual {v1}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v1

    .line 100
    const-string v3, "[A-Za-z0-9_-]{12,100}"

    invoke-virtual {v1, v3}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v3
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    if-eqz v3, :cond_2

    goto :goto_0

    :cond_2
    move-object v1, v2

    .line 101
    :goto_0
    if-eqz v0, :cond_3

    :try_start_2
    invoke-virtual {v0}, Ljava/io/InputStream;->close()V

    .line 100
    :cond_3
    return-object v1

    .line 101
    :cond_4
    :goto_1
    if-eqz v0, :cond_5

    invoke-virtual {v0}, Ljava/io/InputStream;->close()V
    :try_end_2
    .catch Ljava/io/IOException; {:try_start_2 .. :try_end_2} :catch_0

    .line 98
    :cond_5
    return-object v2

    .line 95
    :catchall_0
    move-exception v1

    if-eqz v0, :cond_6

    :try_start_3
    invoke-virtual {v0}, Ljava/io/InputStream;->close()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_1

    goto :goto_2

    :catchall_1
    move-exception v0

    :try_start_4
    invoke-virtual {v1, v0}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_6
    :goto_2
    throw v1
    :try_end_4
    .catch Ljava/io/IOException; {:try_start_4 .. :try_end_4} :catch_0

    .line 101
    :catch_0
    move-exception v0

    return-object v2
.end method

.method private static form(Ljava/lang/String;)Ljava/lang/String;
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 367
    const-string v0, "UTF-8"

    invoke-static {p0, v0}, Ljava/net/URLEncoder;->encode(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private static http(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/Object;
    .locals 6
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 370
    const-string v0, "https://api.github.com/"

    new-instance v1, Ljava/net/URL;

    invoke-direct {v1, p0}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    invoke-virtual {v1}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;

    move-result-object v1

    check-cast v1, Ljavax/net/ssl/HttpsURLConnection;

    .line 372
    const/4 v2, 0x0

    :try_start_0
    invoke-virtual {v1, v2}, Ljavax/net/ssl/HttpsURLConnection;->setInstanceFollowRedirects(Z)V

    .line 373
    const/16 v3, 0x2ee0

    invoke-virtual {v1, v3}, Ljavax/net/ssl/HttpsURLConnection;->setConnectTimeout(I)V

    .line 374
    const/16 v3, 0x4650

    invoke-virtual {v1, v3}, Ljavax/net/ssl/HttpsURLConnection;->setReadTimeout(I)V

    .line 375
    const-string v3, "User-Agent"

    const-string v4, "XinJian-Android"

    invoke-virtual {v1, v3, v4}, Ljavax/net/ssl/HttpsURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 376
    const-string v3, "Accept"

    const-string v4, "application/json"

    invoke-virtual {v1, v3, v4}, Ljavax/net/ssl/HttpsURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 377
    invoke-virtual {p0, v0}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v3

    if-eqz v3, :cond_0

    const-string v3, "X-GitHub-Api-Version"

    const-string v4, "2022-11-28"

    invoke-virtual {v1, v3, v4}, Ljavax/net/ssl/HttpsURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 378
    :cond_0
    if-eqz p2, :cond_1

    invoke-virtual {p0, v0}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result p0

    if-eqz p0, :cond_1

    const-string p0, "Authorization"

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "Bearer "

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-virtual {v1, p0, p2}, Ljavax/net/ssl/HttpsURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 379
    :cond_1
    if-eqz p1, :cond_3

    .line 380
    const-string p0, "POST"

    invoke-virtual {v1, p0}, Ljavax/net/ssl/HttpsURLConnection;->setRequestMethod(Ljava/lang/String;)V

    .line 381
    const/4 p0, 0x1

    invoke-virtual {v1, p0}, Ljavax/net/ssl/HttpsURLConnection;->setDoOutput(Z)V

    .line 382
    sget-object p0, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {p1, p0}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p0

    .line 383
    array-length p1, p0

    invoke-virtual {v1, p1}, Ljavax/net/ssl/HttpsURLConnection;->setFixedLengthStreamingMode(I)V

    .line 384
    const-string p1, "Content-Type"

    const-string p2, "application/x-www-form-urlencoded"

    invoke-virtual {v1, p1, p2}, Ljavax/net/ssl/HttpsURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    .line 385
    invoke-virtual {v1}, Ljavax/net/ssl/HttpsURLConnection;->getOutputStream()Ljava/io/OutputStream;

    move-result-object p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_6

    :try_start_1
    invoke-virtual {p1, p0}, Ljava/io/OutputStream;->write([B)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    if-eqz p1, :cond_3

    :try_start_2
    invoke-virtual {p1}, Ljava/io/OutputStream;->close()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_6

    goto :goto_1

    :catchall_0
    move-exception p0

    if-eqz p1, :cond_2

    :try_start_3
    invoke-virtual {p1}, Ljava/io/OutputStream;->close()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_1

    goto :goto_0

    :catchall_1
    move-exception p1

    :try_start_4
    invoke-virtual {p0, p1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_2
    :goto_0
    throw p0

    .line 387
    :cond_3
    :goto_1
    invoke-virtual {v1}, Ljavax/net/ssl/HttpsURLConnection;->getResponseCode()I

    move-result p0

    .line 388
    const/16 p1, 0xc8

    if-lt p0, p1, :cond_a

    const/16 p1, 0x12c

    if-lt p0, p1, :cond_4

    goto :goto_6

    .line 400
    :cond_4
    invoke-virtual {v1}, Ljavax/net/ssl/HttpsURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object p0
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_6

    :try_start_5
    new-instance p1, Ljava/io/ByteArrayOutputStream;

    invoke-direct {p1}, Ljava/io/ByteArrayOutputStream;-><init>()V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_4

    .line 401
    const/16 p2, 0x2000

    :try_start_6
    new-array p2, p2, [B

    .line 403
    :goto_2
    invoke-virtual {p0, p2}, Ljava/io/InputStream;->read([B)I

    move-result v0

    if-lez v0, :cond_6

    .line 404
    invoke-virtual {p1}, Ljava/io/ByteArrayOutputStream;->size()I

    move-result v3

    add-int/2addr v3, v0

    const/high16 v4, 0x100000

    if-gt v3, v4, :cond_5

    .line 405
    invoke-virtual {p1, p2, v2, v0}, Ljava/io/ByteArrayOutputStream;->write([BII)V

    goto :goto_2

    .line 404
    :cond_5
    new-instance p2, Ljava/io/IOException;

    const-string v0, "GitHub \u54cd\u5e94\u8fc7\u5927\u3002"

    invoke-direct {p2, v0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p2

    .line 407
    :cond_6
    const-string p2, "UTF-8"

    invoke-virtual {p1, p2}, Ljava/io/ByteArrayOutputStream;->toString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p2

    .line 408
    const-string v0, "["

    invoke-virtual {p2, v0}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_7

    new-instance v0, Lorg/json/JSONArray;

    invoke-direct {v0, p2}, Lorg/json/JSONArray;-><init>(Ljava/lang/String;)V

    goto :goto_3

    :cond_7
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0, p2}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_2

    .line 409
    :goto_3
    :try_start_7
    invoke-virtual {p1}, Ljava/io/ByteArrayOutputStream;->close()V
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_4

    if-eqz p0, :cond_8

    :try_start_8
    invoke-virtual {p0}, Ljava/io/InputStream;->close()V
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_6

    .line 410
    :cond_8
    invoke-virtual {v1}, Ljavax/net/ssl/HttpsURLConnection;->disconnect()V

    .line 408
    return-object v0

    .line 400
    :catchall_2
    move-exception p2

    :try_start_9
    invoke-virtual {p1}, Ljava/io/ByteArrayOutputStream;->close()V
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_3

    goto :goto_4

    :catchall_3
    move-exception p1

    :try_start_a
    invoke-virtual {p2, p1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_4
    throw p2
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_4

    :catchall_4
    move-exception p1

    if-eqz p0, :cond_9

    :try_start_b
    invoke-virtual {p0}, Ljava/io/InputStream;->close()V
    :try_end_b
    .catchall {:try_start_b .. :try_end_b} :catchall_5

    goto :goto_5

    :catchall_5
    move-exception p0

    :try_start_c
    invoke-virtual {p1, p0}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_9
    :goto_5
    throw p1
    :try_end_c
    .catchall {:try_start_c .. :try_end_c} :catchall_6

    .line 389
    :cond_a
    :goto_6
    nop

    .line 390
    :try_start_d
    const-string p1, "Retry-After"

    invoke-virtual {v1, p1}, Ljavax/net/ssl/HttpsURLConnection;->getHeaderField(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    invoke-static {p1}, Ljava/lang/Long;->parseLong(Ljava/lang/String;)J

    move-result-wide p1

    const-wide/16 v2, 0x258

    invoke-static {v2, v3, p1, p2}, Ljava/lang/Math;->min(JJ)J

    move-result-wide p1
    :try_end_d
    .catch Ljava/lang/NumberFormatException; {:try_start_d .. :try_end_d} :catch_0
    .catchall {:try_start_d .. :try_end_d} :catchall_6

    const-wide/16 v2, 0x3e8

    mul-long p1, p1, v2

    .line 391
    goto :goto_7

    :catch_0
    move-exception p1

    const-wide/16 p1, -0x1

    .line 392
    :goto_7
    const/16 v0, 0x1ad

    const-wide/16 v2, 0x0

    if-eq p0, v0, :cond_f

    const/16 v0, 0x193

    if-ne p0, v0, :cond_b

    cmp-long v4, p1, v2

    if-gtz v4, :cond_f

    :try_start_e
    const-string v4, "0"

    const-string v5, "X-RateLimit-Remaining"

    invoke-virtual {v1, v5}, Ljavax/net/ssl/HttpsURLConnection;->getHeaderField(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v4, v5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v4

    if-eqz v4, :cond_b

    goto :goto_8

    .line 395
    :cond_b
    const/16 p1, 0x191

    if-eq p0, p1, :cond_e

    .line 396
    if-eq p0, v0, :cond_d

    .line 397
    const/16 p1, 0x194

    if-ne p0, p1, :cond_c

    new-instance p1, Ltt/xinjian/cn/GitHubAccess$HttpError;

    const-string p2, "\u4ed3\u5e93\u3001\u6587\u4ef6\u6216\u5b89\u88c5\u8303\u56f4\u4e0d\u53ef\u8bbf\u95ee\u3002"

    invoke-direct {p1, p0, p2, v2, v3}, Ltt/xinjian/cn/GitHubAccess$HttpError;-><init>(ILjava/lang/String;J)V

    throw p1

    .line 398
    :cond_c
    new-instance p1, Ltt/xinjian/cn/GitHubAccess$HttpError;

    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v0, "GitHub \u8bf7\u6c42\u5931\u8d25\uff08HTTP "

    invoke-virtual {p2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2, p0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p2

    const-string v0, "\uff09\u3002"

    invoke-virtual {p2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-direct {p1, p0, p2, v2, v3}, Ltt/xinjian/cn/GitHubAccess$HttpError;-><init>(ILjava/lang/String;J)V

    throw p1

    .line 396
    :cond_d
    new-instance p1, Ltt/xinjian/cn/GitHubAccess$HttpError;

    const-string p2, "GitHub \u62d2\u7edd\u8bbf\u95ee\uff0c\u8bf7\u6838\u5bf9 App \u548c\u4ed3\u5e93\u6743\u9650\u3002"

    invoke-direct {p1, p0, p2, v2, v3}, Ltt/xinjian/cn/GitHubAccess$HttpError;-><init>(ILjava/lang/String;J)V

    throw p1

    .line 395
    :cond_e
    new-instance p1, Ltt/xinjian/cn/GitHubAccess$HttpError;

    const-string p2, "GitHub \u6388\u6743\u65e0\u6548\uff0c\u8bf7\u91cd\u65b0\u767b\u5f55\u3002"

    invoke-direct {p1, p0, p2, v2, v3}, Ltt/xinjian/cn/GitHubAccess$HttpError;-><init>(ILjava/lang/String;J)V

    throw p1

    .line 393
    :cond_f
    :goto_8
    new-instance v0, Ltt/xinjian/cn/GitHubAccess$HttpError;

    const-string v4, "GitHub \u8bf7\u6c42\u8fbe\u5230\u9650\u6d41\uff0c\u7a0d\u540e\u91cd\u8bd5\u3002"

    cmp-long v5, p1, v2

    if-lez v5, :cond_10

    goto :goto_9

    :cond_10
    const-wide/32 p1, 0xea60

    :goto_9
    invoke-direct {v0, p0, v4, p1, p2}, Ltt/xinjian/cn/GitHubAccess$HttpError;-><init>(ILjava/lang/String;J)V

    throw v0
    :try_end_e
    .catchall {:try_start_e .. :try_end_e} :catchall_6

    .line 410
    :catchall_6
    move-exception p0

    invoke-virtual {v1}, Ljavax/net/ssl/HttpsURLConnection;->disconnect()V

    throw p0
.end method

.method private installations(Lorg/json/JSONObject;)Ljava/lang/Object;
    .locals 14
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 298
    invoke-static {p1}, Ltt/xinjian/cn/GitHubAccess;->page(Lorg/json/JSONObject;)I

    move-result p1

    .line 299
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "/user/installations?per_page=20&page="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {p0, v0}, Ltt/xinjian/cn/GitHubAccess;->api(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Lorg/json/JSONObject;

    .line 300
    const-string v1, "installations"

    invoke-virtual {v0, v1}, Lorg/json/JSONObject;->getJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v2

    new-instance v3, Lorg/json/JSONArray;

    invoke-direct {v3}, Lorg/json/JSONArray;-><init>()V

    .line 301
    const/4 v4, 0x0

    const/4 v5, 0x0

    :goto_0
    invoke-virtual {v2}, Lorg/json/JSONArray;->length()I

    move-result v6

    if-ge v5, v6, :cond_3

    .line 302
    invoke-virtual {v2, v5}, Lorg/json/JSONArray;->getJSONObject(I)Lorg/json/JSONObject;

    move-result-object v6

    const-string v7, "account"

    invoke-virtual {v6, v7}, Lorg/json/JSONObject;->optJSONObject(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v7

    const-string v8, "permissions"

    invoke-virtual {v6, v8}, Lorg/json/JSONObject;->optJSONObject(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v8

    .line 303
    const-string v9, "id"

    invoke-virtual {v6, v9}, Lorg/json/JSONObject;->optLong(Ljava/lang/String;)J

    move-result-wide v10

    .line 304
    const-wide/16 v12, 0x0

    cmp-long v6, v10, v12

    if-lez v6, :cond_2

    if-nez v7, :cond_0

    goto :goto_2

    .line 305
    :cond_0
    new-instance v6, Lorg/json/JSONObject;

    invoke-direct {v6}, Lorg/json/JSONObject;-><init>()V

    invoke-static {v10, v11}, Ljava/lang/Long;->toString(J)Ljava/lang/String;

    move-result-object v10

    invoke-virtual {v6, v9, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v6

    const-string v9, "login"

    invoke-virtual {v7, v9}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    const-string v9, "owner"

    invoke-virtual {v6, v9, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v6

    .line 306
    const-string v7, "contents"

    if-nez v8, :cond_1

    const-string v8, ""

    goto :goto_1

    :cond_1
    invoke-virtual {v8, v7}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v8

    :goto_1
    invoke-virtual {v6, v7, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v6

    .line 305
    invoke-virtual {v3, v6}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;

    .line 301
    :cond_2
    :goto_2
    add-int/lit8 v5, v5, 0x1

    goto :goto_0

    .line 308
    :cond_3
    new-instance v2, Lorg/json/JSONObject;

    invoke-direct {v2}, Lorg/json/JSONObject;-><init>()V

    invoke-virtual {v2, v1, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const/16 v2, 0x32

    if-ge p1, v2, :cond_4

    mul-int/lit8 p1, p1, 0x14

    const-string v2, "total_count"

    invoke-virtual {v0, v2}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;)I

    move-result v0

    if-ge p1, v0, :cond_4

    const/4 v4, 0x1

    :cond_4
    const-string p1, "more"

    invoke-virtual {v1, p1, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object p1

    return-object p1
.end method

.method private static key(Z)Ljavax/crypto/SecretKey;
    .locals 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 261
    const-string v0, "AndroidKeyStore"

    invoke-static {v0}, Ljava/security/KeyStore;->getInstance(Ljava/lang/String;)Ljava/security/KeyStore;

    move-result-object v1

    .line 262
    const/4 v2, 0x0

    invoke-virtual {v1, v2}, Ljava/security/KeyStore;->load(Ljava/security/KeyStore$LoadStoreParameter;)V

    .line 263
    const-string v3, "xinjian-github-device"

    invoke-virtual {v1, v3}, Ljava/security/KeyStore;->containsAlias(Ljava/lang/String;)Z

    move-result v4

    if-eqz v4, :cond_0

    invoke-virtual {v1, v3, v2}, Ljava/security/KeyStore;->getKey(Ljava/lang/String;[C)Ljava/security/Key;

    move-result-object p0

    check-cast p0, Ljavax/crypto/SecretKey;

    return-object p0

    .line 264
    :cond_0
    if-eqz p0, :cond_1

    .line 265
    const-string p0, "AES"

    invoke-static {p0, v0}, Ljavax/crypto/KeyGenerator;->getInstance(Ljava/lang/String;Ljava/lang/String;)Ljavax/crypto/KeyGenerator;

    move-result-object p0

    .line 266
    new-instance v0, Landroid/security/keystore/KeyGenParameterSpec$Builder;

    const/4 v1, 0x3

    invoke-direct {v0, v3, v1}, Landroid/security/keystore/KeyGenParameterSpec$Builder;-><init>(Ljava/lang/String;I)V

    const-string v1, "GCM"

    filled-new-array {v1}, [Ljava/lang/String;

    move-result-object v1

    .line 267
    invoke-virtual {v0, v1}, Landroid/security/keystore/KeyGenParameterSpec$Builder;->setBlockModes([Ljava/lang/String;)Landroid/security/keystore/KeyGenParameterSpec$Builder;

    move-result-object v0

    const-string v1, "NoPadding"

    filled-new-array {v1}, [Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Landroid/security/keystore/KeyGenParameterSpec$Builder;->setEncryptionPaddings([Ljava/lang/String;)Landroid/security/keystore/KeyGenParameterSpec$Builder;

    move-result-object v0

    invoke-virtual {v0}, Landroid/security/keystore/KeyGenParameterSpec$Builder;->build()Landroid/security/keystore/KeyGenParameterSpec;

    move-result-object v0

    .line 266
    invoke-virtual {p0, v0}, Ljavax/crypto/KeyGenerator;->init(Ljava/security/spec/AlgorithmParameterSpec;)V

    .line 268
    invoke-virtual {p0}, Ljavax/crypto/KeyGenerator;->generateKey()Ljavax/crypto/SecretKey;

    move-result-object p0

    return-object p0

    .line 264
    :cond_1
    new-instance p0, Ljava/io/IOException;

    const-string v0, "\u6388\u6743\u5bc6\u94a5\u4e0d\u53ef\u7528\u3002"

    invoke-direct {p0, v0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method private declared-synchronized logout()Z
    .locals 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    monitor-enter p0

    .line 272
    const/4 v0, 0x0

    :try_start_0
    iput-object v0, p0, Ltt/xinjian/cn/GitHubAccess;->pending:Ltt/xinjian/cn/GitHubAccess$Flow;

    .line 273
    iget-object v1, p0, Ltt/xinjian/cn/GitHubAccess;->settings:Landroid/content/SharedPreferences;

    invoke-interface {v1}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v1

    invoke-interface {v1}, Landroid/content/SharedPreferences$Editor;->clear()Landroid/content/SharedPreferences$Editor;

    move-result-object v1

    invoke-interface {v1}, Landroid/content/SharedPreferences$Editor;->commit()Z

    move-result v1

    if-eqz v1, :cond_0

    .line 274
    const-string v1, "AndroidKeyStore"

    invoke-static {v1}, Ljava/security/KeyStore;->getInstance(Ljava/lang/String;)Ljava/security/KeyStore;

    move-result-object v1

    .line 275
    invoke-virtual {v1, v0}, Ljava/security/KeyStore;->load(Ljava/security/KeyStore$LoadStoreParameter;)V

    .line 276
    const-string v0, "xinjian-github-device"

    invoke-virtual {v1, v0}, Ljava/security/KeyStore;->deleteEntry(Ljava/lang/String;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 277
    monitor-exit p0

    const/4 v0, 0x1

    return v0

    .line 273
    :cond_0
    :try_start_1
    new-instance v0, Ljava/io/IOException;

    const-string v1, "\u65e0\u6cd5\u6e05\u9664\u672c\u673a\u6388\u6743\u3002"

    invoke-direct {v0, v1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 271
    :catchall_0
    move-exception v0

    monitor-exit p0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw v0
.end method

.method private static page(Lorg/json/JSONObject;)I
    .locals 2

    .line 295
    const-string v0, "page"

    const/4 v1, 0x1

    invoke-virtual {p0, v0, v1}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I

    move-result p0

    const/16 v0, 0x32

    invoke-static {v0, p0}, Ljava/lang/Math;->min(II)I

    move-result p0

    invoke-static {v1, p0}, Ljava/lang/Math;->max(II)I

    move-result p0

    return p0
.end method

.method private persist(Lorg/json/JSONObject;)V
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 251
    const-string v0, "AES/GCM/NoPadding"

    invoke-static {v0}, Ljavax/crypto/Cipher;->getInstance(Ljava/lang/String;)Ljavax/crypto/Cipher;

    move-result-object v0

    .line 252
    const/4 v1, 0x1

    invoke-static {v1}, Ltt/xinjian/cn/GitHubAccess;->key(Z)Ljavax/crypto/SecretKey;

    move-result-object v2

    invoke-virtual {v0, v1, v2}, Ljavax/crypto/Cipher;->init(ILjava/security/Key;)V

    .line 253
    invoke-virtual {p1}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p1

    sget-object v1, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {p1, v1}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p1

    invoke-virtual {v0, p1}, Ljavax/crypto/Cipher;->doFinal([B)[B

    move-result-object p1

    .line 254
    iget-object v1, p0, Ltt/xinjian/cn/GitHubAccess;->settings:Landroid/content/SharedPreferences;

    invoke-interface {v1}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v1

    invoke-virtual {v0}, Ljavax/crypto/Cipher;->getIV()[B

    move-result-object v0

    const/4 v2, 0x2

    invoke-static {v0, v2}, Landroid/util/Base64;->encodeToString([BI)Ljava/lang/String;

    move-result-object v0

    const-string v3, "iv"

    invoke-interface {v1, v3, v0}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    .line 255
    invoke-static {p1, v2}, Landroid/util/Base64;->encodeToString([BI)Ljava/lang/String;

    move-result-object p1

    const-string v1, "ciphertext"

    invoke-interface {v0, v1, p1}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object p1

    invoke-interface {p1}, Landroid/content/SharedPreferences$Editor;->commit()Z

    move-result p1

    if-eqz p1, :cond_0

    .line 258
    return-void

    .line 256
    :cond_0
    new-instance p1, Ljava/io/IOException;

    const-string v0, "\u65e0\u6cd5\u4fdd\u5b58\u672c\u673a\u6388\u6743\u3002"

    invoke-direct {p1, v0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private poll(Ljava/lang/String;)Ljava/lang/Object;
    .locals 9
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 131
    monitor-enter p0

    .line 132
    :try_start_0
    iget-object v1, p0, Ltt/xinjian/cn/GitHubAccess;->pending:Ltt/xinjian/cn/GitHubAccess$Flow;

    .line 133
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v2

    .line 134
    if-eqz v1, :cond_a

    iget-object v0, v1, Ltt/xinjian/cn/GitHubAccess$Flow;->id:Ljava/lang/String;

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_0

    goto/16 :goto_4

    .line 135
    :cond_0
    iget-wide v4, v1, Ltt/xinjian/cn/GitHubAccess$Flow;->expires:J

    const/4 v0, 0x0

    cmp-long v6, v2, v4

    if-ltz v6, :cond_1

    iput-object v0, p0, Ltt/xinjian/cn/GitHubAccess;->pending:Ltt/xinjian/cn/GitHubAccess$Flow;

    const-string p1, "expired"

    const-string v0, "\u6388\u6743\u7801\u5df2\u8fc7\u671f\uff0c\u8bf7\u91cd\u65b0\u83b7\u53d6\u3002"

    invoke-static {p1, v0}, Ltt/xinjian/cn/GitHubAccess;->terminal(Ljava/lang/String;Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object p1

    monitor-exit p0

    return-object p1

    .line 136
    :cond_1
    iget-wide v4, v1, Ltt/xinjian/cn/GitHubAccess$Flow;->nextPoll:J

    cmp-long v6, v2, v4

    if-gez v6, :cond_2

    const-string p1, "waiting"

    const-string v4, "\u7b49\u5f85\u5728 GitHub \u786e\u8ba4\u6388\u6743\u3002"

    iget-wide v5, v1, Ltt/xinjian/cn/GitHubAccess$Flow;->nextPoll:J

    sub-long/2addr v5, v2

    move-object v0, p0

    move-object v2, p1

    move-object v3, v4

    move-wide v4, v5

    invoke-direct/range {v0 .. v5}, Ltt/xinjian/cn/GitHubAccess;->waiting(Ltt/xinjian/cn/GitHubAccess$Flow;Ljava/lang/String;Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object p1

    monitor-exit p0

    return-object p1

    .line 137
    :cond_2
    monitor-exit p0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_1

    .line 140
    :try_start_1
    const-string v2, "https://github.com/login/oauth/access_token"

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "client_id="

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    iget-object v4, v1, Ltt/xinjian/cn/GitHubAccess$Flow;->client:Ljava/lang/String;

    invoke-static {v4}, Ltt/xinjian/cn/GitHubAccess;->form(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, "&device_code="

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    iget-object v4, v1, Ltt/xinjian/cn/GitHubAccess$Flow;->deviceCode:Ljava/lang/String;

    invoke-static {v4}, Ltt/xinjian/cn/GitHubAccess;->form(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, "&grant_type=urn%3Aietf%3Aparams%3Aoauth%3Agrant-type%3Adevice_code"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-static {v2, v3, v0}, Ltt/xinjian/cn/GitHubAccess;->http(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Lorg/json/JSONObject;
    :try_end_1
    .catch Ltt/xinjian/cn/GitHubAccess$HttpError; {:try_start_1 .. :try_end_1} :catch_3
    .catch Ljavax/net/ssl/SSLException; {:try_start_1 .. :try_end_1} :catch_2
    .catch Ljava/io/IOException; {:try_start_1 .. :try_end_1} :catch_1

    .line 154
    nop

    .line 155
    const-string v3, "error"

    invoke-virtual {v2, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/String;->hashCode()I

    move-result v4

    sparse-switch v4, :sswitch_data_0

    :cond_3
    goto :goto_0

    :sswitch_0
    const-string v4, "expired_token"

    invoke-virtual {v3, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_3

    const/4 v3, 0x2

    goto :goto_1

    :sswitch_1
    const-string v4, "slow_down"

    invoke-virtual {v3, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_3

    const/4 v3, 0x1

    goto :goto_1

    :sswitch_2
    const-string v4, "access_denied"

    invoke-virtual {v3, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_3

    const/4 v3, 0x3

    goto :goto_1

    :sswitch_3
    const-string v4, "authorization_pending"

    invoke-virtual {v3, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_3

    const/4 v3, 0x0

    goto :goto_1

    :goto_0
    const/4 v3, -0x1

    :goto_1
    packed-switch v3, :pswitch_data_0

    .line 163
    const-string v3, "access_token"

    invoke-virtual {v2, v3}, Lorg/json/JSONObject;->has(Ljava/lang/String;)Z

    move-result v3

    if-nez v3, :cond_4

    invoke-virtual {p0, p1}, Ltt/xinjian/cn/GitHubAccess;->cancel(Ljava/lang/String;)Z

    const-string p1, "failed"

    const-string v0, "GitHub \u672a\u5b8c\u6210\u6388\u6743\uff0c\u8bf7\u68c0\u67e5 App \u914d\u7f6e\u3002"

    invoke-static {p1, v0}, Ltt/xinjian/cn/GitHubAccess;->terminal(Ljava/lang/String;Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object p1

    return-object p1

    .line 161
    :pswitch_0
    invoke-virtual {p0, p1}, Ltt/xinjian/cn/GitHubAccess;->cancel(Ljava/lang/String;)Z

    const-string p1, "denied"

    const-string v0, "\u5df2\u5728 GitHub \u62d2\u7edd\u6388\u6743\u3002"

    invoke-static {p1, v0}, Ltt/xinjian/cn/GitHubAccess;->terminal(Ljava/lang/String;Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object p1

    return-object p1

    .line 160
    :pswitch_1
    invoke-virtual {p0, p1}, Ltt/xinjian/cn/GitHubAccess;->cancel(Ljava/lang/String;)Z

    const-string p1, "expired"

    const-string v0, "\u6388\u6743\u7801\u5df2\u8fc7\u671f\uff0c\u8bf7\u91cd\u65b0\u83b7\u53d6\u3002"

    invoke-static {p1, v0}, Ltt/xinjian/cn/GitHubAccess;->terminal(Ljava/lang/String;Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object p1

    return-object p1

    .line 158
    :pswitch_2
    iget-wide v3, v1, Ltt/xinjian/cn/GitHubAccess$Flow;->interval:J

    const-wide/16 v5, 0x1388

    add-long/2addr v3, v5

    const-string p1, "interval"

    invoke-virtual {v2, p1}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;)I

    move-result p1

    int-to-long v5, p1

    const-wide/16 v7, 0x3e8

    mul-long v5, v5, v7

    invoke-static {v3, v4, v5, v6}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v2

    iput-wide v2, v1, Ltt/xinjian/cn/GitHubAccess$Flow;->interval:J

    .line 159
    const-string v2, "limited"

    const-string v3, "GitHub \u8bf7\u6c42\u8fc7\u5feb\uff0c\u5df2\u5ef6\u957f\u68c0\u67e5\u95f4\u9694\u3002"

    iget-wide v4, v1, Ltt/xinjian/cn/GitHubAccess$Flow;->interval:J

    move-object v0, p0

    invoke-direct/range {v0 .. v5}, Ltt/xinjian/cn/GitHubAccess;->waiting(Ltt/xinjian/cn/GitHubAccess$Flow;Ljava/lang/String;Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object p1

    return-object p1

    .line 156
    :pswitch_3
    const-string v2, "waiting"

    const-string v3, "\u7b49\u5f85\u5728 GitHub \u786e\u8ba4\u6388\u6743\u3002"

    iget-wide v4, v1, Ltt/xinjian/cn/GitHubAccess$Flow;->interval:J

    move-object v0, p0

    invoke-direct/range {v0 .. v5}, Ltt/xinjian/cn/GitHubAccess;->waiting(Ltt/xinjian/cn/GitHubAccess$Flow;Ljava/lang/String;Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object p1

    return-object p1

    .line 164
    :cond_4
    monitor-enter p0

    .line 165
    :try_start_2
    iget-object p1, p0, Ltt/xinjian/cn/GitHubAccess;->pending:Ltt/xinjian/cn/GitHubAccess$Flow;

    if-eq p1, v1, :cond_5

    const-string p1, "cancelled"

    const-string v0, "\u6388\u6743\u5df2\u53d6\u6d88\u3002"

    invoke-static {p1, v0}, Ltt/xinjian/cn/GitHubAccess;->terminal(Ljava/lang/String;Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object p1

    monitor-exit p0

    return-object p1

    .line 166
    :cond_5
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v3

    iget-wide v5, v1, Ltt/xinjian/cn/GitHubAccess$Flow;->expires:J

    cmp-long p1, v3, v5

    if-ltz p1, :cond_6

    .line 167
    iput-object v0, p0, Ltt/xinjian/cn/GitHubAccess;->pending:Ltt/xinjian/cn/GitHubAccess$Flow;

    .line 168
    const-string p1, "expired"

    const-string v0, "\u6388\u6743\u7801\u5df2\u8fc7\u671f\uff0c\u8bf7\u91cd\u65b0\u83b7\u53d6\u3002"

    invoke-static {p1, v0}, Ltt/xinjian/cn/GitHubAccess;->terminal(Ljava/lang/String;Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object p1

    monitor-exit p0

    return-object p1

    .line 170
    :cond_6
    iget-object p1, v1, Ltt/xinjian/cn/GitHubAccess$Flow;->client:Ljava/lang/String;

    invoke-static {v2, p1}, Ltt/xinjian/cn/GitHubAccess;->tokenResponse(Lorg/json/JSONObject;Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object p1

    invoke-direct {p0, p1}, Ltt/xinjian/cn/GitHubAccess;->persist(Lorg/json/JSONObject;)V

    .line 171
    iput-object v0, p0, Ltt/xinjian/cn/GitHubAccess;->pending:Ltt/xinjian/cn/GitHubAccess$Flow;

    .line 172
    monitor-exit p0
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    .line 174
    :try_start_3
    const-string p1, "authorized"

    const-string v0, "\u6388\u6743\u5b8c\u6210\u3002"

    invoke-static {p1, v0}, Ltt/xinjian/cn/GitHubAccess;->terminal(Ljava/lang/String;Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object p1

    const-string v0, "account"

    invoke-direct {p0}, Ltt/xinjian/cn/GitHubAccess;->account()Ljava/lang/Object;

    move-result-object v1

    invoke-virtual {p1, v0, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p1
    :try_end_3
    .catch Ljava/io/IOException; {:try_start_3 .. :try_end_3} :catch_0

    return-object p1

    .line 175
    :catch_0
    move-exception p1

    const-string p1, "authorized"

    const-string v0, "\u6388\u6743\u5df2\u4fdd\u5b58\uff0c\u7a0d\u540e\u5237\u65b0\u8d26\u53f7\u4fe1\u606f\u3002"

    invoke-static {p1, v0}, Ltt/xinjian/cn/GitHubAccess;->terminal(Ljava/lang/String;Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object p1

    return-object p1

    .line 172
    :catchall_0
    move-exception p1

    :try_start_4
    monitor-exit p0
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_0

    throw p1

    .line 151
    :catch_1
    move-exception p1

    .line 152
    const-string v2, "network"

    instance-of p1, p1, Ljava/net/SocketTimeoutException;

    if-eqz p1, :cond_7

    .line 153
    const-string p1, "GitHub \u8fde\u63a5\u8d85\u65f6\uff0c\u7a0d\u540e\u91cd\u8bd5\u3002"

    goto :goto_2

    :cond_7
    const-string p1, "GitHub \u7f51\u7edc\u8fde\u63a5\u4e2d\u65ad\uff0c\u7a0d\u540e\u91cd\u8bd5\u3002"

    :goto_2
    move-object v3, p1

    iget-wide v4, v1, Ltt/xinjian/cn/GitHubAccess$Flow;->interval:J

    const-wide/16 v6, 0x2710

    invoke-static {v4, v5, v6, v7}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v4

    .line 152
    move-object v0, p0

    invoke-direct/range {v0 .. v5}, Ltt/xinjian/cn/GitHubAccess;->waiting(Ltt/xinjian/cn/GitHubAccess$Flow;Ljava/lang/String;Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object p1

    return-object p1

    .line 148
    :catch_2
    move-exception v0

    .line 149
    invoke-virtual {p0, p1}, Ltt/xinjian/cn/GitHubAccess;->cancel(Ljava/lang/String;)Z

    .line 150
    const-string p1, "failed"

    const-string v0, "GitHub HTTPS \u8bc1\u4e66\u65e0\u6cd5\u9a8c\u8bc1\u3002"

    invoke-static {p1, v0}, Ltt/xinjian/cn/GitHubAccess;->terminal(Ljava/lang/String;Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object p1

    return-object p1

    .line 142
    :catch_3
    move-exception v0

    .line 143
    iget-wide v2, v0, Ltt/xinjian/cn/GitHubAccess$HttpError;->retry:J

    const-wide/16 v4, 0x0

    cmp-long v6, v2, v4

    if-gtz v6, :cond_9

    iget v2, v0, Ltt/xinjian/cn/GitHubAccess$HttpError;->status:I

    const/16 v3, 0x1f4

    if-lt v2, v3, :cond_8

    goto :goto_3

    .line 146
    :cond_8
    invoke-virtual {p0, p1}, Ltt/xinjian/cn/GitHubAccess;->cancel(Ljava/lang/String;)Z

    .line 147
    const-string p1, "failed"

    invoke-virtual {v0}, Ltt/xinjian/cn/GitHubAccess$HttpError;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-static {p1, v0}, Ltt/xinjian/cn/GitHubAccess;->terminal(Ljava/lang/String;Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object p1

    return-object p1

    .line 144
    :cond_9
    :goto_3
    const-string v2, "network"

    invoke-virtual {v0}, Ltt/xinjian/cn/GitHubAccess$HttpError;->getMessage()Ljava/lang/String;

    move-result-object v3

    iget-wide v4, v1, Ltt/xinjian/cn/GitHubAccess$Flow;->interval:J

    iget-wide v6, v0, Ltt/xinjian/cn/GitHubAccess$HttpError;->retry:J

    invoke-static {v4, v5, v6, v7}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v4

    move-object v0, p0

    invoke-direct/range {v0 .. v5}, Ltt/xinjian/cn/GitHubAccess;->waiting(Ltt/xinjian/cn/GitHubAccess$Flow;Ljava/lang/String;Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object p1

    return-object p1

    .line 134
    :cond_a
    :goto_4
    :try_start_5
    const-string p1, "cancelled"

    const-string v0, "\u6388\u6743\u5df2\u53d6\u6d88\u3002"

    invoke-static {p1, v0}, Ltt/xinjian/cn/GitHubAccess;->terminal(Ljava/lang/String;Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object p1

    monitor-exit p0

    return-object p1

    .line 137
    :catchall_1
    move-exception p1

    monitor-exit p0
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_1

    throw p1

    :sswitch_data_0
    .sparse-switch
        -0x723d782f -> :sswitch_3
        -0x1a80552a -> :sswitch_2
        0x2e0b0c20 -> :sswitch_1
        0x6017145f -> :sswitch_0
    .end sparse-switch

    :pswitch_data_0
    .packed-switch 0x0
        :pswitch_3
        :pswitch_2
        :pswitch_1
        :pswitch_0
    .end packed-switch
.end method

.method private static readToken(Lorg/json/JSONObject;Ljava/lang/String;)Ljava/lang/String;
    .locals 0
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 245
    invoke-virtual {p0, p1}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    .line 246
    const-string p1, "[A-Za-z0-9_]{20,512}"

    invoke-virtual {p0, p1}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_0

    .line 247
    return-object p0

    .line 246
    :cond_0
    new-instance p0, Ljava/io/IOException;

    const-string p1, "GitHub \u8fd4\u56de\u7684\u6388\u6743\u683c\u5f0f\u65e0\u6548\u3002"

    invoke-direct {p0, p1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method private readme(Lorg/json/JSONObject;)Ljava/lang/Object;
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 343
    const-string v0, "path"

    invoke-virtual {p1, v0}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 344
    invoke-static {v0}, Ltt/xinjian/cn/GitHubAccess;->repositoryName(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_2

    .line 345
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "/repos/"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, "/readme"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 346
    const-string v1, "private"

    invoke-virtual {p1, v1}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_0

    invoke-direct {p0, v0}, Ltt/xinjian/cn/GitHubAccess;->api(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p1

    goto :goto_0

    :cond_0
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "https://api.github.com"

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const/4 v0, 0x0

    invoke-static {p1, v0, v0}, Ltt/xinjian/cn/GitHubAccess;->http(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p1

    :goto_0
    check-cast p1, Lorg/json/JSONObject;

    .line 347
    const-string v0, "size"

    invoke-virtual {p1, v0}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;)I

    move-result v0

    .line 348
    if-ltz v0, :cond_1

    const/high16 v1, 0x20000

    if-gt v0, v1, :cond_1

    const-string v0, "encoding"

    invoke-virtual {p1, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    const-string v1, "base64"

    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_1

    .line 349
    new-instance v0, Ljava/lang/String;

    const-string v1, "content"

    invoke-virtual {p1, v1}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    const/4 v1, 0x0

    invoke-static {p1, v1}, Landroid/util/Base64;->decode(Ljava/lang/String;I)[B

    move-result-object p1

    sget-object v1, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-direct {v0, p1, v1}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V

    return-object v0

    .line 348
    :cond_1
    new-instance p1, Ljava/io/IOException;

    const-string v0, "README \u4e0d\u652f\u6301\u5728\u9762\u677f\u5185\u9884\u89c8\u3002"

    invoke-direct {p1, v0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 344
    :cond_2
    new-instance p1, Ljava/io/IOException;

    const-string v0, "\u4ed3\u5e93\u540d\u79f0\u65e0\u6548\u3002"

    invoke-direct {p1, v0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private repositories(Lorg/json/JSONObject;Z)Ljava/lang/Object;
    .locals 10
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 312
    invoke-static {p1}, Ltt/xinjian/cn/GitHubAccess;->page(Lorg/json/JSONObject;)I

    move-result v0

    .line 313
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "&per_page=20&page="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    .line 316
    const-string v2, "total_count"

    const/4 v3, 0x1

    if-eqz p2, :cond_1

    .line 317
    const-string p2, "installation"

    invoke-virtual {p1, p2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 318
    const-string p2, "[1-9][0-9]{0,17}"

    invoke-virtual {p1, p2}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result p2

    if-eqz p2, :cond_0

    .line 319
    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "/user/installations/"

    invoke-virtual {p2, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, "/repositories?"

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {v1, v3}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Ltt/xinjian/cn/GitHubAccess;->api(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Lorg/json/JSONObject;

    .line 320
    const-string p2, "repositories"

    invoke-virtual {p1, p2}, Lorg/json/JSONObject;->getJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object p2

    .line 321
    invoke-virtual {p1, v2}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;)I

    move-result p1

    .line 322
    goto :goto_0

    .line 318
    :cond_0
    new-instance p1, Ljava/io/IOException;

    const-string p2, "\u8bf7\u9009\u62e9\u5df2\u6388\u6743\u7684 GitHub App \u5b89\u88c5\u8303\u56f4\u3002"

    invoke-direct {p1, p2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 323
    :cond_1
    const-string p2, "query"

    invoke-virtual {p1, p2}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p1

    .line 324
    invoke-virtual {p1}, Ljava/lang/String;->isEmpty()Z

    move-result p2

    if-nez p2, :cond_7

    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result p2

    const/16 v4, 0x78

    if-gt p2, v4, :cond_7

    .line 325
    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "https://api.github.com/search/repositories?q="

    invoke-virtual {p2, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v4, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v4, " is:public"

    invoke-virtual {p1, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {p1}, Ltt/xinjian/cn/GitHubAccess;->form(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const/4 p2, 0x0

    invoke-static {p1, p2, p2}, Ltt/xinjian/cn/GitHubAccess;->http(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Lorg/json/JSONObject;

    .line 326
    const-string p2, "items"

    invoke-virtual {p1, p2}, Lorg/json/JSONObject;->getJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object p2

    .line 327
    const/16 v1, 0x3e8

    invoke-virtual {p1, v2}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;)I

    move-result p1

    invoke-static {v1, p1}, Ljava/lang/Math;->min(II)I

    move-result p1

    .line 329
    :goto_0
    new-instance v1, Lorg/json/JSONArray;

    invoke-direct {v1}, Lorg/json/JSONArray;-><init>()V

    .line 330
    const/4 v2, 0x0

    const/4 v4, 0x0

    :goto_1
    invoke-virtual {p2}, Lorg/json/JSONArray;->length()I

    move-result v5

    if-ge v4, v5, :cond_5

    .line 331
    invoke-virtual {p2, v4}, Lorg/json/JSONArray;->getJSONObject(I)Lorg/json/JSONObject;

    move-result-object v5

    .line 332
    const-string v6, "full_name"

    invoke-virtual {v5, v6}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v6

    .line 333
    invoke-static {v6}, Ltt/xinjian/cn/GitHubAccess;->repositoryName(Ljava/lang/String;)Z

    move-result v7

    if-nez v7, :cond_2

    goto :goto_4

    .line 334
    :cond_2
    new-instance v7, Lorg/json/JSONObject;

    invoke-direct {v7}, Lorg/json/JSONObject;-><init>()V

    const-string v8, "path"

    invoke-virtual {v7, v8, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v6

    const-string v7, "name"

    invoke-virtual {v5, v7}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v8

    invoke-virtual {v6, v7, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v6

    const-string v7, "private"

    invoke-virtual {v5, v7}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result v8

    invoke-virtual {v6, v7, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v6

    .line 335
    const-string v7, "updated_at"

    invoke-virtual {v5, v7}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    const-string v8, "updated"

    invoke-virtual {v6, v8, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v6

    const-string v7, "default_branch"

    invoke-virtual {v5, v7}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    const-string v8, "branch"

    invoke-virtual {v6, v8, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v6

    .line 336
    const-string v7, "language"

    invoke-virtual {v5, v7}, Lorg/json/JSONObject;->isNull(Ljava/lang/String;)Z

    move-result v8

    const-string v9, ""

    if-eqz v8, :cond_3

    move-object v8, v9

    goto :goto_2

    :cond_3
    invoke-virtual {v5, v7}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v8

    :goto_2
    invoke-virtual {v6, v7, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v6

    .line 337
    const-string v7, "description"

    invoke-virtual {v5, v7}, Lorg/json/JSONObject;->isNull(Ljava/lang/String;)Z

    move-result v8

    if-eqz v8, :cond_4

    goto :goto_3

    :cond_4
    invoke-virtual {v5, v7}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v9

    :goto_3
    invoke-virtual {v6, v7, v9}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v5

    .line 334
    invoke-virtual {v1, v5}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;

    .line 330
    :goto_4
    add-int/lit8 v4, v4, 0x1

    goto :goto_1

    .line 339
    :cond_5
    new-instance p2, Lorg/json/JSONObject;

    invoke-direct {p2}, Lorg/json/JSONObject;-><init>()V

    const-string v4, "repos"

    invoke-virtual {p2, v4, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p2

    const/16 v1, 0x32

    if-ge v0, v1, :cond_6

    mul-int/lit8 v0, v0, 0x14

    if-ge v0, p1, :cond_6

    goto :goto_5

    :cond_6
    const/4 v3, 0x0

    :goto_5
    const-string p1, "more"

    invoke-virtual {p2, p1, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object p1

    return-object p1

    .line 324
    :cond_7
    new-instance p1, Ljava/io/IOException;

    const-string p2, "\u8bf7\u8f93\u5165 1 \u5230 120 \u5b57\u7684\u4ed3\u5e93\u5173\u952e\u8bcd\u3002"

    invoke-direct {p1, p2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private static repositoryName(Ljava/lang/String;)Z
    .locals 1

    .line 366
    const-string v0, "[A-Za-z0-9-]{1,39}/[A-Za-z0-9_.-]{1,100}"

    invoke-virtual {p0, v0}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_0

    const-string v0, "/."

    invoke-virtual {p0, v0}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v0

    if-nez v0, :cond_0

    const-string v0, "/.."

    invoke-virtual {p0, v0}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result p0

    if-nez p0, :cond_0

    const/4 p0, 0x1

    goto :goto_0

    :cond_0
    const/4 p0, 0x0

    :goto_0
    return p0
.end method

.method private static terminal(Ljava/lang/String;Ljava/lang/String;)Lorg/json/JSONObject;
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 188
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V

    const-string v1, "pending"

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v0

    const-string v1, "state"

    invoke-virtual {v0, v1, p0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p0

    const-string v0, "message"

    invoke-virtual {p0, v0, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p0

    return-object p0
.end method

.method private token(Z)Ljava/lang/String;
    .locals 12
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 194
    iget-object v0, p0, Ltt/xinjian/cn/GitHubAccess;->settings:Landroid/content/SharedPreferences;

    const-string v1, "ciphertext"

    const-string v2, ""

    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 195
    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v1

    const/4 v3, 0x0

    if-eqz v1, :cond_0

    return-object v3

    .line 198
    :cond_0
    const/4 v1, 0x2

    :try_start_0
    invoke-static {v0, v1}, Landroid/util/Base64;->decode(Ljava/lang/String;I)[B

    move-result-object v0

    .line 199
    iget-object v4, p0, Ltt/xinjian/cn/GitHubAccess;->settings:Landroid/content/SharedPreferences;

    const-string v5, "iv"

    invoke-interface {v4, v5, v2}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-static {v2, v1}, Landroid/util/Base64;->decode(Ljava/lang/String;I)[B

    move-result-object v2

    .line 200
    const-string v4, "AES/GCM/NoPadding"

    invoke-static {v4}, Ljavax/crypto/Cipher;->getInstance(Ljava/lang/String;)Ljavax/crypto/Cipher;

    move-result-object v4

    .line 201
    const/4 v5, 0x0

    invoke-static {v5}, Ltt/xinjian/cn/GitHubAccess;->key(Z)Ljavax/crypto/SecretKey;

    move-result-object v6

    new-instance v7, Ljavax/crypto/spec/GCMParameterSpec;

    const/16 v8, 0x80

    invoke-direct {v7, v8, v2}, Ljavax/crypto/spec/GCMParameterSpec;-><init>(I[B)V

    invoke-virtual {v4, v1, v6, v7}, Ljavax/crypto/Cipher;->init(ILjava/security/Key;Ljava/security/spec/AlgorithmParameterSpec;)V

    .line 202
    new-instance v2, Lorg/json/JSONObject;

    new-instance v6, Ljava/lang/String;

    invoke-virtual {v4, v0}, Ljavax/crypto/Cipher;->doFinal([B)[B

    move-result-object v0

    sget-object v4, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-direct {v6, v0, v4}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V

    invoke-direct {v2, v6}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    .line 206
    nop

    .line 207
    const-string v0, "expires"

    invoke-virtual {v2, v0}, Lorg/json/JSONObject;->optLong(Ljava/lang/String;)J

    move-result-wide v6

    .line 208
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v8

    .line 209
    const-string v0, "access"

    if-nez p1, :cond_2

    const-wide/16 v10, 0x0

    cmp-long p1, v6, v10

    if-lez p1, :cond_1

    const-wide/16 v10, 0x7530

    add-long/2addr v10, v8

    cmp-long p1, v6, v10

    if-lez p1, :cond_2

    :cond_1
    invoke-virtual {v2, v0}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    return-object p1

    .line 210
    :cond_2
    const-string p1, "refresh"

    invoke-virtual {v2, p1}, Lorg/json/JSONObject;->has(Ljava/lang/String;)Z

    move-result v4

    if-eqz v4, :cond_5

    const-string v4, "refreshExpires"

    const-wide v6, 0x7fffffffffffffffL

    invoke-virtual {v2, v4, v6, v7}, Lorg/json/JSONObject;->optLong(Ljava/lang/String;J)J

    move-result-wide v6

    cmp-long v4, v6, v8

    if-lez v4, :cond_5

    .line 214
    const-string v4, "client"

    invoke-virtual {v2, v4}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    .line 215
    new-instance v6, Ljava/lang/StringBuilder;

    invoke-direct {v6}, Ljava/lang/StringBuilder;-><init>()V

    const-string v7, "client_id="

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-static {v4}, Ltt/xinjian/cn/GitHubAccess;->form(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    const-string v7, "&grant_type=refresh_token&refresh_token="

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    .line 216
    invoke-virtual {v2, p1}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    invoke-static {p1}, Ltt/xinjian/cn/GitHubAccess;->form(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v6, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    .line 215
    const-string v2, "https://github.com/login/oauth/access_token"

    invoke-static {v2, p1, v3}, Ltt/xinjian/cn/GitHubAccess;->http(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Lorg/json/JSONObject;

    .line 217
    const-string v2, "access_token"

    invoke-virtual {p1, v2}, Lorg/json/JSONObject;->has(Ljava/lang/String;)Z

    move-result v2

    if-nez v2, :cond_4

    .line 218
    const-string v0, "error"

    invoke-virtual {p1, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/String;->hashCode()I

    move-result v0

    sparse-switch v0, :sswitch_data_0

    :cond_3
    goto :goto_0

    :sswitch_0
    const-string v0, "expired_token"

    invoke-virtual {p1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_3

    const/4 v1, 0x1

    goto :goto_1

    :sswitch_1
    const-string v0, "incorrect_client_credentials"

    invoke-virtual {p1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_3

    const/4 v1, 0x3

    goto :goto_1

    :sswitch_2
    const-string v0, "bad_refresh_token"

    invoke-virtual {p1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_3

    const/4 v1, 0x0

    goto :goto_1

    :sswitch_3
    const-string v0, "invalid_grant"

    invoke-virtual {p1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_3

    goto :goto_1

    :goto_0
    const/4 v1, -0x1

    :goto_1
    packed-switch v1, :pswitch_data_0

    .line 222
    new-instance p1, Ljava/io/IOException;

    const-string v0, "\u6682\u65f6\u65e0\u6cd5\u7eed\u671f GitHub \u6388\u6743\uff0c\u8bf7\u7a0d\u540e\u91cd\u8bd5\u3002"

    invoke-direct {p1, v0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 220
    :pswitch_0
    invoke-direct {p0}, Ltt/xinjian/cn/GitHubAccess;->logout()Z

    .line 221
    new-instance p1, Ljava/io/IOException;

    const-string v0, "GitHub \u6388\u6743\u5df2\u5931\u6548\uff0c\u8bf7\u91cd\u65b0\u767b\u5f55\u3002"

    invoke-direct {p1, v0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 225
    :cond_4
    invoke-static {p1, v4}, Ltt/xinjian/cn/GitHubAccess;->tokenResponse(Lorg/json/JSONObject;Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object p1

    .line 226
    invoke-direct {p0, p1}, Ltt/xinjian/cn/GitHubAccess;->persist(Lorg/json/JSONObject;)V

    .line 227
    invoke-virtual {p1, v0}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    return-object p1

    .line 211
    :cond_5
    invoke-direct {p0}, Ltt/xinjian/cn/GitHubAccess;->logout()Z

    .line 212
    new-instance p1, Ljava/io/IOException;

    const-string v0, "GitHub \u6388\u6743\u5df2\u8fc7\u671f\uff0c\u8bf7\u91cd\u65b0\u767b\u5f55\u3002"

    invoke-direct {p1, v0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 203
    :catch_0
    move-exception p1

    .line 204
    invoke-direct {p0}, Ltt/xinjian/cn/GitHubAccess;->logout()Z

    .line 205
    new-instance p1, Ljava/io/IOException;

    const-string v0, "\u672c\u673a\u6388\u6743\u65e0\u6cd5\u8bfb\u56de\uff0c\u8bf7\u91cd\u65b0\u767b\u5f55\u3002"

    invoke-direct {p1, v0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1

    :sswitch_data_0
    .sparse-switch
        -0x32887f2c -> :sswitch_3
        -0x110bbf25 -> :sswitch_2
        -0x3e7489e -> :sswitch_1
        0x6017145f -> :sswitch_0
    .end sparse-switch

    :pswitch_data_0
    .packed-switch 0x0
        :pswitch_0
        :pswitch_0
        :pswitch_0
        :pswitch_0
    .end packed-switch
.end method

.method private static tokenResponse(Lorg/json/JSONObject;Ljava/lang/String;)Lorg/json/JSONObject;
    .locals 13
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 231
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    const-string v2, "expires_in"

    invoke-virtual {p0, v2}, Lorg/json/JSONObject;->optLong(Ljava/lang/String;)J

    move-result-wide v2

    const-string v4, "refresh_token_expires_in"

    invoke-virtual {p0, v4}, Lorg/json/JSONObject;->optLong(Ljava/lang/String;)J

    move-result-wide v4

    .line 232
    const-wide/16 v6, 0x0

    cmp-long v8, v2, v6

    if-ltz v8, :cond_2

    const-wide/32 v9, 0x1e28500

    cmp-long v11, v2, v9

    if-gtz v11, :cond_2

    cmp-long v11, v4, v6

    if-ltz v11, :cond_2

    cmp-long v12, v4, v9

    if-gtz v12, :cond_2

    .line 235
    new-instance v9, Lorg/json/JSONObject;

    invoke-direct {v9}, Lorg/json/JSONObject;-><init>()V

    const-string v10, "access_token"

    invoke-static {p0, v10}, Ltt/xinjian/cn/GitHubAccess;->readToken(Lorg/json/JSONObject;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v10

    const-string v12, "access"

    invoke-virtual {v9, v12, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v9

    const-string v10, "client"

    invoke-virtual {v9, v10, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p1

    .line 236
    const-wide/16 v9, 0x3e8

    if-nez v8, :cond_0

    goto :goto_0

    :cond_0
    invoke-static {v2, v3}, Ljava/lang/Long;->signum(J)I

    mul-long v2, v2, v9

    add-long v6, v0, v2

    :goto_0
    const-string v2, "expires"

    invoke-virtual {p1, v2, v6, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object p1

    .line 237
    const-string v2, "refresh_token"

    invoke-virtual {p0, v2}, Lorg/json/JSONObject;->has(Ljava/lang/String;)Z

    move-result v3

    if-eqz v3, :cond_1

    .line 238
    const-string v3, "refresh"

    invoke-static {p0, v2}, Ltt/xinjian/cn/GitHubAccess;->readToken(Lorg/json/JSONObject;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p1, v3, p0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 239
    if-eqz v11, :cond_1

    mul-long v4, v4, v9

    add-long/2addr v0, v4

    const-string p0, "refreshExpires"

    invoke-virtual {p1, p0, v0, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    .line 241
    :cond_1
    return-object p1

    .line 233
    :cond_2
    new-instance p0, Ljava/io/IOException;

    const-string p1, "GitHub \u8fd4\u56de\u7684\u6388\u6743\u671f\u9650\u65e0\u6548\u3002"

    invoke-direct {p0, p1}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method private declared-synchronized waiting(Ltt/xinjian/cn/GitHubAccess$Flow;Ljava/lang/String;Ljava/lang/String;J)Lorg/json/JSONObject;
    .locals 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    monitor-enter p0

    .line 179
    :try_start_0
    iget-object v0, p0, Ltt/xinjian/cn/GitHubAccess;->pending:Ltt/xinjian/cn/GitHubAccess$Flow;

    if-eq v0, p1, :cond_0

    const-string p1, "cancelled"

    const-string p2, "\u6388\u6743\u5df2\u53d6\u6d88\u3002"

    invoke-static {p1, p2}, Ltt/xinjian/cn/GitHubAccess;->terminal(Ljava/lang/String;Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    monitor-exit p0

    return-object p1

    .line 180
    :cond_0
    :try_start_1
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v0

    .line 181
    iget-wide v2, p1, Ltt/xinjian/cn/GitHubAccess$Flow;->expires:J

    cmp-long v4, v0, v2

    if-ltz v4, :cond_1

    const/4 p1, 0x0

    iput-object p1, p0, Ltt/xinjian/cn/GitHubAccess;->pending:Ltt/xinjian/cn/GitHubAccess$Flow;

    const-string p1, "expired"

    const-string p2, "\u6388\u6743\u7801\u5df2\u8fc7\u671f\uff0c\u8bf7\u91cd\u65b0\u83b7\u53d6\u3002"

    invoke-static {p1, p2}, Ltt/xinjian/cn/GitHubAccess;->terminal(Ljava/lang/String;Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object p1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    monitor-exit p0

    return-object p1

    .line 182
    :cond_1
    add-long v2, v0, p4

    :try_start_2
    iput-wide v2, p1, Ltt/xinjian/cn/GitHubAccess$Flow;->nextPoll:J

    .line 183
    invoke-static {p2, p3}, Ltt/xinjian/cn/GitHubAccess;->terminal(Ljava/lang/String;Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object p2

    const-string p3, "pending"

    const/4 v2, 0x1

    invoke-virtual {p2, p3, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object p2

    const-string p3, "interval"

    iget-wide v2, p1, Ltt/xinjian/cn/GitHubAccess$Flow;->expires:J

    sub-long/2addr v2, v0

    invoke-static {p4, p5, v2, v3}, Ljava/lang/Math;->min(JJ)J

    move-result-wide p4

    invoke-virtual {p2, p3, p4, p5}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object p2

    const-string p3, "remaining"

    iget-wide p4, p1, Ltt/xinjian/cn/GitHubAccess$Flow;->expires:J

    sub-long/2addr p4, v0

    .line 184
    invoke-virtual {p2, p3, p4, p5}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object p1
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    .line 183
    monitor-exit p0

    return-object p1

    .line 178
    :catchall_0
    move-exception p1

    :try_start_3
    monitor-exit p0
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    throw p1
.end method


# virtual methods
.method declared-synchronized cancel(Ljava/lang/String;)Z
    .locals 1

    monitor-enter p0

    .line 105
    :try_start_0
    iget-object v0, p0, Ltt/xinjian/cn/GitHubAccess;->pending:Ltt/xinjian/cn/GitHubAccess$Flow;

    if-eqz v0, :cond_1

    iget-object v0, p0, Ltt/xinjian/cn/GitHubAccess;->pending:Ltt/xinjian/cn/GitHubAccess$Flow;

    iget-object v0, v0, Ltt/xinjian/cn/GitHubAccess$Flow;->id:Ljava/lang/String;

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-nez p1, :cond_0

    goto :goto_0

    .line 106
    :cond_0
    const/4 p1, 0x0

    iput-object p1, p0, Ltt/xinjian/cn/GitHubAccess;->pending:Ltt/xinjian/cn/GitHubAccess$Flow;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 107
    monitor-exit p0

    const/4 p1, 0x1

    return p1

    .line 105
    :cond_1
    :goto_0
    monitor-exit p0

    const/4 p1, 0x0

    return p1

    .line 104
    :catchall_0
    move-exception p1

    :try_start_1
    monitor-exit p0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw p1
.end method

.method dispatch(Ljava/lang/String;Lorg/json/JSONObject;)Ljava/lang/Object;
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 67
    invoke-virtual {p1}, Ljava/lang/String;->hashCode()I

    move-result v0

    const/4 v1, 0x1

    const/4 v2, 0x0

    sparse-switch v0, :sswitch_data_0

    :cond_0
    goto/16 :goto_0

    :sswitch_0
    const-string v0, "githubAccount"

    invoke-virtual {p1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_0

    const/4 p1, 0x0

    goto :goto_1

    :sswitch_1
    const-string v0, "githubPoll"

    invoke-virtual {p1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_0

    const/4 p1, 0x2

    goto :goto_1

    :sswitch_2
    const-string v0, "githubOpen"

    invoke-virtual {p1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_0

    const/4 p1, 0x4

    goto :goto_1

    :sswitch_3
    const-string v0, "githubSearch"

    invoke-virtual {p1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_0

    const/4 p1, 0x6

    goto :goto_1

    :sswitch_4
    const-string v0, "githubReadme"

    invoke-virtual {p1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_0

    const/16 p1, 0x9

    goto :goto_1

    :sswitch_5
    const-string v0, "githubLogout"

    invoke-virtual {p1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_0

    const/4 p1, 0x5

    goto :goto_1

    :sswitch_6
    const-string v0, "githubBegin"

    invoke-virtual {p1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_0

    const/4 p1, 0x1

    goto :goto_1

    :sswitch_7
    const-string v0, "githubCancel"

    invoke-virtual {p1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_0

    const/4 p1, 0x3

    goto :goto_1

    :sswitch_8
    const-string v0, "githubInstallations"

    invoke-virtual {p1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_0

    const/4 p1, 0x7

    goto :goto_1

    :sswitch_9
    const-string v0, "githubRepositories"

    invoke-virtual {p1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_0

    const/16 p1, 0x8

    goto :goto_1

    :goto_0
    const/4 p1, -0x1

    :goto_1
    const-string v0, "flow"

    packed-switch p1, :pswitch_data_0

    .line 78
    new-instance p1, Ljava/io/IOException;

    const-string p2, "\u672a\u77e5 GitHub \u64cd\u4f5c\u3002"

    invoke-direct {p1, p2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 77
    :pswitch_0
    invoke-direct {p0, p2}, Ltt/xinjian/cn/GitHubAccess;->readme(Lorg/json/JSONObject;)Ljava/lang/Object;

    move-result-object p1

    return-object p1

    .line 76
    :pswitch_1
    invoke-direct {p0, p2, v1}, Ltt/xinjian/cn/GitHubAccess;->repositories(Lorg/json/JSONObject;Z)Ljava/lang/Object;

    move-result-object p1

    return-object p1

    .line 75
    :pswitch_2
    invoke-direct {p0, p2}, Ltt/xinjian/cn/GitHubAccess;->installations(Lorg/json/JSONObject;)Ljava/lang/Object;

    move-result-object p1

    return-object p1

    .line 74
    :pswitch_3
    invoke-direct {p0, p2, v2}, Ltt/xinjian/cn/GitHubAccess;->repositories(Lorg/json/JSONObject;Z)Ljava/lang/Object;

    move-result-object p1

    return-object p1

    .line 73
    :pswitch_4
    invoke-direct {p0}, Ltt/xinjian/cn/GitHubAccess;->logout()Z

    move-result p1

    invoke-static {p1}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object p1

    return-object p1

    .line 72
    :pswitch_5
    const-string p1, "url"

    invoke-virtual {p2, p1}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p0, p1}, Ltt/xinjian/cn/GitHubAccess;->open(Ljava/lang/String;)Z

    move-result p1

    invoke-static {p1}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object p1

    return-object p1

    .line 71
    :pswitch_6
    invoke-virtual {p2, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p0, p1}, Ltt/xinjian/cn/GitHubAccess;->cancel(Ljava/lang/String;)Z

    move-result p1

    invoke-static {p1}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object p1

    return-object p1

    .line 70
    :pswitch_7
    invoke-virtual {p2, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Ltt/xinjian/cn/GitHubAccess;->poll(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p1

    return-object p1

    .line 69
    :pswitch_8
    const-string p1, "clientId"

    invoke-virtual {p2, p1}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Ltt/xinjian/cn/GitHubAccess;->begin(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p1

    return-object p1

    .line 68
    :pswitch_9
    invoke-direct {p0}, Ltt/xinjian/cn/GitHubAccess;->account()Ljava/lang/Object;

    move-result-object p1

    return-object p1

    nop

    :sswitch_data_0
    .sparse-switch
        -0xc184b15 -> :sswitch_9
        -0x455d9aa -> :sswitch_8
        0x4946803d -> :sswitch_7
        0x54e56286 -> :sswitch_6
        0x5964674d -> :sswitch_5
        0x6311ab71 -> :sswitch_4
        0x64c6b76b -> :sswitch_3
        0x76600ccd -> :sswitch_2
        0x76607e42 -> :sswitch_1
        0x789170ca -> :sswitch_0
    .end sparse-switch

    :pswitch_data_0
    .packed-switch 0x0
        :pswitch_9
        :pswitch_8
        :pswitch_7
        :pswitch_6
        :pswitch_5
        :pswitch_4
        :pswitch_3
        :pswitch_2
        :pswitch_1
        :pswitch_0
    .end packed-switch
.end method

.method synthetic lambda$open$0$tt-xinjian-cn-GitHubAccess(Ljava/lang/String;)V
    .locals 3

    .line 358
    :try_start_0
    iget-object v0, p0, Ltt/xinjian/cn/GitHubAccess;->activity:Landroid/app/Activity;

    new-instance v1, Landroid/content/Intent;

    const-string v2, "android.intent.action.VIEW"

    invoke-static {p1}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object p1

    invoke-direct {v1, v2, p1}, Landroid/content/Intent;-><init>(Ljava/lang/String;Landroid/net/Uri;)V

    invoke-virtual {v0, v1}, Landroid/app/Activity;->startActivity(Landroid/content/Intent;)V
    :try_end_0
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_0

    .line 361
    goto :goto_0

    .line 359
    :catch_0
    move-exception p1

    .line 360
    iget-object p1, p0, Ltt/xinjian/cn/GitHubAccess;->activity:Landroid/app/Activity;

    const-string v0, "\u65e0\u6cd5\u6253\u5f00\u7cfb\u7edf\u6d4f\u89c8\u5668"

    const/4 v1, 0x0

    invoke-static {p1, v0, v1}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object p1

    invoke-virtual {p1}, Landroid/widget/Toast;->show()V

    .line 362
    :goto_0
    return-void
.end method

.method open(Ljava/lang/String;)Z
    .locals 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 353
    const-string v0, "https://github.com/login/device"

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_1

    const-string v0, "https://github.com/settings/apps/authorizations"

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_1

    .line 354
    const-string v0, "https://github.com/"

    invoke-virtual {p1, v0}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_0

    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v0

    invoke-virtual {p1, v0}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Ltt/xinjian/cn/GitHubAccess;->repositoryName(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_0

    .line 355
    :cond_0
    new-instance p1, Ljava/io/IOException;

    const-string v0, "GitHub \u5730\u5740\u65e0\u6548\u3002"

    invoke-direct {p1, v0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 357
    :cond_1
    :goto_0
    iget-object v0, p0, Ltt/xinjian/cn/GitHubAccess;->activity:Landroid/app/Activity;

    new-instance v1, Ltt/xinjian/cn/GitHubAccess$$ExternalSyntheticLambda0;

    invoke-direct {v1, p0, p1}, Ltt/xinjian/cn/GitHubAccess$$ExternalSyntheticLambda0;-><init>(Ltt/xinjian/cn/GitHubAccess;Ljava/lang/String;)V

    invoke-virtual {v0, v1}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 363
    const/4 p1, 0x1

    return p1
.end method

.method token()Ljava/lang/String;
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 191
    const/4 v0, 0x0

    invoke-direct {p0, v0}, Ltt/xinjian/cn/GitHubAccess;->token(Z)Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method
