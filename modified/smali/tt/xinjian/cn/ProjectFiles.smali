.class public final Ltt/xinjian/cn/ProjectFiles;
.super Ljava/lang/Object;
.source "ProjectFiles.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Ltt/xinjian/cn/ProjectFiles$ProjectError;
    }
.end annotation


# static fields
.field private static final CHUNK:I = 0x40000

.field private static final EXPORT:I = 0x43a

.field private static final MAX_CONTENT:I = 0x4000000

.field private static final MAX_ENTRIES:I = 0x1000

.field private static final MAX_TEXT:I = 0x800000

.field private static final MAX_ZIP:I = 0x2000000

.field private static final ZIP_METADATA:Ljava/lang/String; = ".xinjian-project.json"


# instance fields
.field private final activity:Landroid/app/Activity;

.field private exportZip:Ljava/io/File;

.field private importLength:I

.field private importZip:Ljava/io/File;

.field private final root:Ljava/io/File;

.field private final web:Landroid/webkit/WebView;


# direct methods
.method public constructor <init>(Landroid/app/Activity;Landroid/webkit/WebView;)V
    .locals 1

    .line 42
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 43
    iput-object p1, p0, Ltt/xinjian/cn/ProjectFiles;->activity:Landroid/app/Activity;

    .line 44
    iput-object p2, p0, Ltt/xinjian/cn/ProjectFiles;->web:Landroid/webkit/WebView;

    .line 45
    new-instance p2, Ljava/io/File;

    invoke-virtual {p1}, Landroid/app/Activity;->getFilesDir()Ljava/io/File;

    move-result-object p1

    const-string v0, "projects-v1"

    invoke-direct {p2, p1, v0}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    iput-object p2, p0, Ltt/xinjian/cn/ProjectFiles;->root:Ljava/io/File;

    .line 46
    return-void
.end method

.method private append(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Z
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 308
    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles;->tokenMatches(Ljava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_1

    invoke-virtual {p3}, Ljava/lang/String;->length()I

    move-result p1

    const v0, 0x55558

    if-gt p1, v0, :cond_1

    .line 309
    const/4 p1, 0x0

    invoke-static {p3, p1}, Landroid/util/Base64;->decode(Ljava/lang/String;I)[B

    move-result-object p1

    .line 310
    invoke-static {p2}, Ljava/lang/Long;->parseLong(Ljava/lang/String;)J

    move-result-wide p2

    .line 311
    array-length v0, p1

    const/high16 v1, 0x40000

    if-gt v0, v1, :cond_0

    iget-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;

    invoke-virtual {v0}, Ljava/io/File;->length()J

    move-result-wide v0

    cmp-long v2, p2, v0

    if-nez v2, :cond_0

    array-length v0, p1

    int-to-long v0, v0

    add-long/2addr p2, v0

    iget v0, p0, Ltt/xinjian/cn/ProjectFiles;->importLength:I

    int-to-long v0, v0

    cmp-long v2, p2, v0

    if-gtz v2, :cond_0

    .line 312
    new-instance p2, Ljava/io/FileOutputStream;

    iget-object p3, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;

    const/4 v0, 0x1

    invoke-direct {p2, p3, v0}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;Z)V

    :try_start_0
    invoke-virtual {p2, p1}, Ljava/io/FileOutputStream;->write([B)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    invoke-virtual {p2}, Ljava/io/FileOutputStream;->close()V

    .line 313
    return v0

    .line 312
    :catchall_0
    move-exception p1

    :try_start_1
    invoke-virtual {p2}, Ljava/io/FileOutputStream;->close()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    goto :goto_0

    :catchall_1
    move-exception p2

    invoke-virtual {p1, p2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_0
    throw p1

    .line 311
    :cond_0
    new-instance p1, Ljava/io/IOException;

    invoke-direct {p1}, Ljava/io/IOException;-><init>()V

    throw p1

    .line 308
    :cond_1
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p2, "ZIP \u5bfc\u5165\u5df2\u53d6\u6d88\u3002"

    invoke-direct {p1, p2}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private begin(Ljava/lang/String;)Ljava/lang/String;
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 299
    invoke-static {p1}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result p1

    .line 300
    const/4 v0, 0x4

    if-lt p1, v0, :cond_1

    const/high16 v0, 0x2000000

    if-gt p1, v0, :cond_1

    .line 301
    iget-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;

    if-eqz v0, :cond_0

    iget-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;

    invoke-virtual {v0}, Ljava/io/File;->delete()Z

    .line 302
    :cond_0
    iget-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->activity:Landroid/app/Activity;

    invoke-virtual {v0}, Landroid/app/Activity;->getCacheDir()Ljava/io/File;

    move-result-object v0

    const-string v1, "xj-import-"

    const-string v2, ".zip"

    invoke-static {v1, v2, v0}, Ljava/io/File;->createTempFile(Ljava/lang/String;Ljava/lang/String;Ljava/io/File;)Ljava/io/File;

    move-result-object v0

    iput-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;

    .line 303
    iput p1, p0, Ltt/xinjian/cn/ProjectFiles;->importLength:I

    .line 304
    iget-object p1, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;

    invoke-virtual {p1}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object p1

    return-object p1

    .line 300
    :cond_1
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v0, "ZIP \u6700\u5927\u4e3a 32 MiB\u3002"

    invoke-direct {p1, v0}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private cancel(Ljava/lang/String;)V
    .locals 0

    .line 323
    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles;->tokenMatches(Ljava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_0

    iget-object p1, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;

    invoke-virtual {p1}, Ljava/io/File;->delete()Z

    const/4 p1, 0x0

    iput-object p1, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;

    .line 324
    :cond_0
    return-void
.end method

.method private static children(Ljava/io/File;)[Ljava/io/File;
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 181
    invoke-virtual {p0}, Ljava/io/File;->listFiles()[Ljava/io/File;

    move-result-object p0

    .line 182
    if-eqz p0, :cond_0

    .line 183
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda1;

    invoke-direct {v0}, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda1;-><init>()V

    invoke-static {p0, v0}, Ljava/util/Arrays;->sort([Ljava/lang/Object;Ljava/util/Comparator;)V

    .line 184
    return-object p0

    .line 182
    :cond_0
    new-instance p0, Ljava/io/IOException;

    invoke-direct {p0}, Ljava/io/IOException;-><init>()V

    throw p0
.end method

.method private static collect(Ljava/io/File;Ljava/lang/String;Lorg/json/JSONArray;)V
    .locals 9
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 234
    invoke-static {p0}, Ltt/xinjian/cn/ProjectFiles;->children(Ljava/io/File;)[Ljava/io/File;

    move-result-object p0

    array-length v0, p0

    const/4 v1, 0x0

    :goto_0
    if-ge v1, v0, :cond_3

    aget-object v2, p0, v1

    .line 235
    invoke-virtual {p2}, Lorg/json/JSONArray;->length()I

    move-result v3

    const/16 v4, 0x1000

    if-ge v3, v4, :cond_2

    .line 236
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v3, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v2}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    .line 237
    invoke-virtual {v2}, Ljava/io/File;->isDirectory()Z

    move-result v4

    .line 238
    new-instance v5, Lorg/json/JSONObject;

    invoke-direct {v5}, Lorg/json/JSONObject;-><init>()V

    const-string v6, "path"

    invoke-virtual {v5, v6, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v5

    const-string v6, "directory"

    invoke-virtual {v5, v6, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v5

    if-eqz v4, :cond_0

    const-wide/16 v6, 0x0

    goto :goto_1

    :cond_0
    invoke-virtual {v2}, Ljava/io/File;->length()J

    move-result-wide v6

    :goto_1
    const-string v8, "size"

    invoke-virtual {v5, v8, v6, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object v5

    invoke-virtual {p2, v5}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;

    .line 239
    if-eqz v4, :cond_1

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v4, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, "/"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-static {v2, v3, p2}, Ltt/xinjian/cn/ProjectFiles;->collect(Ljava/io/File;Ljava/lang/String;Lorg/json/JSONArray;)V

    .line 234
    :cond_1
    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    .line 235
    :cond_2
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p1, "\u5de5\u7a0b\u6587\u4ef6\u6570\u8d85\u8fc7 4096\u3002"

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0

    .line 241
    :cond_3
    return-void
.end method

.method private static component(Ljava/lang/String;)V
    .locals 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ltt/xinjian/cn/ProjectFiles$ProjectError;
        }
    .end annotation

    .line 156
    invoke-virtual {p0}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-nez v0, :cond_0

    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v0

    const/16 v1, 0xa0

    if-gt v0, v1, :cond_0

    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    const-string v0, "."

    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_0

    const-string v0, ".."

    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_0

    .line 157
    const-string v0, "(?s).*[\\\\/:*?\"<>|\\p{Cntrl}].*"

    invoke-virtual {p0, v0}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result p0

    if-nez p0, :cond_0

    .line 158
    return-void

    .line 157
    :cond_0
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v0, "\u6587\u4ef6\u6216\u6587\u4ef6\u5939\u540d\u79f0\u65e0\u6548\u3002"

    invoke-direct {p0, v0}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method private static copy(Ljava/io/File;Ljava/io/File;J)J
    .locals 8
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 281
    invoke-virtual {p0}, Ljava/io/File;->isDirectory()Z

    move-result v0

    if-eqz v0, :cond_1

    .line 282
    invoke-static {p1}, Ltt/xinjian/cn/ProjectFiles;->directory(Ljava/io/File;)V

    .line 283
    nop

    .line 284
    invoke-static {p0}, Ltt/xinjian/cn/ProjectFiles;->children(Ljava/io/File;)[Ljava/io/File;

    move-result-object p0

    array-length v0, p0

    const-wide/16 v1, 0x0

    const/4 v3, 0x0

    :goto_0
    if-ge v3, v0, :cond_0

    aget-object v4, p0, v3

    new-instance v5, Ljava/io/File;

    invoke-virtual {v4}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object v6

    invoke-direct {v5, p1, v6}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    sub-long v6, p2, v1

    invoke-static {v4, v5, v6, v7}, Ltt/xinjian/cn/ProjectFiles;->copy(Ljava/io/File;Ljava/io/File;J)J

    move-result-wide v4

    add-long/2addr v1, v4

    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    .line 285
    :cond_0
    return-wide v1

    .line 287
    :cond_1
    new-instance v0, Ljava/io/FileInputStream;

    invoke-direct {v0, p0}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V

    :try_start_0
    new-instance p0, Ljava/io/FileOutputStream;

    invoke-direct {p0, p1}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    .line 288
    :try_start_1
    invoke-static {v0, p0, p2, p3}, Ltt/xinjian/cn/ProjectFiles;->transfer(Ljava/io/InputStream;Ljava/io/OutputStream;J)J

    move-result-wide p1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 289
    :try_start_2
    invoke-virtual {p0}, Ljava/io/OutputStream;->close()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    invoke-virtual {v0}, Ljava/io/InputStream;->close()V

    .line 288
    return-wide p1

    .line 287
    :catchall_0
    move-exception p1

    :try_start_3
    invoke-virtual {p0}, Ljava/io/OutputStream;->close()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_1

    goto :goto_1

    :catchall_1
    move-exception p0

    :try_start_4
    invoke-virtual {p1, p0}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_1
    throw p1
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_2

    :catchall_2
    move-exception p0

    :try_start_5
    invoke-virtual {v0}, Ljava/io/InputStream;->close()V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_3

    goto :goto_2

    :catchall_3
    move-exception p1

    invoke-virtual {p0, p1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_2
    throw p0
.end method

.method private create(Ljava/lang/String;Ljava/io/File;)Lorg/json/JSONObject;
    .locals 6
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 128
    invoke-static {p1}, Ltt/xinjian/cn/ProjectFiles;->component(Ljava/lang/String;)V

    .line 129
    invoke-direct {p0}, Ltt/xinjian/cn/ProjectFiles;->list()Lorg/json/JSONArray;

    move-result-object v0

    .line 130
    const/4 v1, 0x0

    :goto_0
    invoke-virtual {v0}, Lorg/json/JSONArray;->length()I

    move-result v2

    const-string v3, "name"

    if-ge v1, v2, :cond_1

    .line 131
    invoke-virtual {v0, v1}, Lorg/json/JSONArray;->getJSONObject(I)Lorg/json/JSONObject;

    move-result-object v2

    invoke-virtual {v2, v3}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {p1, v2}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result v2

    if-nez v2, :cond_0

    .line 130
    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    .line 132
    :cond_0
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p2, "\u5df2\u6709\u540c\u540d\u5de5\u7a0b\uff0c\u8bf7\u6362\u4e00\u4e2a\u5de5\u7a0b\u540d\u79f0\u3002"

    invoke-direct {p1, p2}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1

    .line 135
    :cond_1
    invoke-static {}, Ljava/util/UUID;->randomUUID()Ljava/util/UUID;

    move-result-object v0

    invoke-virtual {v0}, Ljava/util/UUID;->toString()Ljava/lang/String;

    move-result-object v0

    .line 136
    new-instance v1, Ljava/io/File;

    iget-object v2, p0, Ltt/xinjian/cn/ProjectFiles;->root:Ljava/io/File;

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, ".stage-"

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    invoke-direct {v1, v2, v4}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    new-instance v2, Ljava/io/File;

    const-string v4, "files"

    invoke-direct {v2, v1, v4}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 138
    :try_start_0
    invoke-static {v2}, Ltt/xinjian/cn/ProjectFiles;->directory(Ljava/io/File;)V

    .line 139
    if-nez p2, :cond_2

    const-string p2, ""

    goto :goto_1

    :cond_2
    invoke-static {p2, v2}, Ltt/xinjian/cn/ProjectFiles;->unpack(Ljava/io/File;Ljava/io/File;)Ljava/lang/String;

    move-result-object p2

    .line 140
    :goto_1
    new-instance v2, Lorg/json/JSONObject;

    invoke-direct {v2}, Lorg/json/JSONObject;-><init>()V

    const-string v4, "id"

    invoke-virtual {v2, v4, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v2

    invoke-virtual {v2, v3, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p1

    const-string v2, "entry"

    invoke-virtual {p1, v2, p2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p1

    const-string p2, "opened"

    .line 141
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v2

    invoke-virtual {p1, p2, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object p1

    .line 142
    invoke-static {v1, p1}, Ltt/xinjian/cn/ProjectFiles;->save(Ljava/io/File;Lorg/json/JSONObject;)V

    .line 143
    new-instance p2, Ljava/io/File;

    iget-object v2, p0, Ltt/xinjian/cn/ProjectFiles;->root:Ljava/io/File;

    invoke-direct {p2, v2, v0}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v1, p2}, Ljava/io/File;->renameTo(Ljava/io/File;)Z

    move-result p2
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-eqz p2, :cond_3

    .line 144
    nop

    .line 145
    invoke-static {v1}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    .line 144
    return-object p1

    .line 143
    :cond_3
    :try_start_1
    new-instance p1, Ljava/io/IOException;

    invoke-direct {p1}, Ljava/io/IOException;-><init>()V

    throw p1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 145
    :catchall_0
    move-exception p1

    invoke-static {v1}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    throw p1
.end method

.method private static directory(Ljava/io/File;)V
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 188
    invoke-virtual {p0}, Ljava/io/File;->isDirectory()Z

    move-result v0

    if-nez v0, :cond_1

    invoke-virtual {p0}, Ljava/io/File;->mkdirs()Z

    move-result p0

    if-eqz p0, :cond_0

    goto :goto_0

    :cond_0
    new-instance p0, Ljava/io/IOException;

    invoke-direct {p0}, Ljava/io/IOException;-><init>()V

    throw p0

    .line 189
    :cond_1
    :goto_0
    return-void
.end method

.method private static erase(Ljava/io/File;)V
    .locals 4

    .line 293
    invoke-virtual {p0}, Ljava/io/File;->listFiles()[Ljava/io/File;

    move-result-object v0

    .line 294
    if-eqz v0, :cond_0

    array-length v1, v0

    const/4 v2, 0x0

    :goto_0
    if-ge v2, v1, :cond_0

    aget-object v3, v0, v2

    invoke-static {v3}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    .line 295
    :cond_0
    invoke-virtual {p0}, Ljava/io/File;->delete()Z

    .line 296
    return-void
.end method

.method private export(Ljava/io/File;Lorg/json/JSONObject;)Z
    .locals 11
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 362
    const-string v0, "entry"

    iget-object v1, p0, Ltt/xinjian/cn/ProjectFiles;->exportZip:Ljava/io/File;

    if-nez v1, :cond_4

    .line 363
    iget-object v1, p0, Ltt/xinjian/cn/ProjectFiles;->activity:Landroid/app/Activity;

    invoke-virtual {v1}, Landroid/app/Activity;->getCacheDir()Ljava/io/File;

    move-result-object v1

    const-string v2, "xj-export-"

    const-string v3, ".zip"

    invoke-static {v2, v3, v1}, Ljava/io/File;->createTempFile(Ljava/lang/String;Ljava/lang/String;Ljava/io/File;)Ljava/io/File;

    move-result-object v1

    .line 364
    nop

    .line 366
    :try_start_0
    invoke-static {p1}, Ltt/xinjian/cn/ProjectFiles;->tree(Ljava/io/File;)Lorg/json/JSONArray;

    move-result-object v2

    .line 367
    nop

    .line 368
    new-instance v3, Ljava/util/zip/ZipOutputStream;

    new-instance v4, Ljava/io/BufferedOutputStream;

    new-instance v5, Ljava/io/FileOutputStream;

    invoke-direct {v5, v1}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V

    invoke-direct {v4, v5}, Ljava/io/BufferedOutputStream;-><init>(Ljava/io/OutputStream;)V

    invoke-direct {v3, v4}, Ljava/util/zip/ZipOutputStream;-><init>(Ljava/io/OutputStream;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_4

    .line 369
    :try_start_1
    new-instance v4, Ljava/util/zip/ZipEntry;

    const-string v5, ".xinjian-project.json"

    invoke-direct {v4, v5}, Ljava/util/zip/ZipEntry;-><init>(Ljava/lang/String;)V

    invoke-virtual {v3, v4}, Ljava/util/zip/ZipOutputStream;->putNextEntry(Ljava/util/zip/ZipEntry;)V

    .line 370
    new-instance v4, Lorg/json/JSONObject;

    invoke-direct {v4}, Lorg/json/JSONObject;-><init>()V

    invoke-virtual {p2, v0}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v4, v0, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    invoke-virtual {v0}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object v0

    sget-object v4, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {v0, v4}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object v0

    invoke-virtual {v3, v0}, Ljava/util/zip/ZipOutputStream;->write([B)V

    .line 371
    invoke-virtual {v3}, Ljava/util/zip/ZipOutputStream;->closeEntry()V

    .line 372
    const-wide/16 v4, 0x0

    const/4 v0, 0x0

    :goto_0
    invoke-virtual {v2}, Lorg/json/JSONArray;->length()I

    move-result v6

    if-ge v0, v6, :cond_2

    .line 373
    invoke-virtual {v2, v0}, Lorg/json/JSONArray;->getJSONObject(I)Lorg/json/JSONObject;

    move-result-object v6

    .line 374
    const-string v7, "path"

    invoke-virtual {v6, v7}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    .line 375
    const-string v8, "directory"

    invoke-virtual {v6, v8}, Lorg/json/JSONObject;->getBoolean(Ljava/lang/String;)Z

    move-result v6

    .line 376
    new-instance v8, Ljava/util/zip/ZipEntry;

    if-eqz v6, :cond_0

    new-instance v9, Ljava/lang/StringBuilder;

    invoke-direct {v9}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v9, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v9

    const-string v10, "/"

    invoke-virtual {v9, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v9

    invoke-virtual {v9}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v9

    goto :goto_1

    :cond_0
    move-object v9, v7

    :goto_1
    invoke-direct {v8, v9}, Ljava/util/zip/ZipEntry;-><init>(Ljava/lang/String;)V

    invoke-virtual {v3, v8}, Ljava/util/zip/ZipOutputStream;->putNextEntry(Ljava/util/zip/ZipEntry;)V

    .line 377
    if-nez v6, :cond_1

    .line 378
    new-instance v6, Ljava/io/FileInputStream;

    invoke-static {p1, v7}, Ltt/xinjian/cn/ProjectFiles;->resolve(Ljava/io/File;Ljava/lang/String;)Ljava/io/File;

    move-result-object v7

    invoke-direct {v6, v7}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_2

    .line 379
    const-wide/32 v7, 0x4000000

    sub-long/2addr v7, v4

    :try_start_2
    invoke-static {v6, v3, v7, v8}, Ltt/xinjian/cn/ProjectFiles;->transfer(Ljava/io/InputStream;Ljava/io/OutputStream;J)J

    move-result-wide v7
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    add-long/2addr v4, v7

    .line 380
    :try_start_3
    invoke-virtual {v6}, Ljava/io/InputStream;->close()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_2

    goto :goto_3

    .line 378
    :catchall_0
    move-exception p1

    :try_start_4
    invoke-virtual {v6}, Ljava/io/InputStream;->close()V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_1

    goto :goto_2

    :catchall_1
    move-exception p2

    :try_start_5
    invoke-virtual {p1, p2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_2
    throw p1

    .line 382
    :cond_1
    :goto_3
    invoke-virtual {v3}, Ljava/util/zip/ZipOutputStream;->closeEntry()V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_2

    .line 372
    add-int/lit8 v0, v0, 0x1

    goto :goto_0

    .line 384
    :cond_2
    :try_start_6
    invoke-virtual {v3}, Ljava/util/zip/ZipOutputStream;->close()V

    .line 385
    invoke-virtual {v1}, Ljava/io/File;->length()J

    move-result-wide v2

    const-wide/32 v4, 0x2000000

    cmp-long p1, v2, v4

    if-gtz p1, :cond_3

    .line 386
    const-string p1, "name"

    invoke-virtual {p2, p1}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 387
    iput-object v1, p0, Ltt/xinjian/cn/ProjectFiles;->exportZip:Ljava/io/File;

    .line 388
    iget-object p2, p0, Ltt/xinjian/cn/ProjectFiles;->activity:Landroid/app/Activity;

    new-instance v0, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda0;

    invoke-direct {v0, p0, p1}, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda0;-><init>(Ltt/xinjian/cn/ProjectFiles;Ljava/lang/String;)V

    invoke-virtual {p2, v0}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 394
    nop

    .line 395
    nop

    .line 396
    nop

    .line 395
    const/4 p1, 0x1

    return p1

    .line 385
    :cond_3
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p2, "ZIP \u8d85\u8fc7 32 MiB\u3002"

    invoke-direct {p1, p2}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_4

    .line 368
    :catchall_2
    move-exception p1

    :try_start_7
    invoke-virtual {v3}, Ljava/util/zip/ZipOutputStream;->close()V
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_3

    goto :goto_4

    :catchall_3
    move-exception p2

    :try_start_8
    invoke-virtual {p1, p2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_4
    throw p1
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_4

    .line 396
    :catchall_4
    move-exception p1

    invoke-virtual {v1}, Ljava/io/File;->delete()Z

    throw p1

    .line 362
    :cond_4
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p2, "\u8bf7\u5148\u5b8c\u6210\u6b63\u5728\u8fdb\u884c\u7684\u5de5\u7a0b\u5bfc\u51fa\u3002"

    invoke-direct {p1, p2}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private static fail(Ljava/lang/String;)Z
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ltt/xinjian/cn/ProjectFiles$ProjectError;
        }
    .end annotation

    .line 191
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-direct {v0, p0}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method private finish(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/Object;
    .locals 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 317
    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles;->tokenMatches(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_0

    iget-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;

    invoke-virtual {v0}, Ljava/io/File;->length()J

    move-result-wide v0

    iget v2, p0, Ltt/xinjian/cn/ProjectFiles;->importLength:I

    int-to-long v2, v2

    cmp-long v4, v0, v2

    if-nez v4, :cond_0

    .line 318
    :try_start_0
    iget-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;

    invoke-direct {p0, p2, v0}, Ltt/xinjian/cn/ProjectFiles;->create(Ljava/lang/String;Ljava/io/File;)Lorg/json/JSONObject;

    move-result-object p2
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles;->cancel(Ljava/lang/String;)V

    return-object p2

    :catchall_0
    move-exception p2

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles;->cancel(Ljava/lang/String;)V

    throw p2

    .line 317
    :cond_0
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p2, "ZIP \u672a\u5b8c\u6574\u8bfb\u53d6\u3002"

    invoke-direct {p1, p2}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method static synthetic lambda$children$0(Ljava/io/File;Ljava/io/File;)I
    .locals 0

    .line 183
    invoke-virtual {p0}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p1}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p0, p1}, Ljava/lang/String;->compareTo(Ljava/lang/String;)I

    move-result p0

    return p0
.end method

.method private list()Lorg/json/JSONArray;
    .locals 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 119
    new-instance v0, Lorg/json/JSONArray;

    invoke-direct {v0}, Lorg/json/JSONArray;-><init>()V

    .line 120
    iget-object v1, p0, Ltt/xinjian/cn/ProjectFiles;->root:Ljava/io/File;

    invoke-static {v1}, Ltt/xinjian/cn/ProjectFiles;->children(Ljava/io/File;)[Ljava/io/File;

    move-result-object v1

    array-length v2, v1

    const/4 v3, 0x0

    :goto_0
    if-ge v3, v2, :cond_1

    aget-object v4, v1, v3

    .line 121
    invoke-virtual {v4}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object v5

    const-string v6, "[a-f0-9-]{36}"

    invoke-virtual {v5, v6}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v5

    if-nez v5, :cond_0

    goto :goto_1

    .line 122
    :cond_0
    :try_start_0
    invoke-static {v4}, Ltt/xinjian/cn/ProjectFiles;->metadata(Ljava/io/File;)Lorg/json/JSONObject;

    move-result-object v4

    invoke-virtual {v0, v4}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_1
    .catch Lorg/json/JSONException; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_1

    :catch_0
    move-exception v4

    goto :goto_1

    :catch_1
    move-exception v4

    .line 120
    :goto_1
    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    .line 124
    :cond_1
    return-object v0
.end method

.method private static metadata(Ljava/io/File;)Lorg/json/JSONObject;
    .locals 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 207
    new-instance v0, Landroid/util/AtomicFile;

    new-instance v1, Ljava/io/File;

    const-string v2, "info.json"

    invoke-direct {v1, p0, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-direct {v0, v1}, Landroid/util/AtomicFile;-><init>(Ljava/io/File;)V

    .line 208
    invoke-virtual {v0}, Landroid/util/AtomicFile;->openRead()Ljava/io/FileInputStream;

    move-result-object p0

    :try_start_0
    new-instance v0, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v0}, Ljava/io/ByteArrayOutputStream;-><init>()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    .line 209
    const-wide/16 v1, 0x4000

    :try_start_1
    invoke-static {p0, v0, v1, v2}, Ltt/xinjian/cn/ProjectFiles;->transfer(Ljava/io/InputStream;Ljava/io/OutputStream;J)J

    .line 210
    new-instance v1, Lorg/json/JSONObject;

    new-instance v2, Ljava/lang/String;

    invoke-virtual {v0}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object v3

    sget-object v4, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-direct {v2, v3, v4}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V

    invoke-direct {v1, v2}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 211
    :try_start_2
    invoke-virtual {v0}, Ljava/io/ByteArrayOutputStream;->close()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    if-eqz p0, :cond_0

    invoke-virtual {p0}, Ljava/io/InputStream;->close()V

    .line 210
    :cond_0
    return-object v1

    .line 208
    :catchall_0
    move-exception v1

    :try_start_3
    invoke-virtual {v0}, Ljava/io/ByteArrayOutputStream;->close()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_1

    goto :goto_0

    :catchall_1
    move-exception v0

    :try_start_4
    invoke-virtual {v1, v0}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_0
    throw v1
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_2

    :catchall_2
    move-exception v0

    if-eqz p0, :cond_1

    :try_start_5
    invoke-virtual {p0}, Ljava/io/InputStream;->close()V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_3

    goto :goto_1

    :catchall_3
    move-exception p0

    invoke-virtual {v0, p0}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_1
    :goto_1
    throw v0
.end method

.method private notifyExport(Ljava/lang/String;)V
    .locals 2

    .line 422
    iget-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->activity:Landroid/app/Activity;

    new-instance v1, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda2;

    invoke-direct {v1, p0, p1}, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda2;-><init>(Ltt/xinjian/cn/ProjectFiles;Ljava/lang/String;)V

    invoke-virtual {v0, v1}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 425
    return-void
.end method

.method private project(Ljava/lang/String;)Ljava/io/File;
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 149
    const-string v0, "[a-f0-9]{8}(-[a-f0-9]{4}){3}-[a-f0-9]{12}"

    invoke-virtual {p1, v0}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v0

    const-string v1, "\u5de5\u7a0b\u4e0d\u5b58\u5728\u3002"

    if-eqz v0, :cond_1

    .line 150
    new-instance v0, Ljava/io/File;

    iget-object v2, p0, Ltt/xinjian/cn/ProjectFiles;->root:Ljava/io/File;

    invoke-direct {v0, v2, p1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 151
    invoke-virtual {v0}, Ljava/io/File;->isDirectory()Z

    move-result p1

    if-eqz p1, :cond_0

    .line 152
    return-object v0

    .line 151
    :cond_0
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-direct {p1, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1

    .line 149
    :cond_1
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-direct {p1, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private relocate(Ljava/io/File;Ljava/io/File;Lorg/json/JSONObject;Ljava/io/File;Ljava/lang/String;Ljava/lang/String;Z)Z
    .locals 6
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 245
    invoke-virtual {p4}, Ljava/io/File;->exists()Z

    move-result v0

    if-eqz v0, :cond_d

    .line 246
    invoke-virtual {p6}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_0

    new-instance v0, Ljava/io/File;

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, ".trash-"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-static {}, Ljava/util/UUID;->randomUUID()Ljava/util/UUID;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v0, p1, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    goto :goto_0

    :cond_0
    invoke-static {p2, p6}, Ltt/xinjian/cn/ProjectFiles;->resolve(Ljava/io/File;Ljava/lang/String;)Ljava/io/File;

    move-result-object v0

    .line 247
    :goto_0
    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->requireParent(Ljava/io/File;)V

    .line 248
    invoke-virtual {v0}, Ljava/io/File;->exists()Z

    move-result v1

    if-nez v1, :cond_c

    .line 249
    invoke-virtual {v0}, Ljava/io/File;->getCanonicalPath()Ljava/lang/String;

    move-result-object v1

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p4}, Ljava/io/File;->getCanonicalPath()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    sget-object v3, Ljava/io/File;->separator:Ljava/lang/String;

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v1

    if-nez v1, :cond_b

    .line 252
    invoke-virtual {p4}, Ljava/io/File;->isDirectory()Z

    move-result v1

    if-eqz v1, :cond_1

    invoke-virtual {p6}, Ljava/lang/String;->isEmpty()Z

    move-result v1

    if-nez v1, :cond_1

    invoke-static {p4}, Ltt/xinjian/cn/ProjectFiles;->tree(Ljava/io/File;)Lorg/json/JSONArray;

    move-result-object v1

    goto :goto_1

    :cond_1
    new-instance v1, Lorg/json/JSONArray;

    invoke-direct {v1}, Lorg/json/JSONArray;-><init>()V

    .line 253
    :goto_1
    const/4 v2, 0x0

    :goto_2
    invoke-virtual {v1}, Lorg/json/JSONArray;->length()I

    move-result v3

    const-string v4, "/"

    if-ge v2, v3, :cond_2

    .line 254
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v3, p6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v1, v2}, Lorg/json/JSONArray;->getJSONObject(I)Lorg/json/JSONObject;

    move-result-object v4

    const-string v5, "path"

    invoke-virtual {v4, v5}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-static {v3}, Ltt/xinjian/cn/ProjectFiles;->validatePath(Ljava/lang/String;)V

    .line 253
    add-int/lit8 v2, v2, 0x1

    goto :goto_2

    .line 256
    :cond_2
    const/4 v2, 0x1

    if-eqz p7, :cond_4

    .line 257
    invoke-virtual {v1}, Lorg/json/JSONArray;->length()I

    move-result p3

    add-int/2addr p3, v2

    invoke-static {p2, p3}, Ltt/xinjian/cn/ProjectFiles;->requireRoom(Ljava/io/File;I)V

    .line 258
    new-instance p2, Ljava/io/File;

    new-instance p3, Ljava/lang/StringBuilder;

    invoke-direct {p3}, Ljava/lang/StringBuilder;-><init>()V

    const-string p5, ".copy-"

    invoke-virtual {p3, p5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p3

    invoke-static {}, Ljava/util/UUID;->randomUUID()Ljava/util/UUID;

    move-result-object p5

    invoke-virtual {p3, p5}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object p3

    invoke-virtual {p3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p3

    invoke-direct {p2, p1, p3}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 260
    const-wide/32 p5, 0x4000000

    :try_start_0
    invoke-static {p4, p2, p5, p6}, Ltt/xinjian/cn/ProjectFiles;->copy(Ljava/io/File;Ljava/io/File;J)J

    .line 261
    invoke-virtual {p2, v0}, Ljava/io/File;->renameTo(Ljava/io/File;)Z

    move-result p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-eqz p1, :cond_3

    .line 262
    invoke-static {p2}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    .line 263
    return v2

    .line 261
    :cond_3
    :try_start_1
    new-instance p1, Ljava/io/IOException;

    invoke-direct {p1}, Ljava/io/IOException;-><init>()V

    throw p1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 262
    :catchall_0
    move-exception p1

    invoke-static {p2}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    throw p1

    .line 265
    :cond_4
    const-string p2, "entry"

    invoke-virtual {p3, p2}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p7

    .line 266
    invoke-virtual {p4, v0}, Ljava/io/File;->renameTo(Ljava/io/File;)Z

    move-result v1

    if-eqz v1, :cond_a

    .line 268
    :try_start_2
    invoke-virtual {p7, p5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_5

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v1, p5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {p7, v1}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_7

    .line 269
    :cond_5
    invoke-virtual {p6}, Ljava/lang/String;->isEmpty()Z

    move-result v1

    if-eqz v1, :cond_6

    const-string p5, ""

    goto :goto_3

    :cond_6
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v1, p6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {p5}, Ljava/lang/String;->length()I

    move-result p5

    invoke-virtual {p7, p5}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object p5

    invoke-virtual {v1, p5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p5

    invoke-virtual {p5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p5

    :goto_3
    invoke-virtual {p3, p2, p5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 270
    invoke-static {p1, p3}, Ltt/xinjian/cn/ProjectFiles;->save(Ljava/io/File;Lorg/json/JSONObject;)V
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_0

    .line 275
    :cond_7
    nop

    .line 276
    invoke-virtual {p6}, Ljava/lang/String;->isEmpty()Z

    move-result p1

    if-eqz p1, :cond_8

    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    .line 277
    :cond_8
    return v2

    .line 272
    :catch_0
    move-exception p1

    .line 273
    invoke-virtual {v0, p4}, Ljava/io/File;->renameTo(Ljava/io/File;)Z

    move-result p2

    if-nez p2, :cond_9

    new-instance p2, Ljava/io/IOException;

    const-string p3, "Rollback failed"

    invoke-direct {p2, p3, p1}, Ljava/io/IOException;-><init>(Ljava/lang/String;Ljava/lang/Throwable;)V

    throw p2

    .line 274
    :cond_9
    throw p1

    .line 266
    :cond_a
    new-instance p1, Ljava/io/IOException;

    invoke-direct {p1}, Ljava/io/IOException;-><init>()V

    throw p1

    .line 250
    :cond_b
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p2, "\u4e0d\u80fd\u79fb\u5230\u81ea\u5df1\u7684\u5b50\u76ee\u5f55\u3002"

    invoke-direct {p1, p2}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1

    .line 248
    :cond_c
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p2, "\u76ee\u6807\u5df2\u6709\u540c\u540d\u6587\u4ef6\u6216\u6587\u4ef6\u5939\u3002"

    invoke-direct {p1, p2}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1

    .line 245
    :cond_d
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p2, "\u6587\u4ef6\u6216\u6587\u4ef6\u5939\u5df2\u4e0d\u5b58\u5728\u3002"

    invoke-direct {p1, p2}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private static requireParent(Ljava/io/File;)V
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ltt/xinjian/cn/ProjectFiles$ProjectError;
        }
    .end annotation

    .line 177
    invoke-virtual {p0}, Ljava/io/File;->getParentFile()Ljava/io/File;

    move-result-object p0

    invoke-virtual {p0}, Ljava/io/File;->isDirectory()Z

    move-result p0

    if-eqz p0, :cond_0

    .line 178
    return-void

    .line 177
    :cond_0
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v0, "\u76ee\u6807\u6587\u4ef6\u5939\u4e0d\u5b58\u5728\u3002"

    invoke-direct {p0, v0}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method private static requireRoom(Ljava/io/File;I)V
    .locals 0
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 230
    invoke-static {p0}, Ltt/xinjian/cn/ProjectFiles;->tree(Ljava/io/File;)Lorg/json/JSONArray;

    move-result-object p0

    invoke-virtual {p0}, Lorg/json/JSONArray;->length()I

    move-result p0

    add-int/2addr p0, p1

    const/16 p1, 0x1000

    if-gt p0, p1, :cond_0

    .line 231
    return-void

    .line 230
    :cond_0
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p1, "\u5de5\u7a0b\u6700\u591a\u5305\u542b 4096 \u9879\u3002"

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method private static resolve(Ljava/io/File;Ljava/lang/String;)Ljava/io/File;
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 161
    invoke-static {p1}, Ltt/xinjian/cn/ProjectFiles;->validatePath(Ljava/lang/String;)V

    .line 162
    new-instance v0, Ljava/io/File;

    invoke-direct {v0, p0, p1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 163
    invoke-virtual {v0}, Ljava/io/File;->getCanonicalPath()Ljava/lang/String;

    move-result-object v1

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p0}, Ljava/io/File;->getCanonicalPath()Ljava/lang/String;

    move-result-object p0

    invoke-virtual {v2, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    sget-object v2, Ljava/io/File;->separator:Ljava/lang/String;

    invoke-virtual {p0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-virtual {v1, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_0

    .line 166
    return-object v0

    .line 164
    :cond_0
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p1, "\u6587\u4ef6\u8def\u5f84\u8d85\u51fa\u5de5\u7a0b\u76ee\u5f55\u3002"

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method private run(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/Object;
    .locals 17
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 57
    move-object/from16 v9, p0

    move-object/from16 v0, p1

    move-object/from16 v1, p2

    move-object/from16 v6, p3

    move-object/from16 v7, p4

    iget-object v2, v9, Ltt/xinjian/cn/ProjectFiles;->root:Ljava/io/File;

    invoke-static {v2}, Ltt/xinjian/cn/ProjectFiles;->directory(Ljava/io/File;)V

    .line 58
    invoke-virtual/range {p1 .. p1}, Ljava/lang/String;->hashCode()I

    move-result v2

    const/4 v4, 0x5

    const/4 v5, 0x3

    const/4 v8, 0x2

    const/4 v10, 0x0

    const/4 v11, 0x1

    .line 64
    invoke-static {v11}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v12

    .line 58
    const/4 v13, -0x1

    sparse-switch v2, :sswitch_data_0

    :cond_0
    goto :goto_0

    :sswitch_0
    const-string v2, "importFinish"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_0

    const/4 v2, 0x4

    goto :goto_1

    :sswitch_1
    const-string v2, "importCancel"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_0

    const/4 v2, 0x5

    goto :goto_1

    :sswitch_2
    const-string v2, "importChunk"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_0

    const/4 v2, 0x3

    goto :goto_1

    :sswitch_3
    const-string v2, "importBegin"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_0

    const/4 v2, 0x2

    goto :goto_1

    :sswitch_4
    const-string v2, "list"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_0

    const/4 v2, 0x0

    goto :goto_1

    :sswitch_5
    const-string v2, "create"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_0

    const/4 v2, 0x1

    goto :goto_1

    :goto_0
    const/4 v2, -0x1

    :goto_1
    packed-switch v2, :pswitch_data_0

    .line 66
    invoke-direct {v9, v1}, Ltt/xinjian/cn/ProjectFiles;->project(Ljava/lang/String;)Ljava/io/File;

    move-result-object v2

    .line 67
    new-instance v14, Ljava/io/File;

    const-string v1, "files"

    invoke-direct {v14, v2, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 68
    invoke-static {v2}, Ltt/xinjian/cn/ProjectFiles;->metadata(Ljava/io/File;)Lorg/json/JSONObject;

    move-result-object v15

    .line 69
    const-string v1, "tree"

    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_1

    const-string v0, "nodes"

    invoke-static {v14}, Ltt/xinjian/cn/ProjectFiles;->tree(Ljava/io/File;)Lorg/json/JSONArray;

    move-result-object v1

    invoke-virtual {v15, v0, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    return-object v0

    .line 64
    :pswitch_0
    invoke-direct {v9, v1}, Ltt/xinjian/cn/ProjectFiles;->cancel(Ljava/lang/String;)V

    return-object v12

    .line 63
    :pswitch_1
    invoke-direct {v9, v1, v6}, Ltt/xinjian/cn/ProjectFiles;->finish(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    return-object v0

    .line 62
    :pswitch_2
    invoke-direct {v9, v1, v6, v7}, Ltt/xinjian/cn/ProjectFiles;->append(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Z

    move-result v0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    return-object v0

    .line 61
    :pswitch_3
    invoke-direct {v9, v6}, Ltt/xinjian/cn/ProjectFiles;->begin(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    return-object v0

    .line 60
    :pswitch_4
    const/4 v0, 0x0

    invoke-direct {v9, v6, v0}, Ltt/xinjian/cn/ProjectFiles;->create(Ljava/lang/String;Ljava/io/File;)Lorg/json/JSONObject;

    move-result-object v0

    return-object v0

    .line 59
    :pswitch_5
    invoke-direct/range {p0 .. p0}, Ltt/xinjian/cn/ProjectFiles;->list()Lorg/json/JSONArray;

    move-result-object v0

    return-object v0

    .line 70
    :cond_1
    const-string v1, "open"

    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_2

    .line 71
    const-string v0, "opened"

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v3

    invoke-virtual {v15, v0, v3, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    .line 72
    invoke-static {v2, v15}, Ltt/xinjian/cn/ProjectFiles;->save(Ljava/io/File;Lorg/json/JSONObject;)V

    .line 73
    return-object v15

    .line 75
    :cond_2
    const-string v1, "export"

    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_3

    invoke-direct {v9, v14, v15}, Ltt/xinjian/cn/ProjectFiles;->export(Ljava/io/File;Lorg/json/JSONObject;)Z

    move-result v0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    return-object v0

    .line 76
    :cond_3
    invoke-static {v14, v6}, Ltt/xinjian/cn/ProjectFiles;->resolve(Ljava/io/File;Ljava/lang/String;)Ljava/io/File;

    move-result-object v1

    .line 77
    invoke-virtual/range {p1 .. p1}, Ljava/lang/String;->hashCode()I

    move-result v16

    const-string v3, "entry"

    sparse-switch v16, :sswitch_data_1

    :cond_4
    goto :goto_2

    :sswitch_6
    const-string v4, "write"

    invoke-virtual {v0, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_4

    const/4 v0, 0x3

    goto :goto_3

    :sswitch_7
    const-string v4, "mkdir"

    invoke-virtual {v0, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_4

    const/4 v0, 0x0

    goto :goto_3

    :sswitch_8
    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_4

    const/4 v0, 0x4

    goto :goto_3

    :sswitch_9
    const-string v4, "read"

    invoke-virtual {v0, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_4

    const/4 v0, 0x2

    goto :goto_3

    :sswitch_a
    const-string v4, "move"

    invoke-virtual {v0, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_4

    const/4 v0, 0x6

    goto :goto_3

    :sswitch_b
    const-string v4, "make"

    invoke-virtual {v0, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_4

    const/4 v0, 0x1

    goto :goto_3

    :sswitch_c
    const-string v4, "copy"

    invoke-virtual {v0, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_4

    const/4 v0, 0x7

    goto :goto_3

    :sswitch_d
    const-string v5, "delete"

    invoke-virtual {v0, v5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_4

    const/4 v0, 0x5

    goto :goto_3

    :goto_2
    const/4 v0, -0x1

    :goto_3
    const-string v4, "\u8bf7\u586b\u5199\u76ee\u6807\u8def\u5f84\u3002"

    const-string v5, "\u540d\u79f0\u5df2\u5b58\u5728\u3002"

    const/high16 v8, 0x800000

    packed-switch v0, :pswitch_data_1

    .line 114
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u672a\u77e5\u5de5\u7a0b\u64cd\u4f5c\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 112
    :pswitch_6
    invoke-virtual/range {p4 .. p4}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-nez v0, :cond_5

    .line 113
    const/4 v8, 0x1

    move-object v0, v1

    move-object/from16 v1, p0

    move-object v3, v14

    move-object v4, v15

    move-object v5, v0

    move-object/from16 v6, p3

    move-object/from16 v7, p4

    invoke-direct/range {v1 .. v8}, Ltt/xinjian/cn/ProjectFiles;->relocate(Ljava/io/File;Ljava/io/File;Lorg/json/JSONObject;Ljava/io/File;Ljava/lang/String;Ljava/lang/String;Z)Z

    move-result v0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    return-object v0

    .line 112
    :cond_5
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-direct {v0, v4}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 109
    :pswitch_7
    move-object v0, v1

    invoke-virtual/range {p4 .. p4}, Ljava/lang/String;->isEmpty()Z

    move-result v1

    if-nez v1, :cond_6

    .line 110
    const/4 v8, 0x0

    move-object/from16 v1, p0

    move-object v3, v14

    move-object v4, v15

    move-object v5, v0

    move-object/from16 v6, p3

    move-object/from16 v7, p4

    invoke-direct/range {v1 .. v8}, Ltt/xinjian/cn/ProjectFiles;->relocate(Ljava/io/File;Ljava/io/File;Lorg/json/JSONObject;Ljava/io/File;Ljava/lang/String;Ljava/lang/String;Z)Z

    move-result v0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    return-object v0

    .line 109
    :cond_6
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-direct {v0, v4}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 107
    :pswitch_8
    move-object v0, v1

    const-string v7, ""

    const/4 v8, 0x0

    move-object/from16 v1, p0

    move-object v3, v14

    move-object v4, v15

    move-object v5, v0

    move-object/from16 v6, p3

    invoke-direct/range {v1 .. v8}, Ltt/xinjian/cn/ProjectFiles;->relocate(Ljava/io/File;Ljava/io/File;Lorg/json/JSONObject;Ljava/io/File;Ljava/lang/String;Ljava/lang/String;Z)Z

    move-result v0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    return-object v0

    .line 102
    :pswitch_9
    move-object v0, v1

    invoke-virtual {v0}, Ljava/io/File;->isFile()Z

    move-result v0

    if-eqz v0, :cond_7

    .line 103
    invoke-virtual {v15, v3, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 104
    invoke-static {v2, v15}, Ltt/xinjian/cn/ProjectFiles;->save(Ljava/io/File;Lorg/json/JSONObject;)V

    .line 105
    return-object v12

    .line 102
    :cond_7
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u5165\u53e3\u5fc5\u987b\u662f\u5de5\u7a0b\u4e2d\u7684\u6587\u4ef6\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 92
    :pswitch_a
    move-object v0, v1

    invoke-virtual {v0}, Ljava/io/File;->isFile()Z

    move-result v1

    if-eqz v1, :cond_a

    .line 93
    sget-object v1, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {v7, v1}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object v1

    .line 94
    array-length v3, v1

    if-gt v3, v8, :cond_9

    .line 95
    const-string v3, ".write-"

    const-string v4, ".tmp"

    invoke-static {v3, v4, v2}, Ljava/io/File;->createTempFile(Ljava/lang/String;Ljava/lang/String;Ljava/io/File;)Ljava/io/File;

    move-result-object v2

    .line 97
    :try_start_0
    new-instance v3, Ljava/io/FileOutputStream;

    invoke-direct {v3, v2}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    :try_start_1
    invoke-virtual {v3, v1}, Ljava/io/FileOutputStream;->write([B)V

    invoke-virtual {v3}, Ljava/io/FileOutputStream;->getFD()Ljava/io/FileDescriptor;

    move-result-object v1

    invoke-virtual {v1}, Ljava/io/FileDescriptor;->sync()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    :try_start_2
    invoke-virtual {v3}, Ljava/io/FileOutputStream;->close()V

    .line 98
    invoke-virtual {v2, v0}, Ljava/io/File;->renameTo(Ljava/io/File;)Z

    move-result v0
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    if-eqz v0, :cond_8

    .line 99
    invoke-virtual {v2}, Ljava/io/File;->delete()Z

    .line 100
    return-object v12

    .line 98
    :cond_8
    :try_start_3
    new-instance v0, Ljava/io/IOException;

    invoke-direct {v0}, Ljava/io/IOException;-><init>()V

    throw v0
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_2

    .line 97
    :catchall_0
    move-exception v0

    move-object v1, v0

    :try_start_4
    invoke-virtual {v3}, Ljava/io/FileOutputStream;->close()V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_1

    goto :goto_4

    :catchall_1
    move-exception v0

    move-object v3, v0

    :try_start_5
    invoke-virtual {v1, v3}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_4
    throw v1
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_2

    .line 99
    :catchall_2
    move-exception v0

    invoke-virtual {v2}, Ljava/io/File;->delete()Z

    throw v0

    .line 94
    :cond_9
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u53ef\u7f16\u8f91\u6587\u672c\u6700\u5927\u4e3a 8 MiB\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 92
    :cond_a
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u6587\u4ef6\u5df2\u4e0d\u5b58\u5728\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 88
    :pswitch_b
    move-object v0, v1

    invoke-static {v0, v8}, Ltt/xinjian/cn/ProjectFiles;->text(Ljava/io/File;I)Ljava/lang/String;

    move-result-object v0

    .line 89
    invoke-virtual {v0, v10}, Ljava/lang/String;->indexOf(I)I

    move-result v1

    if-gez v1, :cond_b

    .line 90
    return-object v0

    .line 89
    :cond_b
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u8fd9\u4e2a\u6587\u4ef6\u542b\u6709\u4e8c\u8fdb\u5236\u5185\u5bb9\uff0c\u53ef\u4ee5\u968f\u5de5\u7a0b\u539f\u6837\u5bfc\u51fa\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 83
    :pswitch_c
    move-object v0, v1

    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->requireParent(Ljava/io/File;)V

    .line 84
    invoke-static {v14, v11}, Ltt/xinjian/cn/ProjectFiles;->requireRoom(Ljava/io/File;I)V

    .line 85
    invoke-virtual {v0}, Ljava/io/File;->createNewFile()Z

    move-result v0

    if-eqz v0, :cond_c

    .line 86
    return-object v12

    .line 85
    :cond_c
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-direct {v0, v5}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 79
    :pswitch_d
    move-object v0, v1

    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->requireParent(Ljava/io/File;)V

    .line 80
    invoke-static {v14, v11}, Ltt/xinjian/cn/ProjectFiles;->requireRoom(Ljava/io/File;I)V

    .line 81
    invoke-virtual {v0}, Ljava/io/File;->mkdir()Z

    move-result v0

    if-nez v0, :cond_d

    invoke-static {v5}, Ltt/xinjian/cn/ProjectFiles;->fail(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_e

    :cond_d
    const/4 v10, 0x1

    :cond_e
    invoke-static {v10}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    return-object v0

    nop

    :sswitch_data_0
    .sparse-switch
        -0x509a5f04 -> :sswitch_5
        0x32b09e -> :sswitch_4
        0x55ef9404 -> :sswitch_3
        0x55ff3dc8 -> :sswitch_2
        0x69827e7f -> :sswitch_1
        0x6f11dc98 -> :sswitch_0
    .end sparse-switch

    :pswitch_data_0
    .packed-switch 0x0
        :pswitch_5
        :pswitch_4
        :pswitch_3
        :pswitch_2
        :pswitch_1
        :pswitch_0
    .end packed-switch

    :sswitch_data_1
    .sparse-switch
        -0x4f997a55 -> :sswitch_d
        0x2eaf75 -> :sswitch_c
        0x3305ee -> :sswitch_b
        0x333bd1 -> :sswitch_a
        0x355996 -> :sswitch_9
        0x5c30872 -> :sswitch_8
        0x6322a2f -> :sswitch_7
        0x6c257df -> :sswitch_6
    .end sparse-switch

    :pswitch_data_1
    .packed-switch 0x0
        :pswitch_d
        :pswitch_c
        :pswitch_b
        :pswitch_a
        :pswitch_9
        :pswitch_8
        :pswitch_7
        :pswitch_6
    .end packed-switch
.end method

.method private static save(Ljava/io/File;Lorg/json/JSONObject;)V
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 215
    new-instance v0, Landroid/util/AtomicFile;

    new-instance v1, Ljava/io/File;

    const-string v2, "info.json"

    invoke-direct {v1, p0, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-direct {v0, v1}, Landroid/util/AtomicFile;-><init>(Ljava/io/File;)V

    .line 216
    invoke-virtual {v0}, Landroid/util/AtomicFile;->startWrite()Ljava/io/FileOutputStream;

    move-result-object p0

    .line 218
    :try_start_0
    invoke-virtual {p1}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p1

    sget-object v1, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {p1, v1}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p1

    invoke-virtual {p0, p1}, Ljava/io/FileOutputStream;->write([B)V

    .line 219
    invoke-virtual {v0, p0}, Landroid/util/AtomicFile;->finishWrite(Ljava/io/FileOutputStream;)V
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_0

    .line 220
    nop

    .line 221
    return-void

    .line 220
    :catch_0
    move-exception p1

    invoke-virtual {v0, p0}, Landroid/util/AtomicFile;->failWrite(Ljava/io/FileOutputStream;)V

    throw p1
.end method

.method private static text(Ljava/io/File;I)Ljava/lang/String;
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 194
    invoke-virtual {p0}, Ljava/io/File;->isFile()Z

    move-result v0

    if-eqz v0, :cond_0

    .line 195
    new-instance v0, Ljava/io/FileInputStream;

    invoke-direct {v0, p0}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V

    :try_start_0
    new-instance p0, Ljava/io/ByteArrayOutputStream;

    invoke-direct {p0}, Ljava/io/ByteArrayOutputStream;-><init>()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    .line 196
    int-to-long v1, p1

    :try_start_1
    invoke-static {v0, p0, v1, v2}, Ltt/xinjian/cn/ProjectFiles;->transfer(Ljava/io/InputStream;Ljava/io/OutputStream;J)J
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 198
    :try_start_2
    sget-object p1, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {p1}, Ljava/nio/charset/Charset;->newDecoder()Ljava/nio/charset/CharsetDecoder;

    move-result-object p1

    sget-object v1, Ljava/nio/charset/CodingErrorAction;->REPORT:Ljava/nio/charset/CodingErrorAction;

    invoke-virtual {p1, v1}, Ljava/nio/charset/CharsetDecoder;->onMalformedInput(Ljava/nio/charset/CodingErrorAction;)Ljava/nio/charset/CharsetDecoder;

    move-result-object p1

    sget-object v1, Ljava/nio/charset/CodingErrorAction;->REPORT:Ljava/nio/charset/CodingErrorAction;

    .line 199
    invoke-virtual {p1, v1}, Ljava/nio/charset/CharsetDecoder;->onUnmappableCharacter(Ljava/nio/charset/CodingErrorAction;)Ljava/nio/charset/CharsetDecoder;

    move-result-object p1

    invoke-virtual {p0}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object v1

    invoke-static {v1}, Ljava/nio/ByteBuffer;->wrap([B)Ljava/nio/ByteBuffer;

    move-result-object v1

    invoke-virtual {p1, v1}, Ljava/nio/charset/CharsetDecoder;->decode(Ljava/nio/ByteBuffer;)Ljava/nio/CharBuffer;

    move-result-object p1

    invoke-virtual {p1}, Ljava/nio/CharBuffer;->toString()Ljava/lang/String;

    move-result-object p1
    :try_end_2
    .catch Ljava/nio/charset/CharacterCodingException; {:try_start_2 .. :try_end_2} :catch_0
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    .line 203
    :try_start_3
    invoke-virtual {p0}, Ljava/io/ByteArrayOutputStream;->close()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_2

    invoke-virtual {v0}, Ljava/io/FileInputStream;->close()V

    .line 198
    return-object p1

    .line 200
    :catch_0
    move-exception p1

    .line 201
    :try_start_4
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u8fd9\u4e2a\u6587\u4ef6\u4e0d\u662f UTF-8 \u6587\u672c\uff0c\u53ef\u4ee5\u968f\u5de5\u7a0b\u539f\u6837\u5bfc\u51fa\u3002"

    invoke-direct {p1, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_0

    .line 195
    :catchall_0
    move-exception p1

    :try_start_5
    invoke-virtual {p0}, Ljava/io/ByteArrayOutputStream;->close()V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_1

    goto :goto_0

    :catchall_1
    move-exception p0

    :try_start_6
    invoke-virtual {p1, p0}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_0
    throw p1
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_2

    :catchall_2
    move-exception p0

    :try_start_7
    invoke-virtual {v0}, Ljava/io/FileInputStream;->close()V
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_3

    goto :goto_1

    :catchall_3
    move-exception p1

    invoke-virtual {p0, p1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_1
    throw p0

    .line 194
    :cond_0
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p1, "\u6587\u4ef6\u4e0d\u5b58\u5728\u3002"

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method private tokenMatches(Ljava/lang/String;)Z
    .locals 1

    .line 321
    iget-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;

    if-eqz v0, :cond_0

    iget-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;

    invoke-virtual {v0}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_0

    const/4 p1, 0x1

    goto :goto_0

    :cond_0
    const/4 p1, 0x0

    :goto_0
    return p1
.end method

.method private static transfer(Ljava/io/InputStream;Ljava/io/OutputStream;J)J
    .locals 6
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 428
    const/16 v0, 0x2000

    new-array v0, v0, [B

    .line 429
    const-wide/16 v1, 0x0

    .line 430
    :goto_0
    invoke-virtual {p0, v0}, Ljava/io/InputStream;->read([B)I

    move-result v3

    const/4 v4, -0x1

    if-eq v3, v4, :cond_1

    .line 431
    int-to-long v4, v3

    add-long/2addr v1, v4

    .line 432
    cmp-long v4, v1, p2

    if-gtz v4, :cond_0

    .line 433
    const/4 v4, 0x0

    invoke-virtual {p1, v0, v4, v3}, Ljava/io/OutputStream;->write([BII)V

    goto :goto_0

    .line 432
    :cond_0
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p1, "\u6587\u4ef6\u6216\u89e3\u538b\u540e\u7684\u5185\u5bb9\u8d85\u8fc7\u5927\u5c0f\u9650\u5236\u3002"

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0

    .line 435
    :cond_1
    return-wide v1
.end method

.method private static tree(Ljava/io/File;)Lorg/json/JSONArray;
    .locals 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 224
    new-instance v0, Lorg/json/JSONArray;

    invoke-direct {v0}, Lorg/json/JSONArray;-><init>()V

    .line 225
    const-string v1, ""

    invoke-static {p0, v1, v0}, Ltt/xinjian/cn/ProjectFiles;->collect(Ljava/io/File;Ljava/lang/String;Lorg/json/JSONArray;)V

    .line 226
    return-object v0
.end method

.method private static unpack(Ljava/io/File;Ljava/io/File;)Ljava/lang/String;
    .locals 18
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 327
    move-object/from16 v0, p0

    move-object/from16 v1, p1

    .line 328
    nop

    .line 329
    nop

    .line 330
    new-instance v2, Ljava/util/HashSet;

    invoke-direct {v2}, Ljava/util/HashSet;-><init>()V

    .line 332
    new-instance v3, Ljava/util/zip/ZipFile;

    invoke-direct {v3, v0}, Ljava/util/zip/ZipFile;-><init>(Ljava/io/File;)V

    :try_start_0
    invoke-virtual {v3}, Ljava/util/zip/ZipFile;->size()I

    move-result v4
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_4

    invoke-virtual {v3}, Ljava/util/zip/ZipFile;->close()V

    .line 333
    const-string v3, "ZIP \u5185\u6709\u8fc7\u591a\u6587\u4ef6\u3002"

    const/16 v5, 0x1001

    if-gt v4, v5, :cond_9

    .line 334
    new-instance v6, Ljava/util/zip/ZipInputStream;

    new-instance v7, Ljava/io/BufferedInputStream;

    new-instance v8, Ljava/io/FileInputStream;

    invoke-direct {v8, v0}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V

    invoke-direct {v7, v8}, Ljava/io/BufferedInputStream;-><init>(Ljava/io/InputStream;)V

    invoke-direct {v6, v7}, Ljava/util/zip/ZipInputStream;-><init>(Ljava/io/InputStream;)V

    const/4 v0, 0x0

    const-string v9, ""

    move-object v11, v9

    const/4 v10, 0x0

    const-wide/16 v12, 0x0

    .line 335
    :goto_0
    :try_start_1
    invoke-virtual {v6}, Ljava/util/zip/ZipInputStream;->getNextEntry()Ljava/util/zip/ZipEntry;

    move-result-object v14

    if-eqz v14, :cond_6

    .line 336
    invoke-virtual {v14}, Ljava/util/zip/ZipEntry;->getName()Ljava/lang/String;

    move-result-object v15

    .line 337
    const-string v7, "/"

    invoke-virtual {v15, v7}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v7

    if-eqz v7, :cond_0

    invoke-virtual {v15}, Ljava/lang/String;->length()I

    move-result v7

    add-int/lit8 v7, v7, -0x1

    invoke-virtual {v15, v0, v7}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v15

    .line 338
    :cond_0
    add-int/lit8 v10, v10, 0x1

    if-gt v10, v5, :cond_5

    .line 339
    invoke-virtual {v2, v15}, Ljava/util/HashSet;->add(Ljava/lang/Object;)Z

    move-result v7

    if-eqz v7, :cond_4

    .line 340
    const-string v7, ".xinjian-project.json"

    invoke-virtual {v15, v7}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v7

    if-eqz v7, :cond_1

    invoke-virtual {v14}, Ljava/util/zip/ZipEntry;->isDirectory()Z

    move-result v7

    if-nez v7, :cond_1

    .line 341
    new-instance v7, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v7}, Ljava/io/ByteArrayOutputStream;-><init>()V

    .line 342
    const-wide/16 v14, 0x4000

    invoke-static {v6, v7, v14, v15}, Ltt/xinjian/cn/ProjectFiles;->transfer(Ljava/io/InputStream;Ljava/io/OutputStream;J)J

    .line 343
    new-instance v8, Lorg/json/JSONObject;

    new-instance v11, Ljava/lang/String;

    invoke-virtual {v7}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object v7

    sget-object v14, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-direct {v11, v7, v14}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V

    invoke-direct {v8, v11}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    const-string v7, "entry"

    invoke-virtual {v8, v7}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v11

    .line 344
    goto :goto_1

    .line 345
    :cond_1
    invoke-static {v1, v15}, Ltt/xinjian/cn/ProjectFiles;->resolve(Ljava/io/File;Ljava/lang/String;)Ljava/io/File;

    move-result-object v7

    .line 346
    invoke-virtual {v14}, Ljava/util/zip/ZipEntry;->isDirectory()Z

    move-result v8

    if-eqz v8, :cond_2

    invoke-static {v7}, Ltt/xinjian/cn/ProjectFiles;->directory(Ljava/io/File;)V

    new-instance v7, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v7}, Ljava/io/ByteArrayOutputStream;-><init>()V

    const-wide/16 v14, 0x0

    invoke-static {v6, v7, v14, v15}, Ltt/xinjian/cn/ProjectFiles;->transfer(Ljava/io/InputStream;Ljava/io/OutputStream;J)J

    goto :goto_1

    .line 348
    :cond_2
    const-wide/16 v14, 0x0

    invoke-virtual {v7}, Ljava/io/File;->getParentFile()Ljava/io/File;

    move-result-object v8

    invoke-static {v8}, Ltt/xinjian/cn/ProjectFiles;->directory(Ljava/io/File;)V

    .line 349
    invoke-virtual {v7}, Ljava/io/File;->exists()Z

    move-result v8

    if-nez v8, :cond_3

    .line 350
    new-instance v8, Ljava/io/FileOutputStream;

    invoke-direct {v8, v7}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_2

    const-wide/32 v16, 0x4000000

    sub-long v14, v16, v12

    :try_start_2
    invoke-static {v6, v8, v14, v15}, Ltt/xinjian/cn/ProjectFiles;->transfer(Ljava/io/InputStream;Ljava/io/OutputStream;J)J

    move-result-wide v14
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    add-long/2addr v12, v14

    :try_start_3
    invoke-virtual {v8}, Ljava/io/OutputStream;->close()V

    .line 353
    :goto_1
    invoke-virtual {v6}, Ljava/util/zip/ZipInputStream;->closeEntry()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_2

    .line 354
    goto/16 :goto_0

    .line 350
    :catchall_0
    move-exception v0

    move-object v1, v0

    :try_start_4
    invoke-virtual {v8}, Ljava/io/OutputStream;->close()V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_1

    goto :goto_2

    :catchall_1
    move-exception v0

    move-object v2, v0

    :try_start_5
    invoke-virtual {v1, v2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_2
    throw v1

    .line 349
    :cond_3
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "ZIP \u5185\u6587\u4ef6\u4e0e\u76ee\u5f55\u91cd\u540d\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 339
    :cond_4
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "ZIP \u5185\u542b\u91cd\u590d\u8def\u5f84\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 338
    :cond_5
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-direct {v0, v3}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_2

    .line 355
    :cond_6
    invoke-virtual {v6}, Ljava/util/zip/ZipInputStream;->close()V

    .line 356
    if-ne v4, v10, :cond_8

    .line 357
    invoke-static/range {p1 .. p1}, Ltt/xinjian/cn/ProjectFiles;->tree(Ljava/io/File;)Lorg/json/JSONArray;

    .line 358
    invoke-virtual {v11}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-nez v0, :cond_7

    invoke-static {v1, v11}, Ltt/xinjian/cn/ProjectFiles;->resolve(Ljava/io/File;Ljava/lang/String;)Ljava/io/File;

    move-result-object v0

    invoke-virtual {v0}, Ljava/io/File;->isFile()Z

    move-result v0

    if-eqz v0, :cond_7

    move-object v9, v11

    :cond_7
    return-object v9

    .line 356
    :cond_8
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "ZIP \u6587\u4ef6\u4e0d\u5b8c\u6574\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 334
    :catchall_2
    move-exception v0

    move-object v1, v0

    :try_start_6
    invoke-virtual {v6}, Ljava/util/zip/ZipInputStream;->close()V
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_3

    goto :goto_3

    :catchall_3
    move-exception v0

    move-object v2, v0

    invoke-virtual {v1, v2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_3
    throw v1

    .line 333
    :cond_9
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-direct {v0, v3}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 332
    :catchall_4
    move-exception v0

    move-object v1, v0

    :try_start_7
    invoke-virtual {v3}, Ljava/util/zip/ZipFile;->close()V
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_5

    goto :goto_4

    :catchall_5
    move-exception v0

    move-object v2, v0

    invoke-virtual {v1, v2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_4
    throw v1
.end method

.method private static validatePath(Ljava/lang/String;)V
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ltt/xinjian/cn/ProjectFiles$ProjectError;
        }
    .end annotation

    .line 170
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v0

    const/16 v1, 0x320

    if-gt v0, v1, :cond_2

    const-string v0, ".xinjian-project.json"

    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_2

    .line 171
    const-string v0, "/"

    const/4 v1, -0x1

    invoke-virtual {p0, v0, v1}, Ljava/lang/String;->split(Ljava/lang/String;I)[Ljava/lang/String;

    move-result-object p0

    .line 172
    array-length v0, p0

    const/16 v1, 0x20

    if-gt v0, v1, :cond_1

    .line 173
    array-length v0, p0

    const/4 v1, 0x0

    :goto_0
    if-ge v1, v0, :cond_0

    aget-object v2, p0, v1

    invoke-static {v2}, Ltt/xinjian/cn/ProjectFiles;->component(Ljava/lang/String;)V

    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    .line 174
    :cond_0
    return-void

    .line 172
    :cond_1
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v0, "\u76ee\u5f55\u5c42\u7ea7\u8d85\u8fc7\u9650\u5236\u3002"

    invoke-direct {p0, v0}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0

    .line 170
    :cond_2
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v0, "\u6587\u4ef6\u8def\u5f84\u65e0\u6548\u3002"

    invoke-direct {p0, v0}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0
.end method


# virtual methods
.method synthetic lambda$export$1$tt-xinjian-cn-ProjectFiles(Ljava/lang/String;)V
    .locals 2

    .line 389
    new-instance v0, Landroid/content/Intent;

    const-string v1, "android.intent.action.CREATE_DOCUMENT"

    invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V

    const-string v1, "android.intent.category.OPENABLE"

    invoke-virtual {v0, v1}, Landroid/content/Intent;->addCategory(Ljava/lang/String;)Landroid/content/Intent;

    move-result-object v0

    .line 390
    const-string v1, "application/zip"

    invoke-virtual {v0, v1}, Landroid/content/Intent;->setType(Ljava/lang/String;)Landroid/content/Intent;

    move-result-object v0

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v1, ".zip"

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const-string v1, "android.intent.extra.TITLE"

    invoke-virtual {v0, v1, p1}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;

    move-result-object p1

    .line 391
    const/16 v0, 0x43a

    :try_start_0
    iget-object v1, p0, Ltt/xinjian/cn/ProjectFiles;->activity:Landroid/app/Activity;

    invoke-virtual {v1, p1, v0}, Landroid/app/Activity;->startActivityForResult(Landroid/content/Intent;I)V
    :try_end_0
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_0

    .line 392
    goto :goto_0

    :catch_0
    move-exception p1

    const/4 p1, -0x1

    const/4 v1, 0x0

    invoke-virtual {p0, v0, p1, v1}, Ltt/xinjian/cn/ProjectFiles;->result(IILandroid/content/Intent;)Z

    .line 393
    :goto_0
    return-void
.end method

.method synthetic lambda$notifyExport$3$tt-xinjian-cn-ProjectFiles(Ljava/lang/String;)V
    .locals 3

    .line 423
    iget-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->activity:Landroid/app/Activity;

    invoke-virtual {v0}, Landroid/app/Activity;->isDestroyed()Z

    move-result v0

    if-nez v0, :cond_0

    iget-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->web:Landroid/webkit/WebView;

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "window.__xjProjectExport("

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-static {p1}, Lorg/json/JSONObject;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v1, ")"

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    const/4 v1, 0x0

    invoke-virtual {v0, p1, v1}, Landroid/webkit/WebView;->evaluateJavascript(Ljava/lang/String;Landroid/webkit/ValueCallback;)V

    .line 424
    :cond_0
    return-void
.end method

.method synthetic lambda$result$2$tt-xinjian-cn-ProjectFiles(Ljava/io/File;Landroid/net/Uri;)V
    .locals 4

    .line 411
    const-string v0, "error"

    .line 412
    :try_start_0
    new-instance v1, Ljava/io/FileInputStream;

    invoke-direct {v1, p1}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_4

    :try_start_1
    iget-object v2, p0, Ltt/xinjian/cn/ProjectFiles;->activity:Landroid/app/Activity;

    invoke-virtual {v2}, Landroid/app/Activity;->getContentResolver()Landroid/content/ContentResolver;

    move-result-object v2

    const-string v3, "w"

    invoke-virtual {v2, p2, v3}, Landroid/content/ContentResolver;->openOutputStream(Landroid/net/Uri;Ljava/lang/String;)Ljava/io/OutputStream;

    move-result-object p2
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_2

    .line 413
    if-eqz p2, :cond_1

    const-wide/32 v2, 0x2000000

    :try_start_2
    invoke-static {v1, p2, v2, v3}, Ltt/xinjian/cn/ProjectFiles;->transfer(Ljava/io/InputStream;Ljava/io/OutputStream;J)J

    const-string v2, "saved"
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    goto :goto_1

    .line 412
    :catchall_0
    move-exception v2

    if-eqz p2, :cond_0

    :try_start_3
    invoke-virtual {p2}, Ljava/io/OutputStream;->close()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_1

    goto :goto_0

    :catchall_1
    move-exception p2

    :try_start_4
    invoke-virtual {v2, p2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_0
    :goto_0
    throw v2

    .line 413
    :cond_1
    move-object v2, v0

    .line 414
    :goto_1
    if-eqz p2, :cond_2

    invoke-virtual {p2}, Ljava/io/OutputStream;->close()V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_2

    :cond_2
    :try_start_5
    invoke-virtual {v1}, Ljava/io/InputStream;->close()V
    :try_end_5
    .catch Ljava/lang/Exception; {:try_start_5 .. :try_end_5} :catch_0
    .catchall {:try_start_5 .. :try_end_5} :catchall_4

    .line 415
    invoke-virtual {p1}, Ljava/io/File;->delete()Z

    move-object v0, v2

    goto :goto_3

    .line 412
    :catchall_2
    move-exception p2

    :try_start_6
    invoke-virtual {v1}, Ljava/io/InputStream;->close()V
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_3

    goto :goto_2

    :catchall_3
    move-exception v1

    :try_start_7
    invoke-virtual {p2, v1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_2
    throw p2
    :try_end_7
    .catch Ljava/lang/Exception; {:try_start_7 .. :try_end_7} :catch_0
    .catchall {:try_start_7 .. :try_end_7} :catchall_4

    .line 415
    :catchall_4
    move-exception p2

    invoke-virtual {p1}, Ljava/io/File;->delete()Z

    throw p2

    .line 414
    :catch_0
    move-exception p2

    .line 415
    invoke-virtual {p1}, Ljava/io/File;->delete()Z

    .line 416
    :goto_3
    invoke-direct {p0, v0}, Ltt/xinjian/cn/ProjectFiles;->notifyExport(Ljava/lang/String;)V

    .line 417
    return-void
.end method

.method public declared-synchronized request(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .locals 2
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    monitor-enter p0

    .line 50
    :try_start_0
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V

    const-string v1, "data"

    invoke-direct {p0, p1, p2, p3, p4}, Ltt/xinjian/cn/ProjectFiles;->run(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p1

    invoke-virtual {v0, v1, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p1

    invoke-virtual {p1}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p1
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    monitor-exit p0

    return-object p1

    .line 49
    :catchall_0
    move-exception p1

    goto :goto_1

    .line 51
    :catch_0
    move-exception p1

    .line 52
    :try_start_1
    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    const-string p3, "{\"error\":"

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    instance-of p3, p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    if-eqz p3, :cond_0

    invoke-virtual {p1}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object p1

    goto :goto_0

    :cond_0
    const-string p1, "\u5de5\u7a0b\u6587\u4ef6\u64cd\u4f5c\u5931\u8d25\u3002"

    :goto_0
    invoke-static {p1}, Lorg/json/JSONObject;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, "}"

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    monitor-exit p0

    return-object p1

    .line 49
    :goto_1
    :try_start_2
    monitor-exit p0
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    throw p1
.end method

.method public declared-synchronized result(IILandroid/content/Intent;)Z
    .locals 2

    monitor-enter p0

    .line 400
    const/16 v0, 0x43a

    if-eq p1, v0, :cond_0

    monitor-exit p0

    const/4 p1, 0x0

    return p1

    .line 401
    :cond_0
    :try_start_0
    iget-object p1, p0, Ltt/xinjian/cn/ProjectFiles;->exportZip:Ljava/io/File;

    .line 402
    const/4 v0, 0x0

    iput-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->exportZip:Ljava/io/File;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 403
    const/4 v0, 0x1

    if-nez p1, :cond_1

    monitor-exit p0

    return v0

    .line 404
    :cond_1
    const/4 v1, -0x1

    if-ne p2, v1, :cond_3

    if-eqz p3, :cond_3

    :try_start_1
    invoke-virtual {p3}, Landroid/content/Intent;->getData()Landroid/net/Uri;

    move-result-object v1

    if-nez v1, :cond_2

    goto :goto_0

    .line 409
    :cond_2
    invoke-virtual {p3}, Landroid/content/Intent;->getData()Landroid/net/Uri;

    move-result-object p2

    .line 410
    new-instance p3, Ljava/lang/Thread;

    new-instance v1, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda3;

    invoke-direct {v1, p0, p1, p2}, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda3;-><init>(Ltt/xinjian/cn/ProjectFiles;Ljava/io/File;Landroid/net/Uri;)V

    const-string p1, "xj-project-export"

    invoke-direct {p3, v1, p1}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;Ljava/lang/String;)V

    .line 417
    invoke-virtual {p3}, Ljava/lang/Thread;->start()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 418
    monitor-exit p0

    return v0

    .line 405
    :cond_3
    :goto_0
    :try_start_2
    invoke-virtual {p1}, Ljava/io/File;->delete()Z

    .line 406
    if-nez p2, :cond_4

    const-string p1, "cancel"

    goto :goto_1

    :cond_4
    const-string p1, "error"

    :goto_1
    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles;->notifyExport(Ljava/lang/String;)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    .line 407
    monitor-exit p0

    return v0

    .line 399
    :catchall_0
    move-exception p1

    :try_start_3
    monitor-exit p0
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    throw p1
.end method
