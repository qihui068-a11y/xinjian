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
.field private static final BACKUP_INTERVAL:J = 0x5265c00L

.field private static final CHUNK:I = 0x40000

.field private static final CREDENTIAL:Ljava/util/regex/Pattern;

.field private static final EXPORT:I = 0x43a

.field private static final MAX_CONTENT:I = 0x4000000

.field private static final MAX_ENTRIES:I = 0x1000

.field private static final MAX_TEXT:I = 0x800000

.field private static final MAX_ZIP:I = 0x2000000

.field private static final ZIP_HISTORY:Ljava/lang/String; = ".xinjian-history.bundle"

.field private static final ZIP_METADATA:Ljava/lang/String; = ".xinjian-project.json"

.field private static recoveredStaging:Z


# instance fields
.field private final activity:Landroid/app/Activity;

.field private final backups:Ljava/io/File;

.field private exportZip:Ljava/io/File;

.field private final git:Ltt/xinjian/cn/GitWorkspace;

.field private importLength:I

.field private importZip:Ljava/io/File;

.field private final root:Ljava/io/File;

.field private final web:Landroid/webkit/WebView;


# direct methods
.method static constructor <clinit>()V
    .locals 1

    .line 40
    const-string v0, "-----BEGIN (?:[A-Z0-9]+ )*PRIVATE KEY-----|gh[pousr]_[A-Za-z0-9]{24,}|github_pat_[A-Za-z0-9_]{30,}|(?:AKIA|ASIA)[A-Z0-9]{16}"

    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Ltt/xinjian/cn/ProjectFiles;->CREDENTIAL:Ljava/util/regex/Pattern;

    return-void
.end method

.method public constructor <init>(Landroid/app/Activity;Landroid/webkit/WebView;)V
    .locals 2

    .line 52
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 53
    iput-object p1, p0, Ltt/xinjian/cn/ProjectFiles;->activity:Landroid/app/Activity;

    .line 54
    iput-object p2, p0, Ltt/xinjian/cn/ProjectFiles;->web:Landroid/webkit/WebView;

    .line 55
    new-instance p2, Ljava/io/File;

    invoke-virtual {p1}, Landroid/app/Activity;->getFilesDir()Ljava/io/File;

    move-result-object v0

    const-string v1, "projects-v1"

    invoke-direct {p2, v0, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    iput-object p2, p0, Ltt/xinjian/cn/ProjectFiles;->root:Ljava/io/File;

    .line 56
    new-instance p2, Ljava/io/File;

    invoke-virtual {p1}, Landroid/app/Activity;->getFilesDir()Ljava/io/File;

    move-result-object v0

    const-string v1, "project-backups-v1"

    invoke-direct {p2, v0, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    iput-object p2, p0, Ltt/xinjian/cn/ProjectFiles;->backups:Ljava/io/File;

    .line 57
    new-instance p2, Ltt/xinjian/cn/GitWorkspace;

    invoke-direct {p2, p0, p1}, Ltt/xinjian/cn/GitWorkspace;-><init>(Ltt/xinjian/cn/ProjectFiles;Landroid/app/Activity;)V

    iput-object p2, p0, Ltt/xinjian/cn/ProjectFiles;->git:Ltt/xinjian/cn/GitWorkspace;

    .line 58
    return-void
.end method

.method private append(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Z
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 539
    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles;->tokenMatches(Ljava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_1

    invoke-virtual {p3}, Ljava/lang/String;->length()I

    move-result p1

    const v0, 0x55558

    if-gt p1, v0, :cond_1

    .line 540
    const/4 p1, 0x0

    invoke-static {p3, p1}, Landroid/util/Base64;->decode(Ljava/lang/String;I)[B

    move-result-object p1

    .line 541
    invoke-static {p2}, Ljava/lang/Long;->parseLong(Ljava/lang/String;)J

    move-result-wide p2

    .line 542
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

    .line 543
    new-instance p2, Ljava/io/FileOutputStream;

    iget-object p3, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;

    const/4 v0, 0x1

    invoke-direct {p2, p3, v0}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;Z)V

    :try_start_0
    invoke-virtual {p2, p1}, Ljava/io/FileOutputStream;->write([B)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    invoke-virtual {p2}, Ljava/io/FileOutputStream;->close()V

    .line 544
    return v0

    .line 543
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

    .line 542
    :cond_0
    new-instance p1, Ljava/io/IOException;

    invoke-direct {p1}, Ljava/io/IOException;-><init>()V

    throw p1

    .line 539
    :cond_1
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p2, "ZIP \u5bfc\u5165\u5df2\u53d6\u6d88\u3002"

    invoke-direct {p1, p2}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private archive(Ljava/io/File;Lorg/json/JSONObject;Ljava/io/File;Z)Lorg/json/JSONObject;
    .locals 23
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 697
    move-object/from16 v1, p0

    move-object/from16 v0, p1

    move/from16 v2, p4

    const-string v3, "entry"

    .line 699
    const/4 v4, 0x0

    :try_start_0
    new-instance v5, Lorg/json/JSONObject;

    invoke-direct {v5}, Lorg/json/JSONObject;-><init>()V

    move-object/from16 v6, p2

    invoke-virtual {v6, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v5, v3, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v3

    const-string v5, "history"

    invoke-virtual {v3, v5, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v3

    .line 700
    const-wide/32 v5, 0x2000000

    if-eqz v2, :cond_1

    .line 701
    invoke-static {}, Ltt/xinjian/cn/GitWorkspace;->available()Z

    move-result v2

    if-eqz v2, :cond_0

    .line 702
    const-string v2, "xj-history-"

    const-string v7, ".bundle"

    iget-object v8, v1, Ltt/xinjian/cn/ProjectFiles;->activity:Landroid/app/Activity;

    invoke-virtual {v8}, Landroid/app/Activity;->getCacheDir()Ljava/io/File;

    move-result-object v8

    invoke-static {v2, v7, v8}, Ljava/io/File;->createTempFile(Ljava/lang/String;Ljava/lang/String;Ljava/io/File;)Ljava/io/File;

    move-result-object v4

    .line 703
    const-string v2, "branch"

    iget-object v7, v1, Ltt/xinjian/cn/ProjectFiles;->git:Ltt/xinjian/cn/GitWorkspace;

    invoke-virtual {v7, v0, v4, v5, v6}, Ltt/xinjian/cn/GitWorkspace;->exportHistory(Ljava/io/File;Ljava/io/File;J)Ljava/lang/String;

    move-result-object v7

    invoke-virtual {v3, v2, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    goto :goto_0

    .line 701
    :cond_0
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v2, "\u5bfc\u51fa Git \u5386\u53f2\u9700\u8981 Android 11 \u6216\u66f4\u65b0\u7248\u672c\u3002"

    invoke-direct {v0, v2}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 705
    :cond_1
    :goto_0
    invoke-static/range {p1 .. p1}, Ltt/xinjian/cn/ProjectFiles;->tree(Ljava/io/File;)Lorg/json/JSONArray;

    move-result-object v2

    .line 706
    nop

    .line 707
    nop

    .line 708
    new-instance v7, Ljava/io/FileOutputStream;

    move-object/from16 v8, p3

    invoke-direct {v7, v8}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_a

    .line 709
    :try_start_1
    new-instance v9, Ljava/util/zip/ZipOutputStream;

    new-instance v10, Ljava/io/BufferedOutputStream;

    invoke-direct {v10, v7}, Ljava/io/BufferedOutputStream;-><init>(Ljava/io/OutputStream;)V

    invoke-direct {v9, v10}, Ljava/util/zip/ZipOutputStream;-><init>(Ljava/io/OutputStream;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_8

    .line 710
    const/4 v10, 0x0

    const-wide/16 v11, 0x0

    move-wide v13, v11

    const/4 v11, 0x0

    const/4 v12, 0x0

    :goto_1
    :try_start_2
    invoke-virtual {v2}, Lorg/json/JSONArray;->length()I

    move-result v15

    if-ge v10, v15, :cond_8

    .line 711
    invoke-virtual {v2, v10}, Lorg/json/JSONArray;->getJSONObject(I)Lorg/json/JSONObject;

    move-result-object v15

    .line 712
    const-string v5, "path"

    invoke-virtual {v15, v5}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    .line 713
    const-string v6, "directory"

    invoke-virtual {v15, v6}, Lorg/json/JSONObject;->getBoolean(Ljava/lang/String;)Z

    move-result v6

    .line 714
    invoke-static {v5}, Ltt/xinjian/cn/ProjectFiles;->privateArchivePath(Ljava/lang/String;)Z

    move-result v15

    if-eqz v15, :cond_2

    add-int/lit8 v11, v11, 0x1

    goto/16 :goto_6

    .line 715
    :cond_2
    invoke-static {v0, v5}, Ltt/xinjian/cn/ProjectFiles;->resolve(Ljava/io/File;Ljava/lang/String;)Ljava/io/File;

    move-result-object v15

    .line 716
    const-wide/32 v16, 0x4000000

    if-nez v6, :cond_5

    .line 717
    invoke-virtual {v15}, Ljava/io/File;->length()J

    move-result-wide v18

    sub-long v20, v16, v13

    cmp-long v22, v18, v20

    if-gtz v22, :cond_4

    .line 718
    new-instance v1, Ljava/io/BufferedInputStream;

    new-instance v0, Ljava/io/FileInputStream;

    invoke-direct {v0, v15}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V

    invoke-direct {v1, v0}, Ljava/io/BufferedInputStream;-><init>(Ljava/io/InputStream;)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_6

    .line 719
    :try_start_3
    invoke-static {v1}, Ltt/xinjian/cn/ProjectFiles;->containsCredential(Ljava/io/InputStream;)Z

    move-result v0
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    if-eqz v0, :cond_3

    add-int/lit8 v11, v11, 0x1

    .line 720
    :try_start_4
    invoke-virtual {v1}, Ljava/io/InputStream;->close()V

    .line 719
    goto :goto_6

    .line 720
    :cond_3
    invoke-virtual {v1}, Ljava/io/InputStream;->close()V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_6

    goto :goto_3

    .line 718
    :catchall_0
    move-exception v0

    move-object v2, v0

    :try_start_5
    invoke-virtual {v1}, Ljava/io/InputStream;->close()V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_1

    goto :goto_2

    :catchall_1
    move-exception v0

    move-object v1, v0

    :try_start_6
    invoke-virtual {v2, v1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_2
    throw v2

    .line 717
    :cond_4
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u5de5\u7a0b\u5185\u5bb9\u8d85\u8fc7 64 MiB\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 722
    :cond_5
    :goto_3
    if-eqz v6, :cond_6

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, "/"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    :cond_6
    invoke-static {v5}, Ltt/xinjian/cn/ProjectFiles;->archiveEntry(Ljava/lang/String;)Ljava/util/zip/ZipEntry;

    move-result-object v0

    invoke-virtual {v9, v0}, Ljava/util/zip/ZipOutputStream;->putNextEntry(Ljava/util/zip/ZipEntry;)V

    .line 723
    if-nez v6, :cond_7

    .line 724
    new-instance v1, Ljava/io/FileInputStream;

    invoke-direct {v1, v15}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_6

    sub-long v5, v16, v13

    :try_start_7
    invoke-static {v1, v9, v5, v6}, Ltt/xinjian/cn/ProjectFiles;->transfer(Ljava/io/InputStream;Ljava/io/OutputStream;J)J

    move-result-wide v5
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_2

    add-long/2addr v13, v5

    :try_start_8
    invoke-virtual {v1}, Ljava/io/InputStream;->close()V
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_6

    .line 725
    add-int/lit8 v12, v12, 0x1

    goto :goto_5

    .line 724
    :catchall_2
    move-exception v0

    move-object v2, v0

    :try_start_9
    invoke-virtual {v1}, Ljava/io/InputStream;->close()V
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_3

    goto :goto_4

    :catchall_3
    move-exception v0

    move-object v1, v0

    :try_start_a
    invoke-virtual {v2, v1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_4
    throw v2

    .line 727
    :cond_7
    :goto_5
    invoke-virtual {v9}, Ljava/util/zip/ZipOutputStream;->closeEntry()V

    .line 710
    :goto_6
    add-int/lit8 v10, v10, 0x1

    move-object/from16 v1, p0

    move-object/from16 v0, p1

    const-wide/32 v5, 0x2000000

    goto/16 :goto_1

    .line 729
    :cond_8
    if-eqz v4, :cond_9

    .line 730
    const-string v0, ".xinjian-history.bundle"

    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->archiveEntry(Ljava/lang/String;)Ljava/util/zip/ZipEntry;

    move-result-object v0

    invoke-virtual {v9, v0}, Ljava/util/zip/ZipOutputStream;->putNextEntry(Ljava/util/zip/ZipEntry;)V

    .line 731
    new-instance v1, Ljava/io/FileInputStream;

    invoke-direct {v1, v4}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_6

    const-wide/32 v5, 0x2000000

    :try_start_b
    invoke-static {v1, v9, v5, v6}, Ltt/xinjian/cn/ProjectFiles;->transfer(Ljava/io/InputStream;Ljava/io/OutputStream;J)J
    :try_end_b
    .catchall {:try_start_b .. :try_end_b} :catchall_4

    :try_start_c
    invoke-virtual {v1}, Ljava/io/InputStream;->close()V

    .line 732
    invoke-virtual {v9}, Ljava/util/zip/ZipOutputStream;->closeEntry()V
    :try_end_c
    .catchall {:try_start_c .. :try_end_c} :catchall_6

    goto :goto_8

    .line 731
    :catchall_4
    move-exception v0

    move-object v2, v0

    :try_start_d
    invoke-virtual {v1}, Ljava/io/InputStream;->close()V
    :try_end_d
    .catchall {:try_start_d .. :try_end_d} :catchall_5

    goto :goto_7

    :catchall_5
    move-exception v0

    move-object v1, v0

    :try_start_e
    invoke-virtual {v2, v1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_7
    throw v2

    .line 734
    :cond_9
    :goto_8
    const-string v0, ".xinjian-project.json"

    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->archiveEntry(Ljava/lang/String;)Ljava/util/zip/ZipEntry;

    move-result-object v0

    invoke-virtual {v9, v0}, Ljava/util/zip/ZipOutputStream;->putNextEntry(Ljava/util/zip/ZipEntry;)V

    .line 735
    invoke-virtual {v3}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object v0

    sget-object v1, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {v0, v1}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object v0

    invoke-virtual {v9, v0}, Ljava/util/zip/ZipOutputStream;->write([B)V

    .line 736
    invoke-virtual {v9}, Ljava/util/zip/ZipOutputStream;->closeEntry()V

    .line 737
    invoke-virtual {v9}, Ljava/util/zip/ZipOutputStream;->finish()V

    .line 738
    invoke-virtual {v9}, Ljava/util/zip/ZipOutputStream;->flush()V

    .line 739
    invoke-virtual {v7}, Ljava/io/FileOutputStream;->getFD()Ljava/io/FileDescriptor;

    move-result-object v0

    invoke-virtual {v0}, Ljava/io/FileDescriptor;->sync()V
    :try_end_e
    .catchall {:try_start_e .. :try_end_e} :catchall_6

    .line 740
    :try_start_f
    invoke-virtual {v9}, Ljava/util/zip/ZipOutputStream;->close()V
    :try_end_f
    .catchall {:try_start_f .. :try_end_f} :catchall_8

    :try_start_10
    invoke-virtual {v7}, Ljava/io/FileOutputStream;->close()V

    .line 741
    invoke-virtual/range {p3 .. p3}, Ljava/io/File;->length()J

    move-result-wide v0

    const-wide/32 v5, 0x2000000

    cmp-long v2, v0, v5

    if-gtz v2, :cond_b

    .line 742
    const-string v0, "fileCount"

    invoke-virtual {v3, v0, v12}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v0

    const-string v1, "omitted"

    invoke-virtual {v0, v1, v11}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v0
    :try_end_10
    .catchall {:try_start_10 .. :try_end_10} :catchall_a

    .line 743
    if-eqz v4, :cond_a

    invoke-virtual {v4}, Ljava/io/File;->delete()Z

    .line 742
    :cond_a
    return-object v0

    .line 741
    :cond_b
    :try_start_11
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "ZIP \u8d85\u8fc7 32 MiB\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_11
    .catchall {:try_start_11 .. :try_end_11} :catchall_a

    .line 708
    :catchall_6
    move-exception v0

    move-object v1, v0

    :try_start_12
    invoke-virtual {v9}, Ljava/util/zip/ZipOutputStream;->close()V
    :try_end_12
    .catchall {:try_start_12 .. :try_end_12} :catchall_7

    goto :goto_9

    :catchall_7
    move-exception v0

    move-object v2, v0

    :try_start_13
    invoke-virtual {v1, v2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_9
    throw v1
    :try_end_13
    .catchall {:try_start_13 .. :try_end_13} :catchall_8

    :catchall_8
    move-exception v0

    move-object v1, v0

    :try_start_14
    invoke-virtual {v7}, Ljava/io/FileOutputStream;->close()V
    :try_end_14
    .catchall {:try_start_14 .. :try_end_14} :catchall_9

    goto :goto_a

    :catchall_9
    move-exception v0

    move-object v2, v0

    :try_start_15
    invoke-virtual {v1, v2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_a
    throw v1
    :try_end_15
    .catchall {:try_start_15 .. :try_end_15} :catchall_a

    .line 743
    :catchall_a
    move-exception v0

    if-eqz v4, :cond_c

    invoke-virtual {v4}, Ljava/io/File;->delete()Z

    :cond_c
    throw v0
.end method

.method private static archiveEntry(Ljava/lang/String;)Ljava/util/zip/ZipEntry;
    .locals 3

    .line 691
    new-instance v0, Ljava/util/zip/ZipEntry;

    invoke-direct {v0, p0}, Ljava/util/zip/ZipEntry;-><init>(Ljava/lang/String;)V

    .line 692
    const-wide/16 v1, 0x0

    invoke-virtual {v0, v1, v2}, Ljava/util/zip/ZipEntry;->setTime(J)V

    .line 693
    return-object v0
.end method

.method private backup(Ljava/lang/String;)Ljava/io/File;
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 756
    const-string v0, "[a-f0-9]{8}(-[a-f0-9]{4}){3}-[a-f0-9]{12}"

    invoke-virtual {p1, v0}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v0

    const-string v1, "\u5907\u4efd\u4e0d\u5b58\u5728\u3002"

    if-eqz v0, :cond_1

    .line 757
    new-instance v0, Ljava/io/File;

    iget-object v2, p0, Ltt/xinjian/cn/ProjectFiles;->backups:Ljava/io/File;

    invoke-direct {v0, v2, p1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 758
    invoke-virtual {v0}, Ljava/io/File;->isDirectory()Z

    move-result p1

    if-eqz p1, :cond_0

    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->direct(Ljava/io/File;)Z

    move-result p1

    if-eqz p1, :cond_0

    .line 759
    return-object v0

    .line 758
    :cond_0
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-direct {p1, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1

    .line 756
    :cond_1
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-direct {p1, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private backupList()Lorg/json/JSONArray;
    .locals 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 763
    iget-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->backups:Ljava/io/File;

    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->directory(Ljava/io/File;)V

    .line 764
    new-instance v0, Lorg/json/JSONArray;

    invoke-direct {v0}, Lorg/json/JSONArray;-><init>()V

    .line 765
    iget-object v1, p0, Ltt/xinjian/cn/ProjectFiles;->backups:Ljava/io/File;

    invoke-static {v1}, Ltt/xinjian/cn/ProjectFiles;->children(Ljava/io/File;)[Ljava/io/File;

    move-result-object v1

    array-length v2, v1

    const/4 v3, 0x0

    :goto_0
    if-ge v3, v2, :cond_2

    aget-object v4, v1, v3

    .line 766
    invoke-virtual {v4}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object v5

    const-string v6, "[a-f0-9-]{36}"

    invoke-virtual {v5, v6}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v5

    if-eqz v5, :cond_1

    invoke-virtual {v4}, Ljava/io/File;->isDirectory()Z

    move-result v5

    if-eqz v5, :cond_1

    invoke-static {v4}, Ltt/xinjian/cn/ProjectFiles;->direct(Ljava/io/File;)Z

    move-result v5

    if-nez v5, :cond_0

    goto :goto_2

    .line 767
    :cond_0
    :try_start_0
    invoke-static {v4}, Ltt/xinjian/cn/ProjectFiles;->metadata(Ljava/io/File;)Lorg/json/JSONObject;

    move-result-object v4

    invoke-virtual {v0, v4}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_1
    .catch Lorg/json/JSONException; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_1

    .line 768
    :catch_0
    move-exception v4

    goto :goto_1

    :catch_1
    move-exception v4

    :goto_1
    nop

    .line 765
    :cond_1
    :goto_2
    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    .line 770
    :cond_2
    return-object v0
.end method

.method private begin(Ljava/lang/String;)Ljava/lang/String;
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 530
    invoke-static {p1}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result p1

    .line 531
    const/4 v0, 0x4

    if-lt p1, v0, :cond_1

    const/high16 v0, 0x2000000

    if-gt p1, v0, :cond_1

    .line 532
    iget-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;

    if-eqz v0, :cond_0

    iget-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;

    invoke-virtual {v0}, Ljava/io/File;->delete()Z

    .line 533
    :cond_0
    iget-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->activity:Landroid/app/Activity;

    invoke-virtual {v0}, Landroid/app/Activity;->getCacheDir()Ljava/io/File;

    move-result-object v0

    const-string v1, "xj-import-"

    const-string v2, ".zip"

    invoke-static {v1, v2, v0}, Ljava/io/File;->createTempFile(Ljava/lang/String;Ljava/lang/String;Ljava/io/File;)Ljava/io/File;

    move-result-object v0

    iput-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;

    .line 534
    iput p1, p0, Ltt/xinjian/cn/ProjectFiles;->importLength:I

    .line 535
    iget-object p1, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;

    invoke-virtual {p1}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object p1

    return-object p1

    .line 531
    :cond_1
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v0, "ZIP \u6700\u5927\u4e3a 32 MiB\u3002"

    invoke-direct {p1, v0}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private cancel(Ljava/lang/String;)V
    .locals 0

    .line 561
    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles;->tokenMatches(Ljava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_0

    iget-object p1, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;

    invoke-virtual {p1}, Ljava/io/File;->delete()Z

    const/4 p1, 0x0

    iput-object p1, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;

    .line 562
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

    .line 409
    invoke-virtual {p0}, Ljava/io/File;->listFiles()[Ljava/io/File;

    move-result-object p0

    .line 410
    if-eqz p0, :cond_0

    .line 411
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda0;

    invoke-direct {v0}, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda0;-><init>()V

    invoke-static {p0, v0}, Ljava/util/Arrays;->sort([Ljava/lang/Object;Ljava/util/Comparator;)V

    .line 412
    return-object p0

    .line 410
    :cond_0
    new-instance p0, Ljava/io/IOException;

    invoke-direct {p0}, Ljava/io/IOException;-><init>()V

    throw p0
.end method

.method private static cleanStages(Ljava/io/File;Ljava/lang/String;)V
    .locals 2

    .line 655
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda2;

    invoke-direct {v0, p1}, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda2;-><init>(Ljava/lang/String;)V

    invoke-virtual {p0, v0}, Ljava/io/File;->listFiles(Ljava/io/FilenameFilter;)[Ljava/io/File;

    move-result-object p0

    .line 657
    if-eqz p0, :cond_0

    array-length p1, p0

    const/4 v0, 0x0

    :goto_0
    if-ge v0, p1, :cond_0

    aget-object v1, p0, v0

    invoke-static {v1}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    add-int/lit8 v0, v0, 0x1

    goto :goto_0

    .line 658
    :cond_0
    return-void
.end method

.method private static collect(Ljava/io/File;Ljava/lang/String;Lorg/json/JSONArray;)V
    .locals 9
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 462
    invoke-static {p0}, Ltt/xinjian/cn/ProjectFiles;->children(Ljava/io/File;)[Ljava/io/File;

    move-result-object p0

    array-length v0, p0

    const/4 v1, 0x0

    :goto_0
    if-ge v1, v0, :cond_4

    aget-object v2, p0, v1

    .line 463
    invoke-virtual {v2}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object v3

    invoke-static {v3}, Ltt/xinjian/cn/ProjectFiles;->gitMetadata(Ljava/lang/String;)Z

    move-result v3

    if-nez v3, :cond_3

    invoke-static {v2}, Ltt/xinjian/cn/ProjectFiles;->direct(Ljava/io/File;)Z

    move-result v3

    if-nez v3, :cond_0

    goto :goto_2

    .line 464
    :cond_0
    invoke-virtual {p2}, Lorg/json/JSONArray;->length()I

    move-result v3

    const/16 v4, 0x1000

    if-ge v3, v4, :cond_2

    .line 465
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

    .line 466
    invoke-virtual {v2}, Ljava/io/File;->isDirectory()Z

    move-result v4

    .line 467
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

    .line 468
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

    .line 464
    :cond_2
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p1, "\u5de5\u7a0b\u6587\u4ef6\u6570\u8d85\u8fc7 4096\u3002"

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0

    .line 462
    :cond_3
    :goto_2
    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    .line 470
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

    .line 373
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

    .line 374
    invoke-static {p0}, Ltt/xinjian/cn/ProjectFiles;->gitMetadata(Ljava/lang/String;)Z

    move-result v0

    if-nez v0, :cond_0

    .line 375
    const-string v0, "(?s).*[\\\\/:*?\"<>|\\p{Cntrl}].*"

    invoke-virtual {p0, v0}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result p0

    if-nez p0, :cond_0

    .line 376
    return-void

    .line 375
    :cond_0
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v0, "\u6587\u4ef6\u6216\u6587\u4ef6\u5939\u540d\u79f0\u65e0\u6548\u3002"

    invoke-direct {p0, v0}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method static containsCredential(Ljava/io/InputStream;)Z
    .locals 6
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 678
    const/16 v0, 0x2180

    new-array v0, v0, [B

    .line 679
    const/4 v1, 0x0

    const/4 v2, 0x0

    .line 680
    :goto_0
    rsub-int v3, v2, 0x2180

    invoke-virtual {p0, v0, v2, v3}, Ljava/io/InputStream;->read([BII)I

    move-result v3

    const/4 v4, -0x1

    if-eq v3, v4, :cond_2

    .line 681
    if-nez v3, :cond_0

    goto :goto_0

    .line 682
    :cond_0
    add-int/2addr v2, v3

    .line 683
    sget-object v3, Ltt/xinjian/cn/ProjectFiles;->CREDENTIAL:Ljava/util/regex/Pattern;

    new-instance v4, Ljava/lang/String;

    sget-object v5, Ljava/nio/charset/StandardCharsets;->ISO_8859_1:Ljava/nio/charset/Charset;

    invoke-direct {v4, v0, v1, v2, v5}, Ljava/lang/String;-><init>([BIILjava/nio/charset/Charset;)V

    invoke-virtual {v3, v4}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object v3

    invoke-virtual {v3}, Ljava/util/regex/Matcher;->find()Z

    move-result v3

    if-eqz v3, :cond_1

    const/4 p0, 0x1

    return p0

    .line 684
    :cond_1
    const/16 v3, 0x180

    invoke-static {v3, v2}, Ljava/lang/Math;->min(II)I

    move-result v3

    .line 685
    sub-int/2addr v2, v3

    invoke-static {v0, v2, v0, v1, v3}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    .line 686
    move v2, v3

    goto :goto_0

    .line 687
    :cond_2
    return v1
.end method

.method private static copy(Ljava/io/File;Ljava/io/File;J)J
    .locals 8
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 510
    invoke-virtual {p0}, Ljava/io/File;->isDirectory()Z

    move-result v0

    if-eqz v0, :cond_1

    .line 511
    invoke-static {p1}, Ltt/xinjian/cn/ProjectFiles;->directory(Ljava/io/File;)V

    .line 512
    nop

    .line 513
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

    .line 514
    :cond_0
    return-wide v1

    .line 516
    :cond_1
    new-instance v0, Ljava/io/FileInputStream;

    invoke-direct {v0, p0}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V

    :try_start_0
    new-instance p0, Ljava/io/FileOutputStream;

    invoke-direct {p0, p1}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    .line 517
    :try_start_1
    invoke-static {v0, p0, p2, p3}, Ltt/xinjian/cn/ProjectFiles;->transfer(Ljava/io/InputStream;Ljava/io/OutputStream;J)J

    move-result-wide p1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 518
    :try_start_2
    invoke-virtual {p0}, Ljava/io/OutputStream;->close()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    invoke-virtual {v0}, Ljava/io/InputStream;->close()V

    .line 517
    return-wide p1

    .line 516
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
    .locals 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 279
    const-string v0, ""

    invoke-direct {p0, p1, v0}, Ltt/xinjian/cn/ProjectFiles;->uniqueName(Ljava/lang/String;Ljava/lang/String;)V

    .line 280
    invoke-static {}, Ljava/util/UUID;->randomUUID()Ljava/util/UUID;

    move-result-object v1

    invoke-virtual {v1}, Ljava/util/UUID;->toString()Ljava/lang/String;

    move-result-object v1

    .line 281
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

    .line 283
    :try_start_0
    invoke-static {v3}, Ltt/xinjian/cn/ProjectFiles;->directory(Ljava/io/File;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 285
    const-string v4, "entry"

    if-nez p2, :cond_1

    if-nez p3, :cond_0

    goto :goto_0

    :cond_0
    :try_start_1
    invoke-static {v3, p3}, Ltt/xinjian/cn/ProjectFiles;->seed(Ljava/io/File;Lorg/json/JSONObject;)Ljava/lang/String;

    move-result-object v0

    goto :goto_0

    .line 287
    :cond_1
    new-instance p3, Ljava/io/File;

    const-string v0, "history.bundle"

    invoke-direct {p3, v2, v0}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 288
    invoke-static {p2, v3, p3}, Ltt/xinjian/cn/ProjectFiles;->unpack(Ljava/io/File;Ljava/io/File;Ljava/io/File;)Lorg/json/JSONObject;

    move-result-object p2

    .line 289
    invoke-virtual {p2, v4}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 290
    invoke-virtual {p3}, Ljava/io/File;->isFile()Z

    move-result v5

    if-eqz v5, :cond_4

    .line 291
    invoke-static {}, Ltt/xinjian/cn/GitWorkspace;->available()Z

    move-result v5

    if-eqz v5, :cond_3

    .line 292
    iget-object v5, p0, Ltt/xinjian/cn/ProjectFiles;->git:Ltt/xinjian/cn/GitWorkspace;

    const-string v6, "branch"

    invoke-virtual {p2, v6}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {v5, v3, p3, p2}, Ltt/xinjian/cn/GitWorkspace;->restoreHistory(Ljava/io/File;Ljava/io/File;Ljava/lang/String;)V

    .line 293
    invoke-virtual {p3}, Ljava/io/File;->delete()Z

    move-result p2

    if-eqz p2, :cond_2

    goto :goto_0

    :cond_2
    new-instance p1, Ljava/io/IOException;

    const-string p2, "\u65e0\u6cd5\u6e05\u7406\u4e34\u65f6\u5386\u53f2\u6587\u4ef6\u3002"

    invoke-direct {p1, p2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 291
    :cond_3
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p2, "\u6062\u590d Git \u5386\u53f2\u9700\u8981 Android 11 \u6216\u66f4\u65b0\u7248\u672c\u3002"

    invoke-direct {p1, p2}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1

    .line 296
    :cond_4
    :goto_0
    new-instance p2, Lorg/json/JSONObject;

    invoke-direct {p2}, Lorg/json/JSONObject;-><init>()V

    const-string p3, "id"

    invoke-virtual {p2, p3, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p2

    const-string p3, "name"

    invoke-virtual {p2, p3, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p1

    invoke-virtual {p1, v4, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p1

    const-string p2, "opened"

    .line 297
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v3

    invoke-virtual {p1, p2, v3, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object p1

    .line 298
    invoke-static {v2, p1}, Ltt/xinjian/cn/ProjectFiles;->save(Ljava/io/File;Lorg/json/JSONObject;)V

    .line 299
    new-instance p2, Ljava/io/File;

    iget-object p3, p0, Ltt/xinjian/cn/ProjectFiles;->root:Ljava/io/File;

    invoke-direct {p2, p3, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v2, p2}, Ljava/io/File;->renameTo(Ljava/io/File;)Z

    move-result p2
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    if-eqz p2, :cond_5

    .line 300
    nop

    .line 301
    invoke-static {v2}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    .line 300
    return-object p1

    .line 299
    :cond_5
    :try_start_2
    new-instance p1, Ljava/io/IOException;

    invoke-direct {p1}, Ljava/io/IOException;-><init>()V

    throw p1
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    .line 301
    :catchall_0
    move-exception p1

    invoke-static {v2}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    throw p1
.end method

.method private createBackup(Ljava/io/File;Lorg/json/JSONObject;ZZ)Lorg/json/JSONObject;
    .locals 18
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 774
    move-object/from16 v1, p0

    move-object/from16 v0, p2

    move/from16 v2, p4

    const-string v3, "automatic"

    const-string v4, "name"

    const-string v5, "digest"

    const-string v6, "source"

    const-string v7, "id"

    iget-object v8, v1, Ltt/xinjian/cn/ProjectFiles;->backups:Ljava/io/File;

    invoke-static {v8}, Ltt/xinjian/cn/ProjectFiles;->directory(Ljava/io/File;)V

    .line 775
    invoke-direct/range {p0 .. p0}, Ltt/xinjian/cn/ProjectFiles;->backupList()Lorg/json/JSONArray;

    move-result-object v8

    .line 776
    invoke-virtual {v8}, Lorg/json/JSONArray;->length()I

    move-result v9

    const/16 v10, 0x10

    if-ge v9, v10, :cond_5

    .line 777
    nop

    .line 778
    const-wide/16 v10, 0x0

    const/4 v12, 0x0

    :goto_0
    invoke-virtual {v8}, Lorg/json/JSONArray;->length()I

    move-result v13

    const-string v14, "size"

    if-ge v12, v13, :cond_0

    invoke-virtual {v8, v12}, Lorg/json/JSONArray;->getJSONObject(I)Lorg/json/JSONObject;

    move-result-object v13

    invoke-virtual {v13, v14}, Lorg/json/JSONObject;->optLong(Ljava/lang/String;)J

    move-result-wide v13

    add-long/2addr v10, v13

    add-int/lit8 v12, v12, 0x1

    goto :goto_0

    .line 779
    :cond_0
    invoke-static {}, Ljava/util/UUID;->randomUUID()Ljava/util/UUID;

    move-result-object v12

    invoke-virtual {v12}, Ljava/util/UUID;->toString()Ljava/lang/String;

    move-result-object v12

    .line 780
    new-instance v13, Ljava/io/File;

    iget-object v15, v1, Ltt/xinjian/cn/ProjectFiles;->backups:Ljava/io/File;

    new-instance v9, Ljava/lang/StringBuilder;

    invoke-direct {v9}, Ljava/lang/StringBuilder;-><init>()V

    move-wide/from16 v16, v10

    const-string v10, ".pending-"

    invoke-virtual {v9, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v9

    invoke-virtual {v9, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v9

    invoke-virtual {v9}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v9

    invoke-direct {v13, v15, v9}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    new-instance v9, Ljava/io/File;

    const-string v10, "project.zip"

    invoke-direct {v9, v13, v10}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 782
    :try_start_0
    invoke-static {v13}, Ltt/xinjian/cn/ProjectFiles;->directory(Ljava/io/File;)V

    .line 783
    move-object/from16 v10, p1

    move/from16 v11, p3

    invoke-direct {v1, v10, v0, v9, v11}, Ltt/xinjian/cn/ProjectFiles;->archive(Ljava/io/File;Lorg/json/JSONObject;Ljava/io/File;Z)Lorg/json/JSONObject;

    move-result-object v10

    invoke-virtual {v10, v7, v12}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v10

    invoke-virtual {v0, v7}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v11

    invoke-virtual {v10, v6, v11}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v10

    .line 784
    invoke-virtual {v0, v4}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v10, v4, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    const-string v4, "created"

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v10

    invoke-virtual {v0, v4, v10, v11}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object v0

    .line 785
    invoke-virtual {v9}, Ljava/io/File;->length()J

    move-result-wide v10

    invoke-virtual {v0, v14, v10, v11}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object v0

    invoke-static {v9}, Ltt/xinjian/cn/ProjectFiles;->sha256(Ljava/io/File;)Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v0, v5, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    invoke-virtual {v0, v3, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v4

    .line 786
    if-eqz v2, :cond_2

    .line 787
    const/4 v2, 0x0

    :goto_1
    invoke-virtual {v8}, Lorg/json/JSONArray;->length()I

    move-result v0

    if-ge v2, v0, :cond_2

    .line 788
    invoke-virtual {v8, v2}, Lorg/json/JSONArray;->getJSONObject(I)Lorg/json/JSONObject;

    move-result-object v0

    .line 789
    invoke-virtual {v0, v3}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result v10

    if-eqz v10, :cond_1

    .line 790
    invoke-virtual {v0, v6}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v10

    invoke-virtual {v4, v6}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v11

    invoke-virtual {v10, v11}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v10

    if-eqz v10, :cond_1

    .line 791
    invoke-virtual {v0, v5}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v10

    invoke-virtual {v4, v5}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v11

    invoke-virtual {v10, v11}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v10
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-eqz v10, :cond_1

    .line 792
    :try_start_1
    invoke-virtual {v0, v7}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-direct {v1, v0}, Ltt/xinjian/cn/ProjectFiles;->inspectBackup(Ljava/lang/String;)Lorg/json/JSONObject;
    :try_end_1
    .catch Ljava/io/IOException; {:try_start_1 .. :try_end_1} :catch_1
    .catch Lorg/json/JSONException; {:try_start_1 .. :try_end_1} :catch_0
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 801
    invoke-static {v13}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    .line 792
    const/4 v0, 0x0

    return-object v0

    .line 793
    :catch_0
    move-exception v0

    goto :goto_2

    :catch_1
    move-exception v0

    .line 787
    :cond_1
    :goto_2
    add-int/lit8 v2, v2, 0x1

    goto :goto_1

    .line 797
    :cond_2
    :try_start_2
    invoke-virtual {v9}, Ljava/io/File;->length()J

    move-result-wide v2

    add-long v10, v16, v2

    const-wide/32 v2, 0x8000000

    cmp-long v0, v10, v2

    if-gtz v0, :cond_4

    .line 798
    invoke-static {v13, v4}, Ltt/xinjian/cn/ProjectFiles;->save(Ljava/io/File;Lorg/json/JSONObject;)V

    .line 799
    new-instance v0, Ljava/io/File;

    iget-object v2, v1, Ltt/xinjian/cn/ProjectFiles;->backups:Ljava/io/File;

    invoke-direct {v0, v2, v12}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v13, v0}, Ljava/io/File;->renameTo(Ljava/io/File;)Z

    move-result v0
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    if-eqz v0, :cond_3

    .line 800
    nop

    .line 801
    invoke-static {v13}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    .line 800
    return-object v4

    .line 799
    :cond_3
    :try_start_3
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v2, "\u65e0\u6cd5\u53d1\u5e03\u5de5\u7a0b\u5907\u4efd\u3002"

    invoke-direct {v0, v2}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 797
    :cond_4
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v2, "\u672c\u673a\u5de5\u7a0b\u5907\u4efd\u603b\u91cf\u6700\u591a\u4e3a 128 MiB\u3002"

    invoke-direct {v0, v2}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    .line 801
    :catchall_0
    move-exception v0

    invoke-static {v13}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    throw v0

    .line 776
    :cond_5
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v2, "\u6700\u591a\u4fdd\u7559 16 \u4efd\u672c\u673a\u5de5\u7a0b\u5907\u4efd\u3002"

    invoke-direct {v0, v2}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method private deleteBackup(Ljava/lang/String;)Z
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 818
    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles;->backup(Ljava/lang/String;)Ljava/io/File;

    move-result-object p1

    new-instance v0, Ljava/io/File;

    iget-object v1, p0, Ltt/xinjian/cn/ProjectFiles;->backups:Ljava/io/File;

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

    .line 819
    invoke-virtual {p1, v0}, Ljava/io/File;->renameTo(Ljava/io/File;)Z

    move-result p1

    if-eqz p1, :cond_0

    .line 820
    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    .line 821
    const/4 p1, 0x1

    return p1

    .line 819
    :cond_0
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v0, "\u65e0\u6cd5\u79fb\u9664\u5907\u4efd\u3002"

    invoke-direct {p1, v0}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private static direct(Ljava/io/File;)Z
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 383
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

    .line 416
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

    .line 417
    :cond_1
    :goto_0
    return-void
.end method

.method static erase(Ljava/io/File;)V
    .locals 4

    .line 523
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

    .line 524
    :catch_0
    move-exception v1

    :cond_0
    :goto_0
    nop

    .line 525
    if-eqz v0, :cond_1

    array-length v1, v0

    const/4 v2, 0x0

    :goto_1
    if-ge v2, v1, :cond_1

    aget-object v3, v0, v2

    invoke-static {v3}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    add-int/lit8 v2, v2, 0x1

    goto :goto_1

    .line 526
    :cond_1
    invoke-virtual {p0}, Ljava/io/File;->delete()Z

    .line 527
    return-void
.end method

.method private export(Ljava/io/File;Lorg/json/JSONObject;Z)Z
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 825
    iget-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->exportZip:Ljava/io/File;

    if-nez v0, :cond_0

    .line 826
    iget-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->activity:Landroid/app/Activity;

    invoke-virtual {v0}, Landroid/app/Activity;->getCacheDir()Ljava/io/File;

    move-result-object v0

    const-string v1, "xj-export-"

    const-string v2, ".zip"

    invoke-static {v1, v2, v0}, Ljava/io/File;->createTempFile(Ljava/lang/String;Ljava/lang/String;Ljava/io/File;)Ljava/io/File;

    move-result-object v0

    .line 827
    nop

    .line 829
    :try_start_0
    invoke-direct {p0, p1, p2, v0, p3}, Ltt/xinjian/cn/ProjectFiles;->archive(Ljava/io/File;Lorg/json/JSONObject;Ljava/io/File;Z)Lorg/json/JSONObject;

    .line 830
    const-string p1, "name"

    invoke-virtual {p2, p1}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 831
    iput-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->exportZip:Ljava/io/File;

    .line 832
    iget-object p2, p0, Ltt/xinjian/cn/ProjectFiles;->activity:Landroid/app/Activity;

    new-instance p3, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda1;

    invoke-direct {p3, p0, p1}, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda1;-><init>(Ltt/xinjian/cn/ProjectFiles;Ljava/lang/String;)V

    invoke-virtual {p2, p3}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 838
    nop

    .line 839
    nop

    .line 840
    nop

    .line 839
    const/4 p1, 0x1

    return p1

    .line 840
    :catchall_0
    move-exception p1

    invoke-virtual {v0}, Ljava/io/File;->delete()Z

    throw p1

    .line 825
    :cond_0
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

    .line 419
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

    .line 548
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

    .line 549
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

    .line 548
    :cond_0
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p2, "ZIP \u672a\u5b8c\u6574\u8bfb\u53d6\u3002"

    invoke-direct {p1, p2}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private static gitMetadata(Ljava/lang/String;)Z
    .locals 1

    .line 379
    const-string v0, "(?i)(?:\\.git[ .]*|git~[1-9][0-9]*)"

    invoke-virtual {p0, v0}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result p0

    return p0
.end method

.method private inspectBackup(Ljava/lang/String;)Lorg/json/JSONObject;
    .locals 6
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 805
    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles;->backup(Ljava/lang/String;)Ljava/io/File;

    move-result-object p1

    new-instance v0, Ljava/io/File;

    const-string v1, "project.zip"

    invoke-direct {v0, p1, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 806
    invoke-static {p1}, Ltt/xinjian/cn/ProjectFiles;->metadata(Ljava/io/File;)Lorg/json/JSONObject;

    move-result-object p1

    .line 807
    invoke-virtual {v0}, Ljava/io/File;->isFile()Z

    move-result v1

    if-eqz v1, :cond_0

    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->direct(Ljava/io/File;)Z

    move-result v1

    if-eqz v1, :cond_0

    invoke-virtual {v0}, Ljava/io/File;->length()J

    move-result-wide v1

    const-string v3, "size"

    invoke-virtual {p1, v3}, Lorg/json/JSONObject;->getLong(Ljava/lang/String;)J

    move-result-wide v3

    cmp-long v5, v1, v3

    if-nez v5, :cond_0

    invoke-virtual {v0}, Ljava/io/File;->length()J

    move-result-wide v1

    const-wide/32 v3, 0x2000000

    cmp-long v5, v1, v3

    if-gtz v5, :cond_0

    .line 808
    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->sha256(Ljava/io/File;)Ljava/lang/String;

    move-result-object v0

    const-string v1, "digest"

    invoke-virtual {p1, v1}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    .line 809
    return-object p1

    .line 808
    :cond_0
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v0, "\u5907\u4efd\u6821\u9a8c\u5931\u8d25\uff0c\u539f\u5de5\u7a0b\u5df2\u4fdd\u7559\u3002"

    invoke-direct {p1, v0}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private static intLE(Ljava/io/RandomAccessFile;)J
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 611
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

    .line 411
    invoke-virtual {p0}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p1}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p0, p1}, Ljava/lang/String;->compareTo(Ljava/lang/String;)I

    move-result p0

    return p0
.end method

.method static synthetic lambda$cleanStages$2(Ljava/lang/String;Ljava/io/File;Ljava/lang/String;)Z
    .locals 0

    .line 656
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string p1, "[a-f0-9]{8}(-[a-f0-9]{4}){3}-[a-f0-9]{12}"

    invoke-virtual {p0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p2, p0}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result p0

    return p0
.end method

.method private list()Lorg/json/JSONArray;
    .locals 14
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 226
    new-instance v0, Lorg/json/JSONArray;

    invoke-direct {v0}, Lorg/json/JSONArray;-><init>()V

    .line 227
    iget-object v1, p0, Ltt/xinjian/cn/ProjectFiles;->root:Ljava/io/File;

    invoke-static {v1}, Ltt/xinjian/cn/ProjectFiles;->children(Ljava/io/File;)[Ljava/io/File;

    move-result-object v1

    array-length v2, v1

    const/4 v3, 0x0

    const/4 v4, 0x0

    :goto_0
    if-ge v4, v2, :cond_4

    aget-object v5, v1, v4

    .line 228
    invoke-virtual {v5}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object v6

    const-string v7, "[a-f0-9-]{36}"

    invoke-virtual {v6, v7}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v6

    if-nez v6, :cond_0

    goto/16 :goto_4

    .line 230
    :cond_0
    :try_start_0
    invoke-static {v5}, Ltt/xinjian/cn/ProjectFiles;->metadata(Ljava/io/File;)Lorg/json/JSONObject;

    move-result-object v6

    .line 231
    new-instance v7, Ljava/io/File;

    const-string v8, "files"

    invoke-direct {v7, v5, v8}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 232
    new-instance v8, Ljava/io/File;

    const-string v9, ".git"

    invoke-direct {v8, v7, v9}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 233
    invoke-virtual {v8}, Ljava/io/File;->isDirectory()Z

    move-result v9

    if-eqz v9, :cond_1

    invoke-static {v8}, Ltt/xinjian/cn/ProjectFiles;->direct(Ljava/io/File;)Z

    move-result v9

    if-eqz v9, :cond_1

    const/4 v9, 0x1

    goto :goto_1

    :cond_1
    const/4 v9, 0x0

    .line 234
    :goto_1
    const-string v10, "git"

    invoke-virtual {v6, v10, v9}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v10

    const-string v11, "modifiedAt"

    invoke-virtual {v7}, Ljava/io/File;->lastModified()J

    move-result-wide v12

    invoke-virtual {v10, v11, v12, v13}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object v7

    const-string v10, "location"

    new-instance v11, Ljava/lang/StringBuilder;

    invoke-direct {v11}, Ljava/lang/StringBuilder;-><init>()V

    const-string v12, "projects-v1/"

    invoke-virtual {v11, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v11

    .line 235
    invoke-virtual {v5}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v11, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    const-string v11, "/files"

    invoke-virtual {v5, v11}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v7, v10, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_2
    .catch Lorg/json/JSONException; {:try_start_0 .. :try_end_0} :catch_1

    .line 236
    if-eqz v9, :cond_3

    .line 238
    :try_start_1
    new-instance v5, Ljava/io/File;

    const-string v7, "HEAD"

    invoke-direct {v5, v8, v7}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    const/16 v7, 0x400

    invoke-static {v5, v7}, Ltt/xinjian/cn/ProjectFiles;->text(Ljava/io/File;I)Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v5

    .line 239
    const-string v7, "ref: refs/heads/"

    invoke-virtual {v5, v7}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v7

    if-eqz v7, :cond_2

    const-string v7, "branch"

    const/16 v9, 0x10

    invoke-virtual {v5, v9}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v6, v7, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 240
    :cond_2
    new-instance v5, Ljava/io/File;

    const-string v7, "config"

    invoke-direct {v5, v8, v7}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    const/16 v7, 0x4000

    invoke-static {v5, v7}, Ltt/xinjian/cn/ProjectFiles;->text(Ljava/io/File;I)Ljava/lang/String;

    move-result-object v5

    .line 241
    const-string v7, "remoteConfigured"

    const-string v8, "[remote \"origin\"]"

    invoke-virtual {v5, v8}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v5

    invoke-virtual {v6, v7, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_0
    .catch Ljava/io/IOException; {:try_start_1 .. :try_end_1} :catch_2
    .catch Lorg/json/JSONException; {:try_start_1 .. :try_end_1} :catch_1

    goto :goto_2

    .line 242
    :catch_0
    move-exception v5

    :goto_2
    nop

    .line 244
    :cond_3
    :try_start_2
    invoke-virtual {v0, v6}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;
    :try_end_2
    .catch Ljava/io/IOException; {:try_start_2 .. :try_end_2} :catch_2
    .catch Lorg/json/JSONException; {:try_start_2 .. :try_end_2} :catch_1

    goto :goto_3

    .line 245
    :catch_1
    move-exception v5

    goto :goto_3

    :catch_2
    move-exception v5

    :goto_3
    nop

    .line 227
    :goto_4
    add-int/lit8 v4, v4, 0x1

    goto/16 :goto_0

    .line 247
    :cond_4
    return-object v0
.end method

.method private static markEdited(Ljava/io/File;)V
    .locals 2

    .line 251
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    invoke-virtual {p0, v0, v1}, Ljava/io/File;->setLastModified(J)Z

    .line 252
    return-void
.end method

.method private static metadata(Ljava/io/File;)Lorg/json/JSONObject;
    .locals 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 435
    new-instance v0, Landroid/util/AtomicFile;

    new-instance v1, Ljava/io/File;

    const-string v2, "info.json"

    invoke-direct {v1, p0, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-direct {v0, v1}, Landroid/util/AtomicFile;-><init>(Ljava/io/File;)V

    .line 436
    invoke-virtual {v0}, Landroid/util/AtomicFile;->openRead()Ljava/io/FileInputStream;

    move-result-object p0

    :try_start_0
    new-instance v0, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v0}, Ljava/io/ByteArrayOutputStream;-><init>()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    .line 437
    const-wide/16 v1, 0x4000

    :try_start_1
    invoke-static {p0, v0, v1, v2}, Ltt/xinjian/cn/ProjectFiles;->transfer(Ljava/io/InputStream;Ljava/io/OutputStream;J)J

    .line 438
    new-instance v1, Lorg/json/JSONObject;

    new-instance v2, Ljava/lang/String;

    invoke-virtual {v0}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object v3

    sget-object v4, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-direct {v2, v3, v4}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V

    invoke-direct {v1, v2}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 439
    :try_start_2
    invoke-virtual {v0}, Ljava/io/ByteArrayOutputStream;->close()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    if-eqz p0, :cond_0

    invoke-virtual {p0}, Ljava/io/InputStream;->close()V

    .line 438
    :cond_0
    return-object v1

    .line 436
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

    .line 866
    iget-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->activity:Landroid/app/Activity;

    new-instance v1, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda3;

    invoke-direct {v1, p0, p1}, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda3;-><init>(Ltt/xinjian/cn/ProjectFiles;Ljava/lang/String;)V

    invoke-virtual {v0, v1}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 869
    return-void
.end method

.method static privateArchivePath(Ljava/lang/String;)Z
    .locals 6

    .line 670
    invoke-static {p0}, Ltt/xinjian/cn/ProjectFiles;->secretPath(Ljava/lang/String;)Z

    move-result v0

    const/4 v1, 0x1

    if-eqz v0, :cond_0

    return v1

    .line 671
    :cond_0
    sget-object v0, Ljava/util/Locale;->ROOT:Ljava/util/Locale;

    invoke-virtual {p0, v0}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object p0

    const-string v0, "/"

    invoke-virtual {p0, v0}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object p0

    array-length v0, p0

    const/4 v2, 0x0

    const/4 v3, 0x0

    :goto_0
    if-ge v3, v0, :cond_2

    aget-object v4, p0, v3

    .line 672
    const-string v5, "(?:\\.cache|__pycache__|\\.gradle|\\.idea|.*\\.tmp)"

    invoke-virtual {v4, v5}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v4

    if-eqz v4, :cond_1

    return v1

    .line 671
    :cond_1
    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    .line 674
    :cond_2
    return v2
.end method

.method private project(Ljava/lang/String;)Ljava/io/File;
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 338
    const-string v0, "[a-f0-9]{8}(-[a-f0-9]{4}){3}-[a-f0-9]{12}"

    invoke-virtual {p1, v0}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v0

    const-string v1, "\u5de5\u7a0b\u4e0d\u5b58\u5728\u3002"

    if-eqz v0, :cond_1

    .line 339
    new-instance v0, Ljava/io/File;

    iget-object v2, p0, Ltt/xinjian/cn/ProjectFiles;->root:Ljava/io/File;

    invoke-direct {v0, v2, p1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 340
    invoke-virtual {v0}, Ljava/io/File;->isDirectory()Z

    move-result p1

    if-eqz p1, :cond_0

    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->direct(Ljava/io/File;)Z

    move-result p1

    if-eqz p1, :cond_0

    .line 341
    return-object v0

    .line 340
    :cond_0
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-direct {p1, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1

    .line 338
    :cond_1
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-direct {p1, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private recoverStaging()V
    .locals 3

    .line 661
    const-class v0, Ltt/xinjian/cn/ProjectFiles;

    monitor-enter v0

    .line 662
    :try_start_0
    sget-boolean v1, Ltt/xinjian/cn/ProjectFiles;->recoveredStaging:Z

    if-eqz v1, :cond_0

    monitor-exit v0

    return-void

    .line 663
    :cond_0
    iget-object v1, p0, Ltt/xinjian/cn/ProjectFiles;->root:Ljava/io/File;

    const-string v2, "(?:\\.stage-|\\.git-clone-|\\.deleted-)"

    invoke-static {v1, v2}, Ltt/xinjian/cn/ProjectFiles;->cleanStages(Ljava/io/File;Ljava/lang/String;)V

    .line 664
    iget-object v1, p0, Ltt/xinjian/cn/ProjectFiles;->backups:Ljava/io/File;

    const-string v2, "(?:\\.pending-|\\.deleted-)"

    invoke-static {v1, v2}, Ltt/xinjian/cn/ProjectFiles;->cleanStages(Ljava/io/File;Ljava/lang/String;)V

    .line 665
    const/4 v1, 0x1

    sput-boolean v1, Ltt/xinjian/cn/ProjectFiles;->recoveredStaging:Z

    .line 666
    monitor-exit v0

    .line 667
    return-void

    .line 666
    :catchall_0
    move-exception v1

    monitor-exit v0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    throw v1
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

    .line 325
    const/4 v0, 0x0

    const/4 v1, 0x0

    .line 327
    :cond_0
    const/16 v2, 0x2f

    invoke-virtual {p1, v2, v1}, Ljava/lang/String;->indexOf(II)I

    move-result v1

    .line 328
    if-gez v1, :cond_1

    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v1

    .line 329
    :cond_1
    invoke-virtual {p1, v0, v1}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v2

    .line 330
    sget-object v3, Ljava/util/Locale;->ROOT:Ljava/util/Locale;

    invoke-virtual {v2, v3}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object v3

    invoke-interface {p0, v3, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Ljava/lang/String;

    .line 331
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

    .line 332
    :cond_3
    :goto_0
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v2

    if-ne v1, v2, :cond_4

    return-void

    .line 333
    :cond_4
    add-int/lit8 v1, v1, 0x1

    .line 334
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v2

    if-lt v1, v2, :cond_0

    .line 335
    return-void
.end method

.method private static rejectZipLinks(Ljava/io/File;I)V
    .locals 13
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 616
    new-instance v0, Ljava/io/RandomAccessFile;

    const-string v1, "r"

    invoke-direct {v0, p0, v1}, Ljava/io/RandomAccessFile;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 617
    :try_start_0
    invoke-virtual {v0}, Ljava/io/RandomAccessFile;->length()J

    move-result-wide v1

    const-wide/32 v3, 0x10015

    invoke-static {v1, v2, v3, v4}, Ljava/lang/Math;->min(JJ)J

    move-result-wide v1

    long-to-int p0, v1

    new-array v1, p0, [B

    .line 618
    invoke-virtual {v0}, Ljava/io/RandomAccessFile;->length()J

    move-result-wide v2

    int-to-long v4, p0

    sub-long/2addr v2, v4

    invoke-virtual {v0, v2, v3}, Ljava/io/RandomAccessFile;->seek(J)V

    .line 619
    invoke-virtual {v0, v1}, Ljava/io/RandomAccessFile;->readFully([B)V

    .line 620
    invoke-static {v1}, Ljava/nio/ByteBuffer;->wrap([B)Ljava/nio/ByteBuffer;

    move-result-object v1

    sget-object v2, Ljava/nio/ByteOrder;->LITTLE_ENDIAN:Ljava/nio/ByteOrder;

    invoke-virtual {v1, v2}, Ljava/nio/ByteBuffer;->order(Ljava/nio/ByteOrder;)Ljava/nio/ByteBuffer;

    move-result-object v1

    .line 621
    add-int/lit8 v2, p0, -0x16

    :goto_0
    if-ltz v2, :cond_6

    .line 622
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

    .line 623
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

    .line 624
    invoke-virtual {v1, p0}, Ljava/nio/ByteBuffer;->getShort(I)S

    move-result p0

    and-int/2addr p0, v7

    if-ne p0, p1, :cond_6

    .line 625
    add-int/lit8 p0, v2, 0x10

    invoke-virtual {v1, p0}, Ljava/nio/ByteBuffer;->getInt(I)I

    move-result p0

    int-to-long v6, p0

    const-wide v8, 0xffffffffL

    and-long/2addr v6, v8

    .line 626
    add-int/lit8 p0, v2, 0xc

    invoke-virtual {v1, p0}, Ljava/nio/ByteBuffer;->getInt(I)I

    move-result p0

    int-to-long v10, p0

    and-long/2addr v8, v10

    add-long/2addr v8, v6

    .line 627
    invoke-virtual {v0}, Ljava/io/RandomAccessFile;->length()J

    move-result-wide v10
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    sub-long/2addr v10, v4

    int-to-long v1, v2

    add-long/2addr v10, v1

    cmp-long p0, v8, v10

    if-nez p0, :cond_6

    .line 628
    const/4 p0, 0x0

    :goto_1
    if-ge p0, p1, :cond_4

    .line 629
    const-wide/16 v1, 0x2e

    add-long v3, v6, v1

    const-string v5, "ZIP \u76ee\u5f55\u4e0d\u5b8c\u6574\u3002"

    cmp-long v10, v3, v8

    if-gtz v10, :cond_3

    .line 630
    :try_start_1
    invoke-virtual {v0, v6, v7}, Ljava/io/RandomAccessFile;->seek(J)V

    .line 631
    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->intLE(Ljava/io/RandomAccessFile;)J

    move-result-wide v3

    const-wide/32 v10, 0x2014b50    # 1.6619997E-316

    cmp-long v12, v3, v10

    if-nez v12, :cond_2

    .line 632
    const-wide/16 v3, 0x1c

    add-long/2addr v3, v6

    invoke-virtual {v0, v3, v4}, Ljava/io/RandomAccessFile;->seek(J)V

    .line 633
    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->shortLE(Ljava/io/RandomAccessFile;)I

    move-result v3

    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->shortLE(Ljava/io/RandomAccessFile;)I

    move-result v4

    add-int/2addr v3, v4

    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->shortLE(Ljava/io/RandomAccessFile;)I

    move-result v4

    add-int/2addr v3, v4

    .line 634
    const-wide/16 v4, 0x26

    add-long/2addr v4, v6

    invoke-virtual {v0, v4, v5}, Ljava/io/RandomAccessFile;->seek(J)V

    .line 635
    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->intLE(Ljava/io/RandomAccessFile;)J

    move-result-wide v4

    .line 636
    const/16 v10, 0x10

    ushr-long/2addr v4, v10

    const-wide/32 v10, 0xf000

    and-long/2addr v4, v10

    const-wide/32 v10, 0xa000

    cmp-long v12, v4, v10

    if-eqz v12, :cond_1

    .line 637
    int-to-long v3, v3

    add-long/2addr v3, v1

    add-long/2addr v6, v3

    .line 628
    add-int/lit8 p0, p0, 0x1

    goto :goto_1

    .line 636
    :cond_1
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p1, "ZIP \u542b\u4e0d\u5b89\u5168\u7684\u7b26\u53f7\u94fe\u63a5\u3002"

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0

    .line 631
    :cond_2
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-direct {p0, v5}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0

    .line 629
    :cond_3
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-direct {p0, v5}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 639
    :cond_4
    cmp-long p0, v6, v8

    if-nez p0, :cond_6

    .line 642
    invoke-virtual {v0}, Ljava/io/RandomAccessFile;->close()V

    .line 639
    return-void

    .line 621
    :cond_5
    :goto_2
    add-int/lit8 v2, v2, -0x1

    goto/16 :goto_0

    .line 642
    :cond_6
    invoke-virtual {v0}, Ljava/io/RandomAccessFile;->close()V

    .line 643
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p1, "ZIP \u76ee\u5f55\u683c\u5f0f\u65e0\u6548\u3002"

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0

    .line 616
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

    .line 474
    invoke-virtual {p4}, Ljava/io/File;->exists()Z

    move-result v0

    if-eqz v0, :cond_d

    .line 475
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

    .line 476
    :goto_0
    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->requireParent(Ljava/io/File;)V

    .line 477
    invoke-virtual {v0}, Ljava/io/File;->exists()Z

    move-result v1

    if-nez v1, :cond_c

    .line 478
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

    .line 481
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

    .line 482
    :goto_1
    const/4 v2, 0x0

    :goto_2
    invoke-virtual {v1}, Lorg/json/JSONArray;->length()I

    move-result v3

    const-string v4, "/"

    if-ge v2, v3, :cond_2

    .line 483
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

    .line 482
    add-int/lit8 v2, v2, 0x1

    goto :goto_2

    .line 485
    :cond_2
    const/4 v2, 0x1

    if-eqz p7, :cond_4

    .line 486
    invoke-virtual {v1}, Lorg/json/JSONArray;->length()I

    move-result p3

    add-int/2addr p3, v2

    invoke-static {p2, p3}, Ltt/xinjian/cn/ProjectFiles;->requireRoom(Ljava/io/File;I)V

    .line 487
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

    .line 489
    const-wide/32 p5, 0x4000000

    :try_start_0
    invoke-static {p4, p2, p5, p6}, Ltt/xinjian/cn/ProjectFiles;->copy(Ljava/io/File;Ljava/io/File;J)J

    .line 490
    invoke-virtual {p2, v0}, Ljava/io/File;->renameTo(Ljava/io/File;)Z

    move-result p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-eqz p1, :cond_3

    .line 491
    invoke-static {p2}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    .line 492
    return v2

    .line 490
    :cond_3
    :try_start_1
    new-instance p1, Ljava/io/IOException;

    invoke-direct {p1}, Ljava/io/IOException;-><init>()V

    throw p1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 491
    :catchall_0
    move-exception p1

    invoke-static {p2}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    throw p1

    .line 494
    :cond_4
    const-string p2, "entry"

    invoke-virtual {p3, p2}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p7

    .line 495
    invoke-virtual {p4, v0}, Ljava/io/File;->renameTo(Ljava/io/File;)Z

    move-result v1

    if-eqz v1, :cond_a

    .line 497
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

    .line 498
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

    .line 499
    invoke-static {p1, p3}, Ltt/xinjian/cn/ProjectFiles;->save(Ljava/io/File;Lorg/json/JSONObject;)V
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_0

    .line 504
    :cond_7
    nop

    .line 505
    invoke-virtual {p6}, Ljava/lang/String;->isEmpty()Z

    move-result p1

    if-eqz p1, :cond_8

    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    .line 506
    :cond_8
    return v2

    .line 501
    :catch_0
    move-exception p1

    .line 502
    invoke-virtual {v0, p4}, Ljava/io/File;->renameTo(Ljava/io/File;)Z

    move-result p2

    if-nez p2, :cond_9

    new-instance p2, Ljava/io/IOException;

    const-string p3, "Rollback failed"

    invoke-direct {p2, p3, p1}, Ljava/io/IOException;-><init>(Ljava/lang/String;Ljava/lang/Throwable;)V

    throw p2

    .line 503
    :cond_9
    throw p1

    .line 495
    :cond_a
    new-instance p1, Ljava/io/IOException;

    invoke-direct {p1}, Ljava/io/IOException;-><init>()V

    throw p1

    .line 479
    :cond_b
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p2, "\u4e0d\u80fd\u79fb\u5230\u81ea\u5df1\u7684\u5b50\u76ee\u5f55\u3002"

    invoke-direct {p1, p2}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1

    .line 477
    :cond_c
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p2, "\u76ee\u6807\u5df2\u6709\u540c\u540d\u6587\u4ef6\u6216\u6587\u4ef6\u5939\u3002"

    invoke-direct {p1, p2}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1

    .line 474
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

    .line 405
    invoke-virtual {p0}, Ljava/io/File;->getParentFile()Ljava/io/File;

    move-result-object p0

    invoke-virtual {p0}, Ljava/io/File;->isDirectory()Z

    move-result p0

    if-eqz p0, :cond_0

    .line 406
    return-void

    .line 405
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

    .line 458
    invoke-static {p0}, Ltt/xinjian/cn/ProjectFiles;->tree(Ljava/io/File;)Lorg/json/JSONArray;

    move-result-object p0

    invoke-virtual {p0}, Lorg/json/JSONArray;->length()I

    move-result p0

    add-int/2addr p0, p1

    const/16 p1, 0x1000

    if-gt p0, p1, :cond_0

    .line 459
    return-void

    .line 458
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

    .line 387
    invoke-static {p1}, Ltt/xinjian/cn/ProjectFiles;->validatePath(Ljava/lang/String;)V

    .line 388
    new-instance v0, Ljava/io/File;

    invoke-direct {v0, p0, p1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 389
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

    .line 392
    return-object v0

    .line 390
    :cond_0
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p1, "\u6587\u4ef6\u8def\u5f84\u8d85\u51fa\u5de5\u7a0b\u76ee\u5f55\u3002"

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method private restoreBackup(Ljava/lang/String;Ljava/lang/String;)Lorg/json/JSONObject;
    .locals 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 813
    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles;->inspectBackup(Ljava/lang/String;)Lorg/json/JSONObject;

    .line 814
    new-instance v0, Ljava/io/File;

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles;->backup(Ljava/lang/String;)Ljava/io/File;

    move-result-object p1

    const-string v1, "project.zip"

    invoke-direct {v0, p1, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    const/4 p1, 0x0

    invoke-direct {p0, p2, v0, p1}, Ltt/xinjian/cn/ProjectFiles;->create(Ljava/lang/String;Ljava/io/File;Lorg/json/JSONObject;)Lorg/json/JSONObject;

    move-result-object p1

    return-object p1
.end method

.method private run(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/Object;
    .locals 20
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 69
    move-object/from16 v9, p0

    move-object/from16 v0, p1

    move-object/from16 v1, p2

    move-object/from16 v6, p3

    move-object/from16 v2, p4

    iget-object v3, v9, Ltt/xinjian/cn/ProjectFiles;->root:Ljava/io/File;

    invoke-static {v3}, Ltt/xinjian/cn/ProjectFiles;->directory(Ljava/io/File;)V

    .line 70
    invoke-direct/range {p0 .. p0}, Ltt/xinjian/cn/ProjectFiles;->recoverStaging()V

    .line 71
    invoke-virtual/range {p1 .. p1}, Ljava/lang/String;->hashCode()I

    move-result v3

    const/4 v14, 0x7

    const/4 v15, 0x2

    const/4 v4, 0x0

    const/4 v5, 0x1

    .line 93
    invoke-static {v5}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v16

    .line 71
    const/16 v17, -0x1

    sparse-switch v3, :sswitch_data_0

    :cond_0
    goto/16 :goto_0

    :sswitch_0
    const-string v3, "githubOpenUrl"

    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_0

    const/4 v3, 0x5

    goto/16 :goto_1

    :sswitch_1
    const-string v3, "importFinish"

    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_0

    const/16 v3, 0xb

    goto/16 :goto_1

    :sswitch_2
    const-string v3, "importCancel"

    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_0

    const/16 v3, 0xc

    goto/16 :goto_1

    :sswitch_3
    const-string v3, "importChunk"

    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_0

    const/16 v3, 0xa

    goto/16 :goto_1

    :sswitch_4
    const-string v3, "importBegin"

    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_0

    const/16 v3, 0x9

    goto/16 :goto_1

    :sswitch_5
    const-string v3, "gitStart"

    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_0

    const/4 v3, 0x1

    goto/16 :goto_1

    :sswitch_6
    const-string v3, "githubCancelFlow"

    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_0

    const/4 v3, 0x4

    goto/16 :goto_1

    :sswitch_7
    const-string v3, "gitAvailable"

    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_0

    const/4 v3, 0x0

    goto :goto_1

    :sswitch_8
    const-string v3, "gitPoll"

    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_0

    const/4 v3, 0x2

    goto :goto_1

    :sswitch_9
    const-string v3, "list"

    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_0

    const/4 v3, 0x6

    goto :goto_1

    :sswitch_a
    const-string v3, "backupInspect"

    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_0

    const/16 v3, 0xe

    goto :goto_1

    :sswitch_b
    const-string v3, "createTemplate"

    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_0

    const/16 v3, 0x8

    goto :goto_1

    :sswitch_c
    const-string v3, "backupDelete"

    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_0

    const/16 v3, 0x10

    goto :goto_1

    :sswitch_d
    const-string v3, "backupList"

    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_0

    const/16 v3, 0xd

    goto :goto_1

    :sswitch_e
    const-string v3, "backupRestore"

    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_0

    const/16 v3, 0xf

    goto :goto_1

    :sswitch_f
    const-string v3, "gitCancel"

    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_0

    const/4 v3, 0x3

    goto :goto_1

    :sswitch_10
    const-string v3, "create"

    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_0

    const/4 v3, 0x7

    goto :goto_1

    :goto_0
    const/4 v3, -0x1

    :goto_1
    const/4 v7, 0x0

    packed-switch v3, :pswitch_data_0

    .line 99
    iget-object v3, v9, Ltt/xinjian/cn/ProjectFiles;->git:Ltt/xinjian/cn/GitWorkspace;

    invoke-virtual {v3, v1}, Ltt/xinjian/cn/GitWorkspace;->locksProject(Ljava/lang/String;)Z

    move-result v3

    const-string v7, "\u5de5\u7a0b\u6b63\u5728\u6267\u884c Git \u64cd\u4f5c\uff0c\u8bf7\u7a0d\u5019\u3002"

    if-nez v3, :cond_27

    const-string v3, "deleteProject"

    invoke-virtual {v3, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v18

    if-eqz v18, :cond_3

    iget-object v8, v9, Ltt/xinjian/cn/ProjectFiles;->git:Ltt/xinjian/cn/GitWorkspace;

    invoke-virtual {v8, v1}, Ltt/xinjian/cn/GitWorkspace;->busy(Ljava/lang/String;)Z

    move-result v8

    if-nez v8, :cond_27

    goto/16 :goto_2

    .line 97
    :pswitch_0
    invoke-direct {v9, v1}, Ltt/xinjian/cn/ProjectFiles;->deleteBackup(Ljava/lang/String;)Z

    move-result v0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    return-object v0

    .line 96
    :pswitch_1
    invoke-direct {v9, v1, v6}, Ltt/xinjian/cn/ProjectFiles;->restoreBackup(Ljava/lang/String;Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v0

    return-object v0

    .line 95
    :pswitch_2
    invoke-direct {v9, v1}, Ltt/xinjian/cn/ProjectFiles;->inspectBackup(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v0

    return-object v0

    .line 94
    :pswitch_3
    invoke-direct/range {p0 .. p0}, Ltt/xinjian/cn/ProjectFiles;->backupList()Lorg/json/JSONArray;

    move-result-object v0

    return-object v0

    .line 93
    :pswitch_4
    invoke-direct {v9, v1}, Ltt/xinjian/cn/ProjectFiles;->cancel(Ljava/lang/String;)V

    return-object v16

    .line 92
    :pswitch_5
    invoke-direct {v9, v1, v6}, Ltt/xinjian/cn/ProjectFiles;->finish(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    return-object v0

    .line 91
    :pswitch_6
    invoke-direct {v9, v1, v6, v2}, Ltt/xinjian/cn/ProjectFiles;->append(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Z

    move-result v0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    return-object v0

    .line 90
    :pswitch_7
    invoke-direct {v9, v6}, Ltt/xinjian/cn/ProjectFiles;->begin(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    return-object v0

    .line 88
    :pswitch_8
    invoke-virtual/range {p4 .. p4}, Ljava/lang/String;->length()I

    move-result v0

    const/high16 v1, 0x10000

    if-gt v0, v1, :cond_1

    .line 89
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0, v2}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    invoke-direct {v9, v6, v7, v0}, Ltt/xinjian/cn/ProjectFiles;->create(Ljava/lang/String;Ljava/io/File;Lorg/json/JSONObject;)Lorg/json/JSONObject;

    move-result-object v0

    return-object v0

    .line 88
    :cond_1
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u5de5\u7a0b\u6a21\u677f\u8fc7\u5927\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 86
    :pswitch_9
    invoke-direct {v9, v6, v7, v7}, Ltt/xinjian/cn/ProjectFiles;->create(Ljava/lang/String;Ljava/io/File;Lorg/json/JSONObject;)Lorg/json/JSONObject;

    move-result-object v0

    return-object v0

    .line 85
    :pswitch_a
    invoke-direct/range {p0 .. p0}, Ltt/xinjian/cn/ProjectFiles;->list()Lorg/json/JSONArray;

    move-result-object v0

    return-object v0

    .line 83
    :pswitch_b
    :try_start_0
    iget-object v0, v9, Ltt/xinjian/cn/ProjectFiles;->git:Ltt/xinjian/cn/GitWorkspace;

    invoke-virtual {v0, v6}, Ltt/xinjian/cn/GitWorkspace;->openGithub(Ljava/lang/String;)Z

    move-result v0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_0

    return-object v0

    .line 84
    :catch_0
    move-exception v0

    new-instance v1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-virtual {v0}, Ljava/io/IOException;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v1, v0}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v1

    .line 81
    :pswitch_c
    iget-object v0, v9, Ltt/xinjian/cn/ProjectFiles;->git:Ltt/xinjian/cn/GitWorkspace;

    invoke-virtual {v0, v1}, Ltt/xinjian/cn/GitWorkspace;->cancelDeviceFlow(Ljava/lang/String;)Z

    move-result v0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    return-object v0

    .line 80
    :pswitch_d
    iget-object v0, v9, Ltt/xinjian/cn/ProjectFiles;->git:Ltt/xinjian/cn/GitWorkspace;

    invoke-virtual {v0, v1}, Ltt/xinjian/cn/GitWorkspace;->cancel(Ljava/lang/String;)Z

    move-result v0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    return-object v0

    .line 78
    :pswitch_e
    :try_start_1
    iget-object v0, v9, Ltt/xinjian/cn/ProjectFiles;->git:Ltt/xinjian/cn/GitWorkspace;

    invoke-virtual {v0, v1}, Ltt/xinjian/cn/GitWorkspace;->poll(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v0
    :try_end_1
    .catch Ljava/io/IOException; {:try_start_1 .. :try_end_1} :catch_1

    return-object v0

    .line 79
    :catch_1
    move-exception v0

    new-instance v1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-virtual {v0}, Ljava/io/IOException;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v1, v0}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v1

    .line 74
    :pswitch_f
    invoke-virtual/range {p4 .. p4}, Ljava/lang/String;->length()I

    move-result v0

    const v3, 0x8000

    if-gt v0, v3, :cond_2

    .line 75
    :try_start_2
    iget-object v0, v9, Ltt/xinjian/cn/ProjectFiles;->git:Ltt/xinjian/cn/GitWorkspace;

    new-instance v3, Lorg/json/JSONObject;

    invoke-direct {v3, v2}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, v6, v1, v3}, Ltt/xinjian/cn/GitWorkspace;->start(Ljava/lang/String;Ljava/lang/String;Lorg/json/JSONObject;)Ljava/lang/String;

    move-result-object v0
    :try_end_2
    .catch Ljava/io/IOException; {:try_start_2 .. :try_end_2} :catch_2

    return-object v0

    .line 76
    :catch_2
    move-exception v0

    new-instance v1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-virtual {v0}, Ljava/io/IOException;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v1, v0}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v1

    .line 74
    :cond_2
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "Git \u53c2\u6570\u8fc7\u591a\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 72
    :pswitch_10
    invoke-static {}, Ltt/xinjian/cn/GitWorkspace;->available()Z

    move-result v0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    return-object v0

    .line 102
    :cond_3
    :goto_2
    invoke-direct {v9, v1}, Ltt/xinjian/cn/ProjectFiles;->project(Ljava/lang/String;)Ljava/io/File;

    move-result-object v8

    .line 103
    new-instance v10, Ljava/io/File;

    const-string v11, "files"

    invoke-direct {v10, v8, v11}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 104
    invoke-static {v8}, Ltt/xinjian/cn/ProjectFiles;->metadata(Ljava/io/File;)Lorg/json/JSONObject;

    move-result-object v11

    .line 105
    const-string v12, "tree"

    invoke-virtual {v12, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v12

    if-eqz v12, :cond_4

    const-string v0, "nodes"

    invoke-static {v10}, Ltt/xinjian/cn/ProjectFiles;->tree(Ljava/io/File;)Lorg/json/JSONArray;

    move-result-object v1

    invoke-virtual {v11, v0, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    return-object v0

    .line 106
    :cond_4
    const-string v12, "open"

    invoke-virtual {v12, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v12

    if-eqz v12, :cond_5

    .line 107
    const-string v0, "opened"

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v1

    invoke-virtual {v11, v0, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    .line 108
    invoke-static {v8, v11}, Ltt/xinjian/cn/ProjectFiles;->save(Ljava/io/File;Lorg/json/JSONObject;)V

    .line 109
    return-object v11

    .line 111
    :cond_5
    const-string v12, "export"

    invoke-virtual {v12, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v19

    if-nez v19, :cond_24

    const-string v13, "backupCreate"

    invoke-virtual {v13, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v13

    if-eqz v13, :cond_6

    goto/16 :goto_b

    .line 116
    :cond_6
    const-string v7, "backupPolicy"

    invoke-virtual {v7, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v7

    const-string v12, "autoBackup"

    if-eqz v7, :cond_7

    .line 117
    invoke-static/range {p4 .. p4}, Ljava/lang/Boolean;->parseBoolean(Ljava/lang/String;)Z

    move-result v0

    invoke-virtual {v11, v12, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    .line 118
    invoke-static {v8, v11}, Ltt/xinjian/cn/ProjectFiles;->save(Ljava/io/File;Lorg/json/JSONObject;)V

    .line 119
    return-object v11

    .line 121
    :cond_7
    const-string v7, "backupAuto"

    invoke-virtual {v7, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v7

    if-eqz v7, :cond_c

    .line 122
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v2

    .line 123
    const-string v0, "autoBackupChecked"

    invoke-virtual {v11, v0}, Lorg/json/JSONObject;->optLong(Ljava/lang/String;)J

    move-result-wide v6

    .line 124
    invoke-virtual {v11, v12}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result v12

    const-string v13, "created"

    if-eqz v12, :cond_b

    const-wide/16 v14, 0x0

    cmp-long v12, v6, v14

    if-lez v12, :cond_8

    cmp-long v12, v2, v6

    if-ltz v12, :cond_8

    sub-long v6, v2, v6

    const-wide/32 v14, 0x5265c00

    cmp-long v12, v6, v14

    if-ltz v12, :cond_b

    :cond_8
    iget-object v6, v9, Ltt/xinjian/cn/ProjectFiles;->git:Ltt/xinjian/cn/GitWorkspace;

    .line 125
    invoke-virtual {v6, v1}, Ltt/xinjian/cn/GitWorkspace;->busy(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_9

    goto :goto_3

    .line 126
    :cond_9
    invoke-direct {v9, v10, v11, v4, v5}, Ltt/xinjian/cn/ProjectFiles;->createBackup(Ljava/io/File;Lorg/json/JSONObject;ZZ)Lorg/json/JSONObject;

    move-result-object v1

    .line 127
    invoke-virtual {v11, v0, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    .line 128
    invoke-static {v8, v11}, Ltt/xinjian/cn/ProjectFiles;->save(Ljava/io/File;Lorg/json/JSONObject;)V

    .line 129
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V

    if-eqz v1, :cond_a

    const/4 v4, 0x1

    :cond_a
    invoke-virtual {v0, v13, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v0

    return-object v0

    .line 125
    :cond_b
    :goto_3
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V

    invoke-virtual {v0, v13, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v0

    return-object v0

    .line 131
    :cond_c
    const-string v7, "favorite"

    invoke-virtual {v7, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v12

    if-eqz v12, :cond_d

    .line 132
    invoke-static/range {p4 .. p4}, Ljava/lang/Boolean;->parseBoolean(Ljava/lang/String;)Z

    move-result v0

    invoke-virtual {v11, v7, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    .line 133
    invoke-static {v8, v11}, Ltt/xinjian/cn/ProjectFiles;->save(Ljava/io/File;Lorg/json/JSONObject;)V

    .line 134
    return-object v11

    .line 136
    :cond_d
    const-string v7, "renameProject"

    invoke-virtual {v7, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v7

    if-eqz v7, :cond_e

    .line 137
    invoke-direct {v9, v6, v1}, Ltt/xinjian/cn/ProjectFiles;->uniqueName(Ljava/lang/String;Ljava/lang/String;)V

    .line 138
    const-string v0, "name"

    invoke-virtual {v11, v0, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 139
    invoke-static {v8, v11}, Ltt/xinjian/cn/ProjectFiles;->save(Ljava/io/File;Lorg/json/JSONObject;)V

    .line 140
    return-object v11

    .line 142
    :cond_e
    invoke-virtual {v3, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_10

    .line 143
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

    .line 144
    invoke-virtual {v8, v0}, Ljava/io/File;->renameTo(Ljava/io/File;)Z

    move-result v1

    if-eqz v1, :cond_f

    .line 145
    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    .line 146
    return-object v16

    .line 144
    :cond_f
    new-instance v0, Ljava/io/IOException;

    invoke-direct {v0}, Ljava/io/IOException;-><init>()V

    throw v0

    .line 148
    :cond_10
    const-string v1, "entry"

    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_11

    invoke-virtual/range {p3 .. p3}, Ljava/lang/String;->isEmpty()Z

    move-result v3

    if-eqz v3, :cond_11

    .line 149
    const-string v0, ""

    invoke-virtual {v11, v1, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 150
    invoke-static {v8, v11}, Ltt/xinjian/cn/ProjectFiles;->save(Ljava/io/File;Lorg/json/JSONObject;)V

    .line 151
    return-object v16

    .line 153
    :cond_11
    invoke-static {v10, v6}, Ltt/xinjian/cn/ProjectFiles;->resolve(Ljava/io/File;Ljava/lang/String;)Ljava/io/File;

    move-result-object v7

    .line 154
    invoke-virtual/range {p1 .. p1}, Ljava/lang/String;->hashCode()I

    move-result v3

    sparse-switch v3, :sswitch_data_1

    :cond_12
    goto/16 :goto_4

    :sswitch_11
    const-string v3, "importAsset"

    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_12

    const/4 v14, 0x4

    goto/16 :goto_5

    :sswitch_12
    const-string v3, "writeExpected"

    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_12

    goto/16 :goto_5

    :sswitch_13
    const-string v3, "write"

    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_12

    const/4 v14, 0x6

    goto :goto_5

    :sswitch_14
    const-string v3, "mkdir"

    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_12

    const/4 v14, 0x0

    goto :goto_5

    :sswitch_15
    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_12

    const/16 v14, 0x8

    goto :goto_5

    :sswitch_16
    const-string v3, "bytes"

    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_12

    const/4 v14, 0x3

    goto :goto_5

    :sswitch_17
    const-string v3, "read"

    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_12

    const/4 v14, 0x2

    goto :goto_5

    :sswitch_18
    const-string v3, "move"

    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_12

    const/16 v14, 0xa

    goto :goto_5

    :sswitch_19
    const-string v3, "make"

    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_12

    const/4 v14, 0x1

    goto :goto_5

    :sswitch_1a
    const-string v3, "copy"

    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_12

    const/16 v14, 0xb

    goto :goto_5

    :sswitch_1b
    const-string v3, "preview"

    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_12

    const/4 v14, 0x5

    goto :goto_5

    :sswitch_1c
    const-string v3, "delete"

    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_12

    const/16 v14, 0x9

    goto :goto_5

    :goto_4
    const/4 v14, -0x1

    :goto_5
    packed-switch v14, :pswitch_data_1

    .line 221
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u672a\u77e5\u5de5\u7a0b\u64cd\u4f5c\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 216
    :pswitch_11
    const-string v1, "delete"

    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    .line 217
    if-nez v1, :cond_14

    invoke-virtual/range {p4 .. p4}, Ljava/lang/String;->isEmpty()Z

    move-result v3

    if-nez v3, :cond_13

    goto :goto_6

    :cond_13
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u8bf7\u586b\u5199\u76ee\u6807\u8def\u5f84\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 218
    :cond_14
    :goto_6
    if-eqz v1, :cond_15

    const-string v1, ""

    move-object v12, v1

    goto :goto_7

    :cond_15
    move-object v12, v2

    :goto_7
    const-string v1, "copy"

    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    move-object/from16 v1, p0

    move-object v2, v8

    move-object v3, v10

    move-object v4, v11

    move-object v5, v7

    move-object/from16 v6, p3

    move-object v7, v12

    move v8, v0

    invoke-direct/range {v1 .. v8}, Ltt/xinjian/cn/ProjectFiles;->relocate(Ljava/io/File;Ljava/io/File;Lorg/json/JSONObject;Ljava/io/File;Ljava/lang/String;Ljava/lang/String;Z)Z

    move-result v0

    .line 219
    if-eqz v0, :cond_16

    invoke-static {v10}, Ltt/xinjian/cn/ProjectFiles;->markEdited(Ljava/io/File;)V

    .line 220
    :cond_16
    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    return-object v0

    .line 209
    :pswitch_12
    invoke-virtual {v7}, Ljava/io/File;->isFile()Z

    move-result v0

    if-eqz v0, :cond_17

    .line 210
    invoke-virtual {v11, v1, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 211
    invoke-static {v8, v11}, Ltt/xinjian/cn/ProjectFiles;->save(Ljava/io/File;Lorg/json/JSONObject;)V

    .line 212
    return-object v16

    .line 209
    :cond_17
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u5165\u53e3\u5fc5\u987b\u662f\u5de5\u7a0b\u4e2d\u7684\u6587\u4ef6\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 201
    :pswitch_13
    invoke-virtual/range {p4 .. p4}, Ljava/lang/String;->length()I

    move-result v0

    const v1, 0x6000400

    if-gt v0, v1, :cond_1a

    .line 202
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0, v2}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    .line 203
    const-string v1, "text"

    invoke-virtual {v0, v1}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 204
    const/high16 v2, 0x800000

    invoke-static {v7, v2}, Ltt/xinjian/cn/ProjectFiles;->text(Ljava/io/File;I)Ljava/lang/String;

    move-result-object v2

    .line 205
    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_18

    return-object v16

    .line 206
    :cond_18
    const-string v3, "expected"

    invoke-virtual {v0, v3}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v2, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_19

    .line 207
    invoke-static {v8, v7, v1}, Ltt/xinjian/cn/ProjectFiles;->write(Ljava/io/File;Ljava/io/File;Ljava/lang/String;)Z

    move-result v0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    return-object v0

    .line 206
    :cond_19
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u78c1\u76d8\u6587\u4ef6\u5df2\u53d8\u5316\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 201
    :cond_1a
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u4fdd\u5b58\u8bf7\u6c42\u8fc7\u5927\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 199
    :pswitch_14
    invoke-static {v8, v7, v2}, Ltt/xinjian/cn/ProjectFiles;->write(Ljava/io/File;Ljava/io/File;Ljava/lang/String;)Z

    move-result v0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    return-object v0

    .line 191
    :pswitch_15
    invoke-virtual {v7}, Ljava/io/File;->isFile()Z

    move-result v0

    if-eqz v0, :cond_1c

    invoke-static/range {p3 .. p3}, Ltt/xinjian/cn/ProjectPreview;->isDocument(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_1c

    .line 193
    :try_start_3
    invoke-static {v10}, Ltt/xinjian/cn/ProjectPreview;->freeze(Ljava/io/File;)Ltt/xinjian/cn/ProjectPreview;

    move-result-object v0
    :try_end_3
    .catch Ljava/io/IOException; {:try_start_3 .. :try_end_3} :catch_3

    .line 194
    nop

    .line 195
    invoke-virtual {v0, v6}, Ltt/xinjian/cn/ProjectPreview;->contains(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_1b

    .line 196
    iget-object v1, v9, Ltt/xinjian/cn/ProjectFiles;->activity:Landroid/app/Activity;

    new-instance v2, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda4;

    invoke-direct {v2, v9, v0, v6}, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda4;-><init>(Ltt/xinjian/cn/ProjectFiles;Ltt/xinjian/cn/ProjectPreview;Ljava/lang/String;)V

    invoke-virtual {v1, v2}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 197
    return-object v16

    .line 195
    :cond_1b
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u9884\u89c8\u5165\u53e3\u4e0d\u5728\u53ef\u8bbf\u95ee\u7684\u9759\u6001\u8d44\u6e90\u4e2d\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 194
    :catch_3
    move-exception v0

    move-object v1, v0

    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-virtual {v1}, Ljava/io/IOException;->getMessage()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 191
    :cond_1c
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u8bf7\u9009\u62e9\u5de5\u7a0b\u4e2d\u7684 HTML \u6587\u4ef6\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 178
    :pswitch_16
    invoke-static {v7}, Ltt/xinjian/cn/ProjectFiles;->requireParent(Ljava/io/File;)V

    .line 179
    invoke-static {v10, v5}, Ltt/xinjian/cn/ProjectFiles;->requireRoom(Ljava/io/File;I)V

    .line 180
    invoke-virtual/range {p4 .. p4}, Ljava/lang/String;->length()I

    move-result v0

    const v1, 0x55555a

    if-gt v0, v1, :cond_1f

    .line 181
    invoke-static {v2, v4}, Landroid/util/Base64;->decode(Ljava/lang/String;I)[B

    move-result-object v0

    .line 182
    array-length v1, v0

    const/high16 v2, 0x400000

    if-gt v1, v2, :cond_1e

    invoke-virtual {v7}, Ljava/io/File;->exists()Z

    move-result v1

    if-nez v1, :cond_1e

    .line 183
    const-string v1, ".import-"

    const-string v2, ".tmp"

    invoke-static {v1, v2, v8}, Ljava/io/File;->createTempFile(Ljava/lang/String;Ljava/lang/String;Ljava/io/File;)Ljava/io/File;

    move-result-object v1

    .line 185
    :try_start_4
    new-instance v2, Ljava/io/FileOutputStream;

    invoke-direct {v2, v1}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_2

    :try_start_5
    invoke-virtual {v2, v0}, Ljava/io/FileOutputStream;->write([B)V

    invoke-virtual {v2}, Ljava/io/FileOutputStream;->getFD()Ljava/io/FileDescriptor;

    move-result-object v0

    invoke-virtual {v0}, Ljava/io/FileDescriptor;->sync()V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_0

    :try_start_6
    invoke-virtual {v2}, Ljava/io/FileOutputStream;->close()V

    .line 186
    invoke-virtual {v1, v7}, Ljava/io/File;->renameTo(Ljava/io/File;)Z

    move-result v0
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_2

    if-eqz v0, :cond_1d

    .line 187
    invoke-virtual {v1}, Ljava/io/File;->delete()Z

    .line 188
    invoke-static {v10}, Ltt/xinjian/cn/ProjectFiles;->markEdited(Ljava/io/File;)V

    .line 189
    return-object v16

    .line 186
    :cond_1d
    :try_start_7
    new-instance v0, Ljava/io/IOException;

    invoke-direct {v0}, Ljava/io/IOException;-><init>()V

    throw v0
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_2

    .line 185
    :catchall_0
    move-exception v0

    move-object v3, v0

    :try_start_8
    invoke-virtual {v2}, Ljava/io/FileOutputStream;->close()V
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_1

    goto :goto_8

    :catchall_1
    move-exception v0

    move-object v2, v0

    :try_start_9
    invoke-virtual {v3, v2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_8
    throw v3
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_2

    .line 187
    :catchall_2
    move-exception v0

    invoke-virtual {v1}, Ljava/io/File;->delete()Z

    throw v0

    .line 182
    :cond_1e
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u6587\u4ef6\u8fc7\u5927\u6216\u76ee\u6807\u5df2\u5b58\u5728\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 180
    :cond_1f
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u5bfc\u5165\u6587\u4ef6\u6700\u591a 4 MiB\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 172
    :pswitch_17
    invoke-virtual {v7}, Ljava/io/File;->isFile()Z

    move-result v0

    if-eqz v0, :cond_20

    invoke-virtual {v7}, Ljava/io/File;->length()J

    move-result-wide v0

    const-wide/32 v2, 0x800000

    cmp-long v4, v0, v2

    if-gtz v4, :cond_20

    .line 173
    new-instance v1, Ljava/io/FileInputStream;

    invoke-direct {v1, v7}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V

    :try_start_a
    new-instance v2, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v2}, Ljava/io/ByteArrayOutputStream;-><init>()V
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_5

    .line 174
    const-wide/32 v3, 0x800000

    :try_start_b
    invoke-static {v1, v2, v3, v4}, Ltt/xinjian/cn/ProjectFiles;->transfer(Ljava/io/InputStream;Ljava/io/OutputStream;J)J

    .line 175
    invoke-virtual {v2}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object v0

    invoke-static {v0, v15}, Landroid/util/Base64;->encodeToString([BI)Ljava/lang/String;

    move-result-object v0
    :try_end_b
    .catchall {:try_start_b .. :try_end_b} :catchall_3

    .line 176
    :try_start_c
    invoke-virtual {v2}, Ljava/io/ByteArrayOutputStream;->close()V
    :try_end_c
    .catchall {:try_start_c .. :try_end_c} :catchall_5

    invoke-virtual {v1}, Ljava/io/FileInputStream;->close()V

    .line 175
    return-object v0

    .line 173
    :catchall_3
    move-exception v0

    move-object v3, v0

    :try_start_d
    invoke-virtual {v2}, Ljava/io/ByteArrayOutputStream;->close()V
    :try_end_d
    .catchall {:try_start_d .. :try_end_d} :catchall_4

    goto :goto_9

    :catchall_4
    move-exception v0

    move-object v2, v0

    :try_start_e
    invoke-virtual {v3, v2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_9
    throw v3
    :try_end_e
    .catchall {:try_start_e .. :try_end_e} :catchall_5

    :catchall_5
    move-exception v0

    move-object v2, v0

    :try_start_f
    invoke-virtual {v1}, Ljava/io/FileInputStream;->close()V
    :try_end_f
    .catchall {:try_start_f .. :try_end_f} :catchall_6

    goto :goto_a

    :catchall_6
    move-exception v0

    move-object v1, v0

    invoke-virtual {v2, v1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_a
    throw v2

    .line 172
    :cond_20
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u8fd0\u884c\u5feb\u7167\u5355\u4e2a\u6587\u4ef6\u6700\u5927\u4e3a 8 MiB\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 168
    :pswitch_18
    const/high16 v0, 0x800000

    invoke-static {v7, v0}, Ltt/xinjian/cn/ProjectFiles;->text(Ljava/io/File;I)Ljava/lang/String;

    move-result-object v0

    .line 169
    invoke-virtual {v0, v4}, Ljava/lang/String;->indexOf(I)I

    move-result v1

    if-gez v1, :cond_21

    .line 170
    return-object v0

    .line 169
    :cond_21
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u8fd9\u4e2a\u6587\u4ef6\u542b\u6709\u4e8c\u8fdb\u5236\u5185\u5bb9\uff0c\u53ef\u4ee5\u968f\u5de5\u7a0b\u539f\u6837\u5bfc\u51fa\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 162
    :pswitch_19
    invoke-static {v7}, Ltt/xinjian/cn/ProjectFiles;->requireParent(Ljava/io/File;)V

    .line 163
    invoke-static {v10, v5}, Ltt/xinjian/cn/ProjectFiles;->requireRoom(Ljava/io/File;I)V

    .line 164
    invoke-virtual {v7}, Ljava/io/File;->createNewFile()Z

    move-result v0

    if-eqz v0, :cond_22

    .line 165
    invoke-static {v10}, Ltt/xinjian/cn/ProjectFiles;->markEdited(Ljava/io/File;)V

    .line 166
    return-object v16

    .line 164
    :cond_22
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u540d\u79f0\u5df2\u5b58\u5728\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 156
    :pswitch_1a
    invoke-static {v7}, Ltt/xinjian/cn/ProjectFiles;->requireParent(Ljava/io/File;)V

    .line 157
    invoke-static {v10, v5}, Ltt/xinjian/cn/ProjectFiles;->requireRoom(Ljava/io/File;I)V

    .line 158
    invoke-virtual {v7}, Ljava/io/File;->mkdir()Z

    move-result v0

    if-nez v0, :cond_23

    const-string v0, "\u540d\u79f0\u5df2\u5b58\u5728\u3002"

    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->fail(Ljava/lang/String;)Z

    move-result v0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    return-object v0

    .line 159
    :cond_23
    invoke-static {v10}, Ltt/xinjian/cn/ProjectFiles;->markEdited(Ljava/io/File;)V

    .line 160
    return-object v16

    .line 112
    :cond_24
    :goto_b
    iget-object v2, v9, Ltt/xinjian/cn/ProjectFiles;->git:Ltt/xinjian/cn/GitWorkspace;

    invoke-virtual {v2, v1}, Ltt/xinjian/cn/GitWorkspace;->busy(Ljava/lang/String;)Z

    move-result v1

    if-nez v1, :cond_26

    .line 113
    const-string v1, "history"

    invoke-virtual {v1, v6}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    .line 114
    invoke-virtual {v12, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_25

    invoke-direct {v9, v10, v11, v1}, Ltt/xinjian/cn/ProjectFiles;->export(Ljava/io/File;Lorg/json/JSONObject;Z)Z

    move-result v0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    goto :goto_c

    :cond_25
    invoke-direct {v9, v10, v11, v1, v4}, Ltt/xinjian/cn/ProjectFiles;->createBackup(Ljava/io/File;Lorg/json/JSONObject;ZZ)Lorg/json/JSONObject;

    move-result-object v0

    :goto_c
    return-object v0

    .line 112
    :cond_26
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-direct {v0, v7}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 100
    :cond_27
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-direct {v0, v7}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    nop

    :sswitch_data_0
    .sparse-switch
        -0x509a5f04 -> :sswitch_10
        -0x4ce9fb14 -> :sswitch_f
        -0x3df6a994 -> :sswitch_e
        -0x37b01680 -> :sswitch_d
        -0x19e6f1f3 -> :sswitch_c
        -0x17c7ea6a -> :sswitch_b
        -0xab51a0e -> :sswitch_a
        0x32b09e -> :sswitch_9
        0x25762b1 -> :sswitch_8
        0x2741c717 -> :sswitch_7
        0x45838f0b -> :sswitch_6
        0x48c157b0 -> :sswitch_5
        0x55ef9404 -> :sswitch_4
        0x55ff3dc8 -> :sswitch_3
        0x69827e7f -> :sswitch_2
        0x6f11dc98 -> :sswitch_1
        0x7372f162 -> :sswitch_0
    .end sparse-switch

    :pswitch_data_0
    .packed-switch 0x0
        :pswitch_10
        :pswitch_f
        :pswitch_e
        :pswitch_d
        :pswitch_c
        :pswitch_b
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
        -0x4f997a55 -> :sswitch_1c
        -0x12f71c38 -> :sswitch_1b
        0x2eaf75 -> :sswitch_1a
        0x3305ee -> :sswitch_19
        0x333bd1 -> :sswitch_18
        0x355996 -> :sswitch_17
        0x59dc06b -> :sswitch_16
        0x5c30872 -> :sswitch_15
        0x6322a2f -> :sswitch_14
        0x6c257df -> :sswitch_13
        0x1e91b3b7 -> :sswitch_12
        0x55e8064b -> :sswitch_11
    .end sparse-switch

    :pswitch_data_1
    .packed-switch 0x0
        :pswitch_1a
        :pswitch_19
        :pswitch_18
        :pswitch_17
        :pswitch_16
        :pswitch_15
        :pswitch_14
        :pswitch_13
        :pswitch_12
        :pswitch_11
        :pswitch_11
        :pswitch_11
    .end packed-switch
.end method

.method private static save(Ljava/io/File;Lorg/json/JSONObject;)V
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 443
    new-instance v0, Landroid/util/AtomicFile;

    new-instance v1, Ljava/io/File;

    const-string v2, "info.json"

    invoke-direct {v1, p0, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-direct {v0, v1}, Landroid/util/AtomicFile;-><init>(Ljava/io/File;)V

    .line 444
    invoke-virtual {v0}, Landroid/util/AtomicFile;->startWrite()Ljava/io/FileOutputStream;

    move-result-object p0

    .line 446
    :try_start_0
    invoke-virtual {p1}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p1

    sget-object v1, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {p1, v1}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p1

    invoke-virtual {p0, p1}, Ljava/io/FileOutputStream;->write([B)V

    .line 447
    invoke-virtual {v0, p0}, Landroid/util/AtomicFile;->finishWrite(Ljava/io/FileOutputStream;)V
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_0

    .line 448
    nop

    .line 449
    return-void

    .line 448
    :catch_0
    move-exception p1

    invoke-virtual {v0, p0}, Landroid/util/AtomicFile;->failWrite(Ljava/io/FileOutputStream;)V

    throw p1
.end method

.method static secretPath(Ljava/lang/String;)Z
    .locals 5

    .line 647
    sget-object v0, Ljava/util/Locale;->ROOT:Ljava/util/Locale;

    invoke-virtual {p0, v0}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object p0

    const-string v0, "/"

    invoke-virtual {p0, v0}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object p0

    array-length v0, p0

    const/4 v1, 0x0

    const/4 v2, 0x0

    :goto_0
    if-ge v2, v0, :cond_2

    aget-object v3, p0, v2

    .line 648
    const-string v4, "(?:\\.local|\\.ssh|\\.aws|\\.git-credentials|\\.netrc|\\.npmrc|\\.pypirc|id_rsa|id_ed25519|.*\\.(?:jks|keystore|p12|pfx|pem|key))"

    invoke-virtual {v3, v4}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v4

    if-nez v4, :cond_1

    .line 649
    const-string v4, ".env"

    invoke-virtual {v3, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v4

    if-nez v4, :cond_1

    const-string v4, ".env."

    invoke-virtual {v3, v4}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v4

    if-eqz v4, :cond_0

    const-string v4, ".env.example"

    invoke-virtual {v3, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-nez v3, :cond_0

    goto :goto_1

    .line 647
    :cond_0
    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    .line 649
    :cond_1
    :goto_1
    const/4 p0, 0x1

    return p0

    .line 651
    :cond_2
    return v1
.end method

.method private static seed(Ljava/io/File;Lorg/json/JSONObject;)Ljava/lang/String;
    .locals 6
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 305
    const-string v0, "files"

    invoke-virtual {p1, v0}, Lorg/json/JSONObject;->getJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v0

    .line 306
    invoke-virtual {v0}, Lorg/json/JSONArray;->length()I

    move-result v1

    const/16 v2, 0x20

    if-gt v1, v2, :cond_4

    .line 307
    new-instance v1, Ljava/util/HashMap;

    invoke-direct {v1}, Ljava/util/HashMap;-><init>()V

    .line 308
    const/4 v2, 0x0

    :goto_0
    invoke-virtual {v0}, Lorg/json/JSONArray;->length()I

    move-result v3

    if-ge v2, v3, :cond_1

    .line 309
    invoke-virtual {v0, v2}, Lorg/json/JSONArray;->getJSONObject(I)Lorg/json/JSONObject;

    move-result-object v3

    .line 310
    const-string v4, "path"

    invoke-virtual {v3, v4}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    .line 311
    invoke-static {p0, v4}, Ltt/xinjian/cn/ProjectFiles;->resolve(Ljava/io/File;Ljava/lang/String;)Ljava/io/File;

    move-result-object v5

    .line 312
    invoke-static {v1, v4}, Ltt/xinjian/cn/ProjectFiles;->rejectCaseConflict(Ljava/util/Map;Ljava/lang/String;)V

    .line 313
    invoke-virtual {v5}, Ljava/io/File;->getParentFile()Ljava/io/File;

    move-result-object v4

    invoke-static {v4}, Ltt/xinjian/cn/ProjectFiles;->directory(Ljava/io/File;)V

    .line 314
    invoke-virtual {v5}, Ljava/io/File;->exists()Z

    move-result v4

    if-nez v4, :cond_0

    .line 315
    new-instance v4, Ljava/io/FileOutputStream;

    invoke-direct {v4, v5}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V

    .line 316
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

    .line 317
    invoke-virtual {v4}, Ljava/io/FileOutputStream;->close()V

    .line 308
    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    .line 315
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

    .line 314
    :cond_0
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p1, "\u6a21\u677f\u542b\u91cd\u590d\u6587\u4ef6\u3002"

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0

    .line 319
    :cond_1
    const-string v0, "entry"

    invoke-virtual {p1, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 320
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

    .line 321
    :cond_3
    :goto_2
    return-object p1

    .line 306
    :cond_4
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p1, "\u5de5\u7a0b\u6a21\u677f\u6587\u4ef6\u8fc7\u591a\u3002"

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method private static sha256(Ljava/io/File;)Ljava/lang/String;
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 747
    const-string v0, "SHA-256"

    invoke-static {v0}, Ljava/security/MessageDigest;->getInstance(Ljava/lang/String;)Ljava/security/MessageDigest;

    move-result-object v0

    .line 748
    new-instance v1, Ljava/io/FileInputStream;

    invoke-direct {v1, p0}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V

    .line 749
    const/16 p0, 0x2000

    :try_start_0
    new-array p0, p0, [B

    .line 750
    :goto_0
    invoke-virtual {v1, p0}, Ljava/io/InputStream;->read([B)I

    move-result v2

    const/4 v3, -0x1

    if-eq v2, v3, :cond_0

    const/4 v3, 0x0

    invoke-virtual {v0, p0, v3, v2}, Ljava/security/MessageDigest;->update([BII)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    goto :goto_0

    .line 751
    :cond_0
    invoke-virtual {v1}, Ljava/io/InputStream;->close()V

    .line 752
    invoke-virtual {v0}, Ljava/security/MessageDigest;->digest()[B

    move-result-object p0

    const/4 v0, 0x2

    invoke-static {p0, v0}, Landroid/util/Base64;->encodeToString([BI)Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 748
    :catchall_0
    move-exception p0

    :try_start_1
    invoke-virtual {v1}, Ljava/io/InputStream;->close()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    goto :goto_1

    :catchall_1
    move-exception v0

    invoke-virtual {p0, v0}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_1
    throw p0
.end method

.method private static shortLE(Ljava/io/RandomAccessFile;)I
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 607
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

    .line 422
    invoke-virtual {p0}, Ljava/io/File;->isFile()Z

    move-result v0

    if-eqz v0, :cond_0

    .line 423
    new-instance v0, Ljava/io/FileInputStream;

    invoke-direct {v0, p0}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V

    :try_start_0
    new-instance p0, Ljava/io/ByteArrayOutputStream;

    invoke-direct {p0}, Ljava/io/ByteArrayOutputStream;-><init>()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    .line 424
    int-to-long v1, p1

    :try_start_1
    invoke-static {v0, p0, v1, v2}, Ltt/xinjian/cn/ProjectFiles;->transfer(Ljava/io/InputStream;Ljava/io/OutputStream;J)J
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 426
    :try_start_2
    sget-object p1, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {p1}, Ljava/nio/charset/Charset;->newDecoder()Ljava/nio/charset/CharsetDecoder;

    move-result-object p1

    sget-object v1, Ljava/nio/charset/CodingErrorAction;->REPORT:Ljava/nio/charset/CodingErrorAction;

    invoke-virtual {p1, v1}, Ljava/nio/charset/CharsetDecoder;->onMalformedInput(Ljava/nio/charset/CodingErrorAction;)Ljava/nio/charset/CharsetDecoder;

    move-result-object p1

    sget-object v1, Ljava/nio/charset/CodingErrorAction;->REPORT:Ljava/nio/charset/CodingErrorAction;

    .line 427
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

    .line 431
    :try_start_3
    invoke-virtual {p0}, Ljava/io/ByteArrayOutputStream;->close()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_2

    invoke-virtual {v0}, Ljava/io/FileInputStream;->close()V

    .line 426
    return-object p1

    .line 428
    :catch_0
    move-exception p1

    .line 429
    :try_start_4
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u8fd9\u4e2a\u6587\u4ef6\u4e0d\u662f UTF-8 \u6587\u672c\uff0c\u53ef\u4ee5\u968f\u5de5\u7a0b\u539f\u6837\u5bfc\u51fa\u3002"

    invoke-direct {p1, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_0

    .line 423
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

    .line 422
    :cond_0
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p1, "\u6587\u4ef6\u4e0d\u5b58\u5728\u3002"

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method private tokenMatches(Ljava/lang/String;)Z
    .locals 1

    .line 559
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

    .line 872
    const/16 v0, 0x2000

    new-array v0, v0, [B

    .line 873
    const-wide/16 v1, 0x0

    .line 874
    :goto_0
    invoke-virtual {p0, v0}, Ljava/io/InputStream;->read([B)I

    move-result v3

    const/4 v4, -0x1

    if-eq v3, v4, :cond_1

    .line 875
    int-to-long v4, v3

    add-long/2addr v1, v4

    .line 876
    cmp-long v4, v1, p2

    if-gtz v4, :cond_0

    .line 877
    const/4 v4, 0x0

    invoke-virtual {p1, v0, v4, v3}, Ljava/io/OutputStream;->write([BII)V

    goto :goto_0

    .line 876
    :cond_0
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p1, "\u6587\u4ef6\u6216\u89e3\u538b\u540e\u7684\u5185\u5bb9\u8d85\u8fc7\u5927\u5c0f\u9650\u5236\u3002"

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0

    .line 879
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

    .line 452
    new-instance v0, Lorg/json/JSONArray;

    invoke-direct {v0}, Lorg/json/JSONArray;-><init>()V

    .line 453
    const-string v1, ""

    invoke-static {p0, v1, v0}, Ltt/xinjian/cn/ProjectFiles;->collect(Ljava/io/File;Ljava/lang/String;Lorg/json/JSONArray;)V

    .line 454
    return-object v0
.end method

.method private uniqueName(Ljava/lang/String;Ljava/lang/String;)V
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 268
    invoke-static {p1}, Ltt/xinjian/cn/ProjectFiles;->component(Ljava/lang/String;)V

    .line 269
    invoke-direct {p0}, Ltt/xinjian/cn/ProjectFiles;->list()Lorg/json/JSONArray;

    move-result-object v0

    .line 270
    const/4 v1, 0x0

    :goto_0
    invoke-virtual {v0}, Lorg/json/JSONArray;->length()I

    move-result v2

    if-ge v1, v2, :cond_2

    .line 271
    invoke-virtual {v0, v1}, Lorg/json/JSONArray;->getJSONObject(I)Lorg/json/JSONObject;

    move-result-object v2

    .line 272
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

    .line 273
    :cond_0
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p2, "\u5df2\u6709\u540c\u540d\u5de5\u7a0b\uff0c\u8bf7\u6362\u4e00\u4e2a\u5de5\u7a0b\u540d\u79f0\u3002"

    invoke-direct {p1, p2}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1

    .line 270
    :cond_1
    :goto_1
    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    .line 276
    :cond_2
    return-void
.end method

.method private static unpack(Ljava/io/File;Ljava/io/File;Ljava/io/File;)Lorg/json/JSONObject;
    .locals 19
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 565
    move-object/from16 v0, p0

    move-object/from16 v1, p1

    .line 566
    nop

    .line 567
    new-instance v2, Lorg/json/JSONObject;

    invoke-direct {v2}, Lorg/json/JSONObject;-><init>()V

    .line 568
    new-instance v3, Ljava/util/HashSet;

    invoke-direct {v3}, Ljava/util/HashSet;-><init>()V

    .line 569
    new-instance v4, Ljava/util/HashMap;

    invoke-direct {v4}, Ljava/util/HashMap;-><init>()V

    .line 571
    new-instance v5, Ljava/util/zip/ZipFile;

    invoke-direct {v5, v0}, Ljava/util/zip/ZipFile;-><init>(Ljava/io/File;)V

    :try_start_0
    invoke-virtual {v5}, Ljava/util/zip/ZipFile;->size()I

    move-result v6
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_6

    invoke-virtual {v5}, Ljava/util/zip/ZipFile;->close()V

    .line 572
    const-string v5, "ZIP \u5185\u6709\u8fc7\u591a\u6587\u4ef6\u3002"

    const/16 v7, 0x1002

    if-gt v6, v7, :cond_b

    .line 573
    invoke-static {v0, v6}, Ltt/xinjian/cn/ProjectFiles;->rejectZipLinks(Ljava/io/File;I)V

    .line 574
    new-instance v8, Ljava/util/zip/ZipInputStream;

    new-instance v9, Ljava/io/BufferedInputStream;

    new-instance v10, Ljava/io/FileInputStream;

    invoke-direct {v10, v0}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V

    invoke-direct {v9, v10}, Ljava/io/BufferedInputStream;-><init>(Ljava/io/InputStream;)V

    invoke-direct {v8, v9}, Ljava/util/zip/ZipInputStream;-><init>(Ljava/io/InputStream;)V

    const/4 v0, 0x0

    const/4 v11, 0x0

    const-wide/16 v12, 0x0

    .line 575
    :goto_0
    :try_start_1
    invoke-virtual {v8}, Ljava/util/zip/ZipInputStream;->getNextEntry()Ljava/util/zip/ZipEntry;

    move-result-object v14

    if-eqz v14, :cond_7

    .line 576
    invoke-virtual {v14}, Ljava/util/zip/ZipEntry;->getName()Ljava/lang/String;

    move-result-object v15

    .line 577
    const-string v9, "/"

    invoke-virtual {v15, v9}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v9

    if-eqz v9, :cond_0

    invoke-virtual {v15}, Ljava/lang/String;->length()I

    move-result v9

    add-int/lit8 v9, v9, -0x1

    invoke-virtual {v15, v0, v9}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v15

    .line 578
    :cond_0
    add-int/lit8 v11, v11, 0x1

    if-gt v11, v7, :cond_6

    .line 579
    invoke-virtual {v3, v15}, Ljava/util/HashSet;->add(Ljava/lang/Object;)Z

    move-result v9

    if-eqz v9, :cond_5

    .line 580
    invoke-static {v4, v15}, Ltt/xinjian/cn/ProjectFiles;->rejectCaseConflict(Ljava/util/Map;Ljava/lang/String;)V

    .line 581
    const-string v9, ".xinjian-project.json"

    invoke-virtual {v15, v9}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v9

    if-eqz v9, :cond_1

    invoke-virtual {v14}, Ljava/util/zip/ZipEntry;->isDirectory()Z

    move-result v9

    if-nez v9, :cond_1

    .line 582
    new-instance v2, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v2}, Ljava/io/ByteArrayOutputStream;-><init>()V

    .line 583
    const-wide/16 v9, 0x4000

    invoke-static {v8, v2, v9, v10}, Ltt/xinjian/cn/ProjectFiles;->transfer(Ljava/io/InputStream;Ljava/io/OutputStream;J)J

    .line 584
    new-instance v9, Lorg/json/JSONObject;

    new-instance v10, Ljava/lang/String;

    invoke-virtual {v2}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object v2

    sget-object v14, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-direct {v10, v2, v14}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V

    invoke-direct {v9, v10}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    .line 585
    move-object/from16 v10, p2

    move-object v2, v9

    goto :goto_2

    :cond_1
    const-string v9, ".xinjian-history.bundle"

    invoke-virtual {v15, v9}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v9

    if-eqz v9, :cond_2

    invoke-virtual {v14}, Ljava/util/zip/ZipEntry;->isDirectory()Z

    move-result v9

    if-nez v9, :cond_2

    .line 586
    new-instance v9, Ljava/io/FileOutputStream;

    move-object/from16 v10, p2

    invoke-direct {v9, v10}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_4

    const-wide/32 v14, 0x2000000

    :try_start_2
    invoke-static {v8, v9, v14, v15}, Ltt/xinjian/cn/ProjectFiles;->transfer(Ljava/io/InputStream;Ljava/io/OutputStream;J)J
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    :try_start_3
    invoke-virtual {v9}, Ljava/io/OutputStream;->close()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_4

    const-wide/16 v14, 0x0

    goto :goto_2

    :catchall_0
    move-exception v0

    move-object v1, v0

    :try_start_4
    invoke-virtual {v9}, Ljava/io/OutputStream;->close()V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_1

    goto :goto_1

    :catchall_1
    move-exception v0

    move-object v2, v0

    :try_start_5
    invoke-virtual {v1, v2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_1
    throw v1

    .line 585
    :cond_2
    move-object/from16 v10, p2

    .line 588
    invoke-static {v1, v15}, Ltt/xinjian/cn/ProjectFiles;->resolve(Ljava/io/File;Ljava/lang/String;)Ljava/io/File;

    move-result-object v9

    .line 589
    invoke-virtual {v14}, Ljava/util/zip/ZipEntry;->isDirectory()Z

    move-result v14

    if-eqz v14, :cond_3

    invoke-static {v9}, Ltt/xinjian/cn/ProjectFiles;->directory(Ljava/io/File;)V

    new-instance v9, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v9}, Ljava/io/ByteArrayOutputStream;-><init>()V

    const-wide/16 v14, 0x0

    invoke-static {v8, v9, v14, v15}, Ltt/xinjian/cn/ProjectFiles;->transfer(Ljava/io/InputStream;Ljava/io/OutputStream;J)J

    goto :goto_2

    .line 591
    :cond_3
    const-wide/16 v14, 0x0

    invoke-virtual {v9}, Ljava/io/File;->getParentFile()Ljava/io/File;

    move-result-object v16

    invoke-static/range {v16 .. v16}, Ltt/xinjian/cn/ProjectFiles;->directory(Ljava/io/File;)V

    .line 592
    invoke-virtual {v9}, Ljava/io/File;->exists()Z

    move-result v16

    if-nez v16, :cond_4

    .line 593
    new-instance v7, Ljava/io/FileOutputStream;

    invoke-direct {v7, v9}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_4

    const-wide/32 v17, 0x4000000

    sub-long v14, v17, v12

    :try_start_6
    invoke-static {v8, v7, v14, v15}, Ltt/xinjian/cn/ProjectFiles;->transfer(Ljava/io/InputStream;Ljava/io/OutputStream;J)J

    move-result-wide v14
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_2

    add-long/2addr v12, v14

    :try_start_7
    invoke-virtual {v7}, Ljava/io/OutputStream;->close()V

    .line 596
    :goto_2
    invoke-virtual {v8}, Ljava/util/zip/ZipInputStream;->closeEntry()V
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_4

    .line 597
    const/16 v7, 0x1002

    goto/16 :goto_0

    .line 593
    :catchall_2
    move-exception v0

    move-object v1, v0

    :try_start_8
    invoke-virtual {v7}, Ljava/io/OutputStream;->close()V
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_3

    goto :goto_3

    :catchall_3
    move-exception v0

    move-object v2, v0

    :try_start_9
    invoke-virtual {v1, v2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_3
    throw v1

    .line 592
    :cond_4
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "ZIP \u5185\u6587\u4ef6\u4e0e\u76ee\u5f55\u91cd\u540d\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 579
    :cond_5
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "ZIP \u5185\u542b\u91cd\u590d\u8def\u5f84\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 578
    :cond_6
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-direct {v0, v5}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_4

    .line 598
    :cond_7
    move-object/from16 v10, p2

    invoke-virtual {v8}, Ljava/util/zip/ZipInputStream;->close()V

    .line 599
    if-ne v6, v11, :cond_a

    .line 600
    invoke-static/range {p1 .. p1}, Ltt/xinjian/cn/ProjectFiles;->tree(Ljava/io/File;)Lorg/json/JSONArray;

    .line 601
    const-string v0, "history"

    invoke-virtual {v2, v0}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result v0

    invoke-virtual/range {p2 .. p2}, Ljava/io/File;->isFile()Z

    move-result v3

    if-ne v0, v3, :cond_9

    .line 602
    const-string v0, "entry"

    invoke-virtual {v2, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    .line 603
    invoke-virtual {v3}, Ljava/lang/String;->isEmpty()Z

    move-result v4

    if-nez v4, :cond_8

    invoke-static {v1, v3}, Ltt/xinjian/cn/ProjectFiles;->resolve(Ljava/io/File;Ljava/lang/String;)Ljava/io/File;

    move-result-object v1

    invoke-virtual {v1}, Ljava/io/File;->isFile()Z

    move-result v1

    if-eqz v1, :cond_8

    goto :goto_4

    :cond_8
    const-string v3, ""

    :goto_4
    invoke-virtual {v2, v0, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    return-object v0

    .line 601
    :cond_9
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "ZIP \u7684 Git \u5386\u53f2\u4e0e\u76ee\u5f55\u6e05\u5355\u4e0d\u7b26\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 599
    :cond_a
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "ZIP \u6587\u4ef6\u4e0d\u5b8c\u6574\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 574
    :catchall_4
    move-exception v0

    move-object v1, v0

    :try_start_a
    invoke-virtual {v8}, Ljava/util/zip/ZipInputStream;->close()V
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_5

    goto :goto_5

    :catchall_5
    move-exception v0

    move-object v2, v0

    invoke-virtual {v1, v2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_5
    throw v1

    .line 572
    :cond_b
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-direct {v0, v5}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 571
    :catchall_6
    move-exception v0

    move-object v1, v0

    :try_start_b
    invoke-virtual {v5}, Ljava/util/zip/ZipFile;->close()V
    :try_end_b
    .catchall {:try_start_b .. :try_end_b} :catchall_7

    goto :goto_6

    :catchall_7
    move-exception v0

    move-object v2, v0

    invoke-virtual {v1, v2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_6
    throw v1
.end method

.method static validatePath(Ljava/lang/String;)V
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ltt/xinjian/cn/ProjectFiles$ProjectError;
        }
    .end annotation

    .line 396
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v0

    const/16 v1, 0x320

    if-gt v0, v1, :cond_2

    const-string v0, ".xinjian-project.json"

    invoke-virtual {p0, v0}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result v0

    if-nez v0, :cond_2

    const-string v0, ".xinjian-history.bundle"

    invoke-virtual {p0, v0}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result v0

    if-nez v0, :cond_2

    .line 399
    const-string v0, "/"

    const/4 v1, -0x1

    invoke-virtual {p0, v0, v1}, Ljava/lang/String;->split(Ljava/lang/String;I)[Ljava/lang/String;

    move-result-object p0

    .line 400
    array-length v0, p0

    const/16 v1, 0x20

    if-gt v0, v1, :cond_1

    .line 401
    array-length v0, p0

    const/4 v1, 0x0

    :goto_0
    if-ge v1, v0, :cond_0

    aget-object v2, p0, v1

    invoke-static {v2}, Ltt/xinjian/cn/ProjectFiles;->component(Ljava/lang/String;)V

    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    .line 402
    :cond_0
    return-void

    .line 400
    :cond_1
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v0, "\u76ee\u5f55\u5c42\u7ea7\u8d85\u8fc7\u9650\u5236\u3002"

    invoke-direct {p0, v0}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0

    .line 397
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

    .line 255
    invoke-virtual {p1}, Ljava/io/File;->isFile()Z

    move-result v0

    if-eqz v0, :cond_2

    .line 256
    sget-object v0, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {p2, v0}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p2

    .line 257
    array-length v0, p2

    const/high16 v1, 0x800000

    if-gt v0, v1, :cond_1

    .line 258
    const-string v0, ".write-"

    const-string v1, ".tmp"

    invoke-static {v0, v1, p0}, Ljava/io/File;->createTempFile(Ljava/lang/String;Ljava/lang/String;Ljava/io/File;)Ljava/io/File;

    move-result-object v0

    .line 260
    :try_start_0
    new-instance v1, Ljava/io/FileOutputStream;

    invoke-direct {v1, v0}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    :try_start_1
    invoke-virtual {v1, p2}, Ljava/io/FileOutputStream;->write([B)V

    invoke-virtual {v1}, Ljava/io/FileOutputStream;->getFD()Ljava/io/FileDescriptor;

    move-result-object p2

    invoke-virtual {p2}, Ljava/io/FileDescriptor;->sync()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    :try_start_2
    invoke-virtual {v1}, Ljava/io/FileOutputStream;->close()V

    .line 261
    invoke-virtual {v0, p1}, Ljava/io/File;->renameTo(Ljava/io/File;)Z

    move-result p1

    if-eqz p1, :cond_0

    .line 262
    new-instance p1, Ljava/io/File;

    const-string p2, "files"

    invoke-direct {p1, p0, p2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-static {p1}, Ltt/xinjian/cn/ProjectFiles;->markEdited(Ljava/io/File;)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    .line 263
    invoke-virtual {v0}, Ljava/io/File;->delete()Z

    .line 264
    const/4 p0, 0x1

    return p0

    .line 261
    :cond_0
    :try_start_3
    new-instance p0, Ljava/io/IOException;

    invoke-direct {p0}, Ljava/io/IOException;-><init>()V

    throw p0
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_2

    .line 260
    :catchall_0
    move-exception p0

    :try_start_4
    invoke-virtual {v1}, Ljava/io/FileOutputStream;->close()V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_1

    goto :goto_0

    :catchall_1
    move-exception p1

    :try_start_5
    invoke-virtual {p0, p1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_0
    throw p0
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_2

    .line 263
    :catchall_2
    move-exception p0

    invoke-virtual {v0}, Ljava/io/File;->delete()Z

    throw p0

    .line 257
    :cond_1
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p1, "\u53ef\u7f16\u8f91\u6587\u672c\u6700\u5927\u4e3a 8 MiB\u3002"

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0

    .line 255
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

    .line 345
    new-instance v0, Ljava/io/File;

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles;->project(Ljava/lang/String;)Ljava/io/File;

    move-result-object p1

    const-string v1, "files"

    invoke-direct {v0, p1, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 346
    invoke-virtual {v0}, Ljava/io/File;->isDirectory()Z

    move-result p1

    if-eqz p1, :cond_0

    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->direct(Ljava/io/File;)Z

    move-result p1

    if-eqz p1, :cond_0

    .line 347
    invoke-virtual {v0}, Ljava/io/File;->getCanonicalFile()Ljava/io/File;

    move-result-object p1

    return-object p1

    .line 346
    :cond_0
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v0, "\u5de5\u7a0b\u76ee\u5f55\u65e0\u6548\u3002"

    invoke-direct {p1, v0}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method synthetic lambda$export$3$tt-xinjian-cn-ProjectFiles(Ljava/lang/String;)V
    .locals 2

    .line 833
    new-instance v0, Landroid/content/Intent;

    const-string v1, "android.intent.action.CREATE_DOCUMENT"

    invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V

    const-string v1, "android.intent.category.OPENABLE"

    invoke-virtual {v0, v1}, Landroid/content/Intent;->addCategory(Ljava/lang/String;)Landroid/content/Intent;

    move-result-object v0

    .line 834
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

    .line 835
    const/16 v0, 0x43a

    :try_start_0
    iget-object v1, p0, Ltt/xinjian/cn/ProjectFiles;->activity:Landroid/app/Activity;

    invoke-virtual {v1, p1, v0}, Landroid/app/Activity;->startActivityForResult(Landroid/content/Intent;I)V
    :try_end_0
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_0

    .line 836
    goto :goto_0

    :catch_0
    move-exception p1

    const/4 p1, -0x1

    const/4 v1, 0x0

    invoke-virtual {p0, v0, p1, v1}, Ltt/xinjian/cn/ProjectFiles;->result(IILandroid/content/Intent;)Z

    .line 837
    :goto_0
    return-void
.end method

.method synthetic lambda$notifyExport$5$tt-xinjian-cn-ProjectFiles(Ljava/lang/String;)V
    .locals 3

    .line 867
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

    .line 868
    :cond_0
    return-void
.end method

.method synthetic lambda$result$4$tt-xinjian-cn-ProjectFiles(Ljava/io/File;Landroid/net/Uri;)V
    .locals 4

    .line 855
    const-string v0, "error"

    .line 856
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

    .line 857
    if-eqz p2, :cond_1

    const-wide/32 v2, 0x2000000

    :try_start_2
    invoke-static {v1, p2, v2, v3}, Ltt/xinjian/cn/ProjectFiles;->transfer(Ljava/io/InputStream;Ljava/io/OutputStream;J)J

    const-string v2, "saved"
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    goto :goto_1

    .line 856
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

    .line 857
    :cond_1
    move-object v2, v0

    .line 858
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

    .line 859
    invoke-virtual {p1}, Ljava/io/File;->delete()Z

    move-object v0, v2

    goto :goto_3

    .line 856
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

    .line 859
    :catchall_4
    move-exception p2

    invoke-virtual {p1}, Ljava/io/File;->delete()Z

    throw p2

    .line 858
    :catch_0
    move-exception p2

    .line 859
    invoke-virtual {p1}, Ljava/io/File;->delete()Z

    .line 860
    :goto_3
    invoke-direct {p0, v0}, Ltt/xinjian/cn/ProjectFiles;->notifyExport(Ljava/lang/String;)V

    .line 861
    return-void
.end method

.method synthetic lambda$run$0$tt-xinjian-cn-ProjectFiles(Ltt/xinjian/cn/ProjectPreview;Ljava/lang/String;)V
    .locals 1

    .line 196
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

    .line 358
    :try_start_0
    const-string v0, ""

    invoke-direct {p0, p2, v0}, Ltt/xinjian/cn/ProjectFiles;->uniqueName(Ljava/lang/String;Ljava/lang/String;)V

    .line 359
    invoke-static {}, Ljava/util/UUID;->randomUUID()Ljava/util/UUID;

    move-result-object v0

    invoke-virtual {v0}, Ljava/util/UUID;->toString()Ljava/lang/String;

    move-result-object v0

    .line 360
    new-instance v1, Ljava/io/File;

    const-string v2, "files"

    invoke-direct {v1, p1, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 361
    const-string v2, ""

    .line 362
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

    .line 363
    new-instance v5, Ljava/io/File;

    invoke-direct {v5, v1, v4}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v5}, Ljava/io/File;->isFile()Z

    move-result v5

    if-eqz v5, :cond_0

    move-object v2, v4

    goto :goto_1

    .line 364
    :cond_0
    goto :goto_0

    .line 365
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

    .line 366
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v2

    invoke-virtual {p2, v1, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object p2

    .line 367
    invoke-static {p1, p2}, Ltt/xinjian/cn/ProjectFiles;->save(Ljava/io/File;Lorg/json/JSONObject;)V

    .line 368
    new-instance v1, Ljava/io/File;

    iget-object v2, p0, Ltt/xinjian/cn/ProjectFiles;->root:Ljava/io/File;

    invoke-direct {v1, v2, v0}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {p1, v1}, Ljava/io/File;->renameTo(Ljava/io/File;)Z

    move-result p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-eqz p1, :cond_2

    .line 369
    monitor-exit p0

    return-object p2

    .line 368
    :cond_2
    :try_start_1
    new-instance p1, Ljava/io/IOException;

    const-string p2, "\u65e0\u6cd5\u4fdd\u5b58\u514b\u9686\u7684\u5de5\u7a0b\u3002"

    invoke-direct {p1, p2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 357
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

    .line 62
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

    .line 61
    :catchall_0
    move-exception p1

    goto :goto_1

    .line 63
    :catch_0
    move-exception p1

    .line 64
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

    .line 61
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

    .line 844
    const/16 v0, 0x43a

    if-eq p1, v0, :cond_0

    monitor-exit p0

    const/4 p1, 0x0

    return p1

    .line 845
    :cond_0
    :try_start_0
    iget-object p1, p0, Ltt/xinjian/cn/ProjectFiles;->exportZip:Ljava/io/File;

    .line 846
    const/4 v0, 0x0

    iput-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->exportZip:Ljava/io/File;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 847
    const/4 v0, 0x1

    if-nez p1, :cond_1

    monitor-exit p0

    return v0

    .line 848
    :cond_1
    const/4 v1, -0x1

    if-ne p2, v1, :cond_3

    if-eqz p3, :cond_3

    :try_start_1
    invoke-virtual {p3}, Landroid/content/Intent;->getData()Landroid/net/Uri;

    move-result-object v1

    if-nez v1, :cond_2

    goto :goto_0

    .line 853
    :cond_2
    invoke-virtual {p3}, Landroid/content/Intent;->getData()Landroid/net/Uri;

    move-result-object p2

    .line 854
    new-instance p3, Ljava/lang/Thread;

    new-instance v1, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda5;

    invoke-direct {v1, p0, p1, p2}, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda5;-><init>(Ltt/xinjian/cn/ProjectFiles;Ljava/io/File;Landroid/net/Uri;)V

    const-string p1, "xj-project-export"

    invoke-direct {p3, v1, p1}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;Ljava/lang/String;)V

    .line 861
    invoke-virtual {p3}, Ljava/lang/Thread;->start()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 862
    monitor-exit p0

    return v0

    .line 849
    :cond_3
    :goto_0
    :try_start_2
    invoke-virtual {p1}, Ljava/io/File;->delete()Z

    .line 850
    if-nez p2, :cond_4

    const-string p1, "cancel"

    goto :goto_1

    :cond_4
    const-string p1, "error"

    :goto_1
    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles;->notifyExport(Ljava/lang/String;)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    .line 851
    monitor-exit p0

    return v0

    .line 843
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

    .line 351
    const-string v0, ""

    invoke-direct {p0, p1, v0}, Ltt/xinjian/cn/ProjectFiles;->uniqueName(Ljava/lang/String;Ljava/lang/String;)V

    .line 352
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

    .line 353
    invoke-virtual {p1}, Ljava/io/File;->mkdir()Z

    move-result v0

    if-eqz v0, :cond_0

    .line 354
    new-instance v0, Ljava/io/File;

    invoke-virtual {p1}, Ljava/io/File;->getCanonicalFile()Ljava/io/File;

    move-result-object p1

    const-string v1, "files"

    invoke-direct {v0, p1, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    return-object v0

    .line 353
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

    .line 553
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

    .line 554
    iget-object p1, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;

    .line 555
    const/4 v0, 0x0

    iput-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 556
    monitor-exit p0

    return-object p1

    .line 553
    :cond_0
    :try_start_1
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v0, "Git Bundle \u672a\u5b8c\u6574\u8bfb\u53d6\u3002"

    invoke-direct {p1, v0}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1

    .line 552
    :catchall_0
    move-exception p1

    monitor-exit p0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw p1
.end method
