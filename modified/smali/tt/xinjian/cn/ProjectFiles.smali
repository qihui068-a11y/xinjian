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

.field private final git:Ltt/xinjian/cn/GitWorkspace;

.field private importLength:I

.field private importZip:Ljava/io/File;

.field private final root:Ljava/io/File;

.field private final web:Landroid/webkit/WebView;


# direct methods
.method public constructor <init>(Landroid/app/Activity;Landroid/webkit/WebView;)V
    .locals 2

    .line 46
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 47
    iput-object p1, p0, Ltt/xinjian/cn/ProjectFiles;->activity:Landroid/app/Activity;

    .line 48
    iput-object p2, p0, Ltt/xinjian/cn/ProjectFiles;->web:Landroid/webkit/WebView;

    .line 49
    new-instance p2, Ljava/io/File;

    invoke-virtual {p1}, Landroid/app/Activity;->getFilesDir()Ljava/io/File;

    move-result-object v0

    const-string v1, "projects-v1"

    invoke-direct {p2, v0, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    iput-object p2, p0, Ltt/xinjian/cn/ProjectFiles;->root:Ljava/io/File;

    .line 50
    new-instance p2, Ltt/xinjian/cn/GitWorkspace;

    invoke-direct {p2, p0, p1}, Ltt/xinjian/cn/GitWorkspace;-><init>(Ltt/xinjian/cn/ProjectFiles;Landroid/app/Activity;)V

    iput-object p2, p0, Ltt/xinjian/cn/ProjectFiles;->git:Ltt/xinjian/cn/GitWorkspace;

    .line 51
    return-void
.end method

.method private append(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Z
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 481
    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles;->tokenMatches(Ljava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_1

    invoke-virtual {p3}, Ljava/lang/String;->length()I

    move-result p1

    const v0, 0x55558

    if-gt p1, v0, :cond_1

    .line 482
    const/4 p1, 0x0

    invoke-static {p3, p1}, Landroid/util/Base64;->decode(Ljava/lang/String;I)[B

    move-result-object p1

    .line 483
    invoke-static {p2}, Ljava/lang/Long;->parseLong(Ljava/lang/String;)J

    move-result-wide p2

    .line 484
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

    .line 485
    new-instance p2, Ljava/io/FileOutputStream;

    iget-object p3, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;

    const/4 v0, 0x1

    invoke-direct {p2, p3, v0}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;Z)V

    :try_start_0
    invoke-virtual {p2, p1}, Ljava/io/FileOutputStream;->write([B)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    invoke-virtual {p2}, Ljava/io/FileOutputStream;->close()V

    .line 486
    return v0

    .line 485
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

    .line 484
    :cond_0
    new-instance p1, Ljava/io/IOException;

    invoke-direct {p1}, Ljava/io/IOException;-><init>()V

    throw p1

    .line 481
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

    .line 472
    invoke-static {p1}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result p1

    .line 473
    const/4 v0, 0x4

    if-lt p1, v0, :cond_1

    const/high16 v0, 0x2000000

    if-gt p1, v0, :cond_1

    .line 474
    iget-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;

    if-eqz v0, :cond_0

    iget-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;

    invoke-virtual {v0}, Ljava/io/File;->delete()Z

    .line 475
    :cond_0
    iget-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->activity:Landroid/app/Activity;

    invoke-virtual {v0}, Landroid/app/Activity;->getCacheDir()Ljava/io/File;

    move-result-object v0

    const-string v1, "xj-import-"

    const-string v2, ".zip"

    invoke-static {v1, v2, v0}, Ljava/io/File;->createTempFile(Ljava/lang/String;Ljava/lang/String;Ljava/io/File;)Ljava/io/File;

    move-result-object v0

    iput-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;

    .line 476
    iput p1, p0, Ltt/xinjian/cn/ProjectFiles;->importLength:I

    .line 477
    iget-object p1, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;

    invoke-virtual {p1}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object p1

    return-object p1

    .line 473
    :cond_1
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v0, "ZIP \u6700\u5927\u4e3a 32 MiB\u3002"

    invoke-direct {p1, v0}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private cancel(Ljava/lang/String;)V
    .locals 0

    .line 503
    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles;->tokenMatches(Ljava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_0

    iget-object p1, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;

    invoke-virtual {p1}, Ljava/io/File;->delete()Z

    const/4 p1, 0x0

    iput-object p1, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;

    .line 504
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

    .line 351
    invoke-virtual {p0}, Ljava/io/File;->listFiles()[Ljava/io/File;

    move-result-object p0

    .line 352
    if-eqz p0, :cond_0

    .line 353
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda1;

    invoke-direct {v0}, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda1;-><init>()V

    invoke-static {p0, v0}, Ljava/util/Arrays;->sort([Ljava/lang/Object;Ljava/util/Comparator;)V

    .line 354
    return-object p0

    .line 352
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

    .line 404
    invoke-static {p0}, Ltt/xinjian/cn/ProjectFiles;->children(Ljava/io/File;)[Ljava/io/File;

    move-result-object p0

    array-length v0, p0

    const/4 v1, 0x0

    :goto_0
    if-ge v1, v0, :cond_4

    aget-object v2, p0, v1

    .line 405
    invoke-virtual {v2}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object v3

    invoke-static {v3}, Ltt/xinjian/cn/ProjectFiles;->gitMetadata(Ljava/lang/String;)Z

    move-result v3

    if-nez v3, :cond_3

    invoke-static {v2}, Ltt/xinjian/cn/ProjectFiles;->direct(Ljava/io/File;)Z

    move-result v3

    if-nez v3, :cond_0

    goto :goto_2

    .line 406
    :cond_0
    invoke-virtual {p2}, Lorg/json/JSONArray;->length()I

    move-result v3

    const/16 v4, 0x1000

    if-ge v3, v4, :cond_2

    .line 407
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

    .line 408
    invoke-virtual {v2}, Ljava/io/File;->isDirectory()Z

    move-result v4

    .line 409
    new-instance v5, Lorg/json/JSONObject;

    invoke-direct {v5}, Lorg/json/JSONObject;-><init>()V

    const-string v6, "path"

    invoke-virtual {v5, v6, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v5

    const-string v6, "directory"

    invoke-virtual {v5, v6, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v5

    if-eqz v4, :cond_1

    const-wide/16 v6, 0x0

    goto :goto_1

    :cond_1
    invoke-virtual {v2}, Ljava/io/File;->length()J

    move-result-wide v6

    :goto_1
    const-string v8, "size"

    invoke-virtual {v5, v8, v6, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object v5

    invoke-virtual {p2, v5}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;

    .line 410
    if-eqz v4, :cond_3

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

    goto :goto_2

    .line 406
    :cond_2
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p1, "\u5de5\u7a0b\u6587\u4ef6\u6570\u8d85\u8fc7 4096\u3002"

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0

    .line 404
    :cond_3
    :goto_2
    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    .line 412
    :cond_4
    return-void
.end method

.method private static component(Ljava/lang/String;)V
    .locals 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ltt/xinjian/cn/ProjectFiles$ProjectError;
        }
    .end annotation

    .line 317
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

    .line 318
    invoke-static {p0}, Ltt/xinjian/cn/ProjectFiles;->gitMetadata(Ljava/lang/String;)Z

    move-result v0

    if-nez v0, :cond_0

    .line 319
    const-string v0, "(?s).*[\\\\/:*?\"<>|\\p{Cntrl}].*"

    invoke-virtual {p0, v0}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result p0

    if-nez p0, :cond_0

    .line 320
    return-void

    .line 319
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

    .line 452
    invoke-virtual {p0}, Ljava/io/File;->isDirectory()Z

    move-result v0

    if-eqz v0, :cond_1

    .line 453
    invoke-static {p1}, Ltt/xinjian/cn/ProjectFiles;->directory(Ljava/io/File;)V

    .line 454
    nop

    .line 455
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

    .line 456
    :cond_0
    return-wide v1

    .line 458
    :cond_1
    new-instance v0, Ljava/io/FileInputStream;

    invoke-direct {v0, p0}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V

    :try_start_0
    new-instance p0, Ljava/io/FileOutputStream;

    invoke-direct {p0, p1}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    .line 459
    :try_start_1
    invoke-static {v0, p0, p2, p3}, Ltt/xinjian/cn/ProjectFiles;->transfer(Ljava/io/InputStream;Ljava/io/OutputStream;J)J

    move-result-wide p1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 460
    :try_start_2
    invoke-virtual {p0}, Ljava/io/OutputStream;->close()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    invoke-virtual {v0}, Ljava/io/InputStream;->close()V

    .line 459
    return-wide p1

    .line 458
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

.method private create(Ljava/lang/String;Ljava/io/File;Lorg/json/JSONObject;)Lorg/json/JSONObject;
    .locals 6
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 234
    const-string v0, ""

    invoke-direct {p0, p1, v0}, Ltt/xinjian/cn/ProjectFiles;->uniqueName(Ljava/lang/String;Ljava/lang/String;)V

    .line 235
    invoke-static {}, Ljava/util/UUID;->randomUUID()Ljava/util/UUID;

    move-result-object v1

    invoke-virtual {v1}, Ljava/util/UUID;->toString()Ljava/lang/String;

    move-result-object v1

    .line 236
    new-instance v2, Ljava/io/File;

    iget-object v3, p0, Ltt/xinjian/cn/ProjectFiles;->root:Ljava/io/File;

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, ".stage-"

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    invoke-direct {v2, v3, v4}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    new-instance v3, Ljava/io/File;

    const-string v4, "files"

    invoke-direct {v3, v2, v4}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 238
    :try_start_0
    invoke-static {v3}, Ltt/xinjian/cn/ProjectFiles;->directory(Ljava/io/File;)V

    .line 239
    if-nez p2, :cond_1

    if-nez p3, :cond_0

    goto :goto_0

    :cond_0
    invoke-static {v3, p3}, Ltt/xinjian/cn/ProjectFiles;->seed(Ljava/io/File;Lorg/json/JSONObject;)Ljava/lang/String;

    move-result-object v0

    goto :goto_0

    :cond_1
    invoke-static {p2, v3}, Ltt/xinjian/cn/ProjectFiles;->unpack(Ljava/io/File;Ljava/io/File;)Ljava/lang/String;

    move-result-object v0

    .line 240
    :goto_0
    new-instance p2, Lorg/json/JSONObject;

    invoke-direct {p2}, Lorg/json/JSONObject;-><init>()V

    const-string p3, "id"

    invoke-virtual {p2, p3, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p2

    const-string p3, "name"

    invoke-virtual {p2, p3, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p1

    const-string p2, "entry"

    invoke-virtual {p1, p2, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p1

    const-string p2, "opened"

    .line 241
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v3

    invoke-virtual {p1, p2, v3, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object p1

    .line 242
    invoke-static {v2, p1}, Ltt/xinjian/cn/ProjectFiles;->save(Ljava/io/File;Lorg/json/JSONObject;)V

    .line 243
    new-instance p2, Ljava/io/File;

    iget-object p3, p0, Ltt/xinjian/cn/ProjectFiles;->root:Ljava/io/File;

    invoke-direct {p2, p3, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v2, p2}, Ljava/io/File;->renameTo(Ljava/io/File;)Z

    move-result p2
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-eqz p2, :cond_2

    .line 244
    nop

    .line 245
    invoke-static {v2}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    .line 244
    return-object p1

    .line 243
    :cond_2
    :try_start_1
    new-instance p1, Ljava/io/IOException;

    invoke-direct {p1}, Ljava/io/IOException;-><init>()V

    throw p1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 245
    :catchall_0
    move-exception p1

    invoke-static {v2}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    throw p1
.end method

.method private static direct(Ljava/io/File;)Z
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 327
    invoke-virtual {p0}, Ljava/io/File;->getCanonicalFile()Ljava/io/File;

    move-result-object v0

    new-instance v1, Ljava/io/File;

    invoke-virtual {p0}, Ljava/io/File;->getParentFile()Ljava/io/File;

    move-result-object v2

    invoke-virtual {v2}, Ljava/io/File;->getCanonicalFile()Ljava/io/File;

    move-result-object v2

    invoke-virtual {p0}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object p0

    invoke-direct {v1, v2, p0}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v0, v1}, Ljava/io/File;->equals(Ljava/lang/Object;)Z

    move-result p0

    return p0
.end method

.method private static directory(Ljava/io/File;)V
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 358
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

    .line 359
    :cond_1
    :goto_0
    return-void
.end method

.method static erase(Ljava/io/File;)V
    .locals 4

    .line 465
    const/4 v0, 0x0

    :try_start_0
    invoke-static {p0}, Ltt/xinjian/cn/ProjectFiles;->direct(Ljava/io/File;)Z

    move-result v1

    if-eqz v1, :cond_0

    invoke-virtual {p0}, Ljava/io/File;->listFiles()[Ljava/io/File;

    move-result-object v0
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_0

    .line 466
    :catch_0
    move-exception v1

    :cond_0
    :goto_0
    nop

    .line 467
    if-eqz v0, :cond_1

    array-length v1, v0

    const/4 v2, 0x0

    :goto_1
    if-ge v2, v1, :cond_1

    aget-object v3, v0, v2

    invoke-static {v3}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    add-int/lit8 v2, v2, 0x1

    goto :goto_1

    .line 468
    :cond_1
    invoke-virtual {p0}, Ljava/io/File;->delete()Z

    .line 469
    return-void
.end method

.method private export(Ljava/io/File;Lorg/json/JSONObject;)Z
    .locals 11
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 585
    const-string v0, "entry"

    iget-object v1, p0, Ltt/xinjian/cn/ProjectFiles;->exportZip:Ljava/io/File;

    if-nez v1, :cond_4

    .line 586
    iget-object v1, p0, Ltt/xinjian/cn/ProjectFiles;->activity:Landroid/app/Activity;

    invoke-virtual {v1}, Landroid/app/Activity;->getCacheDir()Ljava/io/File;

    move-result-object v1

    const-string v2, "xj-export-"

    const-string v3, ".zip"

    invoke-static {v2, v3, v1}, Ljava/io/File;->createTempFile(Ljava/lang/String;Ljava/lang/String;Ljava/io/File;)Ljava/io/File;

    move-result-object v1

    .line 587
    nop

    .line 589
    :try_start_0
    invoke-static {p1}, Ltt/xinjian/cn/ProjectFiles;->tree(Ljava/io/File;)Lorg/json/JSONArray;

    move-result-object v2

    .line 590
    nop

    .line 591
    new-instance v3, Ljava/util/zip/ZipOutputStream;

    new-instance v4, Ljava/io/BufferedOutputStream;

    new-instance v5, Ljava/io/FileOutputStream;

    invoke-direct {v5, v1}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V

    invoke-direct {v4, v5}, Ljava/io/BufferedOutputStream;-><init>(Ljava/io/OutputStream;)V

    invoke-direct {v3, v4}, Ljava/util/zip/ZipOutputStream;-><init>(Ljava/io/OutputStream;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_4

    .line 592
    :try_start_1
    new-instance v4, Ljava/util/zip/ZipEntry;

    const-string v5, ".xinjian-project.json"

    invoke-direct {v4, v5}, Ljava/util/zip/ZipEntry;-><init>(Ljava/lang/String;)V

    invoke-virtual {v3, v4}, Ljava/util/zip/ZipOutputStream;->putNextEntry(Ljava/util/zip/ZipEntry;)V

    .line 593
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

    .line 594
    invoke-virtual {v3}, Ljava/util/zip/ZipOutputStream;->closeEntry()V

    .line 595
    const-wide/16 v4, 0x0

    const/4 v0, 0x0

    :goto_0
    invoke-virtual {v2}, Lorg/json/JSONArray;->length()I

    move-result v6

    if-ge v0, v6, :cond_2

    .line 596
    invoke-virtual {v2, v0}, Lorg/json/JSONArray;->getJSONObject(I)Lorg/json/JSONObject;

    move-result-object v6

    .line 597
    const-string v7, "path"

    invoke-virtual {v6, v7}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    .line 598
    const-string v8, "directory"

    invoke-virtual {v6, v8}, Lorg/json/JSONObject;->getBoolean(Ljava/lang/String;)Z

    move-result v6

    .line 599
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

    .line 600
    if-nez v6, :cond_1

    .line 601
    new-instance v6, Ljava/io/FileInputStream;

    invoke-static {p1, v7}, Ltt/xinjian/cn/ProjectFiles;->resolve(Ljava/io/File;Ljava/lang/String;)Ljava/io/File;

    move-result-object v7

    invoke-direct {v6, v7}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_2

    .line 602
    const-wide/32 v7, 0x4000000

    sub-long/2addr v7, v4

    :try_start_2
    invoke-static {v6, v3, v7, v8}, Ltt/xinjian/cn/ProjectFiles;->transfer(Ljava/io/InputStream;Ljava/io/OutputStream;J)J

    move-result-wide v7
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    add-long/2addr v4, v7

    .line 603
    :try_start_3
    invoke-virtual {v6}, Ljava/io/InputStream;->close()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_2

    goto :goto_3

    .line 601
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

    .line 605
    :cond_1
    :goto_3
    invoke-virtual {v3}, Ljava/util/zip/ZipOutputStream;->closeEntry()V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_2

    .line 595
    add-int/lit8 v0, v0, 0x1

    goto :goto_0

    .line 607
    :cond_2
    :try_start_6
    invoke-virtual {v3}, Ljava/util/zip/ZipOutputStream;->close()V

    .line 608
    invoke-virtual {v1}, Ljava/io/File;->length()J

    move-result-wide v2

    const-wide/32 v4, 0x2000000

    cmp-long p1, v2, v4

    if-gtz p1, :cond_3

    .line 609
    const-string p1, "name"

    invoke-virtual {p2, p1}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 610
    iput-object v1, p0, Ltt/xinjian/cn/ProjectFiles;->exportZip:Ljava/io/File;

    .line 611
    iget-object p2, p0, Ltt/xinjian/cn/ProjectFiles;->activity:Landroid/app/Activity;

    new-instance v0, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda0;

    invoke-direct {v0, p0, p1}, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda0;-><init>(Ltt/xinjian/cn/ProjectFiles;Ljava/lang/String;)V

    invoke-virtual {p2, v0}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 617
    nop

    .line 618
    nop

    .line 619
    nop

    .line 618
    const/4 p1, 0x1

    return p1

    .line 608
    :cond_3
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p2, "ZIP \u8d85\u8fc7 32 MiB\u3002"

    invoke-direct {p1, p2}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_4

    .line 591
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

    .line 619
    :catchall_4
    move-exception p1

    invoke-virtual {v1}, Ljava/io/File;->delete()Z

    throw p1

    .line 585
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

    .line 361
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

    .line 490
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

    .line 491
    :try_start_0
    iget-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;

    const/4 v1, 0x0

    invoke-direct {p0, p2, v0, v1}, Ltt/xinjian/cn/ProjectFiles;->create(Ljava/lang/String;Ljava/io/File;Lorg/json/JSONObject;)Lorg/json/JSONObject;

    move-result-object p2
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles;->cancel(Ljava/lang/String;)V

    return-object p2

    :catchall_0
    move-exception p2

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles;->cancel(Ljava/lang/String;)V

    throw p2

    .line 490
    :cond_0
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p2, "ZIP \u672a\u5b8c\u6574\u8bfb\u53d6\u3002"

    invoke-direct {p1, p2}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private static gitMetadata(Ljava/lang/String;)Z
    .locals 1

    .line 323
    const-string v0, "(?i)(?:\\.git[ .]*|git~[1-9][0-9]*)"

    invoke-virtual {p0, v0}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result p0

    return p0
.end method

.method private static intLE(Ljava/io/RandomAccessFile;)J
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 549
    invoke-virtual {p0}, Ljava/io/RandomAccessFile;->readInt()I

    move-result p0

    invoke-static {p0}, Ljava/lang/Integer;->reverseBytes(I)I

    move-result p0

    int-to-long v0, p0

    const-wide v2, 0xffffffffL

    and-long/2addr v0, v2

    return-wide v0
.end method

.method static synthetic lambda$children$1(Ljava/io/File;Ljava/io/File;)I
    .locals 0

    .line 353
    invoke-virtual {p0}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p1}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p0, p1}, Ljava/lang/String;->compareTo(Ljava/lang/String;)I

    move-result p0

    return p0
.end method

.method private list()Lorg/json/JSONArray;
    .locals 16
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 187
    new-instance v1, Lorg/json/JSONArray;

    invoke-direct {v1}, Lorg/json/JSONArray;-><init>()V

    .line 188
    move-object/from16 v2, p0

    iget-object v0, v2, Ltt/xinjian/cn/ProjectFiles;->root:Ljava/io/File;

    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->children(Ljava/io/File;)[Ljava/io/File;

    move-result-object v3

    array-length v4, v3

    const/4 v6, 0x0

    :goto_0
    if-ge v6, v4, :cond_4

    aget-object v0, v3, v6

    .line 189
    invoke-virtual {v0}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object v7

    const-string v8, "[a-f0-9-]{36}"

    invoke-virtual {v7, v8}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v7

    if-nez v7, :cond_0

    move v15, v6

    goto/16 :goto_5

    .line 191
    :cond_0
    :try_start_0
    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->metadata(Ljava/io/File;)Lorg/json/JSONObject;

    move-result-object v7

    .line 192
    new-instance v8, Ljava/io/File;

    const-string v9, "files"

    invoke-direct {v8, v0, v9}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 193
    new-instance v9, Ljava/io/File;

    const-string v10, ".git"

    invoke-direct {v9, v8, v10}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 194
    invoke-virtual {v9}, Ljava/io/File;->isDirectory()Z

    move-result v10

    if-eqz v10, :cond_1

    invoke-static {v9}, Ltt/xinjian/cn/ProjectFiles;->direct(Ljava/io/File;)Z

    move-result v10

    if-eqz v10, :cond_1

    const/4 v10, 0x1

    goto :goto_1

    :cond_1
    const/4 v10, 0x0

    .line 195
    :goto_1
    const-string v11, "git"

    invoke-virtual {v7, v11, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v11

    const-string v12, "modifiedAt"

    invoke-virtual {v8}, Ljava/io/File;->lastModified()J

    move-result-wide v13
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_4
    .catch Lorg/json/JSONException; {:try_start_0 .. :try_end_0} :catch_3

    move v15, v6

    :try_start_1
    invoke-virtual {v0}, Ljava/io/File;->lastModified()J

    move-result-wide v5

    invoke-static {v13, v14, v5, v6}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v5

    invoke-virtual {v11, v12, v5, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;
    :try_end_1
    .catch Ljava/io/IOException; {:try_start_1 .. :try_end_1} :catch_2
    .catch Lorg/json/JSONException; {:try_start_1 .. :try_end_1} :catch_1

    .line 196
    if-eqz v10, :cond_3

    .line 198
    :try_start_2
    new-instance v0, Ljava/io/File;

    const-string v5, "HEAD"

    invoke-direct {v0, v9, v5}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    const/16 v5, 0x400

    invoke-static {v0, v5}, Ltt/xinjian/cn/ProjectFiles;->text(Ljava/io/File;I)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v0

    .line 199
    const-string v5, "ref: refs/heads/"

    invoke-virtual {v0, v5}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v5

    if-eqz v5, :cond_2

    const-string v5, "branch"

    const/16 v6, 0x10

    invoke-virtual {v0, v6}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v7, v5, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 200
    :cond_2
    new-instance v0, Ljava/io/File;

    const-string v5, "config"

    invoke-direct {v0, v9, v5}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    const/16 v5, 0x4000

    invoke-static {v0, v5}, Ltt/xinjian/cn/ProjectFiles;->text(Ljava/io/File;I)Ljava/lang/String;

    move-result-object v0

    .line 201
    const-string v5, "remoteConfigured"

    const-string v6, "[remote \"origin\"]"

    invoke-virtual {v0, v6}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v0

    invoke-virtual {v7, v5, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_0
    .catch Ljava/io/IOException; {:try_start_2 .. :try_end_2} :catch_2
    .catch Lorg/json/JSONException; {:try_start_2 .. :try_end_2} :catch_1

    goto :goto_2

    .line 202
    :catch_0
    move-exception v0

    :goto_2
    nop

    .line 204
    :cond_3
    :try_start_3
    invoke-virtual {v1, v7}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;
    :try_end_3
    .catch Ljava/io/IOException; {:try_start_3 .. :try_end_3} :catch_2
    .catch Lorg/json/JSONException; {:try_start_3 .. :try_end_3} :catch_1

    goto :goto_4

    .line 205
    :catch_1
    move-exception v0

    goto :goto_4

    :catch_2
    move-exception v0

    goto :goto_4

    :catch_3
    move-exception v0

    goto :goto_3

    :catch_4
    move-exception v0

    :goto_3
    move v15, v6

    :goto_4
    nop

    .line 188
    :goto_5
    add-int/lit8 v6, v15, 0x1

    goto/16 :goto_0

    .line 207
    :cond_4
    return-object v1
.end method

.method private static metadata(Ljava/io/File;)Lorg/json/JSONObject;
    .locals 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 377
    new-instance v0, Landroid/util/AtomicFile;

    new-instance v1, Ljava/io/File;

    const-string v2, "info.json"

    invoke-direct {v1, p0, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-direct {v0, v1}, Landroid/util/AtomicFile;-><init>(Ljava/io/File;)V

    .line 378
    invoke-virtual {v0}, Landroid/util/AtomicFile;->openRead()Ljava/io/FileInputStream;

    move-result-object p0

    :try_start_0
    new-instance v0, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v0}, Ljava/io/ByteArrayOutputStream;-><init>()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    .line 379
    const-wide/16 v1, 0x4000

    :try_start_1
    invoke-static {p0, v0, v1, v2}, Ltt/xinjian/cn/ProjectFiles;->transfer(Ljava/io/InputStream;Ljava/io/OutputStream;J)J

    .line 380
    new-instance v1, Lorg/json/JSONObject;

    new-instance v2, Ljava/lang/String;

    invoke-virtual {v0}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object v3

    sget-object v4, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-direct {v2, v3, v4}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V

    invoke-direct {v1, v2}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 381
    :try_start_2
    invoke-virtual {v0}, Ljava/io/ByteArrayOutputStream;->close()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    if-eqz p0, :cond_0

    invoke-virtual {p0}, Ljava/io/InputStream;->close()V

    .line 380
    :cond_0
    return-object v1

    .line 378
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

    .line 645
    iget-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->activity:Landroid/app/Activity;

    new-instance v1, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda2;

    invoke-direct {v1, p0, p1}, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda2;-><init>(Ltt/xinjian/cn/ProjectFiles;Ljava/lang/String;)V

    invoke-virtual {v0, v1}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 648
    return-void
.end method

.method private project(Ljava/lang/String;)Ljava/io/File;
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 282
    const-string v0, "[a-f0-9]{8}(-[a-f0-9]{4}){3}-[a-f0-9]{12}"

    invoke-virtual {p1, v0}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v0

    const-string v1, "\u5de5\u7a0b\u4e0d\u5b58\u5728\u3002"

    if-eqz v0, :cond_1

    .line 283
    new-instance v0, Ljava/io/File;

    iget-object v2, p0, Ltt/xinjian/cn/ProjectFiles;->root:Ljava/io/File;

    invoke-direct {v0, v2, p1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 284
    invoke-virtual {v0}, Ljava/io/File;->isDirectory()Z

    move-result p1

    if-eqz p1, :cond_0

    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->direct(Ljava/io/File;)Z

    move-result p1

    if-eqz p1, :cond_0

    .line 285
    return-object v0

    .line 284
    :cond_0
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-direct {p1, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1

    .line 282
    :cond_1
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-direct {p1, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method static rejectCaseConflict(Ljava/util/Map;Ljava/lang/String;)V
    .locals 4
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;",
            "Ljava/lang/String;",
            ")V"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ltt/xinjian/cn/ProjectFiles$ProjectError;
        }
    .end annotation

    .line 269
    const/4 v0, 0x0

    const/4 v1, 0x0

    .line 271
    :cond_0
    const/16 v2, 0x2f

    invoke-virtual {p1, v2, v1}, Ljava/lang/String;->indexOf(II)I

    move-result v1

    .line 272
    if-gez v1, :cond_1

    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v1

    .line 273
    :cond_1
    invoke-virtual {p1, v0, v1}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v2

    .line 274
    sget-object v3, Ljava/util/Locale;->ROOT:Ljava/util/Locale;

    invoke-virtual {v2, v3}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object v3

    invoke-interface {p0, v3, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Ljava/lang/String;

    .line 275
    if-eqz v3, :cond_3

    invoke-virtual {v3, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_2

    goto :goto_0

    :cond_2
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p1, "\u8def\u5f84\u5b58\u5728\u5927\u5c0f\u5199\u51b2\u7a81\u3002"

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0

    .line 276
    :cond_3
    :goto_0
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v2

    if-ne v1, v2, :cond_4

    return-void

    .line 277
    :cond_4
    add-int/lit8 v1, v1, 0x1

    .line 278
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v2

    if-lt v1, v2, :cond_0

    .line 279
    return-void
.end method

.method private static rejectZipLinks(Ljava/io/File;I)V
    .locals 13
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 554
    new-instance v0, Ljava/io/RandomAccessFile;

    const-string v1, "r"

    invoke-direct {v0, p0, v1}, Ljava/io/RandomAccessFile;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 555
    :try_start_0
    invoke-virtual {v0}, Ljava/io/RandomAccessFile;->length()J

    move-result-wide v1

    const-wide/32 v3, 0x10015

    invoke-static {v1, v2, v3, v4}, Ljava/lang/Math;->min(JJ)J

    move-result-wide v1

    long-to-int p0, v1

    new-array v1, p0, [B

    .line 556
    invoke-virtual {v0}, Ljava/io/RandomAccessFile;->length()J

    move-result-wide v2

    int-to-long v4, p0

    sub-long/2addr v2, v4

    invoke-virtual {v0, v2, v3}, Ljava/io/RandomAccessFile;->seek(J)V

    .line 557
    invoke-virtual {v0, v1}, Ljava/io/RandomAccessFile;->readFully([B)V

    .line 558
    invoke-static {v1}, Ljava/nio/ByteBuffer;->wrap([B)Ljava/nio/ByteBuffer;

    move-result-object v1

    sget-object v2, Ljava/nio/ByteOrder;->LITTLE_ENDIAN:Ljava/nio/ByteOrder;

    invoke-virtual {v1, v2}, Ljava/nio/ByteBuffer;->order(Ljava/nio/ByteOrder;)Ljava/nio/ByteBuffer;

    move-result-object v1

    .line 559
    add-int/lit8 v2, p0, -0x16

    :goto_0
    if-ltz v2, :cond_6

    .line 560
    invoke-virtual {v1, v2}, Ljava/nio/ByteBuffer;->getInt(I)I

    move-result v3

    const v6, 0x6054b50

    if-ne v3, v6, :cond_5

    add-int/lit8 v3, v2, 0x16

    add-int/lit8 v6, v2, 0x14

    invoke-virtual {v1, v6}, Ljava/nio/ByteBuffer;->getShort(I)S

    move-result v6

    const v7, 0xffff

    and-int/2addr v6, v7

    add-int/2addr v3, v6

    if-eq v3, p0, :cond_0

    goto/16 :goto_2

    .line 561
    :cond_0
    add-int/lit8 p0, v2, 0x4

    invoke-virtual {v1, p0}, Ljava/nio/ByteBuffer;->getShort(I)S

    move-result p0

    if-nez p0, :cond_6

    add-int/lit8 p0, v2, 0x6

    invoke-virtual {v1, p0}, Ljava/nio/ByteBuffer;->getShort(I)S

    move-result p0

    if-nez p0, :cond_6

    add-int/lit8 p0, v2, 0xa

    .line 562
    invoke-virtual {v1, p0}, Ljava/nio/ByteBuffer;->getShort(I)S

    move-result p0

    and-int/2addr p0, v7

    if-ne p0, p1, :cond_6

    .line 563
    add-int/lit8 p0, v2, 0x10

    invoke-virtual {v1, p0}, Ljava/nio/ByteBuffer;->getInt(I)I

    move-result p0

    int-to-long v6, p0

    const-wide v8, 0xffffffffL

    and-long/2addr v6, v8

    .line 564
    add-int/lit8 p0, v2, 0xc

    invoke-virtual {v1, p0}, Ljava/nio/ByteBuffer;->getInt(I)I

    move-result p0

    int-to-long v10, p0

    and-long/2addr v8, v10

    add-long/2addr v8, v6

    .line 565
    invoke-virtual {v0}, Ljava/io/RandomAccessFile;->length()J

    move-result-wide v10
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    sub-long/2addr v10, v4

    int-to-long v1, v2

    add-long/2addr v10, v1

    cmp-long p0, v8, v10

    if-nez p0, :cond_6

    .line 566
    const/4 p0, 0x0

    :goto_1
    if-ge p0, p1, :cond_4

    .line 567
    const-wide/16 v1, 0x2e

    add-long v3, v6, v1

    const-string v5, "ZIP \u76ee\u5f55\u4e0d\u5b8c\u6574\u3002"

    cmp-long v10, v3, v8

    if-gtz v10, :cond_3

    .line 568
    :try_start_1
    invoke-virtual {v0, v6, v7}, Ljava/io/RandomAccessFile;->seek(J)V

    .line 569
    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->intLE(Ljava/io/RandomAccessFile;)J

    move-result-wide v3

    const-wide/32 v10, 0x2014b50    # 1.6619997E-316

    cmp-long v12, v3, v10

    if-nez v12, :cond_2

    .line 570
    const-wide/16 v3, 0x1c

    add-long/2addr v3, v6

    invoke-virtual {v0, v3, v4}, Ljava/io/RandomAccessFile;->seek(J)V

    .line 571
    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->shortLE(Ljava/io/RandomAccessFile;)I

    move-result v3

    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->shortLE(Ljava/io/RandomAccessFile;)I

    move-result v4

    add-int/2addr v3, v4

    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->shortLE(Ljava/io/RandomAccessFile;)I

    move-result v4

    add-int/2addr v3, v4

    .line 572
    const-wide/16 v4, 0x26

    add-long/2addr v4, v6

    invoke-virtual {v0, v4, v5}, Ljava/io/RandomAccessFile;->seek(J)V

    .line 573
    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->intLE(Ljava/io/RandomAccessFile;)J

    move-result-wide v4

    .line 574
    const/16 v10, 0x10

    ushr-long/2addr v4, v10

    const-wide/32 v10, 0xf000

    and-long/2addr v4, v10

    const-wide/32 v10, 0xa000

    cmp-long v12, v4, v10

    if-eqz v12, :cond_1

    .line 575
    int-to-long v3, v3

    add-long/2addr v3, v1

    add-long/2addr v6, v3

    .line 566
    add-int/lit8 p0, p0, 0x1

    goto :goto_1

    .line 574
    :cond_1
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p1, "ZIP \u542b\u4e0d\u5b89\u5168\u7684\u7b26\u53f7\u94fe\u63a5\u3002"

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0

    .line 569
    :cond_2
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-direct {p0, v5}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0

    .line 567
    :cond_3
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-direct {p0, v5}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 577
    :cond_4
    cmp-long p0, v6, v8

    if-nez p0, :cond_6

    .line 580
    invoke-virtual {v0}, Ljava/io/RandomAccessFile;->close()V

    .line 577
    return-void

    .line 559
    :cond_5
    :goto_2
    add-int/lit8 v2, v2, -0x1

    goto/16 :goto_0

    .line 580
    :cond_6
    invoke-virtual {v0}, Ljava/io/RandomAccessFile;->close()V

    .line 581
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p1, "ZIP \u76ee\u5f55\u683c\u5f0f\u65e0\u6548\u3002"

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0

    .line 554
    :catchall_0
    move-exception p0

    :try_start_2
    invoke-virtual {v0}, Ljava/io/RandomAccessFile;->close()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_1

    goto :goto_3

    :catchall_1
    move-exception p1

    invoke-virtual {p0, p1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_3
    throw p0
.end method

.method private relocate(Ljava/io/File;Ljava/io/File;Lorg/json/JSONObject;Ljava/io/File;Ljava/lang/String;Ljava/lang/String;Z)Z
    .locals 6
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 416
    invoke-virtual {p4}, Ljava/io/File;->exists()Z

    move-result v0

    if-eqz v0, :cond_d

    .line 417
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

    .line 418
    :goto_0
    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->requireParent(Ljava/io/File;)V

    .line 419
    invoke-virtual {v0}, Ljava/io/File;->exists()Z

    move-result v1

    if-nez v1, :cond_c

    .line 420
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

    .line 423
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

    .line 424
    :goto_1
    const/4 v2, 0x0

    :goto_2
    invoke-virtual {v1}, Lorg/json/JSONArray;->length()I

    move-result v3

    const-string v4, "/"

    if-ge v2, v3, :cond_2

    .line 425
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

    .line 424
    add-int/lit8 v2, v2, 0x1

    goto :goto_2

    .line 427
    :cond_2
    const/4 v2, 0x1

    if-eqz p7, :cond_4

    .line 428
    invoke-virtual {v1}, Lorg/json/JSONArray;->length()I

    move-result p3

    add-int/2addr p3, v2

    invoke-static {p2, p3}, Ltt/xinjian/cn/ProjectFiles;->requireRoom(Ljava/io/File;I)V

    .line 429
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

    .line 431
    const-wide/32 p5, 0x4000000

    :try_start_0
    invoke-static {p4, p2, p5, p6}, Ltt/xinjian/cn/ProjectFiles;->copy(Ljava/io/File;Ljava/io/File;J)J

    .line 432
    invoke-virtual {p2, v0}, Ljava/io/File;->renameTo(Ljava/io/File;)Z

    move-result p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-eqz p1, :cond_3

    .line 433
    invoke-static {p2}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    .line 434
    return v2

    .line 432
    :cond_3
    :try_start_1
    new-instance p1, Ljava/io/IOException;

    invoke-direct {p1}, Ljava/io/IOException;-><init>()V

    throw p1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 433
    :catchall_0
    move-exception p1

    invoke-static {p2}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    throw p1

    .line 436
    :cond_4
    const-string p2, "entry"

    invoke-virtual {p3, p2}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p7

    .line 437
    invoke-virtual {p4, v0}, Ljava/io/File;->renameTo(Ljava/io/File;)Z

    move-result v1

    if-eqz v1, :cond_a

    .line 439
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

    .line 440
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

    .line 441
    invoke-static {p1, p3}, Ltt/xinjian/cn/ProjectFiles;->save(Ljava/io/File;Lorg/json/JSONObject;)V
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_0

    .line 446
    :cond_7
    nop

    .line 447
    invoke-virtual {p6}, Ljava/lang/String;->isEmpty()Z

    move-result p1

    if-eqz p1, :cond_8

    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    .line 448
    :cond_8
    return v2

    .line 443
    :catch_0
    move-exception p1

    .line 444
    invoke-virtual {v0, p4}, Ljava/io/File;->renameTo(Ljava/io/File;)Z

    move-result p2

    if-nez p2, :cond_9

    new-instance p2, Ljava/io/IOException;

    const-string p3, "Rollback failed"

    invoke-direct {p2, p3, p1}, Ljava/io/IOException;-><init>(Ljava/lang/String;Ljava/lang/Throwable;)V

    throw p2

    .line 445
    :cond_9
    throw p1

    .line 437
    :cond_a
    new-instance p1, Ljava/io/IOException;

    invoke-direct {p1}, Ljava/io/IOException;-><init>()V

    throw p1

    .line 421
    :cond_b
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p2, "\u4e0d\u80fd\u79fb\u5230\u81ea\u5df1\u7684\u5b50\u76ee\u5f55\u3002"

    invoke-direct {p1, p2}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1

    .line 419
    :cond_c
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p2, "\u76ee\u6807\u5df2\u6709\u540c\u540d\u6587\u4ef6\u6216\u6587\u4ef6\u5939\u3002"

    invoke-direct {p1, p2}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1

    .line 416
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

    .line 347
    invoke-virtual {p0}, Ljava/io/File;->getParentFile()Ljava/io/File;

    move-result-object p0

    invoke-virtual {p0}, Ljava/io/File;->isDirectory()Z

    move-result p0

    if-eqz p0, :cond_0

    .line 348
    return-void

    .line 347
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

    .line 400
    invoke-static {p0}, Ltt/xinjian/cn/ProjectFiles;->tree(Ljava/io/File;)Lorg/json/JSONArray;

    move-result-object p0

    invoke-virtual {p0}, Lorg/json/JSONArray;->length()I

    move-result p0

    add-int/2addr p0, p1

    const/16 p1, 0x1000

    if-gt p0, p1, :cond_0

    .line 401
    return-void

    .line 400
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

    .line 331
    invoke-static {p1}, Ltt/xinjian/cn/ProjectFiles;->validatePath(Ljava/lang/String;)V

    .line 332
    new-instance v0, Ljava/io/File;

    invoke-direct {v0, p0, p1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 333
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

    .line 336
    return-object v0

    .line 334
    :cond_0
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p1, "\u6587\u4ef6\u8def\u5f84\u8d85\u51fa\u5de5\u7a0b\u76ee\u5f55\u3002"

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method private run(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/Object;
    .locals 19
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 62
    move-object/from16 v9, p0

    move-object/from16 v0, p1

    move-object/from16 v1, p2

    move-object/from16 v6, p3

    move-object/from16 v7, p4

    iget-object v2, v9, Ltt/xinjian/cn/ProjectFiles;->root:Ljava/io/File;

    invoke-static {v2}, Ltt/xinjian/cn/ProjectFiles;->directory(Ljava/io/File;)V

    .line 63
    invoke-virtual/range {p1 .. p1}, Ljava/lang/String;->hashCode()I

    move-result v2

    const/4 v11, 0x6

    const/4 v12, 0x3

    const/4 v13, 0x5

    const/4 v14, 0x2

    const/4 v15, 0x0

    const/4 v3, 0x1

    .line 81
    invoke-static {v3}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v16

    .line 63
    const/16 v17, -0x1

    sparse-switch v2, :sswitch_data_0

    :cond_0
    goto/16 :goto_0

    :sswitch_0
    const-string v2, "importFinish"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_0

    const/16 v2, 0x9

    goto/16 :goto_1

    :sswitch_1
    const-string v2, "importCancel"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_0

    const/16 v2, 0xa

    goto :goto_1

    :sswitch_2
    const-string v2, "importChunk"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_0

    const/16 v2, 0x8

    goto :goto_1

    :sswitch_3
    const-string v2, "importBegin"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_0

    const/4 v2, 0x7

    goto :goto_1

    :sswitch_4
    const-string v2, "gitStart"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_0

    const/4 v2, 0x1

    goto :goto_1

    :sswitch_5
    const-string v2, "gitAvailable"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_0

    const/4 v2, 0x0

    goto :goto_1

    :sswitch_6
    const-string v2, "gitPoll"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_0

    const/4 v2, 0x2

    goto :goto_1

    :sswitch_7
    const-string v2, "list"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_0

    const/4 v2, 0x4

    goto :goto_1

    :sswitch_8
    const-string v2, "createTemplate"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_0

    const/4 v2, 0x6

    goto :goto_1

    :sswitch_9
    const-string v2, "gitCancel"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_0

    const/4 v2, 0x3

    goto :goto_1

    :sswitch_a
    const-string v2, "create"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_0

    const/4 v2, 0x5

    goto :goto_1

    :goto_0
    const/4 v2, -0x1

    :goto_1
    const/4 v4, 0x0

    packed-switch v2, :pswitch_data_0

    .line 83
    iget-object v2, v9, Ltt/xinjian/cn/ProjectFiles;->git:Ltt/xinjian/cn/GitWorkspace;

    invoke-virtual {v2, v1}, Ltt/xinjian/cn/GitWorkspace;->locksProject(Ljava/lang/String;)Z

    move-result v2

    if-nez v2, :cond_1d

    const-string v2, "deleteProject"

    invoke-virtual {v2, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v4

    if-eqz v4, :cond_3

    iget-object v4, v9, Ltt/xinjian/cn/ProjectFiles;->git:Ltt/xinjian/cn/GitWorkspace;

    invoke-virtual {v4, v1}, Ltt/xinjian/cn/GitWorkspace;->busy(Ljava/lang/String;)Z

    move-result v4

    if-nez v4, :cond_1d

    goto/16 :goto_2

    .line 81
    :pswitch_0
    invoke-direct {v9, v1}, Ltt/xinjian/cn/ProjectFiles;->cancel(Ljava/lang/String;)V

    return-object v16

    .line 80
    :pswitch_1
    invoke-direct {v9, v1, v6}, Ltt/xinjian/cn/ProjectFiles;->finish(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    return-object v0

    .line 79
    :pswitch_2
    invoke-direct {v9, v1, v6, v7}, Ltt/xinjian/cn/ProjectFiles;->append(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Z

    move-result v0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    return-object v0

    .line 78
    :pswitch_3
    invoke-direct {v9, v6}, Ltt/xinjian/cn/ProjectFiles;->begin(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    return-object v0

    .line 76
    :pswitch_4
    invoke-virtual/range {p4 .. p4}, Ljava/lang/String;->length()I

    move-result v0

    const/high16 v1, 0x10000

    if-gt v0, v1, :cond_1

    .line 77
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0, v7}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    invoke-direct {v9, v6, v4, v0}, Ltt/xinjian/cn/ProjectFiles;->create(Ljava/lang/String;Ljava/io/File;Lorg/json/JSONObject;)Lorg/json/JSONObject;

    move-result-object v0

    return-object v0

    .line 76
    :cond_1
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u5de5\u7a0b\u6a21\u677f\u8fc7\u5927\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 74
    :pswitch_5
    invoke-direct {v9, v6, v4, v4}, Ltt/xinjian/cn/ProjectFiles;->create(Ljava/lang/String;Ljava/io/File;Lorg/json/JSONObject;)Lorg/json/JSONObject;

    move-result-object v0

    return-object v0

    .line 73
    :pswitch_6
    invoke-direct/range {p0 .. p0}, Ltt/xinjian/cn/ProjectFiles;->list()Lorg/json/JSONArray;

    move-result-object v0

    return-object v0

    .line 72
    :pswitch_7
    iget-object v0, v9, Ltt/xinjian/cn/ProjectFiles;->git:Ltt/xinjian/cn/GitWorkspace;

    invoke-virtual {v0, v1}, Ltt/xinjian/cn/GitWorkspace;->cancel(Ljava/lang/String;)Z

    move-result v0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    return-object v0

    .line 70
    :pswitch_8
    :try_start_0
    iget-object v0, v9, Ltt/xinjian/cn/ProjectFiles;->git:Ltt/xinjian/cn/GitWorkspace;

    invoke-virtual {v0, v1}, Ltt/xinjian/cn/GitWorkspace;->poll(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v0
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_0

    return-object v0

    .line 71
    :catch_0
    move-exception v0

    new-instance v1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-virtual {v0}, Ljava/io/IOException;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v1, v0}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v1

    .line 66
    :pswitch_9
    invoke-virtual/range {p4 .. p4}, Ljava/lang/String;->length()I

    move-result v0

    const v2, 0x8000

    if-gt v0, v2, :cond_2

    .line 67
    :try_start_1
    iget-object v0, v9, Ltt/xinjian/cn/ProjectFiles;->git:Ltt/xinjian/cn/GitWorkspace;

    new-instance v2, Lorg/json/JSONObject;

    invoke-direct {v2, v7}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, v6, v1, v2}, Ltt/xinjian/cn/GitWorkspace;->start(Ljava/lang/String;Ljava/lang/String;Lorg/json/JSONObject;)Ljava/lang/String;

    move-result-object v0
    :try_end_1
    .catch Ljava/io/IOException; {:try_start_1 .. :try_end_1} :catch_1

    return-object v0

    .line 68
    :catch_1
    move-exception v0

    new-instance v1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-virtual {v0}, Ljava/io/IOException;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v1, v0}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v1

    .line 66
    :cond_2
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "Git \u53c2\u6570\u8fc7\u591a\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 64
    :pswitch_a
    invoke-static {}, Ltt/xinjian/cn/GitWorkspace;->available()Z

    move-result v0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    return-object v0

    .line 86
    :cond_3
    :goto_2
    invoke-direct {v9, v1}, Ltt/xinjian/cn/ProjectFiles;->project(Ljava/lang/String;)Ljava/io/File;

    move-result-object v4

    .line 87
    new-instance v5, Ljava/io/File;

    const-string v8, "files"

    invoke-direct {v5, v4, v8}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 88
    invoke-static {v4}, Ltt/xinjian/cn/ProjectFiles;->metadata(Ljava/io/File;)Lorg/json/JSONObject;

    move-result-object v8

    .line 89
    const-string v10, "tree"

    invoke-virtual {v10, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v10

    if-eqz v10, :cond_4

    const-string v0, "nodes"

    invoke-static {v5}, Ltt/xinjian/cn/ProjectFiles;->tree(Ljava/io/File;)Lorg/json/JSONArray;

    move-result-object v1

    invoke-virtual {v8, v0, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    return-object v0

    .line 90
    :cond_4
    const-string v10, "open"

    invoke-virtual {v10, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v10

    if-eqz v10, :cond_5

    .line 91
    const-string v0, "opened"

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v1

    invoke-virtual {v8, v0, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    .line 92
    invoke-static {v4, v8}, Ltt/xinjian/cn/ProjectFiles;->save(Ljava/io/File;Lorg/json/JSONObject;)V

    .line 93
    return-object v8

    .line 95
    :cond_5
    const-string v10, "export"

    invoke-virtual {v10, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v10

    if-eqz v10, :cond_6

    invoke-direct {v9, v5, v8}, Ltt/xinjian/cn/ProjectFiles;->export(Ljava/io/File;Lorg/json/JSONObject;)Z

    move-result v0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    return-object v0

    .line 96
    :cond_6
    const-string v10, "favorite"

    invoke-virtual {v10, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v18

    if-eqz v18, :cond_7

    .line 97
    invoke-static/range {p4 .. p4}, Ljava/lang/Boolean;->parseBoolean(Ljava/lang/String;)Z

    move-result v0

    invoke-virtual {v8, v10, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    .line 98
    invoke-static {v4, v8}, Ltt/xinjian/cn/ProjectFiles;->save(Ljava/io/File;Lorg/json/JSONObject;)V

    .line 99
    return-object v8

    .line 101
    :cond_7
    const-string v10, "renameProject"

    invoke-virtual {v10, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v10

    if-eqz v10, :cond_8

    .line 102
    invoke-direct {v9, v6, v1}, Ltt/xinjian/cn/ProjectFiles;->uniqueName(Ljava/lang/String;Ljava/lang/String;)V

    .line 103
    const-string v0, "name"

    invoke-virtual {v8, v0, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 104
    invoke-static {v4, v8}, Ltt/xinjian/cn/ProjectFiles;->save(Ljava/io/File;Lorg/json/JSONObject;)V

    .line 105
    return-object v8

    .line 107
    :cond_8
    invoke-virtual {v2, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_a

    .line 108
    new-instance v0, Ljava/io/File;

    iget-object v1, v9, Ltt/xinjian/cn/ProjectFiles;->root:Ljava/io/File;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, ".deleted-"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-static {}, Ljava/util/UUID;->randomUUID()Ljava/util/UUID;

    move-result-object v3

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-direct {v0, v1, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 109
    invoke-virtual {v4, v0}, Ljava/io/File;->renameTo(Ljava/io/File;)Z

    move-result v1

    if-eqz v1, :cond_9

    .line 110
    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    .line 111
    return-object v16

    .line 109
    :cond_9
    new-instance v0, Ljava/io/IOException;

    invoke-direct {v0}, Ljava/io/IOException;-><init>()V

    throw v0

    .line 113
    :cond_a
    const-string v1, "entry"

    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_b

    invoke-virtual/range {p3 .. p3}, Ljava/lang/String;->isEmpty()Z

    move-result v2

    if-eqz v2, :cond_b

    .line 114
    const-string v0, ""

    invoke-virtual {v8, v1, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 115
    invoke-static {v4, v8}, Ltt/xinjian/cn/ProjectFiles;->save(Ljava/io/File;Lorg/json/JSONObject;)V

    .line 116
    return-object v16

    .line 118
    :cond_b
    invoke-static {v5, v6}, Ltt/xinjian/cn/ProjectFiles;->resolve(Ljava/io/File;Ljava/lang/String;)Ljava/io/File;

    move-result-object v10

    .line 119
    invoke-virtual/range {p1 .. p1}, Ljava/lang/String;->hashCode()I

    move-result v2

    sparse-switch v2, :sswitch_data_1

    :cond_c
    goto/16 :goto_3

    :sswitch_b
    const-string v2, "importAsset"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_c

    const/4 v0, 0x4

    goto/16 :goto_4

    :sswitch_c
    const-string v2, "writeExpected"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_c

    const/4 v0, 0x7

    goto/16 :goto_4

    :sswitch_d
    const-string v2, "write"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_c

    const/4 v0, 0x6

    goto :goto_4

    :sswitch_e
    const-string v2, "mkdir"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_c

    const/4 v0, 0x0

    goto :goto_4

    :sswitch_f
    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_c

    const/16 v0, 0x8

    goto :goto_4

    :sswitch_10
    const-string v2, "bytes"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_c

    const/4 v0, 0x3

    goto :goto_4

    :sswitch_11
    const-string v2, "read"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_c

    const/4 v0, 0x2

    goto :goto_4

    :sswitch_12
    const-string v2, "move"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_c

    const/16 v0, 0xa

    goto :goto_4

    :sswitch_13
    const-string v2, "make"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_c

    const/4 v0, 0x1

    goto :goto_4

    :sswitch_14
    const-string v2, "copy"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_c

    const/16 v0, 0xb

    goto :goto_4

    :sswitch_15
    const-string v2, "preview"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_c

    const/4 v0, 0x5

    goto :goto_4

    :sswitch_16
    const-string v2, "delete"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_c

    const/16 v0, 0x9

    goto :goto_4

    :goto_3
    const/4 v0, -0x1

    :goto_4
    const-string v2, "\u8bf7\u586b\u5199\u76ee\u6807\u8def\u5f84\u3002"

    const-string v11, "\u540d\u79f0\u5df2\u5b58\u5728\u3002"

    const/high16 v12, 0x800000

    packed-switch v0, :pswitch_data_1

    .line 182
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u672a\u77e5\u5de5\u7a0b\u64cd\u4f5c\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 180
    :pswitch_b
    invoke-virtual/range {p4 .. p4}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-nez v0, :cond_d

    .line 181
    const/4 v0, 0x1

    move-object/from16 v1, p0

    move-object v2, v4

    move-object v3, v5

    move-object v4, v8

    move-object v5, v10

    move-object/from16 v6, p3

    move-object/from16 v7, p4

    move v8, v0

    invoke-direct/range {v1 .. v8}, Ltt/xinjian/cn/ProjectFiles;->relocate(Ljava/io/File;Ljava/io/File;Lorg/json/JSONObject;Ljava/io/File;Ljava/lang/String;Ljava/lang/String;Z)Z

    move-result v0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    return-object v0

    .line 180
    :cond_d
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-direct {v0, v2}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 177
    :pswitch_c
    invoke-virtual/range {p4 .. p4}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-nez v0, :cond_e

    .line 178
    const/4 v0, 0x0

    move-object/from16 v1, p0

    move-object v2, v4

    move-object v3, v5

    move-object v4, v8

    move-object v5, v10

    move-object/from16 v6, p3

    move-object/from16 v7, p4

    move v8, v0

    invoke-direct/range {v1 .. v8}, Ltt/xinjian/cn/ProjectFiles;->relocate(Ljava/io/File;Ljava/io/File;Lorg/json/JSONObject;Ljava/io/File;Ljava/lang/String;Ljava/lang/String;Z)Z

    move-result v0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    return-object v0

    .line 177
    :cond_e
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-direct {v0, v2}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 175
    :pswitch_d
    const-string v7, ""

    const/4 v0, 0x0

    move-object/from16 v1, p0

    move-object v2, v4

    move-object v3, v5

    move-object v4, v8

    move-object v5, v10

    move-object/from16 v6, p3

    move v8, v0

    invoke-direct/range {v1 .. v8}, Ltt/xinjian/cn/ProjectFiles;->relocate(Ljava/io/File;Ljava/io/File;Lorg/json/JSONObject;Ljava/io/File;Ljava/lang/String;Ljava/lang/String;Z)Z

    move-result v0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    return-object v0

    .line 170
    :pswitch_e
    invoke-virtual {v10}, Ljava/io/File;->isFile()Z

    move-result v0

    if-eqz v0, :cond_f

    .line 171
    invoke-virtual {v8, v1, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 172
    invoke-static {v4, v8}, Ltt/xinjian/cn/ProjectFiles;->save(Ljava/io/File;Lorg/json/JSONObject;)V

    .line 173
    return-object v16

    .line 170
    :cond_f
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u5165\u53e3\u5fc5\u987b\u662f\u5de5\u7a0b\u4e2d\u7684\u6587\u4ef6\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 162
    :pswitch_f
    invoke-virtual/range {p4 .. p4}, Ljava/lang/String;->length()I

    move-result v0

    const v1, 0x6000400

    if-gt v0, v1, :cond_12

    .line 163
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0, v7}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    .line 164
    const-string v1, "text"

    invoke-virtual {v0, v1}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 165
    invoke-static {v10, v12}, Ltt/xinjian/cn/ProjectFiles;->text(Ljava/io/File;I)Ljava/lang/String;

    move-result-object v2

    .line 166
    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_10

    return-object v16

    .line 167
    :cond_10
    const-string v3, "expected"

    invoke-virtual {v0, v3}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v2, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_11

    .line 168
    invoke-static {v4, v10, v1}, Ltt/xinjian/cn/ProjectFiles;->write(Ljava/io/File;Ljava/io/File;Ljava/lang/String;)Z

    move-result v0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    return-object v0

    .line 167
    :cond_11
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u78c1\u76d8\u6587\u4ef6\u5df2\u53d8\u5316\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 162
    :cond_12
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u4fdd\u5b58\u8bf7\u6c42\u8fc7\u5927\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 160
    :pswitch_10
    invoke-static {v4, v10, v7}, Ltt/xinjian/cn/ProjectFiles;->write(Ljava/io/File;Ljava/io/File;Ljava/lang/String;)Z

    move-result v0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    return-object v0

    .line 152
    :pswitch_11
    invoke-virtual {v10}, Ljava/io/File;->isFile()Z

    move-result v0

    if-eqz v0, :cond_14

    invoke-static/range {p3 .. p3}, Ltt/xinjian/cn/ProjectPreview;->isDocument(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_14

    .line 154
    :try_start_2
    invoke-static {v5}, Ltt/xinjian/cn/ProjectPreview;->freeze(Ljava/io/File;)Ltt/xinjian/cn/ProjectPreview;

    move-result-object v0
    :try_end_2
    .catch Ljava/io/IOException; {:try_start_2 .. :try_end_2} :catch_2

    .line 155
    nop

    .line 156
    invoke-virtual {v0, v6}, Ltt/xinjian/cn/ProjectPreview;->contains(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_13

    .line 157
    iget-object v1, v9, Ltt/xinjian/cn/ProjectFiles;->activity:Landroid/app/Activity;

    new-instance v2, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda3;

    invoke-direct {v2, v9, v0, v6}, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda3;-><init>(Ltt/xinjian/cn/ProjectFiles;Ltt/xinjian/cn/ProjectPreview;Ljava/lang/String;)V

    invoke-virtual {v1, v2}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 158
    return-object v16

    .line 156
    :cond_13
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u9884\u89c8\u5165\u53e3\u4e0d\u5728\u53ef\u8bbf\u95ee\u7684\u9759\u6001\u8d44\u6e90\u4e2d\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 155
    :catch_2
    move-exception v0

    move-object v1, v0

    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-virtual {v1}, Ljava/io/IOException;->getMessage()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 152
    :cond_14
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u8bf7\u9009\u62e9\u5de5\u7a0b\u4e2d\u7684 HTML \u6587\u4ef6\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 140
    :pswitch_12
    invoke-static {v10}, Ltt/xinjian/cn/ProjectFiles;->requireParent(Ljava/io/File;)V

    .line 141
    invoke-static {v5, v3}, Ltt/xinjian/cn/ProjectFiles;->requireRoom(Ljava/io/File;I)V

    .line 142
    invoke-virtual/range {p4 .. p4}, Ljava/lang/String;->length()I

    move-result v0

    const v1, 0x55555a

    if-gt v0, v1, :cond_17

    .line 143
    invoke-static {v7, v15}, Landroid/util/Base64;->decode(Ljava/lang/String;I)[B

    move-result-object v0

    .line 144
    array-length v1, v0

    const/high16 v2, 0x400000

    if-gt v1, v2, :cond_16

    invoke-virtual {v10}, Ljava/io/File;->exists()Z

    move-result v1

    if-nez v1, :cond_16

    .line 145
    const-string v1, ".import-"

    const-string v2, ".tmp"

    invoke-static {v1, v2, v4}, Ljava/io/File;->createTempFile(Ljava/lang/String;Ljava/lang/String;Ljava/io/File;)Ljava/io/File;

    move-result-object v1

    .line 147
    :try_start_3
    new-instance v2, Ljava/io/FileOutputStream;

    invoke-direct {v2, v1}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_2

    :try_start_4
    invoke-virtual {v2, v0}, Ljava/io/FileOutputStream;->write([B)V

    invoke-virtual {v2}, Ljava/io/FileOutputStream;->getFD()Ljava/io/FileDescriptor;

    move-result-object v0

    invoke-virtual {v0}, Ljava/io/FileDescriptor;->sync()V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_0

    :try_start_5
    invoke-virtual {v2}, Ljava/io/FileOutputStream;->close()V

    .line 148
    invoke-virtual {v1, v10}, Ljava/io/File;->renameTo(Ljava/io/File;)Z

    move-result v0
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_2

    if-eqz v0, :cond_15

    .line 149
    invoke-virtual {v1}, Ljava/io/File;->delete()Z

    .line 150
    return-object v16

    .line 148
    :cond_15
    :try_start_6
    new-instance v0, Ljava/io/IOException;

    invoke-direct {v0}, Ljava/io/IOException;-><init>()V

    throw v0
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_2

    .line 147
    :catchall_0
    move-exception v0

    move-object v3, v0

    :try_start_7
    invoke-virtual {v2}, Ljava/io/FileOutputStream;->close()V
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_1

    goto :goto_5

    :catchall_1
    move-exception v0

    move-object v2, v0

    :try_start_8
    invoke-virtual {v3, v2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_5
    throw v3
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_2

    .line 149
    :catchall_2
    move-exception v0

    invoke-virtual {v1}, Ljava/io/File;->delete()Z

    throw v0

    .line 144
    :cond_16
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u6587\u4ef6\u8fc7\u5927\u6216\u76ee\u6807\u5df2\u5b58\u5728\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 142
    :cond_17
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u5bfc\u5165\u6587\u4ef6\u6700\u591a 4 MiB\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 134
    :pswitch_13
    invoke-virtual {v10}, Ljava/io/File;->isFile()Z

    move-result v0

    if-eqz v0, :cond_18

    invoke-virtual {v10}, Ljava/io/File;->length()J

    move-result-wide v0

    const-wide/32 v2, 0x800000

    cmp-long v4, v0, v2

    if-gtz v4, :cond_18

    .line 135
    new-instance v1, Ljava/io/FileInputStream;

    invoke-direct {v1, v10}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V

    :try_start_9
    new-instance v4, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v4}, Ljava/io/ByteArrayOutputStream;-><init>()V
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_5

    .line 136
    :try_start_a
    invoke-static {v1, v4, v2, v3}, Ltt/xinjian/cn/ProjectFiles;->transfer(Ljava/io/InputStream;Ljava/io/OutputStream;J)J

    .line 137
    invoke-virtual {v4}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object v0

    invoke-static {v0, v14}, Landroid/util/Base64;->encodeToString([BI)Ljava/lang/String;

    move-result-object v0
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_3

    .line 138
    :try_start_b
    invoke-virtual {v4}, Ljava/io/ByteArrayOutputStream;->close()V
    :try_end_b
    .catchall {:try_start_b .. :try_end_b} :catchall_5

    invoke-virtual {v1}, Ljava/io/FileInputStream;->close()V

    .line 137
    return-object v0

    .line 135
    :catchall_3
    move-exception v0

    move-object v2, v0

    :try_start_c
    invoke-virtual {v4}, Ljava/io/ByteArrayOutputStream;->close()V
    :try_end_c
    .catchall {:try_start_c .. :try_end_c} :catchall_4

    goto :goto_6

    :catchall_4
    move-exception v0

    move-object v3, v0

    :try_start_d
    invoke-virtual {v2, v3}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_6
    throw v2
    :try_end_d
    .catchall {:try_start_d .. :try_end_d} :catchall_5

    :catchall_5
    move-exception v0

    move-object v2, v0

    :try_start_e
    invoke-virtual {v1}, Ljava/io/FileInputStream;->close()V
    :try_end_e
    .catchall {:try_start_e .. :try_end_e} :catchall_6

    goto :goto_7

    :catchall_6
    move-exception v0

    move-object v1, v0

    invoke-virtual {v2, v1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_7
    throw v2

    .line 134
    :cond_18
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u8fd0\u884c\u5feb\u7167\u5355\u4e2a\u6587\u4ef6\u6700\u5927\u4e3a 8 MiB\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 130
    :pswitch_14
    invoke-static {v10, v12}, Ltt/xinjian/cn/ProjectFiles;->text(Ljava/io/File;I)Ljava/lang/String;

    move-result-object v0

    .line 131
    invoke-virtual {v0, v15}, Ljava/lang/String;->indexOf(I)I

    move-result v1

    if-gez v1, :cond_19

    .line 132
    return-object v0

    .line 131
    :cond_19
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u8fd9\u4e2a\u6587\u4ef6\u542b\u6709\u4e8c\u8fdb\u5236\u5185\u5bb9\uff0c\u53ef\u4ee5\u968f\u5de5\u7a0b\u539f\u6837\u5bfc\u51fa\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 125
    :pswitch_15
    invoke-static {v10}, Ltt/xinjian/cn/ProjectFiles;->requireParent(Ljava/io/File;)V

    .line 126
    invoke-static {v5, v3}, Ltt/xinjian/cn/ProjectFiles;->requireRoom(Ljava/io/File;I)V

    .line 127
    invoke-virtual {v10}, Ljava/io/File;->createNewFile()Z

    move-result v0

    if-eqz v0, :cond_1a

    .line 128
    return-object v16

    .line 127
    :cond_1a
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-direct {v0, v11}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 121
    :pswitch_16
    invoke-static {v10}, Ltt/xinjian/cn/ProjectFiles;->requireParent(Ljava/io/File;)V

    .line 122
    invoke-static {v5, v3}, Ltt/xinjian/cn/ProjectFiles;->requireRoom(Ljava/io/File;I)V

    .line 123
    invoke-virtual {v10}, Ljava/io/File;->mkdir()Z

    move-result v0

    if-nez v0, :cond_1b

    invoke-static {v11}, Ltt/xinjian/cn/ProjectFiles;->fail(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_1c

    :cond_1b
    const/4 v15, 0x1

    :cond_1c
    invoke-static {v15}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    return-object v0

    .line 84
    :cond_1d
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u5de5\u7a0b\u6b63\u5728\u6267\u884c Git \u64cd\u4f5c\uff0c\u8bf7\u7a0d\u5019\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    :sswitch_data_0
    .sparse-switch
        -0x509a5f04 -> :sswitch_a
        -0x4ce9fb14 -> :sswitch_9
        -0x17c7ea6a -> :sswitch_8
        0x32b09e -> :sswitch_7
        0x25762b1 -> :sswitch_6
        0x2741c717 -> :sswitch_5
        0x48c157b0 -> :sswitch_4
        0x55ef9404 -> :sswitch_3
        0x55ff3dc8 -> :sswitch_2
        0x69827e7f -> :sswitch_1
        0x6f11dc98 -> :sswitch_0
    .end sparse-switch

    :pswitch_data_0
    .packed-switch 0x0
        :pswitch_a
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

    :sswitch_data_1
    .sparse-switch
        -0x4f997a55 -> :sswitch_16
        -0x12f71c38 -> :sswitch_15
        0x2eaf75 -> :sswitch_14
        0x3305ee -> :sswitch_13
        0x333bd1 -> :sswitch_12
        0x355996 -> :sswitch_11
        0x59dc06b -> :sswitch_10
        0x5c30872 -> :sswitch_f
        0x6322a2f -> :sswitch_e
        0x6c257df -> :sswitch_d
        0x1e91b3b7 -> :sswitch_c
        0x55e8064b -> :sswitch_b
    .end sparse-switch

    :pswitch_data_1
    .packed-switch 0x0
        :pswitch_16
        :pswitch_15
        :pswitch_14
        :pswitch_13
        :pswitch_12
        :pswitch_11
        :pswitch_10
        :pswitch_f
        :pswitch_e
        :pswitch_d
        :pswitch_c
        :pswitch_b
    .end packed-switch
.end method

.method private static save(Ljava/io/File;Lorg/json/JSONObject;)V
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 385
    new-instance v0, Landroid/util/AtomicFile;

    new-instance v1, Ljava/io/File;

    const-string v2, "info.json"

    invoke-direct {v1, p0, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-direct {v0, v1}, Landroid/util/AtomicFile;-><init>(Ljava/io/File;)V

    .line 386
    invoke-virtual {v0}, Landroid/util/AtomicFile;->startWrite()Ljava/io/FileOutputStream;

    move-result-object p0

    .line 388
    :try_start_0
    invoke-virtual {p1}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p1

    sget-object v1, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {p1, v1}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p1

    invoke-virtual {p0, p1}, Ljava/io/FileOutputStream;->write([B)V

    .line 389
    invoke-virtual {v0, p0}, Landroid/util/AtomicFile;->finishWrite(Ljava/io/FileOutputStream;)V
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_0

    .line 390
    nop

    .line 391
    return-void

    .line 390
    :catch_0
    move-exception p1

    invoke-virtual {v0, p0}, Landroid/util/AtomicFile;->failWrite(Ljava/io/FileOutputStream;)V

    throw p1
.end method

.method private static seed(Ljava/io/File;Lorg/json/JSONObject;)Ljava/lang/String;
    .locals 6
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 249
    const-string v0, "files"

    invoke-virtual {p1, v0}, Lorg/json/JSONObject;->getJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v0

    .line 250
    invoke-virtual {v0}, Lorg/json/JSONArray;->length()I

    move-result v1

    const/16 v2, 0x20

    if-gt v1, v2, :cond_4

    .line 251
    new-instance v1, Ljava/util/HashMap;

    invoke-direct {v1}, Ljava/util/HashMap;-><init>()V

    .line 252
    const/4 v2, 0x0

    :goto_0
    invoke-virtual {v0}, Lorg/json/JSONArray;->length()I

    move-result v3

    if-ge v2, v3, :cond_1

    .line 253
    invoke-virtual {v0, v2}, Lorg/json/JSONArray;->getJSONObject(I)Lorg/json/JSONObject;

    move-result-object v3

    .line 254
    const-string v4, "path"

    invoke-virtual {v3, v4}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    .line 255
    invoke-static {p0, v4}, Ltt/xinjian/cn/ProjectFiles;->resolve(Ljava/io/File;Ljava/lang/String;)Ljava/io/File;

    move-result-object v5

    .line 256
    invoke-static {v1, v4}, Ltt/xinjian/cn/ProjectFiles;->rejectCaseConflict(Ljava/util/Map;Ljava/lang/String;)V

    .line 257
    invoke-virtual {v5}, Ljava/io/File;->getParentFile()Ljava/io/File;

    move-result-object v4

    invoke-static {v4}, Ltt/xinjian/cn/ProjectFiles;->directory(Ljava/io/File;)V

    .line 258
    invoke-virtual {v5}, Ljava/io/File;->exists()Z

    move-result v4

    if-nez v4, :cond_0

    .line 259
    new-instance v4, Ljava/io/FileOutputStream;

    invoke-direct {v4, v5}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V

    .line 260
    :try_start_0
    const-string v5, "text"

    invoke-virtual {v3, v5}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    sget-object v5, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {v3, v5}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object v3

    invoke-virtual {v4, v3}, Ljava/io/FileOutputStream;->write([B)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 261
    invoke-virtual {v4}, Ljava/io/FileOutputStream;->close()V

    .line 252
    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    .line 259
    :catchall_0
    move-exception p0

    :try_start_1
    invoke-virtual {v4}, Ljava/io/FileOutputStream;->close()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    goto :goto_1

    :catchall_1
    move-exception p1

    invoke-virtual {p0, p1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_1
    throw p0

    .line 258
    :cond_0
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p1, "\u6a21\u677f\u542b\u91cd\u590d\u6587\u4ef6\u3002"

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0

    .line 263
    :cond_1
    const-string v0, "entry"

    invoke-virtual {p1, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 264
    invoke-virtual {p1}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-nez v0, :cond_3

    invoke-static {p0, p1}, Ltt/xinjian/cn/ProjectFiles;->resolve(Ljava/io/File;Ljava/lang/String;)Ljava/io/File;

    move-result-object p0

    invoke-virtual {p0}, Ljava/io/File;->isFile()Z

    move-result p0

    if-eqz p0, :cond_2

    goto :goto_2

    :cond_2
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p1, "\u6a21\u677f\u5165\u53e3\u4e0d\u5b58\u5728\u3002"

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0

    .line 265
    :cond_3
    :goto_2
    return-object p1

    .line 250
    :cond_4
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p1, "\u5de5\u7a0b\u6a21\u677f\u6587\u4ef6\u8fc7\u591a\u3002"

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method private static shortLE(Ljava/io/RandomAccessFile;)I
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 545
    invoke-virtual {p0}, Ljava/io/RandomAccessFile;->readShort()S

    move-result p0

    invoke-static {p0}, Ljava/lang/Short;->reverseBytes(S)S

    move-result p0

    const v0, 0xffff

    and-int/2addr p0, v0

    return p0
.end method

.method private static text(Ljava/io/File;I)Ljava/lang/String;
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 364
    invoke-virtual {p0}, Ljava/io/File;->isFile()Z

    move-result v0

    if-eqz v0, :cond_0

    .line 365
    new-instance v0, Ljava/io/FileInputStream;

    invoke-direct {v0, p0}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V

    :try_start_0
    new-instance p0, Ljava/io/ByteArrayOutputStream;

    invoke-direct {p0}, Ljava/io/ByteArrayOutputStream;-><init>()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    .line 366
    int-to-long v1, p1

    :try_start_1
    invoke-static {v0, p0, v1, v2}, Ltt/xinjian/cn/ProjectFiles;->transfer(Ljava/io/InputStream;Ljava/io/OutputStream;J)J
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 368
    :try_start_2
    sget-object p1, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {p1}, Ljava/nio/charset/Charset;->newDecoder()Ljava/nio/charset/CharsetDecoder;

    move-result-object p1

    sget-object v1, Ljava/nio/charset/CodingErrorAction;->REPORT:Ljava/nio/charset/CodingErrorAction;

    invoke-virtual {p1, v1}, Ljava/nio/charset/CharsetDecoder;->onMalformedInput(Ljava/nio/charset/CodingErrorAction;)Ljava/nio/charset/CharsetDecoder;

    move-result-object p1

    sget-object v1, Ljava/nio/charset/CodingErrorAction;->REPORT:Ljava/nio/charset/CodingErrorAction;

    .line 369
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

    .line 373
    :try_start_3
    invoke-virtual {p0}, Ljava/io/ByteArrayOutputStream;->close()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_2

    invoke-virtual {v0}, Ljava/io/FileInputStream;->close()V

    .line 368
    return-object p1

    .line 370
    :catch_0
    move-exception p1

    .line 371
    :try_start_4
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u8fd9\u4e2a\u6587\u4ef6\u4e0d\u662f UTF-8 \u6587\u672c\uff0c\u53ef\u4ee5\u968f\u5de5\u7a0b\u539f\u6837\u5bfc\u51fa\u3002"

    invoke-direct {p1, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_0

    .line 365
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

    .line 364
    :cond_0
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p1, "\u6587\u4ef6\u4e0d\u5b58\u5728\u3002"

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method private tokenMatches(Ljava/lang/String;)Z
    .locals 1

    .line 501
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

    .line 651
    const/16 v0, 0x2000

    new-array v0, v0, [B

    .line 652
    const-wide/16 v1, 0x0

    .line 653
    :goto_0
    invoke-virtual {p0, v0}, Ljava/io/InputStream;->read([B)I

    move-result v3

    const/4 v4, -0x1

    if-eq v3, v4, :cond_1

    .line 654
    int-to-long v4, v3

    add-long/2addr v1, v4

    .line 655
    cmp-long v4, v1, p2

    if-gtz v4, :cond_0

    .line 656
    const/4 v4, 0x0

    invoke-virtual {p1, v0, v4, v3}, Ljava/io/OutputStream;->write([BII)V

    goto :goto_0

    .line 655
    :cond_0
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p1, "\u6587\u4ef6\u6216\u89e3\u538b\u540e\u7684\u5185\u5bb9\u8d85\u8fc7\u5927\u5c0f\u9650\u5236\u3002"

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0

    .line 658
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

    .line 394
    new-instance v0, Lorg/json/JSONArray;

    invoke-direct {v0}, Lorg/json/JSONArray;-><init>()V

    .line 395
    const-string v1, ""

    invoke-static {p0, v1, v0}, Ltt/xinjian/cn/ProjectFiles;->collect(Ljava/io/File;Ljava/lang/String;Lorg/json/JSONArray;)V

    .line 396
    return-object v0
.end method

.method private uniqueName(Ljava/lang/String;Ljava/lang/String;)V
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 223
    invoke-static {p1}, Ltt/xinjian/cn/ProjectFiles;->component(Ljava/lang/String;)V

    .line 224
    invoke-direct {p0}, Ltt/xinjian/cn/ProjectFiles;->list()Lorg/json/JSONArray;

    move-result-object v0

    .line 225
    const/4 v1, 0x0

    :goto_0
    invoke-virtual {v0}, Lorg/json/JSONArray;->length()I

    move-result v2

    if-ge v1, v2, :cond_2

    .line 226
    invoke-virtual {v0, v1}, Lorg/json/JSONArray;->getJSONObject(I)Lorg/json/JSONObject;

    move-result-object v2

    .line 227
    const-string v3, "id"

    invoke-virtual {v2, v3}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {p2, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-nez v3, :cond_1

    const-string v3, "name"

    invoke-virtual {v2, v3}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {p1, v2}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result v2

    if-nez v2, :cond_0

    goto :goto_1

    .line 228
    :cond_0
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p2, "\u5df2\u6709\u540c\u540d\u5de5\u7a0b\uff0c\u8bf7\u6362\u4e00\u4e2a\u5de5\u7a0b\u540d\u79f0\u3002"

    invoke-direct {p1, p2}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1

    .line 225
    :cond_1
    :goto_1
    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    .line 231
    :cond_2
    return-void
.end method

.method private static unpack(Ljava/io/File;Ljava/io/File;)Ljava/lang/String;
    .locals 18
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 507
    move-object/from16 v0, p0

    move-object/from16 v1, p1

    .line 508
    nop

    .line 509
    nop

    .line 510
    new-instance v2, Ljava/util/HashSet;

    invoke-direct {v2}, Ljava/util/HashSet;-><init>()V

    .line 511
    new-instance v3, Ljava/util/HashMap;

    invoke-direct {v3}, Ljava/util/HashMap;-><init>()V

    .line 513
    new-instance v4, Ljava/util/zip/ZipFile;

    invoke-direct {v4, v0}, Ljava/util/zip/ZipFile;-><init>(Ljava/io/File;)V

    :try_start_0
    invoke-virtual {v4}, Ljava/util/zip/ZipFile;->size()I

    move-result v5
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_4

    invoke-virtual {v4}, Ljava/util/zip/ZipFile;->close()V

    .line 514
    const-string v4, "ZIP \u5185\u6709\u8fc7\u591a\u6587\u4ef6\u3002"

    const/16 v6, 0x1001

    if-gt v5, v6, :cond_9

    .line 515
    invoke-static {v0, v5}, Ltt/xinjian/cn/ProjectFiles;->rejectZipLinks(Ljava/io/File;I)V

    .line 516
    new-instance v7, Ljava/util/zip/ZipInputStream;

    new-instance v8, Ljava/io/BufferedInputStream;

    new-instance v9, Ljava/io/FileInputStream;

    invoke-direct {v9, v0}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V

    invoke-direct {v8, v9}, Ljava/io/BufferedInputStream;-><init>(Ljava/io/InputStream;)V

    invoke-direct {v7, v8}, Ljava/util/zip/ZipInputStream;-><init>(Ljava/io/InputStream;)V

    const/4 v0, 0x0

    const-string v10, ""

    move-object v12, v10

    const/4 v11, 0x0

    const-wide/16 v13, 0x0

    .line 517
    :goto_0
    :try_start_1
    invoke-virtual {v7}, Ljava/util/zip/ZipInputStream;->getNextEntry()Ljava/util/zip/ZipEntry;

    move-result-object v15

    if-eqz v15, :cond_6

    .line 518
    invoke-virtual {v15}, Ljava/util/zip/ZipEntry;->getName()Ljava/lang/String;

    move-result-object v8

    .line 519
    const-string v9, "/"

    invoke-virtual {v8, v9}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v9

    if-eqz v9, :cond_0

    invoke-virtual {v8}, Ljava/lang/String;->length()I

    move-result v9

    add-int/lit8 v9, v9, -0x1

    invoke-virtual {v8, v0, v9}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v8

    .line 520
    :cond_0
    add-int/lit8 v11, v11, 0x1

    if-gt v11, v6, :cond_5

    .line 521
    invoke-virtual {v2, v8}, Ljava/util/HashSet;->add(Ljava/lang/Object;)Z

    move-result v9

    if-eqz v9, :cond_4

    .line 522
    invoke-static {v3, v8}, Ltt/xinjian/cn/ProjectFiles;->rejectCaseConflict(Ljava/util/Map;Ljava/lang/String;)V

    .line 523
    const-string v9, ".xinjian-project.json"

    invoke-virtual {v8, v9}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v9

    if-eqz v9, :cond_1

    invoke-virtual {v15}, Ljava/util/zip/ZipEntry;->isDirectory()Z

    move-result v9

    if-nez v9, :cond_1

    .line 524
    new-instance v8, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v8}, Ljava/io/ByteArrayOutputStream;-><init>()V

    .line 525
    const-wide/16 v0, 0x4000

    invoke-static {v7, v8, v0, v1}, Ltt/xinjian/cn/ProjectFiles;->transfer(Ljava/io/InputStream;Ljava/io/OutputStream;J)J

    .line 526
    new-instance v0, Lorg/json/JSONObject;

    new-instance v1, Ljava/lang/String;

    invoke-virtual {v8}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object v8

    sget-object v9, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-direct {v1, v8, v9}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V

    invoke-direct {v0, v1}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    const-string v1, "entry"

    invoke-virtual {v0, v1}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v12

    .line 527
    move-object/from16 v0, p1

    goto :goto_1

    .line 528
    :cond_1
    move-object/from16 v0, p1

    invoke-static {v0, v8}, Ltt/xinjian/cn/ProjectFiles;->resolve(Ljava/io/File;Ljava/lang/String;)Ljava/io/File;

    move-result-object v1

    .line 529
    invoke-virtual {v15}, Ljava/util/zip/ZipEntry;->isDirectory()Z

    move-result v8

    if-eqz v8, :cond_2

    invoke-static {v1}, Ltt/xinjian/cn/ProjectFiles;->directory(Ljava/io/File;)V

    new-instance v1, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v1}, Ljava/io/ByteArrayOutputStream;-><init>()V

    const-wide/16 v8, 0x0

    invoke-static {v7, v1, v8, v9}, Ltt/xinjian/cn/ProjectFiles;->transfer(Ljava/io/InputStream;Ljava/io/OutputStream;J)J

    goto :goto_1

    .line 531
    :cond_2
    const-wide/16 v8, 0x0

    invoke-virtual {v1}, Ljava/io/File;->getParentFile()Ljava/io/File;

    move-result-object v15

    invoke-static {v15}, Ltt/xinjian/cn/ProjectFiles;->directory(Ljava/io/File;)V

    .line 532
    invoke-virtual {v1}, Ljava/io/File;->exists()Z

    move-result v15

    if-nez v15, :cond_3

    .line 533
    new-instance v15, Ljava/io/FileOutputStream;

    invoke-direct {v15, v1}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_2

    const-wide/32 v16, 0x4000000

    sub-long v8, v16, v13

    :try_start_2
    invoke-static {v7, v15, v8, v9}, Ltt/xinjian/cn/ProjectFiles;->transfer(Ljava/io/InputStream;Ljava/io/OutputStream;J)J

    move-result-wide v8
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    add-long/2addr v13, v8

    :try_start_3
    invoke-virtual {v15}, Ljava/io/OutputStream;->close()V

    .line 536
    :goto_1
    invoke-virtual {v7}, Ljava/util/zip/ZipInputStream;->closeEntry()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_2

    .line 537
    move-object v1, v0

    const/4 v0, 0x0

    goto/16 :goto_0

    .line 533
    :catchall_0
    move-exception v0

    move-object v1, v0

    :try_start_4
    invoke-virtual {v15}, Ljava/io/OutputStream;->close()V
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

    .line 532
    :cond_3
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "ZIP \u5185\u6587\u4ef6\u4e0e\u76ee\u5f55\u91cd\u540d\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 521
    :cond_4
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "ZIP \u5185\u542b\u91cd\u590d\u8def\u5f84\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 520
    :cond_5
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-direct {v0, v4}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_2

    .line 538
    :cond_6
    move-object v0, v1

    invoke-virtual {v7}, Ljava/util/zip/ZipInputStream;->close()V

    .line 539
    if-ne v5, v11, :cond_8

    .line 540
    invoke-static/range {p1 .. p1}, Ltt/xinjian/cn/ProjectFiles;->tree(Ljava/io/File;)Lorg/json/JSONArray;

    .line 541
    invoke-virtual {v12}, Ljava/lang/String;->isEmpty()Z

    move-result v1

    if-nez v1, :cond_7

    invoke-static {v0, v12}, Ltt/xinjian/cn/ProjectFiles;->resolve(Ljava/io/File;Ljava/lang/String;)Ljava/io/File;

    move-result-object v0

    invoke-virtual {v0}, Ljava/io/File;->isFile()Z

    move-result v0

    if-eqz v0, :cond_7

    move-object v10, v12

    :cond_7
    return-object v10

    .line 539
    :cond_8
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "ZIP \u6587\u4ef6\u4e0d\u5b8c\u6574\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 516
    :catchall_2
    move-exception v0

    move-object v1, v0

    :try_start_6
    invoke-virtual {v7}, Ljava/util/zip/ZipInputStream;->close()V
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_3

    goto :goto_3

    :catchall_3
    move-exception v0

    move-object v2, v0

    invoke-virtual {v1, v2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_3
    throw v1

    .line 514
    :cond_9
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-direct {v0, v4}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 513
    :catchall_4
    move-exception v0

    move-object v1, v0

    :try_start_7
    invoke-virtual {v4}, Ljava/util/zip/ZipFile;->close()V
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

.method static validatePath(Ljava/lang/String;)V
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ltt/xinjian/cn/ProjectFiles$ProjectError;
        }
    .end annotation

    .line 340
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v0

    const/16 v1, 0x320

    if-gt v0, v1, :cond_2

    const-string v0, ".xinjian-project.json"

    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_2

    .line 341
    const-string v0, "/"

    const/4 v1, -0x1

    invoke-virtual {p0, v0, v1}, Ljava/lang/String;->split(Ljava/lang/String;I)[Ljava/lang/String;

    move-result-object p0

    .line 342
    array-length v0, p0

    const/16 v1, 0x20

    if-gt v0, v1, :cond_1

    .line 343
    array-length v0, p0

    const/4 v1, 0x0

    :goto_0
    if-ge v1, v0, :cond_0

    aget-object v2, p0, v1

    invoke-static {v2}, Ltt/xinjian/cn/ProjectFiles;->component(Ljava/lang/String;)V

    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    .line 344
    :cond_0
    return-void

    .line 342
    :cond_1
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v0, "\u76ee\u5f55\u5c42\u7ea7\u8d85\u8fc7\u9650\u5236\u3002"

    invoke-direct {p0, v0}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0

    .line 340
    :cond_2
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v0, "\u6587\u4ef6\u8def\u5f84\u65e0\u6548\u3002"

    invoke-direct {p0, v0}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method private static write(Ljava/io/File;Ljava/io/File;Ljava/lang/String;)Z
    .locals 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 211
    invoke-virtual {p1}, Ljava/io/File;->isFile()Z

    move-result v0

    if-eqz v0, :cond_2

    .line 212
    sget-object v0, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {p2, v0}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p2

    .line 213
    array-length v0, p2

    const/high16 v1, 0x800000

    if-gt v0, v1, :cond_1

    .line 214
    const-string v0, ".write-"

    const-string v1, ".tmp"

    invoke-static {v0, v1, p0}, Ljava/io/File;->createTempFile(Ljava/lang/String;Ljava/lang/String;Ljava/io/File;)Ljava/io/File;

    move-result-object p0

    .line 216
    :try_start_0
    new-instance v0, Ljava/io/FileOutputStream;

    invoke-direct {v0, p0}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    :try_start_1
    invoke-virtual {v0, p2}, Ljava/io/FileOutputStream;->write([B)V

    invoke-virtual {v0}, Ljava/io/FileOutputStream;->getFD()Ljava/io/FileDescriptor;

    move-result-object p2

    invoke-virtual {p2}, Ljava/io/FileDescriptor;->sync()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    :try_start_2
    invoke-virtual {v0}, Ljava/io/FileOutputStream;->close()V

    .line 217
    invoke-virtual {p0, p1}, Ljava/io/File;->renameTo(Ljava/io/File;)Z

    move-result p1
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    if-eqz p1, :cond_0

    .line 218
    invoke-virtual {p0}, Ljava/io/File;->delete()Z

    .line 219
    const/4 p0, 0x1

    return p0

    .line 217
    :cond_0
    :try_start_3
    new-instance p1, Ljava/io/IOException;

    invoke-direct {p1}, Ljava/io/IOException;-><init>()V

    throw p1
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_2

    .line 216
    :catchall_0
    move-exception p1

    :try_start_4
    invoke-virtual {v0}, Ljava/io/FileOutputStream;->close()V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_1

    goto :goto_0

    :catchall_1
    move-exception p2

    :try_start_5
    invoke-virtual {p1, p2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_0
    throw p1
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_2

    .line 218
    :catchall_2
    move-exception p1

    invoke-virtual {p0}, Ljava/io/File;->delete()Z

    throw p1

    .line 213
    :cond_1
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p1, "\u53ef\u7f16\u8f91\u6587\u672c\u6700\u5927\u4e3a 8 MiB\u3002"

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0

    .line 211
    :cond_2
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p1, "\u6587\u4ef6\u5df2\u4e0d\u5b58\u5728\u3002"

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0
.end method


# virtual methods
.method gitFiles(Ljava/lang/String;)Ljava/io/File;
    .locals 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 289
    new-instance v0, Ljava/io/File;

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles;->project(Ljava/lang/String;)Ljava/io/File;

    move-result-object p1

    const-string v1, "files"

    invoke-direct {v0, p1, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 290
    invoke-virtual {v0}, Ljava/io/File;->isDirectory()Z

    move-result p1

    if-eqz p1, :cond_0

    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->direct(Ljava/io/File;)Z

    move-result p1

    if-eqz p1, :cond_0

    .line 291
    invoke-virtual {v0}, Ljava/io/File;->getCanonicalFile()Ljava/io/File;

    move-result-object p1

    return-object p1

    .line 290
    :cond_0
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v0, "\u5de5\u7a0b\u76ee\u5f55\u65e0\u6548\u3002"

    invoke-direct {p1, v0}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method synthetic lambda$export$2$tt-xinjian-cn-ProjectFiles(Ljava/lang/String;)V
    .locals 2

    .line 612
    new-instance v0, Landroid/content/Intent;

    const-string v1, "android.intent.action.CREATE_DOCUMENT"

    invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V

    const-string v1, "android.intent.category.OPENABLE"

    invoke-virtual {v0, v1}, Landroid/content/Intent;->addCategory(Ljava/lang/String;)Landroid/content/Intent;

    move-result-object v0

    .line 613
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

    .line 614
    const/16 v0, 0x43a

    :try_start_0
    iget-object v1, p0, Ltt/xinjian/cn/ProjectFiles;->activity:Landroid/app/Activity;

    invoke-virtual {v1, p1, v0}, Landroid/app/Activity;->startActivityForResult(Landroid/content/Intent;I)V
    :try_end_0
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_0

    .line 615
    goto :goto_0

    :catch_0
    move-exception p1

    const/4 p1, -0x1

    const/4 v1, 0x0

    invoke-virtual {p0, v0, p1, v1}, Ltt/xinjian/cn/ProjectFiles;->result(IILandroid/content/Intent;)Z

    .line 616
    :goto_0
    return-void
.end method

.method synthetic lambda$notifyExport$4$tt-xinjian-cn-ProjectFiles(Ljava/lang/String;)V
    .locals 3

    .line 646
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

    .line 647
    :cond_0
    return-void
.end method

.method synthetic lambda$result$3$tt-xinjian-cn-ProjectFiles(Ljava/io/File;Landroid/net/Uri;)V
    .locals 4

    .line 634
    const-string v0, "error"

    .line 635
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

    .line 636
    if-eqz p2, :cond_1

    const-wide/32 v2, 0x2000000

    :try_start_2
    invoke-static {v1, p2, v2, v3}, Ltt/xinjian/cn/ProjectFiles;->transfer(Ljava/io/InputStream;Ljava/io/OutputStream;J)J

    const-string v2, "saved"
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    goto :goto_1

    .line 635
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

    .line 636
    :cond_1
    move-object v2, v0

    .line 637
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

    .line 638
    invoke-virtual {p1}, Ljava/io/File;->delete()Z

    move-object v0, v2

    goto :goto_3

    .line 635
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

    .line 638
    :catchall_4
    move-exception p2

    invoke-virtual {p1}, Ljava/io/File;->delete()Z

    throw p2

    .line 637
    :catch_0
    move-exception p2

    .line 638
    invoke-virtual {p1}, Ljava/io/File;->delete()Z

    .line 639
    :goto_3
    invoke-direct {p0, v0}, Ltt/xinjian/cn/ProjectFiles;->notifyExport(Ljava/lang/String;)V

    .line 640
    return-void
.end method

.method synthetic lambda$run$0$tt-xinjian-cn-ProjectFiles(Ltt/xinjian/cn/ProjectPreview;Ljava/lang/String;)V
    .locals 1

    .line 157
    iget-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->activity:Landroid/app/Activity;

    invoke-virtual {p1, v0, p2}, Ltt/xinjian/cn/ProjectPreview;->show(Landroid/app/Activity;Ljava/lang/String;)V

    return-void
.end method

.method declared-synchronized publishClone(Ljava/io/File;Ljava/lang/String;)Lorg/json/JSONObject;
    .locals 9
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    monitor-enter p0

    .line 302
    :try_start_0
    const-string v0, ""

    invoke-direct {p0, p2, v0}, Ltt/xinjian/cn/ProjectFiles;->uniqueName(Ljava/lang/String;Ljava/lang/String;)V

    .line 303
    invoke-static {}, Ljava/util/UUID;->randomUUID()Ljava/util/UUID;

    move-result-object v0

    invoke-virtual {v0}, Ljava/util/UUID;->toString()Ljava/lang/String;

    move-result-object v0

    .line 304
    new-instance v1, Ljava/io/File;

    const-string v2, "files"

    invoke-direct {v1, p1, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 305
    const-string v2, ""

    .line 306
    const-string v3, "index.html"

    const-string v4, "main.py"

    const-string v5, "main.js"

    const-string v6, "Main.java"

    const-string v7, "main.c"

    const-string v8, "main.cpp"

    filled-new-array/range {v3 .. v8}, [Ljava/lang/String;

    move-result-object v3

    invoke-static {v3}, Ljava/util/Arrays;->asList([Ljava/lang/Object;)Ljava/util/List;

    move-result-object v3

    invoke-interface {v3}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v3

    :goto_0
    invoke-interface {v3}, Ljava/util/Iterator;->hasNext()Z

    move-result v4

    if-eqz v4, :cond_1

    invoke-interface {v3}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v4

    check-cast v4, Ljava/lang/String;

    .line 307
    new-instance v5, Ljava/io/File;

    invoke-direct {v5, v1, v4}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v5}, Ljava/io/File;->isFile()Z

    move-result v5

    if-eqz v5, :cond_0

    move-object v2, v4

    goto :goto_1

    .line 308
    :cond_0
    goto :goto_0

    .line 309
    :cond_1
    :goto_1
    new-instance v1, Lorg/json/JSONObject;

    invoke-direct {v1}, Lorg/json/JSONObject;-><init>()V

    const-string v3, "id"

    invoke-virtual {v1, v3, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const-string v3, "name"

    invoke-virtual {v1, v3, p2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p2

    const-string v1, "entry"

    invoke-virtual {p2, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p2

    const-string v1, "opened"

    .line 310
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v2

    invoke-virtual {p2, v1, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object p2

    .line 311
    invoke-static {p1, p2}, Ltt/xinjian/cn/ProjectFiles;->save(Ljava/io/File;Lorg/json/JSONObject;)V

    .line 312
    new-instance v1, Ljava/io/File;

    iget-object v2, p0, Ltt/xinjian/cn/ProjectFiles;->root:Ljava/io/File;

    invoke-direct {v1, v2, v0}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {p1, v1}, Ljava/io/File;->renameTo(Ljava/io/File;)Z

    move-result p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-eqz p1, :cond_2

    .line 313
    monitor-exit p0

    return-object p2

    .line 312
    :cond_2
    :try_start_1
    new-instance p1, Ljava/io/IOException;

    const-string p2, "\u65e0\u6cd5\u4fdd\u5b58\u514b\u9686\u7684\u5de5\u7a0b\u3002"

    invoke-direct {p1, p2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 301
    :catchall_0
    move-exception p1

    monitor-exit p0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw p1
.end method

.method public declared-synchronized request(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .locals 2
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    monitor-enter p0

    .line 55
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

    .line 54
    :catchall_0
    move-exception p1

    goto :goto_1

    .line 56
    :catch_0
    move-exception p1

    .line 57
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

    .line 54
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

    .line 623
    const/16 v0, 0x43a

    if-eq p1, v0, :cond_0

    monitor-exit p0

    const/4 p1, 0x0

    return p1

    .line 624
    :cond_0
    :try_start_0
    iget-object p1, p0, Ltt/xinjian/cn/ProjectFiles;->exportZip:Ljava/io/File;

    .line 625
    const/4 v0, 0x0

    iput-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->exportZip:Ljava/io/File;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 626
    const/4 v0, 0x1

    if-nez p1, :cond_1

    monitor-exit p0

    return v0

    .line 627
    :cond_1
    const/4 v1, -0x1

    if-ne p2, v1, :cond_3

    if-eqz p3, :cond_3

    :try_start_1
    invoke-virtual {p3}, Landroid/content/Intent;->getData()Landroid/net/Uri;

    move-result-object v1

    if-nez v1, :cond_2

    goto :goto_0

    .line 632
    :cond_2
    invoke-virtual {p3}, Landroid/content/Intent;->getData()Landroid/net/Uri;

    move-result-object p2

    .line 633
    new-instance p3, Ljava/lang/Thread;

    new-instance v1, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda4;

    invoke-direct {v1, p0, p1, p2}, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda4;-><init>(Ltt/xinjian/cn/ProjectFiles;Ljava/io/File;Landroid/net/Uri;)V

    const-string p1, "xj-project-export"

    invoke-direct {p3, v1, p1}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;Ljava/lang/String;)V

    .line 640
    invoke-virtual {p3}, Ljava/lang/Thread;->start()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 641
    monitor-exit p0

    return v0

    .line 628
    :cond_3
    :goto_0
    :try_start_2
    invoke-virtual {p1}, Ljava/io/File;->delete()Z

    .line 629
    if-nez p2, :cond_4

    const-string p1, "cancel"

    goto :goto_1

    :cond_4
    const-string p1, "error"

    :goto_1
    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles;->notifyExport(Ljava/lang/String;)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    .line 630
    monitor-exit p0

    return v0

    .line 622
    :catchall_0
    move-exception p1

    :try_start_3
    monitor-exit p0
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    throw p1
.end method

.method stageClone(Ljava/lang/String;)Ljava/io/File;
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 295
    const-string v0, ""

    invoke-direct {p0, p1, v0}, Ltt/xinjian/cn/ProjectFiles;->uniqueName(Ljava/lang/String;Ljava/lang/String;)V

    .line 296
    new-instance p1, Ljava/io/File;

    iget-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->root:Ljava/io/File;

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, ".git-clone-"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-static {}, Ljava/util/UUID;->randomUUID()Ljava/util/UUID;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {p1, v0, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 297
    invoke-virtual {p1}, Ljava/io/File;->mkdir()Z

    move-result v0

    if-eqz v0, :cond_0

    .line 298
    new-instance v0, Ljava/io/File;

    invoke-virtual {p1}, Ljava/io/File;->getCanonicalFile()Ljava/io/File;

    move-result-object p1

    const-string v1, "files"

    invoke-direct {v0, p1, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    return-object v0

    .line 297
    :cond_0
    new-instance p1, Ljava/io/IOException;

    const-string v0, "\u65e0\u6cd5\u521b\u5efa\u514b\u9686\u4e34\u65f6\u76ee\u5f55\u3002"

    invoke-direct {p1, v0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method declared-synchronized takeBundle(Ljava/lang/String;)Ljava/io/File;
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    monitor-enter p0

    .line 495
    :try_start_0
    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles;->tokenMatches(Ljava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_0

    iget-object p1, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;

    invoke-virtual {p1}, Ljava/io/File;->length()J

    move-result-wide v0

    iget p1, p0, Ltt/xinjian/cn/ProjectFiles;->importLength:I

    int-to-long v2, p1

    cmp-long p1, v0, v2

    if-nez p1, :cond_0

    .line 496
    iget-object p1, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;

    .line 497
    const/4 v0, 0x0

    iput-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 498
    monitor-exit p0

    return-object p1

    .line 495
    :cond_0
    :try_start_1
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v0, "Git Bundle \u672a\u5b8c\u6574\u8bfb\u53d6\u3002"

    invoke-direct {p1, v0}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1

    .line 494
    :catchall_0
    move-exception p1

    monitor-exit p0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw p1
.end method
