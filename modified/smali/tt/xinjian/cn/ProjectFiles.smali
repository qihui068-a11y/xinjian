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

    .line 39
    const-string v0, "-----BEGIN (?:[A-Z0-9]+ )*PRIVATE KEY-----|gh[pousr]_[A-Za-z0-9]{24,}|github_pat_[A-Za-z0-9_]{30,}|(?:AKIA|ASIA)[A-Z0-9]{16}"

    invoke-static {v0}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v0

    sput-object v0, Ltt/xinjian/cn/ProjectFiles;->CREDENTIAL:Ljava/util/regex/Pattern;

    return-void
.end method

.method public constructor <init>(Landroid/app/Activity;Landroid/webkit/WebView;)V
    .locals 2

    .line 51
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 52
    iput-object p1, p0, Ltt/xinjian/cn/ProjectFiles;->activity:Landroid/app/Activity;

    .line 53
    iput-object p2, p0, Ltt/xinjian/cn/ProjectFiles;->web:Landroid/webkit/WebView;

    .line 54
    new-instance p2, Ljava/io/File;

    invoke-virtual {p1}, Landroid/app/Activity;->getFilesDir()Ljava/io/File;

    move-result-object v0

    const-string v1, "projects-v1"

    invoke-direct {p2, v0, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    iput-object p2, p0, Ltt/xinjian/cn/ProjectFiles;->root:Ljava/io/File;

    .line 55
    new-instance p2, Ljava/io/File;

    invoke-virtual {p1}, Landroid/app/Activity;->getFilesDir()Ljava/io/File;

    move-result-object v0

    const-string v1, "project-backups-v1"

    invoke-direct {p2, v0, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    iput-object p2, p0, Ltt/xinjian/cn/ProjectFiles;->backups:Ljava/io/File;

    .line 56
    new-instance p2, Ltt/xinjian/cn/GitWorkspace;

    invoke-direct {p2, p0, p1}, Ltt/xinjian/cn/GitWorkspace;-><init>(Ltt/xinjian/cn/ProjectFiles;Landroid/app/Activity;)V

    iput-object p2, p0, Ltt/xinjian/cn/ProjectFiles;->git:Ltt/xinjian/cn/GitWorkspace;

    .line 57
    return-void
.end method

.method private append(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Z
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 513
    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles;->tokenMatches(Ljava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_1

    invoke-virtual {p3}, Ljava/lang/String;->length()I

    move-result p1

    const v0, 0x55558

    if-gt p1, v0, :cond_1

    .line 514
    const/4 p1, 0x0

    invoke-static {p3, p1}, Landroid/util/Base64;->decode(Ljava/lang/String;I)[B

    move-result-object p1

    .line 515
    invoke-static {p2}, Ljava/lang/Long;->parseLong(Ljava/lang/String;)J

    move-result-wide p2

    .line 516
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

    .line 517
    new-instance p2, Ljava/io/FileOutputStream;

    iget-object p3, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;

    const/4 v0, 0x1

    invoke-direct {p2, p3, v0}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;Z)V

    :try_start_0
    invoke-virtual {p2, p1}, Ljava/io/FileOutputStream;->write([B)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    invoke-virtual {p2}, Ljava/io/FileOutputStream;->close()V

    .line 518
    return v0

    .line 517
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

    .line 516
    :cond_0
    new-instance p1, Ljava/io/IOException;

    invoke-direct {p1}, Ljava/io/IOException;-><init>()V

    throw p1

    .line 513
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

    .line 665
    move-object/from16 v1, p0

    move-object/from16 v0, p1

    move/from16 v2, p4

    const-string v3, "entry"

    .line 667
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

    .line 668
    const-wide/32 v5, 0x2000000

    if-eqz v2, :cond_1

    .line 669
    invoke-static {}, Ltt/xinjian/cn/GitWorkspace;->available()Z

    move-result v2

    if-eqz v2, :cond_0

    .line 670
    const-string v2, "xj-history-"

    const-string v7, ".bundle"

    iget-object v8, v1, Ltt/xinjian/cn/ProjectFiles;->activity:Landroid/app/Activity;

    invoke-virtual {v8}, Landroid/app/Activity;->getCacheDir()Ljava/io/File;

    move-result-object v8

    invoke-static {v2, v7, v8}, Ljava/io/File;->createTempFile(Ljava/lang/String;Ljava/lang/String;Ljava/io/File;)Ljava/io/File;

    move-result-object v4

    .line 671
    const-string v2, "branch"

    iget-object v7, v1, Ltt/xinjian/cn/ProjectFiles;->git:Ltt/xinjian/cn/GitWorkspace;

    invoke-virtual {v7, v0, v4, v5, v6}, Ltt/xinjian/cn/GitWorkspace;->exportHistory(Ljava/io/File;Ljava/io/File;J)Ljava/lang/String;

    move-result-object v7

    invoke-virtual {v3, v2, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    goto :goto_0

    .line 669
    :cond_0
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v2, "\u5bfc\u51fa Git \u5386\u53f2\u9700\u8981 Android 11 \u6216\u66f4\u65b0\u7248\u672c\u3002"

    invoke-direct {v0, v2}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 673
    :cond_1
    :goto_0
    invoke-static/range {p1 .. p1}, Ltt/xinjian/cn/ProjectFiles;->tree(Ljava/io/File;)Lorg/json/JSONArray;

    move-result-object v2

    .line 674
    nop

    .line 675
    nop

    .line 676
    new-instance v7, Ljava/io/FileOutputStream;

    move-object/from16 v8, p3

    invoke-direct {v7, v8}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_a

    .line 677
    :try_start_1
    new-instance v9, Ljava/util/zip/ZipOutputStream;

    new-instance v10, Ljava/io/BufferedOutputStream;

    invoke-direct {v10, v7}, Ljava/io/BufferedOutputStream;-><init>(Ljava/io/OutputStream;)V

    invoke-direct {v9, v10}, Ljava/util/zip/ZipOutputStream;-><init>(Ljava/io/OutputStream;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_8

    .line 678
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

    .line 679
    invoke-virtual {v2, v10}, Lorg/json/JSONArray;->getJSONObject(I)Lorg/json/JSONObject;

    move-result-object v15

    .line 680
    const-string v5, "path"

    invoke-virtual {v15, v5}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    .line 681
    const-string v6, "directory"

    invoke-virtual {v15, v6}, Lorg/json/JSONObject;->getBoolean(Ljava/lang/String;)Z

    move-result v6

    .line 682
    invoke-static {v5}, Ltt/xinjian/cn/ProjectFiles;->privateArchivePath(Ljava/lang/String;)Z

    move-result v15

    if-eqz v15, :cond_2

    add-int/lit8 v11, v11, 0x1

    goto/16 :goto_6

    .line 683
    :cond_2
    invoke-static {v0, v5}, Ltt/xinjian/cn/ProjectFiles;->resolve(Ljava/io/File;Ljava/lang/String;)Ljava/io/File;

    move-result-object v15

    .line 684
    const-wide/32 v16, 0x4000000

    if-nez v6, :cond_5

    .line 685
    invoke-virtual {v15}, Ljava/io/File;->length()J

    move-result-wide v18

    sub-long v20, v16, v13

    cmp-long v22, v18, v20

    if-gtz v22, :cond_4

    .line 686
    new-instance v1, Ljava/io/BufferedInputStream;

    new-instance v0, Ljava/io/FileInputStream;

    invoke-direct {v0, v15}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V

    invoke-direct {v1, v0}, Ljava/io/BufferedInputStream;-><init>(Ljava/io/InputStream;)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_6

    .line 687
    :try_start_3
    invoke-static {v1}, Ltt/xinjian/cn/ProjectFiles;->containsCredential(Ljava/io/InputStream;)Z

    move-result v0
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    if-eqz v0, :cond_3

    add-int/lit8 v11, v11, 0x1

    .line 688
    :try_start_4
    invoke-virtual {v1}, Ljava/io/InputStream;->close()V

    .line 687
    goto :goto_6

    .line 688
    :cond_3
    invoke-virtual {v1}, Ljava/io/InputStream;->close()V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_6

    goto :goto_3

    .line 686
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

    .line 685
    :cond_4
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u5de5\u7a0b\u5185\u5bb9\u8d85\u8fc7 64 MiB\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 690
    :cond_5
    :goto_3
    new-instance v0, Ljava/util/zip/ZipEntry;

    if-eqz v6, :cond_6

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v1, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v5, "/"

    invoke-virtual {v1, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    :cond_6
    invoke-direct {v0, v5}, Ljava/util/zip/ZipEntry;-><init>(Ljava/lang/String;)V

    invoke-virtual {v9, v0}, Ljava/util/zip/ZipOutputStream;->putNextEntry(Ljava/util/zip/ZipEntry;)V

    .line 691
    if-nez v6, :cond_7

    .line 692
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

    .line 693
    add-int/lit8 v12, v12, 0x1

    goto :goto_5

    .line 692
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

    .line 695
    :cond_7
    :goto_5
    invoke-virtual {v9}, Ljava/util/zip/ZipOutputStream;->closeEntry()V

    .line 678
    :goto_6
    add-int/lit8 v10, v10, 0x1

    move-object/from16 v1, p0

    move-object/from16 v0, p1

    const-wide/32 v5, 0x2000000

    goto/16 :goto_1

    .line 697
    :cond_8
    if-eqz v4, :cond_9

    .line 698
    new-instance v0, Ljava/util/zip/ZipEntry;

    const-string v1, ".xinjian-history.bundle"

    invoke-direct {v0, v1}, Ljava/util/zip/ZipEntry;-><init>(Ljava/lang/String;)V

    invoke-virtual {v9, v0}, Ljava/util/zip/ZipOutputStream;->putNextEntry(Ljava/util/zip/ZipEntry;)V

    .line 699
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

    .line 700
    invoke-virtual {v9}, Ljava/util/zip/ZipOutputStream;->closeEntry()V
    :try_end_c
    .catchall {:try_start_c .. :try_end_c} :catchall_6

    goto :goto_8

    .line 699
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

    .line 702
    :cond_9
    :goto_8
    new-instance v0, Ljava/util/zip/ZipEntry;

    const-string v1, ".xinjian-project.json"

    invoke-direct {v0, v1}, Ljava/util/zip/ZipEntry;-><init>(Ljava/lang/String;)V

    invoke-virtual {v9, v0}, Ljava/util/zip/ZipOutputStream;->putNextEntry(Ljava/util/zip/ZipEntry;)V

    .line 703
    invoke-virtual {v3}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object v0

    sget-object v1, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {v0, v1}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object v0

    invoke-virtual {v9, v0}, Ljava/util/zip/ZipOutputStream;->write([B)V

    .line 704
    invoke-virtual {v9}, Ljava/util/zip/ZipOutputStream;->closeEntry()V

    .line 705
    invoke-virtual {v9}, Ljava/util/zip/ZipOutputStream;->finish()V

    .line 706
    invoke-virtual {v9}, Ljava/util/zip/ZipOutputStream;->flush()V

    .line 707
    invoke-virtual {v7}, Ljava/io/FileOutputStream;->getFD()Ljava/io/FileDescriptor;

    move-result-object v0

    invoke-virtual {v0}, Ljava/io/FileDescriptor;->sync()V
    :try_end_e
    .catchall {:try_start_e .. :try_end_e} :catchall_6

    .line 708
    :try_start_f
    invoke-virtual {v9}, Ljava/util/zip/ZipOutputStream;->close()V
    :try_end_f
    .catchall {:try_start_f .. :try_end_f} :catchall_8

    :try_start_10
    invoke-virtual {v7}, Ljava/io/FileOutputStream;->close()V

    .line 709
    invoke-virtual/range {p3 .. p3}, Ljava/io/File;->length()J

    move-result-wide v0

    const-wide/32 v5, 0x2000000

    cmp-long v2, v0, v5

    if-gtz v2, :cond_b

    .line 710
    const-string v0, "fileCount"

    invoke-virtual {v3, v0, v12}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v0

    const-string v1, "omitted"

    invoke-virtual {v0, v1, v11}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v0
    :try_end_10
    .catchall {:try_start_10 .. :try_end_10} :catchall_a

    .line 711
    if-eqz v4, :cond_a

    invoke-virtual {v4}, Ljava/io/File;->delete()Z

    .line 710
    :cond_a
    return-object v0

    .line 709
    :cond_b
    :try_start_11
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "ZIP \u8d85\u8fc7 32 MiB\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_11
    .catchall {:try_start_11 .. :try_end_11} :catchall_a

    .line 676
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

    .line 711
    :catchall_a
    move-exception v0

    if-eqz v4, :cond_c

    invoke-virtual {v4}, Ljava/io/File;->delete()Z

    :cond_c
    throw v0
.end method

.method private backup(Ljava/lang/String;)Ljava/io/File;
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 724
    const-string v0, "[a-f0-9]{8}(-[a-f0-9]{4}){3}-[a-f0-9]{12}"

    invoke-virtual {p1, v0}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v0

    const-string v1, "\u5907\u4efd\u4e0d\u5b58\u5728\u3002"

    if-eqz v0, :cond_1

    .line 725
    new-instance v0, Ljava/io/File;

    iget-object v2, p0, Ltt/xinjian/cn/ProjectFiles;->backups:Ljava/io/File;

    invoke-direct {v0, v2, p1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 726
    invoke-virtual {v0}, Ljava/io/File;->isDirectory()Z

    move-result p1

    if-eqz p1, :cond_0

    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->direct(Ljava/io/File;)Z

    move-result p1

    if-eqz p1, :cond_0

    .line 727
    return-object v0

    .line 726
    :cond_0
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-direct {p1, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1

    .line 724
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

    .line 731
    iget-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->backups:Ljava/io/File;

    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->directory(Ljava/io/File;)V

    .line 732
    new-instance v0, Lorg/json/JSONArray;

    invoke-direct {v0}, Lorg/json/JSONArray;-><init>()V

    .line 733
    iget-object v1, p0, Ltt/xinjian/cn/ProjectFiles;->backups:Ljava/io/File;

    invoke-static {v1}, Ltt/xinjian/cn/ProjectFiles;->children(Ljava/io/File;)[Ljava/io/File;

    move-result-object v1

    array-length v2, v1

    const/4 v3, 0x0

    :goto_0
    if-ge v3, v2, :cond_2

    aget-object v4, v1, v3

    .line 734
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

    .line 735
    :cond_0
    :try_start_0
    invoke-static {v4}, Ltt/xinjian/cn/ProjectFiles;->metadata(Ljava/io/File;)Lorg/json/JSONObject;

    move-result-object v4

    invoke-virtual {v0, v4}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_1
    .catch Lorg/json/JSONException; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_1

    .line 736
    :catch_0
    move-exception v4

    goto :goto_1

    :catch_1
    move-exception v4

    :goto_1
    nop

    .line 733
    :cond_1
    :goto_2
    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    .line 738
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

    .line 504
    invoke-static {p1}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result p1

    .line 505
    const/4 v0, 0x4

    if-lt p1, v0, :cond_1

    const/high16 v0, 0x2000000

    if-gt p1, v0, :cond_1

    .line 506
    iget-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;

    if-eqz v0, :cond_0

    iget-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;

    invoke-virtual {v0}, Ljava/io/File;->delete()Z

    .line 507
    :cond_0
    iget-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->activity:Landroid/app/Activity;

    invoke-virtual {v0}, Landroid/app/Activity;->getCacheDir()Ljava/io/File;

    move-result-object v0

    const-string v1, "xj-import-"

    const-string v2, ".zip"

    invoke-static {v1, v2, v0}, Ljava/io/File;->createTempFile(Ljava/lang/String;Ljava/lang/String;Ljava/io/File;)Ljava/io/File;

    move-result-object v0

    iput-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;

    .line 508
    iput p1, p0, Ltt/xinjian/cn/ProjectFiles;->importLength:I

    .line 509
    iget-object p1, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;

    invoke-virtual {p1}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object p1

    return-object p1

    .line 505
    :cond_1
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v0, "ZIP \u6700\u5927\u4e3a 32 MiB\u3002"

    invoke-direct {p1, v0}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private cancel(Ljava/lang/String;)V
    .locals 0

    .line 535
    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles;->tokenMatches(Ljava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_0

    iget-object p1, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;

    invoke-virtual {p1}, Ljava/io/File;->delete()Z

    const/4 p1, 0x0

    iput-object p1, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;

    .line 536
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

    .line 383
    invoke-virtual {p0}, Ljava/io/File;->listFiles()[Ljava/io/File;

    move-result-object p0

    .line 384
    if-eqz p0, :cond_0

    .line 385
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda0;

    invoke-direct {v0}, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda0;-><init>()V

    invoke-static {p0, v0}, Ljava/util/Arrays;->sort([Ljava/lang/Object;Ljava/util/Comparator;)V

    .line 386
    return-object p0

    .line 384
    :cond_0
    new-instance p0, Ljava/io/IOException;

    invoke-direct {p0}, Ljava/io/IOException;-><init>()V

    throw p0
.end method

.method private static cleanStages(Ljava/io/File;Ljava/lang/String;)V
    .locals 2

    .line 629
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda2;

    invoke-direct {v0, p1}, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda2;-><init>(Ljava/lang/String;)V

    invoke-virtual {p0, v0}, Ljava/io/File;->listFiles(Ljava/io/FilenameFilter;)[Ljava/io/File;

    move-result-object p0

    .line 631
    if-eqz p0, :cond_0

    array-length p1, p0

    const/4 v0, 0x0

    :goto_0
    if-ge v0, p1, :cond_0

    aget-object v1, p0, v0

    invoke-static {v1}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    add-int/lit8 v0, v0, 0x1

    goto :goto_0

    .line 632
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

    .line 436
    invoke-static {p0}, Ltt/xinjian/cn/ProjectFiles;->children(Ljava/io/File;)[Ljava/io/File;

    move-result-object p0

    array-length v0, p0

    const/4 v1, 0x0

    :goto_0
    if-ge v1, v0, :cond_4

    aget-object v2, p0, v1

    .line 437
    invoke-virtual {v2}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object v3

    invoke-static {v3}, Ltt/xinjian/cn/ProjectFiles;->gitMetadata(Ljava/lang/String;)Z

    move-result v3

    if-nez v3, :cond_3

    invoke-static {v2}, Ltt/xinjian/cn/ProjectFiles;->direct(Ljava/io/File;)Z

    move-result v3

    if-nez v3, :cond_0

    goto :goto_2

    .line 438
    :cond_0
    invoke-virtual {p2}, Lorg/json/JSONArray;->length()I

    move-result v3

    const/16 v4, 0x1000

    if-ge v3, v4, :cond_2

    .line 439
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

    .line 440
    invoke-virtual {v2}, Ljava/io/File;->isDirectory()Z

    move-result v4

    .line 441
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

    .line 442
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

    .line 438
    :cond_2
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p1, "\u5de5\u7a0b\u6587\u4ef6\u6570\u8d85\u8fc7 4096\u3002"

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0

    .line 436
    :cond_3
    :goto_2
    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    .line 444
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

    .line 347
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

    .line 348
    invoke-static {p0}, Ltt/xinjian/cn/ProjectFiles;->gitMetadata(Ljava/lang/String;)Z

    move-result v0

    if-nez v0, :cond_0

    .line 349
    const-string v0, "(?s).*[\\\\/:*?\"<>|\\p{Cntrl}].*"

    invoke-virtual {p0, v0}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result p0

    if-nez p0, :cond_0

    .line 350
    return-void

    .line 349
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

    .line 652
    const/16 v0, 0x2180

    new-array v0, v0, [B

    .line 653
    const/4 v1, 0x0

    const/4 v2, 0x0

    .line 654
    :goto_0
    rsub-int v3, v2, 0x2180

    invoke-virtual {p0, v0, v2, v3}, Ljava/io/InputStream;->read([BII)I

    move-result v3

    const/4 v4, -0x1

    if-eq v3, v4, :cond_2

    .line 655
    if-nez v3, :cond_0

    goto :goto_0

    .line 656
    :cond_0
    add-int/2addr v2, v3

    .line 657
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

    .line 658
    :cond_1
    const/16 v3, 0x180

    invoke-static {v3, v2}, Ljava/lang/Math;->min(II)I

    move-result v3

    .line 659
    sub-int/2addr v2, v3

    invoke-static {v0, v2, v0, v1, v3}, Ljava/lang/System;->arraycopy(Ljava/lang/Object;ILjava/lang/Object;II)V

    .line 660
    move v2, v3

    goto :goto_0

    .line 661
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

    .line 484
    invoke-virtual {p0}, Ljava/io/File;->isDirectory()Z

    move-result v0

    if-eqz v0, :cond_1

    .line 485
    invoke-static {p1}, Ltt/xinjian/cn/ProjectFiles;->directory(Ljava/io/File;)V

    .line 486
    nop

    .line 487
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

    .line 488
    :cond_0
    return-wide v1

    .line 490
    :cond_1
    new-instance v0, Ljava/io/FileInputStream;

    invoke-direct {v0, p0}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V

    :try_start_0
    new-instance p0, Ljava/io/FileOutputStream;

    invoke-direct {p0, p1}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    .line 491
    :try_start_1
    invoke-static {v0, p0, p2, p3}, Ltt/xinjian/cn/ProjectFiles;->transfer(Ljava/io/InputStream;Ljava/io/OutputStream;J)J

    move-result-wide p1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 492
    :try_start_2
    invoke-virtual {p0}, Ljava/io/OutputStream;->close()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    invoke-virtual {v0}, Ljava/io/InputStream;->close()V

    .line 491
    return-wide p1

    .line 490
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

    .line 253
    const-string v0, ""

    invoke-direct {p0, p1, v0}, Ltt/xinjian/cn/ProjectFiles;->uniqueName(Ljava/lang/String;Ljava/lang/String;)V

    .line 254
    invoke-static {}, Ljava/util/UUID;->randomUUID()Ljava/util/UUID;

    move-result-object v1

    invoke-virtual {v1}, Ljava/util/UUID;->toString()Ljava/lang/String;

    move-result-object v1

    .line 255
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

    .line 257
    :try_start_0
    invoke-static {v3}, Ltt/xinjian/cn/ProjectFiles;->directory(Ljava/io/File;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 259
    const-string v4, "entry"

    if-nez p2, :cond_1

    if-nez p3, :cond_0

    goto :goto_0

    :cond_0
    :try_start_1
    invoke-static {v3, p3}, Ltt/xinjian/cn/ProjectFiles;->seed(Ljava/io/File;Lorg/json/JSONObject;)Ljava/lang/String;

    move-result-object v0

    goto :goto_0

    .line 261
    :cond_1
    new-instance p3, Ljava/io/File;

    const-string v0, "history.bundle"

    invoke-direct {p3, v2, v0}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 262
    invoke-static {p2, v3, p3}, Ltt/xinjian/cn/ProjectFiles;->unpack(Ljava/io/File;Ljava/io/File;Ljava/io/File;)Lorg/json/JSONObject;

    move-result-object p2

    .line 263
    invoke-virtual {p2, v4}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 264
    invoke-virtual {p3}, Ljava/io/File;->isFile()Z

    move-result v5

    if-eqz v5, :cond_4

    .line 265
    invoke-static {}, Ltt/xinjian/cn/GitWorkspace;->available()Z

    move-result v5

    if-eqz v5, :cond_3

    .line 266
    iget-object v5, p0, Ltt/xinjian/cn/ProjectFiles;->git:Ltt/xinjian/cn/GitWorkspace;

    const-string v6, "branch"

    invoke-virtual {p2, v6}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {v5, v3, p3, p2}, Ltt/xinjian/cn/GitWorkspace;->restoreHistory(Ljava/io/File;Ljava/io/File;Ljava/lang/String;)V

    .line 267
    invoke-virtual {p3}, Ljava/io/File;->delete()Z

    move-result p2

    if-eqz p2, :cond_2

    goto :goto_0

    :cond_2
    new-instance p1, Ljava/io/IOException;

    const-string p2, "\u65e0\u6cd5\u6e05\u7406\u4e34\u65f6\u5386\u53f2\u6587\u4ef6\u3002"

    invoke-direct {p1, p2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 265
    :cond_3
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p2, "\u6062\u590d Git \u5386\u53f2\u9700\u8981 Android 11 \u6216\u66f4\u65b0\u7248\u672c\u3002"

    invoke-direct {p1, p2}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1

    .line 270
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

    .line 271
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v3

    invoke-virtual {p1, p2, v3, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object p1

    .line 272
    invoke-static {v2, p1}, Ltt/xinjian/cn/ProjectFiles;->save(Ljava/io/File;Lorg/json/JSONObject;)V

    .line 273
    new-instance p2, Ljava/io/File;

    iget-object p3, p0, Ltt/xinjian/cn/ProjectFiles;->root:Ljava/io/File;

    invoke-direct {p2, p3, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v2, p2}, Ljava/io/File;->renameTo(Ljava/io/File;)Z

    move-result p2
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    if-eqz p2, :cond_5

    .line 274
    nop

    .line 275
    invoke-static {v2}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    .line 274
    return-object p1

    .line 273
    :cond_5
    :try_start_2
    new-instance p1, Ljava/io/IOException;

    invoke-direct {p1}, Ljava/io/IOException;-><init>()V

    throw p1
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    .line 275
    :catchall_0
    move-exception p1

    invoke-static {v2}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    throw p1
.end method

.method private createBackup(Ljava/io/File;Lorg/json/JSONObject;Z)Lorg/json/JSONObject;
    .locals 10
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 742
    const-string v0, "name"

    const-string v1, "id"

    iget-object v2, p0, Ltt/xinjian/cn/ProjectFiles;->backups:Ljava/io/File;

    invoke-static {v2}, Ltt/xinjian/cn/ProjectFiles;->directory(Ljava/io/File;)V

    .line 743
    invoke-direct {p0}, Ltt/xinjian/cn/ProjectFiles;->backupList()Lorg/json/JSONArray;

    move-result-object v2

    .line 744
    invoke-virtual {v2}, Lorg/json/JSONArray;->length()I

    move-result v3

    const/16 v4, 0x10

    if-ge v3, v4, :cond_3

    .line 745
    nop

    .line 746
    const-wide/16 v3, 0x0

    const/4 v5, 0x0

    :goto_0
    invoke-virtual {v2}, Lorg/json/JSONArray;->length()I

    move-result v6

    const-string v7, "size"

    if-ge v5, v6, :cond_0

    invoke-virtual {v2, v5}, Lorg/json/JSONArray;->getJSONObject(I)Lorg/json/JSONObject;

    move-result-object v6

    invoke-virtual {v6, v7}, Lorg/json/JSONObject;->optLong(Ljava/lang/String;)J

    move-result-wide v6

    add-long/2addr v3, v6

    add-int/lit8 v5, v5, 0x1

    goto :goto_0

    .line 747
    :cond_0
    invoke-static {}, Ljava/util/UUID;->randomUUID()Ljava/util/UUID;

    move-result-object v2

    invoke-virtual {v2}, Ljava/util/UUID;->toString()Ljava/lang/String;

    move-result-object v2

    .line 748
    new-instance v5, Ljava/io/File;

    iget-object v6, p0, Ltt/xinjian/cn/ProjectFiles;->backups:Ljava/io/File;

    new-instance v8, Ljava/lang/StringBuilder;

    invoke-direct {v8}, Ljava/lang/StringBuilder;-><init>()V

    const-string v9, ".pending-"

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-virtual {v8, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-virtual {v8}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v8

    invoke-direct {v5, v6, v8}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    new-instance v6, Ljava/io/File;

    const-string v8, "project.zip"

    invoke-direct {v6, v5, v8}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 750
    :try_start_0
    invoke-static {v5}, Ltt/xinjian/cn/ProjectFiles;->directory(Ljava/io/File;)V

    .line 751
    invoke-direct {p0, p1, p2, v6, p3}, Ltt/xinjian/cn/ProjectFiles;->archive(Ljava/io/File;Lorg/json/JSONObject;Ljava/io/File;Z)Lorg/json/JSONObject;

    move-result-object p1

    invoke-virtual {p1, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p1

    const-string p3, "source"

    invoke-virtual {p2, v1}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {p1, p3, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p1

    .line 752
    invoke-virtual {p2, v0}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p1, v0, p2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p1

    const-string p2, "created"

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    invoke-virtual {p1, p2, v0, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object p1

    .line 753
    invoke-virtual {v6}, Ljava/io/File;->length()J

    move-result-wide p2

    invoke-virtual {p1, v7, p2, p3}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object p1

    const-string p2, "digest"

    invoke-static {v6}, Ltt/xinjian/cn/ProjectFiles;->sha256(Ljava/io/File;)Ljava/lang/String;

    move-result-object p3

    invoke-virtual {p1, p2, p3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p1

    .line 754
    invoke-virtual {v6}, Ljava/io/File;->length()J

    move-result-wide p2

    add-long/2addr v3, p2

    const-wide/32 p2, 0x8000000

    cmp-long v0, v3, p2

    if-gtz v0, :cond_2

    .line 755
    invoke-static {v5, p1}, Ltt/xinjian/cn/ProjectFiles;->save(Ljava/io/File;Lorg/json/JSONObject;)V

    .line 756
    new-instance p2, Ljava/io/File;

    iget-object p3, p0, Ltt/xinjian/cn/ProjectFiles;->backups:Ljava/io/File;

    invoke-direct {p2, p3, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v5, p2}, Ljava/io/File;->renameTo(Ljava/io/File;)Z

    move-result p2
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-eqz p2, :cond_1

    .line 757
    nop

    .line 758
    invoke-static {v5}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    .line 757
    return-object p1

    .line 756
    :cond_1
    :try_start_1
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p2, "\u65e0\u6cd5\u53d1\u5e03\u5de5\u7a0b\u5907\u4efd\u3002"

    invoke-direct {p1, p2}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1

    .line 754
    :cond_2
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p2, "\u672c\u673a\u5de5\u7a0b\u5907\u4efd\u603b\u91cf\u6700\u591a\u4e3a 128 MiB\u3002"

    invoke-direct {p1, p2}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 758
    :catchall_0
    move-exception p1

    invoke-static {v5}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    throw p1

    .line 744
    :cond_3
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p2, "\u6700\u591a\u4fdd\u7559 16 \u4efd\u672c\u673a\u5de5\u7a0b\u5907\u4efd\u3002"

    invoke-direct {p1, p2}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private deleteBackup(Ljava/lang/String;)Z
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 775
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

    .line 776
    invoke-virtual {p1, v0}, Ljava/io/File;->renameTo(Ljava/io/File;)Z

    move-result p1

    if-eqz p1, :cond_0

    .line 777
    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    .line 778
    const/4 p1, 0x1

    return p1

    .line 776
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

    .line 357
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

    .line 390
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

    .line 391
    :cond_1
    :goto_0
    return-void
.end method

.method static erase(Ljava/io/File;)V
    .locals 4

    .line 497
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

    .line 498
    :catch_0
    move-exception v1

    :cond_0
    :goto_0
    nop

    .line 499
    if-eqz v0, :cond_1

    array-length v1, v0

    const/4 v2, 0x0

    :goto_1
    if-ge v2, v1, :cond_1

    aget-object v3, v0, v2

    invoke-static {v3}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    add-int/lit8 v2, v2, 0x1

    goto :goto_1

    .line 500
    :cond_1
    invoke-virtual {p0}, Ljava/io/File;->delete()Z

    .line 501
    return-void
.end method

.method private export(Ljava/io/File;Lorg/json/JSONObject;Z)Z
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 782
    iget-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->exportZip:Ljava/io/File;

    if-nez v0, :cond_0

    .line 783
    iget-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->activity:Landroid/app/Activity;

    invoke-virtual {v0}, Landroid/app/Activity;->getCacheDir()Ljava/io/File;

    move-result-object v0

    const-string v1, "xj-export-"

    const-string v2, ".zip"

    invoke-static {v1, v2, v0}, Ljava/io/File;->createTempFile(Ljava/lang/String;Ljava/lang/String;Ljava/io/File;)Ljava/io/File;

    move-result-object v0

    .line 784
    nop

    .line 786
    :try_start_0
    invoke-direct {p0, p1, p2, v0, p3}, Ltt/xinjian/cn/ProjectFiles;->archive(Ljava/io/File;Lorg/json/JSONObject;Ljava/io/File;Z)Lorg/json/JSONObject;

    .line 787
    const-string p1, "name"

    invoke-virtual {p2, p1}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 788
    iput-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->exportZip:Ljava/io/File;

    .line 789
    iget-object p2, p0, Ltt/xinjian/cn/ProjectFiles;->activity:Landroid/app/Activity;

    new-instance p3, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda1;

    invoke-direct {p3, p0, p1}, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda1;-><init>(Ltt/xinjian/cn/ProjectFiles;Ljava/lang/String;)V

    invoke-virtual {p2, p3}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 795
    nop

    .line 796
    nop

    .line 797
    nop

    .line 796
    const/4 p1, 0x1

    return p1

    .line 797
    :catchall_0
    move-exception p1

    invoke-virtual {v0}, Ljava/io/File;->delete()Z

    throw p1

    .line 782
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

    .line 393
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

    .line 522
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

    .line 523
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

    .line 522
    :cond_0
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p2, "ZIP \u672a\u5b8c\u6574\u8bfb\u53d6\u3002"

    invoke-direct {p1, p2}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private static gitMetadata(Ljava/lang/String;)Z
    .locals 1

    .line 353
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

    .line 762
    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles;->backup(Ljava/lang/String;)Ljava/io/File;

    move-result-object p1

    new-instance v0, Ljava/io/File;

    const-string v1, "project.zip"

    invoke-direct {v0, p1, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 763
    invoke-static {p1}, Ltt/xinjian/cn/ProjectFiles;->metadata(Ljava/io/File;)Lorg/json/JSONObject;

    move-result-object p1

    .line 764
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

    .line 765
    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->sha256(Ljava/io/File;)Ljava/lang/String;

    move-result-object v0

    const-string v1, "digest"

    invoke-virtual {p1, v1}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    .line 766
    return-object p1

    .line 765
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

    .line 585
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

    .line 385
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

    .line 630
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
    .locals 16
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 206
    new-instance v1, Lorg/json/JSONArray;

    invoke-direct {v1}, Lorg/json/JSONArray;-><init>()V

    .line 207
    move-object/from16 v2, p0

    iget-object v0, v2, Ltt/xinjian/cn/ProjectFiles;->root:Ljava/io/File;

    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->children(Ljava/io/File;)[Ljava/io/File;

    move-result-object v3

    array-length v4, v3

    const/4 v6, 0x0

    :goto_0
    if-ge v6, v4, :cond_4

    aget-object v0, v3, v6

    .line 208
    invoke-virtual {v0}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object v7

    const-string v8, "[a-f0-9-]{36}"

    invoke-virtual {v7, v8}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v7

    if-nez v7, :cond_0

    move v15, v6

    goto/16 :goto_5

    .line 210
    :cond_0
    :try_start_0
    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->metadata(Ljava/io/File;)Lorg/json/JSONObject;

    move-result-object v7

    .line 211
    new-instance v8, Ljava/io/File;

    const-string v9, "files"

    invoke-direct {v8, v0, v9}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 212
    new-instance v9, Ljava/io/File;

    const-string v10, ".git"

    invoke-direct {v9, v8, v10}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 213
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

    .line 214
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

    .line 215
    if-eqz v10, :cond_3

    .line 217
    :try_start_2
    new-instance v0, Ljava/io/File;

    const-string v5, "HEAD"

    invoke-direct {v0, v9, v5}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    const/16 v5, 0x400

    invoke-static {v0, v5}, Ltt/xinjian/cn/ProjectFiles;->text(Ljava/io/File;I)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v0

    .line 218
    const-string v5, "ref: refs/heads/"

    invoke-virtual {v0, v5}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v5

    if-eqz v5, :cond_2

    const-string v5, "branch"

    const/16 v6, 0x10

    invoke-virtual {v0, v6}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v7, v5, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 219
    :cond_2
    new-instance v0, Ljava/io/File;

    const-string v5, "config"

    invoke-direct {v0, v9, v5}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    const/16 v5, 0x4000

    invoke-static {v0, v5}, Ltt/xinjian/cn/ProjectFiles;->text(Ljava/io/File;I)Ljava/lang/String;

    move-result-object v0

    .line 220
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

    .line 221
    :catch_0
    move-exception v0

    :goto_2
    nop

    .line 223
    :cond_3
    :try_start_3
    invoke-virtual {v1, v7}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;
    :try_end_3
    .catch Ljava/io/IOException; {:try_start_3 .. :try_end_3} :catch_2
    .catch Lorg/json/JSONException; {:try_start_3 .. :try_end_3} :catch_1

    goto :goto_4

    .line 224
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

    .line 207
    :goto_5
    add-int/lit8 v6, v15, 0x1

    goto/16 :goto_0

    .line 226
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

    .line 409
    new-instance v0, Landroid/util/AtomicFile;

    new-instance v1, Ljava/io/File;

    const-string v2, "info.json"

    invoke-direct {v1, p0, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-direct {v0, v1}, Landroid/util/AtomicFile;-><init>(Ljava/io/File;)V

    .line 410
    invoke-virtual {v0}, Landroid/util/AtomicFile;->openRead()Ljava/io/FileInputStream;

    move-result-object p0

    :try_start_0
    new-instance v0, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v0}, Ljava/io/ByteArrayOutputStream;-><init>()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    .line 411
    const-wide/16 v1, 0x4000

    :try_start_1
    invoke-static {p0, v0, v1, v2}, Ltt/xinjian/cn/ProjectFiles;->transfer(Ljava/io/InputStream;Ljava/io/OutputStream;J)J

    .line 412
    new-instance v1, Lorg/json/JSONObject;

    new-instance v2, Ljava/lang/String;

    invoke-virtual {v0}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object v3

    sget-object v4, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-direct {v2, v3, v4}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V

    invoke-direct {v1, v2}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 413
    :try_start_2
    invoke-virtual {v0}, Ljava/io/ByteArrayOutputStream;->close()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    if-eqz p0, :cond_0

    invoke-virtual {p0}, Ljava/io/InputStream;->close()V

    .line 412
    :cond_0
    return-object v1

    .line 410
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

    .line 823
    iget-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->activity:Landroid/app/Activity;

    new-instance v1, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda3;

    invoke-direct {v1, p0, p1}, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda3;-><init>(Ltt/xinjian/cn/ProjectFiles;Ljava/lang/String;)V

    invoke-virtual {v0, v1}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 826
    return-void
.end method

.method static privateArchivePath(Ljava/lang/String;)Z
    .locals 6

    .line 644
    invoke-static {p0}, Ltt/xinjian/cn/ProjectFiles;->secretPath(Ljava/lang/String;)Z

    move-result v0

    const/4 v1, 0x1

    if-eqz v0, :cond_0

    return v1

    .line 645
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

    .line 646
    const-string v5, "(?:\\.cache|__pycache__|\\.gradle|\\.idea|.*\\.tmp)"

    invoke-virtual {v4, v5}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v4

    if-eqz v4, :cond_1

    return v1

    .line 645
    :cond_1
    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    .line 648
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

    .line 312
    const-string v0, "[a-f0-9]{8}(-[a-f0-9]{4}){3}-[a-f0-9]{12}"

    invoke-virtual {p1, v0}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v0

    const-string v1, "\u5de5\u7a0b\u4e0d\u5b58\u5728\u3002"

    if-eqz v0, :cond_1

    .line 313
    new-instance v0, Ljava/io/File;

    iget-object v2, p0, Ltt/xinjian/cn/ProjectFiles;->root:Ljava/io/File;

    invoke-direct {v0, v2, p1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 314
    invoke-virtual {v0}, Ljava/io/File;->isDirectory()Z

    move-result p1

    if-eqz p1, :cond_0

    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->direct(Ljava/io/File;)Z

    move-result p1

    if-eqz p1, :cond_0

    .line 315
    return-object v0

    .line 314
    :cond_0
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-direct {p1, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1

    .line 312
    :cond_1
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-direct {p1, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private recoverStaging()V
    .locals 3

    .line 635
    const-class v0, Ltt/xinjian/cn/ProjectFiles;

    monitor-enter v0

    .line 636
    :try_start_0
    sget-boolean v1, Ltt/xinjian/cn/ProjectFiles;->recoveredStaging:Z

    if-eqz v1, :cond_0

    monitor-exit v0

    return-void

    .line 637
    :cond_0
    iget-object v1, p0, Ltt/xinjian/cn/ProjectFiles;->root:Ljava/io/File;

    const-string v2, "(?:\\.stage-|\\.git-clone-|\\.deleted-)"

    invoke-static {v1, v2}, Ltt/xinjian/cn/ProjectFiles;->cleanStages(Ljava/io/File;Ljava/lang/String;)V

    .line 638
    iget-object v1, p0, Ltt/xinjian/cn/ProjectFiles;->backups:Ljava/io/File;

    const-string v2, "(?:\\.pending-|\\.deleted-)"

    invoke-static {v1, v2}, Ltt/xinjian/cn/ProjectFiles;->cleanStages(Ljava/io/File;Ljava/lang/String;)V

    .line 639
    const/4 v1, 0x1

    sput-boolean v1, Ltt/xinjian/cn/ProjectFiles;->recoveredStaging:Z

    .line 640
    monitor-exit v0

    .line 641
    return-void

    .line 640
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

    .line 299
    const/4 v0, 0x0

    const/4 v1, 0x0

    .line 301
    :cond_0
    const/16 v2, 0x2f

    invoke-virtual {p1, v2, v1}, Ljava/lang/String;->indexOf(II)I

    move-result v1

    .line 302
    if-gez v1, :cond_1

    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v1

    .line 303
    :cond_1
    invoke-virtual {p1, v0, v1}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v2

    .line 304
    sget-object v3, Ljava/util/Locale;->ROOT:Ljava/util/Locale;

    invoke-virtual {v2, v3}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object v3

    invoke-interface {p0, v3, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Ljava/lang/String;

    .line 305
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

    .line 306
    :cond_3
    :goto_0
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v2

    if-ne v1, v2, :cond_4

    return-void

    .line 307
    :cond_4
    add-int/lit8 v1, v1, 0x1

    .line 308
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v2

    if-lt v1, v2, :cond_0

    .line 309
    return-void
.end method

.method private static rejectZipLinks(Ljava/io/File;I)V
    .locals 13
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 590
    new-instance v0, Ljava/io/RandomAccessFile;

    const-string v1, "r"

    invoke-direct {v0, p0, v1}, Ljava/io/RandomAccessFile;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 591
    :try_start_0
    invoke-virtual {v0}, Ljava/io/RandomAccessFile;->length()J

    move-result-wide v1

    const-wide/32 v3, 0x10015

    invoke-static {v1, v2, v3, v4}, Ljava/lang/Math;->min(JJ)J

    move-result-wide v1

    long-to-int p0, v1

    new-array v1, p0, [B

    .line 592
    invoke-virtual {v0}, Ljava/io/RandomAccessFile;->length()J

    move-result-wide v2

    int-to-long v4, p0

    sub-long/2addr v2, v4

    invoke-virtual {v0, v2, v3}, Ljava/io/RandomAccessFile;->seek(J)V

    .line 593
    invoke-virtual {v0, v1}, Ljava/io/RandomAccessFile;->readFully([B)V

    .line 594
    invoke-static {v1}, Ljava/nio/ByteBuffer;->wrap([B)Ljava/nio/ByteBuffer;

    move-result-object v1

    sget-object v2, Ljava/nio/ByteOrder;->LITTLE_ENDIAN:Ljava/nio/ByteOrder;

    invoke-virtual {v1, v2}, Ljava/nio/ByteBuffer;->order(Ljava/nio/ByteOrder;)Ljava/nio/ByteBuffer;

    move-result-object v1

    .line 595
    add-int/lit8 v2, p0, -0x16

    :goto_0
    if-ltz v2, :cond_6

    .line 596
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

    .line 597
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

    .line 598
    invoke-virtual {v1, p0}, Ljava/nio/ByteBuffer;->getShort(I)S

    move-result p0

    and-int/2addr p0, v7

    if-ne p0, p1, :cond_6

    .line 599
    add-int/lit8 p0, v2, 0x10

    invoke-virtual {v1, p0}, Ljava/nio/ByteBuffer;->getInt(I)I

    move-result p0

    int-to-long v6, p0

    const-wide v8, 0xffffffffL

    and-long/2addr v6, v8

    .line 600
    add-int/lit8 p0, v2, 0xc

    invoke-virtual {v1, p0}, Ljava/nio/ByteBuffer;->getInt(I)I

    move-result p0

    int-to-long v10, p0

    and-long/2addr v8, v10

    add-long/2addr v8, v6

    .line 601
    invoke-virtual {v0}, Ljava/io/RandomAccessFile;->length()J

    move-result-wide v10
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    sub-long/2addr v10, v4

    int-to-long v1, v2

    add-long/2addr v10, v1

    cmp-long p0, v8, v10

    if-nez p0, :cond_6

    .line 602
    const/4 p0, 0x0

    :goto_1
    if-ge p0, p1, :cond_4

    .line 603
    const-wide/16 v1, 0x2e

    add-long v3, v6, v1

    const-string v5, "ZIP \u76ee\u5f55\u4e0d\u5b8c\u6574\u3002"

    cmp-long v10, v3, v8

    if-gtz v10, :cond_3

    .line 604
    :try_start_1
    invoke-virtual {v0, v6, v7}, Ljava/io/RandomAccessFile;->seek(J)V

    .line 605
    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->intLE(Ljava/io/RandomAccessFile;)J

    move-result-wide v3

    const-wide/32 v10, 0x2014b50    # 1.6619997E-316

    cmp-long v12, v3, v10

    if-nez v12, :cond_2

    .line 606
    const-wide/16 v3, 0x1c

    add-long/2addr v3, v6

    invoke-virtual {v0, v3, v4}, Ljava/io/RandomAccessFile;->seek(J)V

    .line 607
    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->shortLE(Ljava/io/RandomAccessFile;)I

    move-result v3

    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->shortLE(Ljava/io/RandomAccessFile;)I

    move-result v4

    add-int/2addr v3, v4

    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->shortLE(Ljava/io/RandomAccessFile;)I

    move-result v4

    add-int/2addr v3, v4

    .line 608
    const-wide/16 v4, 0x26

    add-long/2addr v4, v6

    invoke-virtual {v0, v4, v5}, Ljava/io/RandomAccessFile;->seek(J)V

    .line 609
    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->intLE(Ljava/io/RandomAccessFile;)J

    move-result-wide v4

    .line 610
    const/16 v10, 0x10

    ushr-long/2addr v4, v10

    const-wide/32 v10, 0xf000

    and-long/2addr v4, v10

    const-wide/32 v10, 0xa000

    cmp-long v12, v4, v10

    if-eqz v12, :cond_1

    .line 611
    int-to-long v3, v3

    add-long/2addr v3, v1

    add-long/2addr v6, v3

    .line 602
    add-int/lit8 p0, p0, 0x1

    goto :goto_1

    .line 610
    :cond_1
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p1, "ZIP \u542b\u4e0d\u5b89\u5168\u7684\u7b26\u53f7\u94fe\u63a5\u3002"

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0

    .line 605
    :cond_2
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-direct {p0, v5}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0

    .line 603
    :cond_3
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-direct {p0, v5}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 613
    :cond_4
    cmp-long p0, v6, v8

    if-nez p0, :cond_6

    .line 616
    invoke-virtual {v0}, Ljava/io/RandomAccessFile;->close()V

    .line 613
    return-void

    .line 595
    :cond_5
    :goto_2
    add-int/lit8 v2, v2, -0x1

    goto/16 :goto_0

    .line 616
    :cond_6
    invoke-virtual {v0}, Ljava/io/RandomAccessFile;->close()V

    .line 617
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p1, "ZIP \u76ee\u5f55\u683c\u5f0f\u65e0\u6548\u3002"

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0

    .line 590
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

    .line 448
    invoke-virtual {p4}, Ljava/io/File;->exists()Z

    move-result v0

    if-eqz v0, :cond_d

    .line 449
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

    .line 450
    :goto_0
    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->requireParent(Ljava/io/File;)V

    .line 451
    invoke-virtual {v0}, Ljava/io/File;->exists()Z

    move-result v1

    if-nez v1, :cond_c

    .line 452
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

    .line 455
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

    .line 456
    :goto_1
    const/4 v2, 0x0

    :goto_2
    invoke-virtual {v1}, Lorg/json/JSONArray;->length()I

    move-result v3

    const-string v4, "/"

    if-ge v2, v3, :cond_2

    .line 457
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

    .line 456
    add-int/lit8 v2, v2, 0x1

    goto :goto_2

    .line 459
    :cond_2
    const/4 v2, 0x1

    if-eqz p7, :cond_4

    .line 460
    invoke-virtual {v1}, Lorg/json/JSONArray;->length()I

    move-result p3

    add-int/2addr p3, v2

    invoke-static {p2, p3}, Ltt/xinjian/cn/ProjectFiles;->requireRoom(Ljava/io/File;I)V

    .line 461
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

    .line 463
    const-wide/32 p5, 0x4000000

    :try_start_0
    invoke-static {p4, p2, p5, p6}, Ltt/xinjian/cn/ProjectFiles;->copy(Ljava/io/File;Ljava/io/File;J)J

    .line 464
    invoke-virtual {p2, v0}, Ljava/io/File;->renameTo(Ljava/io/File;)Z

    move-result p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-eqz p1, :cond_3

    .line 465
    invoke-static {p2}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    .line 466
    return v2

    .line 464
    :cond_3
    :try_start_1
    new-instance p1, Ljava/io/IOException;

    invoke-direct {p1}, Ljava/io/IOException;-><init>()V

    throw p1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 465
    :catchall_0
    move-exception p1

    invoke-static {p2}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    throw p1

    .line 468
    :cond_4
    const-string p2, "entry"

    invoke-virtual {p3, p2}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p7

    .line 469
    invoke-virtual {p4, v0}, Ljava/io/File;->renameTo(Ljava/io/File;)Z

    move-result v1

    if-eqz v1, :cond_a

    .line 471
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

    .line 472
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

    .line 473
    invoke-static {p1, p3}, Ltt/xinjian/cn/ProjectFiles;->save(Ljava/io/File;Lorg/json/JSONObject;)V
    :try_end_2
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_2} :catch_0

    .line 478
    :cond_7
    nop

    .line 479
    invoke-virtual {p6}, Ljava/lang/String;->isEmpty()Z

    move-result p1

    if-eqz p1, :cond_8

    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    .line 480
    :cond_8
    return v2

    .line 475
    :catch_0
    move-exception p1

    .line 476
    invoke-virtual {v0, p4}, Ljava/io/File;->renameTo(Ljava/io/File;)Z

    move-result p2

    if-nez p2, :cond_9

    new-instance p2, Ljava/io/IOException;

    const-string p3, "Rollback failed"

    invoke-direct {p2, p3, p1}, Ljava/io/IOException;-><init>(Ljava/lang/String;Ljava/lang/Throwable;)V

    throw p2

    .line 477
    :cond_9
    throw p1

    .line 469
    :cond_a
    new-instance p1, Ljava/io/IOException;

    invoke-direct {p1}, Ljava/io/IOException;-><init>()V

    throw p1

    .line 453
    :cond_b
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p2, "\u4e0d\u80fd\u79fb\u5230\u81ea\u5df1\u7684\u5b50\u76ee\u5f55\u3002"

    invoke-direct {p1, p2}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1

    .line 451
    :cond_c
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p2, "\u76ee\u6807\u5df2\u6709\u540c\u540d\u6587\u4ef6\u6216\u6587\u4ef6\u5939\u3002"

    invoke-direct {p1, p2}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1

    .line 448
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

    .line 379
    invoke-virtual {p0}, Ljava/io/File;->getParentFile()Ljava/io/File;

    move-result-object p0

    invoke-virtual {p0}, Ljava/io/File;->isDirectory()Z

    move-result p0

    if-eqz p0, :cond_0

    .line 380
    return-void

    .line 379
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

    .line 432
    invoke-static {p0}, Ltt/xinjian/cn/ProjectFiles;->tree(Ljava/io/File;)Lorg/json/JSONArray;

    move-result-object p0

    invoke-virtual {p0}, Lorg/json/JSONArray;->length()I

    move-result p0

    add-int/2addr p0, p1

    const/16 p1, 0x1000

    if-gt p0, p1, :cond_0

    .line 433
    return-void

    .line 432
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

    .line 361
    invoke-static {p1}, Ltt/xinjian/cn/ProjectFiles;->validatePath(Ljava/lang/String;)V

    .line 362
    new-instance v0, Ljava/io/File;

    invoke-direct {v0, p0, p1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 363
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

    .line 366
    return-object v0

    .line 364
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

    .line 770
    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles;->inspectBackup(Ljava/lang/String;)Lorg/json/JSONObject;

    .line 771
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

    .line 68
    move-object/from16 v9, p0

    move-object/from16 v0, p1

    move-object/from16 v1, p2

    move-object/from16 v6, p3

    move-object/from16 v7, p4

    iget-object v2, v9, Ltt/xinjian/cn/ProjectFiles;->root:Ljava/io/File;

    invoke-static {v2}, Ltt/xinjian/cn/ProjectFiles;->directory(Ljava/io/File;)V

    .line 69
    invoke-direct/range {p0 .. p0}, Ltt/xinjian/cn/ProjectFiles;->recoverStaging()V

    .line 70
    invoke-virtual/range {p1 .. p1}, Ljava/lang/String;->hashCode()I

    move-result v2

    const/4 v14, 0x7

    const/4 v15, 0x2

    const/4 v3, 0x0

    const/4 v4, 0x1

    .line 92
    invoke-static {v4}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v16

    .line 70
    const/16 v17, -0x1

    sparse-switch v2, :sswitch_data_0

    :cond_0
    goto/16 :goto_0

    :sswitch_0
    const-string v2, "githubOpenUrl"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_0

    const/4 v2, 0x5

    goto/16 :goto_1

    :sswitch_1
    const-string v2, "importFinish"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_0

    const/16 v2, 0xb

    goto/16 :goto_1

    :sswitch_2
    const-string v2, "importCancel"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_0

    const/16 v2, 0xc

    goto/16 :goto_1

    :sswitch_3
    const-string v2, "importChunk"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_0

    const/16 v2, 0xa

    goto/16 :goto_1

    :sswitch_4
    const-string v2, "importBegin"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_0

    const/16 v2, 0x9

    goto/16 :goto_1

    :sswitch_5
    const-string v2, "gitStart"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_0

    const/4 v2, 0x1

    goto/16 :goto_1

    :sswitch_6
    const-string v2, "githubCancelFlow"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_0

    const/4 v2, 0x4

    goto/16 :goto_1

    :sswitch_7
    const-string v2, "gitAvailable"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_0

    const/4 v2, 0x0

    goto :goto_1

    :sswitch_8
    const-string v2, "gitPoll"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_0

    const/4 v2, 0x2

    goto :goto_1

    :sswitch_9
    const-string v2, "list"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_0

    const/4 v2, 0x6

    goto :goto_1

    :sswitch_a
    const-string v2, "backupInspect"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_0

    const/16 v2, 0xe

    goto :goto_1

    :sswitch_b
    const-string v2, "createTemplate"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_0

    const/16 v2, 0x8

    goto :goto_1

    :sswitch_c
    const-string v2, "backupDelete"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_0

    const/16 v2, 0x10

    goto :goto_1

    :sswitch_d
    const-string v2, "backupList"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_0

    const/16 v2, 0xd

    goto :goto_1

    :sswitch_e
    const-string v2, "backupRestore"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_0

    const/16 v2, 0xf

    goto :goto_1

    :sswitch_f
    const-string v2, "gitCancel"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_0

    const/4 v2, 0x3

    goto :goto_1

    :sswitch_10
    const-string v2, "create"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_0

    const/4 v2, 0x7

    goto :goto_1

    :goto_0
    const/4 v2, -0x1

    :goto_1
    const/4 v5, 0x0

    packed-switch v2, :pswitch_data_0

    .line 98
    iget-object v2, v9, Ltt/xinjian/cn/ProjectFiles;->git:Ltt/xinjian/cn/GitWorkspace;

    invoke-virtual {v2, v1}, Ltt/xinjian/cn/GitWorkspace;->locksProject(Ljava/lang/String;)Z

    move-result v2

    const-string v5, "\u5de5\u7a0b\u6b63\u5728\u6267\u884c Git \u64cd\u4f5c\uff0c\u8bf7\u7a0d\u5019\u3002"

    if-nez v2, :cond_20

    const-string v2, "deleteProject"

    invoke-virtual {v2, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v18

    if-eqz v18, :cond_3

    iget-object v8, v9, Ltt/xinjian/cn/ProjectFiles;->git:Ltt/xinjian/cn/GitWorkspace;

    invoke-virtual {v8, v1}, Ltt/xinjian/cn/GitWorkspace;->busy(Ljava/lang/String;)Z

    move-result v8

    if-nez v8, :cond_20

    goto/16 :goto_2

    .line 96
    :pswitch_0
    invoke-direct {v9, v1}, Ltt/xinjian/cn/ProjectFiles;->deleteBackup(Ljava/lang/String;)Z

    move-result v0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    return-object v0

    .line 95
    :pswitch_1
    invoke-direct {v9, v1, v6}, Ltt/xinjian/cn/ProjectFiles;->restoreBackup(Ljava/lang/String;Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v0

    return-object v0

    .line 94
    :pswitch_2
    invoke-direct {v9, v1}, Ltt/xinjian/cn/ProjectFiles;->inspectBackup(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v0

    return-object v0

    .line 93
    :pswitch_3
    invoke-direct/range {p0 .. p0}, Ltt/xinjian/cn/ProjectFiles;->backupList()Lorg/json/JSONArray;

    move-result-object v0

    return-object v0

    .line 92
    :pswitch_4
    invoke-direct {v9, v1}, Ltt/xinjian/cn/ProjectFiles;->cancel(Ljava/lang/String;)V

    return-object v16

    .line 91
    :pswitch_5
    invoke-direct {v9, v1, v6}, Ltt/xinjian/cn/ProjectFiles;->finish(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    return-object v0

    .line 90
    :pswitch_6
    invoke-direct {v9, v1, v6, v7}, Ltt/xinjian/cn/ProjectFiles;->append(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Z

    move-result v0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    return-object v0

    .line 89
    :pswitch_7
    invoke-direct {v9, v6}, Ltt/xinjian/cn/ProjectFiles;->begin(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    return-object v0

    .line 87
    :pswitch_8
    invoke-virtual/range {p4 .. p4}, Ljava/lang/String;->length()I

    move-result v0

    const/high16 v1, 0x10000

    if-gt v0, v1, :cond_1

    .line 88
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0, v7}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    invoke-direct {v9, v6, v5, v0}, Ltt/xinjian/cn/ProjectFiles;->create(Ljava/lang/String;Ljava/io/File;Lorg/json/JSONObject;)Lorg/json/JSONObject;

    move-result-object v0

    return-object v0

    .line 87
    :cond_1
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u5de5\u7a0b\u6a21\u677f\u8fc7\u5927\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 85
    :pswitch_9
    invoke-direct {v9, v6, v5, v5}, Ltt/xinjian/cn/ProjectFiles;->create(Ljava/lang/String;Ljava/io/File;Lorg/json/JSONObject;)Lorg/json/JSONObject;

    move-result-object v0

    return-object v0

    .line 84
    :pswitch_a
    invoke-direct/range {p0 .. p0}, Ltt/xinjian/cn/ProjectFiles;->list()Lorg/json/JSONArray;

    move-result-object v0

    return-object v0

    .line 82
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

    .line 83
    :catch_0
    move-exception v0

    new-instance v1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-virtual {v0}, Ljava/io/IOException;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v1, v0}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v1

    .line 80
    :pswitch_c
    iget-object v0, v9, Ltt/xinjian/cn/ProjectFiles;->git:Ltt/xinjian/cn/GitWorkspace;

    invoke-virtual {v0, v1}, Ltt/xinjian/cn/GitWorkspace;->cancelDeviceFlow(Ljava/lang/String;)Z

    move-result v0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    return-object v0

    .line 79
    :pswitch_d
    iget-object v0, v9, Ltt/xinjian/cn/ProjectFiles;->git:Ltt/xinjian/cn/GitWorkspace;

    invoke-virtual {v0, v1}, Ltt/xinjian/cn/GitWorkspace;->cancel(Ljava/lang/String;)Z

    move-result v0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    return-object v0

    .line 77
    :pswitch_e
    :try_start_1
    iget-object v0, v9, Ltt/xinjian/cn/ProjectFiles;->git:Ltt/xinjian/cn/GitWorkspace;

    invoke-virtual {v0, v1}, Ltt/xinjian/cn/GitWorkspace;->poll(Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object v0
    :try_end_1
    .catch Ljava/io/IOException; {:try_start_1 .. :try_end_1} :catch_1

    return-object v0

    .line 78
    :catch_1
    move-exception v0

    new-instance v1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-virtual {v0}, Ljava/io/IOException;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v1, v0}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v1

    .line 73
    :pswitch_f
    invoke-virtual/range {p4 .. p4}, Ljava/lang/String;->length()I

    move-result v0

    const v2, 0x8000

    if-gt v0, v2, :cond_2

    .line 74
    :try_start_2
    iget-object v0, v9, Ltt/xinjian/cn/ProjectFiles;->git:Ltt/xinjian/cn/GitWorkspace;

    new-instance v2, Lorg/json/JSONObject;

    invoke-direct {v2, v7}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, v6, v1, v2}, Ltt/xinjian/cn/GitWorkspace;->start(Ljava/lang/String;Ljava/lang/String;Lorg/json/JSONObject;)Ljava/lang/String;

    move-result-object v0
    :try_end_2
    .catch Ljava/io/IOException; {:try_start_2 .. :try_end_2} :catch_2

    return-object v0

    .line 75
    :catch_2
    move-exception v0

    new-instance v1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-virtual {v0}, Ljava/io/IOException;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v1, v0}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v1

    .line 73
    :cond_2
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "Git \u53c2\u6570\u8fc7\u591a\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 71
    :pswitch_10
    invoke-static {}, Ltt/xinjian/cn/GitWorkspace;->available()Z

    move-result v0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    return-object v0

    .line 101
    :cond_3
    :goto_2
    invoke-direct {v9, v1}, Ltt/xinjian/cn/ProjectFiles;->project(Ljava/lang/String;)Ljava/io/File;

    move-result-object v8

    .line 102
    new-instance v10, Ljava/io/File;

    const-string v11, "files"

    invoke-direct {v10, v8, v11}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 103
    invoke-static {v8}, Ltt/xinjian/cn/ProjectFiles;->metadata(Ljava/io/File;)Lorg/json/JSONObject;

    move-result-object v11

    .line 104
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

    .line 105
    :cond_4
    const-string v12, "open"

    invoke-virtual {v12, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v12

    if-eqz v12, :cond_5

    .line 106
    const-string v0, "opened"

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v1

    invoke-virtual {v11, v0, v1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    .line 107
    invoke-static {v8, v11}, Ltt/xinjian/cn/ProjectFiles;->save(Ljava/io/File;Lorg/json/JSONObject;)V

    .line 108
    return-object v11

    .line 110
    :cond_5
    const-string v12, "export"

    invoke-virtual {v12, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v19

    if-nez v19, :cond_1d

    const-string v13, "backupCreate"

    invoke-virtual {v13, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v13

    if-eqz v13, :cond_6

    goto/16 :goto_8

    .line 115
    :cond_6
    const-string v5, "favorite"

    invoke-virtual {v5, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v12

    if-eqz v12, :cond_7

    .line 116
    invoke-static/range {p4 .. p4}, Ljava/lang/Boolean;->parseBoolean(Ljava/lang/String;)Z

    move-result v0

    invoke-virtual {v11, v5, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    .line 117
    invoke-static {v8, v11}, Ltt/xinjian/cn/ProjectFiles;->save(Ljava/io/File;Lorg/json/JSONObject;)V

    .line 118
    return-object v11

    .line 120
    :cond_7
    const-string v5, "renameProject"

    invoke-virtual {v5, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5

    if-eqz v5, :cond_8

    .line 121
    invoke-direct {v9, v6, v1}, Ltt/xinjian/cn/ProjectFiles;->uniqueName(Ljava/lang/String;Ljava/lang/String;)V

    .line 122
    const-string v0, "name"

    invoke-virtual {v11, v0, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 123
    invoke-static {v8, v11}, Ltt/xinjian/cn/ProjectFiles;->save(Ljava/io/File;Lorg/json/JSONObject;)V

    .line 124
    return-object v11

    .line 126
    :cond_8
    invoke-virtual {v2, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_a

    .line 127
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

    .line 128
    invoke-virtual {v8, v0}, Ljava/io/File;->renameTo(Ljava/io/File;)Z

    move-result v1

    if-eqz v1, :cond_9

    .line 129
    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    .line 130
    return-object v16

    .line 128
    :cond_9
    new-instance v0, Ljava/io/IOException;

    invoke-direct {v0}, Ljava/io/IOException;-><init>()V

    throw v0

    .line 132
    :cond_a
    const-string v1, "entry"

    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_b

    invoke-virtual/range {p3 .. p3}, Ljava/lang/String;->isEmpty()Z

    move-result v2

    if-eqz v2, :cond_b

    .line 133
    const-string v0, ""

    invoke-virtual {v11, v1, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 134
    invoke-static {v8, v11}, Ltt/xinjian/cn/ProjectFiles;->save(Ljava/io/File;Lorg/json/JSONObject;)V

    .line 135
    return-object v16

    .line 137
    :cond_b
    invoke-static {v10, v6}, Ltt/xinjian/cn/ProjectFiles;->resolve(Ljava/io/File;Ljava/lang/String;)Ljava/io/File;

    move-result-object v5

    .line 138
    invoke-virtual/range {p1 .. p1}, Ljava/lang/String;->hashCode()I

    move-result v2

    sparse-switch v2, :sswitch_data_1

    :cond_c
    goto/16 :goto_3

    :sswitch_11
    const-string v2, "importAsset"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_c

    const/4 v14, 0x4

    goto/16 :goto_4

    :sswitch_12
    const-string v2, "writeExpected"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_c

    goto/16 :goto_4

    :sswitch_13
    const-string v2, "write"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_c

    const/4 v14, 0x6

    goto :goto_4

    :sswitch_14
    const-string v2, "mkdir"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_c

    const/4 v14, 0x0

    goto :goto_4

    :sswitch_15
    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_c

    const/16 v14, 0x8

    goto :goto_4

    :sswitch_16
    const-string v2, "bytes"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_c

    const/4 v14, 0x3

    goto :goto_4

    :sswitch_17
    const-string v2, "read"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_c

    const/4 v14, 0x2

    goto :goto_4

    :sswitch_18
    const-string v2, "move"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_c

    const/16 v14, 0xa

    goto :goto_4

    :sswitch_19
    const-string v2, "make"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_c

    const/4 v14, 0x1

    goto :goto_4

    :sswitch_1a
    const-string v2, "copy"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_c

    const/16 v14, 0xb

    goto :goto_4

    :sswitch_1b
    const-string v2, "preview"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_c

    const/4 v14, 0x5

    goto :goto_4

    :sswitch_1c
    const-string v2, "delete"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_c

    const/16 v14, 0x9

    goto :goto_4

    :goto_3
    const/4 v14, -0x1

    :goto_4
    const-string v0, "\u540d\u79f0\u5df2\u5b58\u5728\u3002"

    const/high16 v2, 0x800000

    packed-switch v14, :pswitch_data_1

    .line 201
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u672a\u77e5\u5de5\u7a0b\u64cd\u4f5c\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 199
    :pswitch_11
    invoke-virtual/range {p4 .. p4}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-nez v0, :cond_d

    .line 200
    const/4 v0, 0x1

    move-object/from16 v1, p0

    move-object v2, v8

    move-object v3, v10

    move-object v4, v11

    move-object/from16 v6, p3

    move-object/from16 v7, p4

    move v8, v0

    invoke-direct/range {v1 .. v8}, Ltt/xinjian/cn/ProjectFiles;->relocate(Ljava/io/File;Ljava/io/File;Lorg/json/JSONObject;Ljava/io/File;Ljava/lang/String;Ljava/lang/String;Z)Z

    move-result v0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    return-object v0

    .line 199
    :cond_d
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u8bf7\u586b\u5199\u76ee\u6807\u8def\u5f84\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 196
    :pswitch_12
    invoke-virtual/range {p4 .. p4}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-nez v0, :cond_e

    .line 197
    const/4 v0, 0x0

    move-object/from16 v1, p0

    move-object v2, v8

    move-object v3, v10

    move-object v4, v11

    move-object/from16 v6, p3

    move-object/from16 v7, p4

    move v8, v0

    invoke-direct/range {v1 .. v8}, Ltt/xinjian/cn/ProjectFiles;->relocate(Ljava/io/File;Ljava/io/File;Lorg/json/JSONObject;Ljava/io/File;Ljava/lang/String;Ljava/lang/String;Z)Z

    move-result v0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    return-object v0

    .line 196
    :cond_e
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u8bf7\u586b\u5199\u76ee\u6807\u8def\u5f84\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 194
    :pswitch_13
    const-string v7, ""

    const/4 v0, 0x0

    move-object/from16 v1, p0

    move-object v2, v8

    move-object v3, v10

    move-object v4, v11

    move-object/from16 v6, p3

    move v8, v0

    invoke-direct/range {v1 .. v8}, Ltt/xinjian/cn/ProjectFiles;->relocate(Ljava/io/File;Ljava/io/File;Lorg/json/JSONObject;Ljava/io/File;Ljava/lang/String;Ljava/lang/String;Z)Z

    move-result v0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    return-object v0

    .line 189
    :pswitch_14
    invoke-virtual {v5}, Ljava/io/File;->isFile()Z

    move-result v0

    if-eqz v0, :cond_f

    .line 190
    invoke-virtual {v11, v1, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 191
    invoke-static {v8, v11}, Ltt/xinjian/cn/ProjectFiles;->save(Ljava/io/File;Lorg/json/JSONObject;)V

    .line 192
    return-object v16

    .line 189
    :cond_f
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u5165\u53e3\u5fc5\u987b\u662f\u5de5\u7a0b\u4e2d\u7684\u6587\u4ef6\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 181
    :pswitch_15
    invoke-virtual/range {p4 .. p4}, Ljava/lang/String;->length()I

    move-result v0

    const v1, 0x6000400

    if-gt v0, v1, :cond_12

    .line 182
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0, v7}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    .line 183
    const-string v1, "text"

    invoke-virtual {v0, v1}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 184
    invoke-static {v5, v2}, Ltt/xinjian/cn/ProjectFiles;->text(Ljava/io/File;I)Ljava/lang/String;

    move-result-object v2

    .line 185
    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_10

    return-object v16

    .line 186
    :cond_10
    const-string v3, "expected"

    invoke-virtual {v0, v3}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v2, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_11

    .line 187
    invoke-static {v8, v5, v1}, Ltt/xinjian/cn/ProjectFiles;->write(Ljava/io/File;Ljava/io/File;Ljava/lang/String;)Z

    move-result v0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    return-object v0

    .line 186
    :cond_11
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u78c1\u76d8\u6587\u4ef6\u5df2\u53d8\u5316\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 181
    :cond_12
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u4fdd\u5b58\u8bf7\u6c42\u8fc7\u5927\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 179
    :pswitch_16
    invoke-static {v8, v5, v7}, Ltt/xinjian/cn/ProjectFiles;->write(Ljava/io/File;Ljava/io/File;Ljava/lang/String;)Z

    move-result v0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    return-object v0

    .line 171
    :pswitch_17
    invoke-virtual {v5}, Ljava/io/File;->isFile()Z

    move-result v0

    if-eqz v0, :cond_14

    invoke-static/range {p3 .. p3}, Ltt/xinjian/cn/ProjectPreview;->isDocument(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_14

    .line 173
    :try_start_3
    invoke-static {v10}, Ltt/xinjian/cn/ProjectPreview;->freeze(Ljava/io/File;)Ltt/xinjian/cn/ProjectPreview;

    move-result-object v0
    :try_end_3
    .catch Ljava/io/IOException; {:try_start_3 .. :try_end_3} :catch_3

    .line 174
    nop

    .line 175
    invoke-virtual {v0, v6}, Ltt/xinjian/cn/ProjectPreview;->contains(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_13

    .line 176
    iget-object v1, v9, Ltt/xinjian/cn/ProjectFiles;->activity:Landroid/app/Activity;

    new-instance v2, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda4;

    invoke-direct {v2, v9, v0, v6}, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda4;-><init>(Ltt/xinjian/cn/ProjectFiles;Ltt/xinjian/cn/ProjectPreview;Ljava/lang/String;)V

    invoke-virtual {v1, v2}, Landroid/app/Activity;->runOnUiThread(Ljava/lang/Runnable;)V

    .line 177
    return-object v16

    .line 175
    :cond_13
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u9884\u89c8\u5165\u53e3\u4e0d\u5728\u53ef\u8bbf\u95ee\u7684\u9759\u6001\u8d44\u6e90\u4e2d\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 174
    :catch_3
    move-exception v0

    move-object v1, v0

    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-virtual {v1}, Ljava/io/IOException;->getMessage()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 171
    :cond_14
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u8bf7\u9009\u62e9\u5de5\u7a0b\u4e2d\u7684 HTML \u6587\u4ef6\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 159
    :pswitch_18
    invoke-static {v5}, Ltt/xinjian/cn/ProjectFiles;->requireParent(Ljava/io/File;)V

    .line 160
    invoke-static {v10, v4}, Ltt/xinjian/cn/ProjectFiles;->requireRoom(Ljava/io/File;I)V

    .line 161
    invoke-virtual/range {p4 .. p4}, Ljava/lang/String;->length()I

    move-result v0

    const v1, 0x55555a

    if-gt v0, v1, :cond_17

    .line 162
    invoke-static {v7, v3}, Landroid/util/Base64;->decode(Ljava/lang/String;I)[B

    move-result-object v0

    .line 163
    array-length v1, v0

    const/high16 v2, 0x400000

    if-gt v1, v2, :cond_16

    invoke-virtual {v5}, Ljava/io/File;->exists()Z

    move-result v1

    if-nez v1, :cond_16

    .line 164
    const-string v1, ".import-"

    const-string v2, ".tmp"

    invoke-static {v1, v2, v8}, Ljava/io/File;->createTempFile(Ljava/lang/String;Ljava/lang/String;Ljava/io/File;)Ljava/io/File;

    move-result-object v1

    .line 166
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

    .line 167
    invoke-virtual {v1, v5}, Ljava/io/File;->renameTo(Ljava/io/File;)Z

    move-result v0
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_2

    if-eqz v0, :cond_15

    .line 168
    invoke-virtual {v1}, Ljava/io/File;->delete()Z

    .line 169
    return-object v16

    .line 167
    :cond_15
    :try_start_7
    new-instance v0, Ljava/io/IOException;

    invoke-direct {v0}, Ljava/io/IOException;-><init>()V

    throw v0
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_2

    .line 166
    :catchall_0
    move-exception v0

    move-object v3, v0

    :try_start_8
    invoke-virtual {v2}, Ljava/io/FileOutputStream;->close()V
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_1

    goto :goto_5

    :catchall_1
    move-exception v0

    move-object v2, v0

    :try_start_9
    invoke-virtual {v3, v2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_5
    throw v3
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_2

    .line 168
    :catchall_2
    move-exception v0

    invoke-virtual {v1}, Ljava/io/File;->delete()Z

    throw v0

    .line 163
    :cond_16
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u6587\u4ef6\u8fc7\u5927\u6216\u76ee\u6807\u5df2\u5b58\u5728\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 161
    :cond_17
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u5bfc\u5165\u6587\u4ef6\u6700\u591a 4 MiB\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 153
    :pswitch_19
    invoke-virtual {v5}, Ljava/io/File;->isFile()Z

    move-result v0

    if-eqz v0, :cond_18

    invoke-virtual {v5}, Ljava/io/File;->length()J

    move-result-wide v0

    const-wide/32 v2, 0x800000

    cmp-long v4, v0, v2

    if-gtz v4, :cond_18

    .line 154
    new-instance v1, Ljava/io/FileInputStream;

    invoke-direct {v1, v5}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V

    :try_start_a
    new-instance v4, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v4}, Ljava/io/ByteArrayOutputStream;-><init>()V
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_5

    .line 155
    :try_start_b
    invoke-static {v1, v4, v2, v3}, Ltt/xinjian/cn/ProjectFiles;->transfer(Ljava/io/InputStream;Ljava/io/OutputStream;J)J

    .line 156
    invoke-virtual {v4}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object v0

    invoke-static {v0, v15}, Landroid/util/Base64;->encodeToString([BI)Ljava/lang/String;

    move-result-object v0
    :try_end_b
    .catchall {:try_start_b .. :try_end_b} :catchall_3

    .line 157
    :try_start_c
    invoke-virtual {v4}, Ljava/io/ByteArrayOutputStream;->close()V
    :try_end_c
    .catchall {:try_start_c .. :try_end_c} :catchall_5

    invoke-virtual {v1}, Ljava/io/FileInputStream;->close()V

    .line 156
    return-object v0

    .line 154
    :catchall_3
    move-exception v0

    move-object v2, v0

    :try_start_d
    invoke-virtual {v4}, Ljava/io/ByteArrayOutputStream;->close()V
    :try_end_d
    .catchall {:try_start_d .. :try_end_d} :catchall_4

    goto :goto_6

    :catchall_4
    move-exception v0

    move-object v3, v0

    :try_start_e
    invoke-virtual {v2, v3}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_6
    throw v2
    :try_end_e
    .catchall {:try_start_e .. :try_end_e} :catchall_5

    :catchall_5
    move-exception v0

    move-object v2, v0

    :try_start_f
    invoke-virtual {v1}, Ljava/io/FileInputStream;->close()V
    :try_end_f
    .catchall {:try_start_f .. :try_end_f} :catchall_6

    goto :goto_7

    :catchall_6
    move-exception v0

    move-object v1, v0

    invoke-virtual {v2, v1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_7
    throw v2

    .line 153
    :cond_18
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u8fd0\u884c\u5feb\u7167\u5355\u4e2a\u6587\u4ef6\u6700\u5927\u4e3a 8 MiB\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 149
    :pswitch_1a
    invoke-static {v5, v2}, Ltt/xinjian/cn/ProjectFiles;->text(Ljava/io/File;I)Ljava/lang/String;

    move-result-object v0

    .line 150
    invoke-virtual {v0, v3}, Ljava/lang/String;->indexOf(I)I

    move-result v1

    if-gez v1, :cond_19

    .line 151
    return-object v0

    .line 150
    :cond_19
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u8fd9\u4e2a\u6587\u4ef6\u542b\u6709\u4e8c\u8fdb\u5236\u5185\u5bb9\uff0c\u53ef\u4ee5\u968f\u5de5\u7a0b\u539f\u6837\u5bfc\u51fa\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 144
    :pswitch_1b
    invoke-static {v5}, Ltt/xinjian/cn/ProjectFiles;->requireParent(Ljava/io/File;)V

    .line 145
    invoke-static {v10, v4}, Ltt/xinjian/cn/ProjectFiles;->requireRoom(Ljava/io/File;I)V

    .line 146
    invoke-virtual {v5}, Ljava/io/File;->createNewFile()Z

    move-result v1

    if-eqz v1, :cond_1a

    .line 147
    return-object v16

    .line 146
    :cond_1a
    new-instance v1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-direct {v1, v0}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v1

    .line 140
    :pswitch_1c
    invoke-static {v5}, Ltt/xinjian/cn/ProjectFiles;->requireParent(Ljava/io/File;)V

    .line 141
    invoke-static {v10, v4}, Ltt/xinjian/cn/ProjectFiles;->requireRoom(Ljava/io/File;I)V

    .line 142
    invoke-virtual {v5}, Ljava/io/File;->mkdir()Z

    move-result v1

    if-nez v1, :cond_1b

    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->fail(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_1c

    :cond_1b
    const/4 v3, 0x1

    :cond_1c
    invoke-static {v3}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    return-object v0

    .line 111
    :cond_1d
    :goto_8
    iget-object v2, v9, Ltt/xinjian/cn/ProjectFiles;->git:Ltt/xinjian/cn/GitWorkspace;

    invoke-virtual {v2, v1}, Ltt/xinjian/cn/GitWorkspace;->busy(Ljava/lang/String;)Z

    move-result v1

    if-nez v1, :cond_1f

    .line 112
    const-string v1, "history"

    invoke-virtual {v1, v6}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    .line 113
    invoke-virtual {v12, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_1e

    invoke-direct {v9, v10, v11, v1}, Ltt/xinjian/cn/ProjectFiles;->export(Ljava/io/File;Lorg/json/JSONObject;Z)Z

    move-result v0

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    goto :goto_9

    :cond_1e
    invoke-direct {v9, v10, v11, v1}, Ltt/xinjian/cn/ProjectFiles;->createBackup(Ljava/io/File;Lorg/json/JSONObject;Z)Lorg/json/JSONObject;

    move-result-object v0

    :goto_9
    return-object v0

    .line 111
    :cond_1f
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-direct {v0, v5}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 99
    :cond_20
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-direct {v0, v5}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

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
        :pswitch_1c
        :pswitch_1b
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
    .end packed-switch
.end method

.method private static save(Ljava/io/File;Lorg/json/JSONObject;)V
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 417
    new-instance v0, Landroid/util/AtomicFile;

    new-instance v1, Ljava/io/File;

    const-string v2, "info.json"

    invoke-direct {v1, p0, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-direct {v0, v1}, Landroid/util/AtomicFile;-><init>(Ljava/io/File;)V

    .line 418
    invoke-virtual {v0}, Landroid/util/AtomicFile;->startWrite()Ljava/io/FileOutputStream;

    move-result-object p0

    .line 420
    :try_start_0
    invoke-virtual {p1}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p1

    sget-object v1, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {p1, v1}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p1

    invoke-virtual {p0, p1}, Ljava/io/FileOutputStream;->write([B)V

    .line 421
    invoke-virtual {v0, p0}, Landroid/util/AtomicFile;->finishWrite(Ljava/io/FileOutputStream;)V
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_0

    .line 422
    nop

    .line 423
    return-void

    .line 422
    :catch_0
    move-exception p1

    invoke-virtual {v0, p0}, Landroid/util/AtomicFile;->failWrite(Ljava/io/FileOutputStream;)V

    throw p1
.end method

.method static secretPath(Ljava/lang/String;)Z
    .locals 5

    .line 621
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

    .line 622
    const-string v4, "(?:\\.local|\\.ssh|\\.aws|\\.git-credentials|\\.netrc|\\.npmrc|\\.pypirc|id_rsa|id_ed25519|.*\\.(?:jks|keystore|p12|pfx|pem|key))"

    invoke-virtual {v3, v4}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v4

    if-nez v4, :cond_1

    .line 623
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

    .line 621
    :cond_0
    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    .line 623
    :cond_1
    :goto_1
    const/4 p0, 0x1

    return p0

    .line 625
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

    .line 279
    const-string v0, "files"

    invoke-virtual {p1, v0}, Lorg/json/JSONObject;->getJSONArray(Ljava/lang/String;)Lorg/json/JSONArray;

    move-result-object v0

    .line 280
    invoke-virtual {v0}, Lorg/json/JSONArray;->length()I

    move-result v1

    const/16 v2, 0x20

    if-gt v1, v2, :cond_4

    .line 281
    new-instance v1, Ljava/util/HashMap;

    invoke-direct {v1}, Ljava/util/HashMap;-><init>()V

    .line 282
    const/4 v2, 0x0

    :goto_0
    invoke-virtual {v0}, Lorg/json/JSONArray;->length()I

    move-result v3

    if-ge v2, v3, :cond_1

    .line 283
    invoke-virtual {v0, v2}, Lorg/json/JSONArray;->getJSONObject(I)Lorg/json/JSONObject;

    move-result-object v3

    .line 284
    const-string v4, "path"

    invoke-virtual {v3, v4}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    .line 285
    invoke-static {p0, v4}, Ltt/xinjian/cn/ProjectFiles;->resolve(Ljava/io/File;Ljava/lang/String;)Ljava/io/File;

    move-result-object v5

    .line 286
    invoke-static {v1, v4}, Ltt/xinjian/cn/ProjectFiles;->rejectCaseConflict(Ljava/util/Map;Ljava/lang/String;)V

    .line 287
    invoke-virtual {v5}, Ljava/io/File;->getParentFile()Ljava/io/File;

    move-result-object v4

    invoke-static {v4}, Ltt/xinjian/cn/ProjectFiles;->directory(Ljava/io/File;)V

    .line 288
    invoke-virtual {v5}, Ljava/io/File;->exists()Z

    move-result v4

    if-nez v4, :cond_0

    .line 289
    new-instance v4, Ljava/io/FileOutputStream;

    invoke-direct {v4, v5}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V

    .line 290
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

    .line 291
    invoke-virtual {v4}, Ljava/io/FileOutputStream;->close()V

    .line 282
    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    .line 289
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

    .line 288
    :cond_0
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p1, "\u6a21\u677f\u542b\u91cd\u590d\u6587\u4ef6\u3002"

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0

    .line 293
    :cond_1
    const-string v0, "entry"

    invoke-virtual {p1, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 294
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

    .line 295
    :cond_3
    :goto_2
    return-object p1

    .line 280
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

    .line 715
    const-string v0, "SHA-256"

    invoke-static {v0}, Ljava/security/MessageDigest;->getInstance(Ljava/lang/String;)Ljava/security/MessageDigest;

    move-result-object v0

    .line 716
    new-instance v1, Ljava/io/FileInputStream;

    invoke-direct {v1, p0}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V

    .line 717
    const/16 p0, 0x2000

    :try_start_0
    new-array p0, p0, [B

    .line 718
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

    .line 719
    :cond_0
    invoke-virtual {v1}, Ljava/io/InputStream;->close()V

    .line 720
    invoke-virtual {v0}, Ljava/security/MessageDigest;->digest()[B

    move-result-object p0

    const/4 v0, 0x2

    invoke-static {p0, v0}, Landroid/util/Base64;->encodeToString([BI)Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 716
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

    .line 581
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

    .line 396
    invoke-virtual {p0}, Ljava/io/File;->isFile()Z

    move-result v0

    if-eqz v0, :cond_0

    .line 397
    new-instance v0, Ljava/io/FileInputStream;

    invoke-direct {v0, p0}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V

    :try_start_0
    new-instance p0, Ljava/io/ByteArrayOutputStream;

    invoke-direct {p0}, Ljava/io/ByteArrayOutputStream;-><init>()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    .line 398
    int-to-long v1, p1

    :try_start_1
    invoke-static {v0, p0, v1, v2}, Ltt/xinjian/cn/ProjectFiles;->transfer(Ljava/io/InputStream;Ljava/io/OutputStream;J)J
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 400
    :try_start_2
    sget-object p1, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {p1}, Ljava/nio/charset/Charset;->newDecoder()Ljava/nio/charset/CharsetDecoder;

    move-result-object p1

    sget-object v1, Ljava/nio/charset/CodingErrorAction;->REPORT:Ljava/nio/charset/CodingErrorAction;

    invoke-virtual {p1, v1}, Ljava/nio/charset/CharsetDecoder;->onMalformedInput(Ljava/nio/charset/CodingErrorAction;)Ljava/nio/charset/CharsetDecoder;

    move-result-object p1

    sget-object v1, Ljava/nio/charset/CodingErrorAction;->REPORT:Ljava/nio/charset/CodingErrorAction;

    .line 401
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

    .line 405
    :try_start_3
    invoke-virtual {p0}, Ljava/io/ByteArrayOutputStream;->close()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_2

    invoke-virtual {v0}, Ljava/io/FileInputStream;->close()V

    .line 400
    return-object p1

    .line 402
    :catch_0
    move-exception p1

    .line 403
    :try_start_4
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "\u8fd9\u4e2a\u6587\u4ef6\u4e0d\u662f UTF-8 \u6587\u672c\uff0c\u53ef\u4ee5\u968f\u5de5\u7a0b\u539f\u6837\u5bfc\u51fa\u3002"

    invoke-direct {p1, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_0

    .line 397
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

    .line 396
    :cond_0
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p1, "\u6587\u4ef6\u4e0d\u5b58\u5728\u3002"

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method private tokenMatches(Ljava/lang/String;)Z
    .locals 1

    .line 533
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

    .line 829
    const/16 v0, 0x2000

    new-array v0, v0, [B

    .line 830
    const-wide/16 v1, 0x0

    .line 831
    :goto_0
    invoke-virtual {p0, v0}, Ljava/io/InputStream;->read([B)I

    move-result v3

    const/4 v4, -0x1

    if-eq v3, v4, :cond_1

    .line 832
    int-to-long v4, v3

    add-long/2addr v1, v4

    .line 833
    cmp-long v4, v1, p2

    if-gtz v4, :cond_0

    .line 834
    const/4 v4, 0x0

    invoke-virtual {p1, v0, v4, v3}, Ljava/io/OutputStream;->write([BII)V

    goto :goto_0

    .line 833
    :cond_0
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p1, "\u6587\u4ef6\u6216\u89e3\u538b\u540e\u7684\u5185\u5bb9\u8d85\u8fc7\u5927\u5c0f\u9650\u5236\u3002"

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0

    .line 836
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

    .line 426
    new-instance v0, Lorg/json/JSONArray;

    invoke-direct {v0}, Lorg/json/JSONArray;-><init>()V

    .line 427
    const-string v1, ""

    invoke-static {p0, v1, v0}, Ltt/xinjian/cn/ProjectFiles;->collect(Ljava/io/File;Ljava/lang/String;Lorg/json/JSONArray;)V

    .line 428
    return-object v0
.end method

.method private uniqueName(Ljava/lang/String;Ljava/lang/String;)V
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 242
    invoke-static {p1}, Ltt/xinjian/cn/ProjectFiles;->component(Ljava/lang/String;)V

    .line 243
    invoke-direct {p0}, Ltt/xinjian/cn/ProjectFiles;->list()Lorg/json/JSONArray;

    move-result-object v0

    .line 244
    const/4 v1, 0x0

    :goto_0
    invoke-virtual {v0}, Lorg/json/JSONArray;->length()I

    move-result v2

    if-ge v1, v2, :cond_2

    .line 245
    invoke-virtual {v0, v1}, Lorg/json/JSONArray;->getJSONObject(I)Lorg/json/JSONObject;

    move-result-object v2

    .line 246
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

    .line 247
    :cond_0
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p2, "\u5df2\u6709\u540c\u540d\u5de5\u7a0b\uff0c\u8bf7\u6362\u4e00\u4e2a\u5de5\u7a0b\u540d\u79f0\u3002"

    invoke-direct {p1, p2}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1

    .line 244
    :cond_1
    :goto_1
    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    .line 250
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

    .line 539
    move-object/from16 v0, p0

    move-object/from16 v1, p1

    .line 540
    nop

    .line 541
    new-instance v2, Lorg/json/JSONObject;

    invoke-direct {v2}, Lorg/json/JSONObject;-><init>()V

    .line 542
    new-instance v3, Ljava/util/HashSet;

    invoke-direct {v3}, Ljava/util/HashSet;-><init>()V

    .line 543
    new-instance v4, Ljava/util/HashMap;

    invoke-direct {v4}, Ljava/util/HashMap;-><init>()V

    .line 545
    new-instance v5, Ljava/util/zip/ZipFile;

    invoke-direct {v5, v0}, Ljava/util/zip/ZipFile;-><init>(Ljava/io/File;)V

    :try_start_0
    invoke-virtual {v5}, Ljava/util/zip/ZipFile;->size()I

    move-result v6
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_6

    invoke-virtual {v5}, Ljava/util/zip/ZipFile;->close()V

    .line 546
    const-string v5, "ZIP \u5185\u6709\u8fc7\u591a\u6587\u4ef6\u3002"

    const/16 v7, 0x1002

    if-gt v6, v7, :cond_b

    .line 547
    invoke-static {v0, v6}, Ltt/xinjian/cn/ProjectFiles;->rejectZipLinks(Ljava/io/File;I)V

    .line 548
    new-instance v8, Ljava/util/zip/ZipInputStream;

    new-instance v9, Ljava/io/BufferedInputStream;

    new-instance v10, Ljava/io/FileInputStream;

    invoke-direct {v10, v0}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V

    invoke-direct {v9, v10}, Ljava/io/BufferedInputStream;-><init>(Ljava/io/InputStream;)V

    invoke-direct {v8, v9}, Ljava/util/zip/ZipInputStream;-><init>(Ljava/io/InputStream;)V

    const/4 v0, 0x0

    const/4 v11, 0x0

    const-wide/16 v12, 0x0

    .line 549
    :goto_0
    :try_start_1
    invoke-virtual {v8}, Ljava/util/zip/ZipInputStream;->getNextEntry()Ljava/util/zip/ZipEntry;

    move-result-object v14

    if-eqz v14, :cond_7

    .line 550
    invoke-virtual {v14}, Ljava/util/zip/ZipEntry;->getName()Ljava/lang/String;

    move-result-object v15

    .line 551
    const-string v9, "/"

    invoke-virtual {v15, v9}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v9

    if-eqz v9, :cond_0

    invoke-virtual {v15}, Ljava/lang/String;->length()I

    move-result v9

    add-int/lit8 v9, v9, -0x1

    invoke-virtual {v15, v0, v9}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v15

    .line 552
    :cond_0
    add-int/lit8 v11, v11, 0x1

    if-gt v11, v7, :cond_6

    .line 553
    invoke-virtual {v3, v15}, Ljava/util/HashSet;->add(Ljava/lang/Object;)Z

    move-result v9

    if-eqz v9, :cond_5

    .line 554
    invoke-static {v4, v15}, Ltt/xinjian/cn/ProjectFiles;->rejectCaseConflict(Ljava/util/Map;Ljava/lang/String;)V

    .line 555
    const-string v9, ".xinjian-project.json"

    invoke-virtual {v15, v9}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v9

    if-eqz v9, :cond_1

    invoke-virtual {v14}, Ljava/util/zip/ZipEntry;->isDirectory()Z

    move-result v9

    if-nez v9, :cond_1

    .line 556
    new-instance v2, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v2}, Ljava/io/ByteArrayOutputStream;-><init>()V

    .line 557
    const-wide/16 v9, 0x4000

    invoke-static {v8, v2, v9, v10}, Ltt/xinjian/cn/ProjectFiles;->transfer(Ljava/io/InputStream;Ljava/io/OutputStream;J)J

    .line 558
    new-instance v9, Lorg/json/JSONObject;

    new-instance v10, Ljava/lang/String;

    invoke-virtual {v2}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object v2

    sget-object v14, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-direct {v10, v2, v14}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V

    invoke-direct {v9, v10}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    .line 559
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

    .line 560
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

    .line 559
    :cond_2
    move-object/from16 v10, p2

    .line 562
    invoke-static {v1, v15}, Ltt/xinjian/cn/ProjectFiles;->resolve(Ljava/io/File;Ljava/lang/String;)Ljava/io/File;

    move-result-object v9

    .line 563
    invoke-virtual {v14}, Ljava/util/zip/ZipEntry;->isDirectory()Z

    move-result v14

    if-eqz v14, :cond_3

    invoke-static {v9}, Ltt/xinjian/cn/ProjectFiles;->directory(Ljava/io/File;)V

    new-instance v9, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v9}, Ljava/io/ByteArrayOutputStream;-><init>()V

    const-wide/16 v14, 0x0

    invoke-static {v8, v9, v14, v15}, Ltt/xinjian/cn/ProjectFiles;->transfer(Ljava/io/InputStream;Ljava/io/OutputStream;J)J

    goto :goto_2

    .line 565
    :cond_3
    const-wide/16 v14, 0x0

    invoke-virtual {v9}, Ljava/io/File;->getParentFile()Ljava/io/File;

    move-result-object v16

    invoke-static/range {v16 .. v16}, Ltt/xinjian/cn/ProjectFiles;->directory(Ljava/io/File;)V

    .line 566
    invoke-virtual {v9}, Ljava/io/File;->exists()Z

    move-result v16

    if-nez v16, :cond_4

    .line 567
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

    .line 570
    :goto_2
    invoke-virtual {v8}, Ljava/util/zip/ZipInputStream;->closeEntry()V
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_4

    .line 571
    const/16 v7, 0x1002

    goto/16 :goto_0

    .line 567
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

    .line 566
    :cond_4
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "ZIP \u5185\u6587\u4ef6\u4e0e\u76ee\u5f55\u91cd\u540d\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 553
    :cond_5
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "ZIP \u5185\u542b\u91cd\u590d\u8def\u5f84\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 552
    :cond_6
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-direct {v0, v5}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_4

    .line 572
    :cond_7
    move-object/from16 v10, p2

    invoke-virtual {v8}, Ljava/util/zip/ZipInputStream;->close()V

    .line 573
    if-ne v6, v11, :cond_a

    .line 574
    invoke-static/range {p1 .. p1}, Ltt/xinjian/cn/ProjectFiles;->tree(Ljava/io/File;)Lorg/json/JSONArray;

    .line 575
    const-string v0, "history"

    invoke-virtual {v2, v0}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result v0

    invoke-virtual/range {p2 .. p2}, Ljava/io/File;->isFile()Z

    move-result v3

    if-ne v0, v3, :cond_9

    .line 576
    const-string v0, "entry"

    invoke-virtual {v2, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    .line 577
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

    .line 575
    :cond_9
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "ZIP \u7684 Git \u5386\u53f2\u4e0e\u76ee\u5f55\u6e05\u5355\u4e0d\u7b26\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 573
    :cond_a
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v1, "ZIP \u6587\u4ef6\u4e0d\u5b8c\u6574\u3002"

    invoke-direct {v0, v1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 548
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

    .line 546
    :cond_b
    new-instance v0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    invoke-direct {v0, v5}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw v0

    .line 545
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

    .line 370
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

    .line 373
    const-string v0, "/"

    const/4 v1, -0x1

    invoke-virtual {p0, v0, v1}, Ljava/lang/String;->split(Ljava/lang/String;I)[Ljava/lang/String;

    move-result-object p0

    .line 374
    array-length v0, p0

    const/16 v1, 0x20

    if-gt v0, v1, :cond_1

    .line 375
    array-length v0, p0

    const/4 v1, 0x0

    :goto_0
    if-ge v1, v0, :cond_0

    aget-object v2, p0, v1

    invoke-static {v2}, Ltt/xinjian/cn/ProjectFiles;->component(Ljava/lang/String;)V

    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    .line 376
    :cond_0
    return-void

    .line 374
    :cond_1
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v0, "\u76ee\u5f55\u5c42\u7ea7\u8d85\u8fc7\u9650\u5236\u3002"

    invoke-direct {p0, v0}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0

    .line 371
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

    .line 230
    invoke-virtual {p1}, Ljava/io/File;->isFile()Z

    move-result v0

    if-eqz v0, :cond_2

    .line 231
    sget-object v0, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {p2, v0}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p2

    .line 232
    array-length v0, p2

    const/high16 v1, 0x800000

    if-gt v0, v1, :cond_1

    .line 233
    const-string v0, ".write-"

    const-string v1, ".tmp"

    invoke-static {v0, v1, p0}, Ljava/io/File;->createTempFile(Ljava/lang/String;Ljava/lang/String;Ljava/io/File;)Ljava/io/File;

    move-result-object p0

    .line 235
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

    .line 236
    invoke-virtual {p0, p1}, Ljava/io/File;->renameTo(Ljava/io/File;)Z

    move-result p1
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    if-eqz p1, :cond_0

    .line 237
    invoke-virtual {p0}, Ljava/io/File;->delete()Z

    .line 238
    const/4 p0, 0x1

    return p0

    .line 236
    :cond_0
    :try_start_3
    new-instance p1, Ljava/io/IOException;

    invoke-direct {p1}, Ljava/io/IOException;-><init>()V

    throw p1
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_2

    .line 235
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

    .line 237
    :catchall_2
    move-exception p1

    invoke-virtual {p0}, Ljava/io/File;->delete()Z

    throw p1

    .line 232
    :cond_1
    new-instance p0, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string p1, "\u53ef\u7f16\u8f91\u6587\u672c\u6700\u5927\u4e3a 8 MiB\u3002"

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p0

    .line 230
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

    .line 319
    new-instance v0, Ljava/io/File;

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles;->project(Ljava/lang/String;)Ljava/io/File;

    move-result-object p1

    const-string v1, "files"

    invoke-direct {v0, p1, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 320
    invoke-virtual {v0}, Ljava/io/File;->isDirectory()Z

    move-result p1

    if-eqz p1, :cond_0

    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->direct(Ljava/io/File;)Z

    move-result p1

    if-eqz p1, :cond_0

    .line 321
    invoke-virtual {v0}, Ljava/io/File;->getCanonicalFile()Ljava/io/File;

    move-result-object p1

    return-object p1

    .line 320
    :cond_0
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v0, "\u5de5\u7a0b\u76ee\u5f55\u65e0\u6548\u3002"

    invoke-direct {p1, v0}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method synthetic lambda$export$3$tt-xinjian-cn-ProjectFiles(Ljava/lang/String;)V
    .locals 2

    .line 790
    new-instance v0, Landroid/content/Intent;

    const-string v1, "android.intent.action.CREATE_DOCUMENT"

    invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V

    const-string v1, "android.intent.category.OPENABLE"

    invoke-virtual {v0, v1}, Landroid/content/Intent;->addCategory(Ljava/lang/String;)Landroid/content/Intent;

    move-result-object v0

    .line 791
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

    .line 792
    const/16 v0, 0x43a

    :try_start_0
    iget-object v1, p0, Ltt/xinjian/cn/ProjectFiles;->activity:Landroid/app/Activity;

    invoke-virtual {v1, p1, v0}, Landroid/app/Activity;->startActivityForResult(Landroid/content/Intent;I)V
    :try_end_0
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_0

    .line 793
    goto :goto_0

    :catch_0
    move-exception p1

    const/4 p1, -0x1

    const/4 v1, 0x0

    invoke-virtual {p0, v0, p1, v1}, Ltt/xinjian/cn/ProjectFiles;->result(IILandroid/content/Intent;)Z

    .line 794
    :goto_0
    return-void
.end method

.method synthetic lambda$notifyExport$5$tt-xinjian-cn-ProjectFiles(Ljava/lang/String;)V
    .locals 3

    .line 824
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

    .line 825
    :cond_0
    return-void
.end method

.method synthetic lambda$result$4$tt-xinjian-cn-ProjectFiles(Ljava/io/File;Landroid/net/Uri;)V
    .locals 4

    .line 812
    const-string v0, "error"

    .line 813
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

    .line 814
    if-eqz p2, :cond_1

    const-wide/32 v2, 0x2000000

    :try_start_2
    invoke-static {v1, p2, v2, v3}, Ltt/xinjian/cn/ProjectFiles;->transfer(Ljava/io/InputStream;Ljava/io/OutputStream;J)J

    const-string v2, "saved"
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    goto :goto_1

    .line 813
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

    .line 814
    :cond_1
    move-object v2, v0

    .line 815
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

    .line 816
    invoke-virtual {p1}, Ljava/io/File;->delete()Z

    move-object v0, v2

    goto :goto_3

    .line 813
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

    .line 816
    :catchall_4
    move-exception p2

    invoke-virtual {p1}, Ljava/io/File;->delete()Z

    throw p2

    .line 815
    :catch_0
    move-exception p2

    .line 816
    invoke-virtual {p1}, Ljava/io/File;->delete()Z

    .line 817
    :goto_3
    invoke-direct {p0, v0}, Ltt/xinjian/cn/ProjectFiles;->notifyExport(Ljava/lang/String;)V

    .line 818
    return-void
.end method

.method synthetic lambda$run$0$tt-xinjian-cn-ProjectFiles(Ltt/xinjian/cn/ProjectPreview;Ljava/lang/String;)V
    .locals 1

    .line 176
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

    .line 332
    :try_start_0
    const-string v0, ""

    invoke-direct {p0, p2, v0}, Ltt/xinjian/cn/ProjectFiles;->uniqueName(Ljava/lang/String;Ljava/lang/String;)V

    .line 333
    invoke-static {}, Ljava/util/UUID;->randomUUID()Ljava/util/UUID;

    move-result-object v0

    invoke-virtual {v0}, Ljava/util/UUID;->toString()Ljava/lang/String;

    move-result-object v0

    .line 334
    new-instance v1, Ljava/io/File;

    const-string v2, "files"

    invoke-direct {v1, p1, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 335
    const-string v2, ""

    .line 336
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

    .line 337
    new-instance v5, Ljava/io/File;

    invoke-direct {v5, v1, v4}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v5}, Ljava/io/File;->isFile()Z

    move-result v5

    if-eqz v5, :cond_0

    move-object v2, v4

    goto :goto_1

    .line 338
    :cond_0
    goto :goto_0

    .line 339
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

    .line 340
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v2

    invoke-virtual {p2, v1, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object p2

    .line 341
    invoke-static {p1, p2}, Ltt/xinjian/cn/ProjectFiles;->save(Ljava/io/File;Lorg/json/JSONObject;)V

    .line 342
    new-instance v1, Ljava/io/File;

    iget-object v2, p0, Ltt/xinjian/cn/ProjectFiles;->root:Ljava/io/File;

    invoke-direct {v1, v2, v0}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {p1, v1}, Ljava/io/File;->renameTo(Ljava/io/File;)Z

    move-result p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-eqz p1, :cond_2

    .line 343
    monitor-exit p0

    return-object p2

    .line 342
    :cond_2
    :try_start_1
    new-instance p1, Ljava/io/IOException;

    const-string p2, "\u65e0\u6cd5\u4fdd\u5b58\u514b\u9686\u7684\u5de5\u7a0b\u3002"

    invoke-direct {p1, p2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 331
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

    .line 61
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

    .line 60
    :catchall_0
    move-exception p1

    goto :goto_1

    .line 62
    :catch_0
    move-exception p1

    .line 63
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

    .line 60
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

    .line 801
    const/16 v0, 0x43a

    if-eq p1, v0, :cond_0

    monitor-exit p0

    const/4 p1, 0x0

    return p1

    .line 802
    :cond_0
    :try_start_0
    iget-object p1, p0, Ltt/xinjian/cn/ProjectFiles;->exportZip:Ljava/io/File;

    .line 803
    const/4 v0, 0x0

    iput-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->exportZip:Ljava/io/File;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 804
    const/4 v0, 0x1

    if-nez p1, :cond_1

    monitor-exit p0

    return v0

    .line 805
    :cond_1
    const/4 v1, -0x1

    if-ne p2, v1, :cond_3

    if-eqz p3, :cond_3

    :try_start_1
    invoke-virtual {p3}, Landroid/content/Intent;->getData()Landroid/net/Uri;

    move-result-object v1

    if-nez v1, :cond_2

    goto :goto_0

    .line 810
    :cond_2
    invoke-virtual {p3}, Landroid/content/Intent;->getData()Landroid/net/Uri;

    move-result-object p2

    .line 811
    new-instance p3, Ljava/lang/Thread;

    new-instance v1, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda5;

    invoke-direct {v1, p0, p1, p2}, Ltt/xinjian/cn/ProjectFiles$$ExternalSyntheticLambda5;-><init>(Ltt/xinjian/cn/ProjectFiles;Ljava/io/File;Landroid/net/Uri;)V

    const-string p1, "xj-project-export"

    invoke-direct {p3, v1, p1}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;Ljava/lang/String;)V

    .line 818
    invoke-virtual {p3}, Ljava/lang/Thread;->start()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 819
    monitor-exit p0

    return v0

    .line 806
    :cond_3
    :goto_0
    :try_start_2
    invoke-virtual {p1}, Ljava/io/File;->delete()Z

    .line 807
    if-nez p2, :cond_4

    const-string p1, "cancel"

    goto :goto_1

    :cond_4
    const-string p1, "error"

    :goto_1
    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectFiles;->notifyExport(Ljava/lang/String;)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    .line 808
    monitor-exit p0

    return v0

    .line 800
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

    .line 325
    const-string v0, ""

    invoke-direct {p0, p1, v0}, Ltt/xinjian/cn/ProjectFiles;->uniqueName(Ljava/lang/String;Ljava/lang/String;)V

    .line 326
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

    .line 327
    invoke-virtual {p1}, Ljava/io/File;->mkdir()Z

    move-result v0

    if-eqz v0, :cond_0

    .line 328
    new-instance v0, Ljava/io/File;

    invoke-virtual {p1}, Ljava/io/File;->getCanonicalFile()Ljava/io/File;

    move-result-object p1

    const-string v1, "files"

    invoke-direct {v0, p1, v1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    return-object v0

    .line 327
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

    .line 527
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

    .line 528
    iget-object p1, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;

    .line 529
    const/4 v0, 0x0

    iput-object v0, p0, Ltt/xinjian/cn/ProjectFiles;->importZip:Ljava/io/File;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 530
    monitor-exit p0

    return-object p1

    .line 527
    :cond_0
    :try_start_1
    new-instance p1, Ltt/xinjian/cn/ProjectFiles$ProjectError;

    const-string v0, "Git Bundle \u672a\u5b8c\u6574\u8bfb\u53d6\u3002"

    invoke-direct {p1, v0}, Ltt/xinjian/cn/ProjectFiles$ProjectError;-><init>(Ljava/lang/String;)V

    throw p1

    .line 526
    :catchall_0
    move-exception p1

    monitor-exit p0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw p1
.end method
