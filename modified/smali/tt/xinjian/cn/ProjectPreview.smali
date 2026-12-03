.class final Ltt/xinjian/cn/ProjectPreview;
.super Ljava/lang/Object;
.source "ProjectPreview.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Ltt/xinjian/cn/ProjectPreview$Asset;
    }
.end annotation


# static fields
.field private static final LIMIT:I = 0x1000000

.field private static final POLICY:Ljava/lang/String; = "default-src \'none\'; script-src \'self\' \'unsafe-inline\'; style-src \'self\' \'unsafe-inline\'; img-src \'self\' data: blob:; font-src \'self\' data:; media-src \'self\' blob:; connect-src \'self\'; frame-src \'none\'; worker-src \'none\'; frame-ancestors \'none\'; form-action \'none\'; base-uri \'none\'; object-src \'none\'"

.field private static final TRACE_TAG:Ljava/lang/String; = "XinJianPreview"

.field private static final UTF8:Ljava/lang/String; = "UTF-8"


# instance fields
.field private final assets:Ljava/util/Map;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ltt/xinjian/cn/ProjectPreview$Asset;",
            ">;"
        }
    .end annotation
.end field

.field private final consoleTrace:Ljava/util/concurrent/atomic/AtomicInteger;

.field private final host:Ljava/lang/String;

.field private final resourceTrace:Ljava/util/concurrent/atomic/AtomicInteger;

.field private total:I


# direct methods
.method constructor <init>()V
    .locals 2

    .line 29
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 37
    new-instance v0, Ljava/util/HashMap;

    invoke-direct {v0}, Ljava/util/HashMap;-><init>()V

    iput-object v0, p0, Ltt/xinjian/cn/ProjectPreview;->assets:Ljava/util/Map;

    .line 38
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "preview-"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-static {}, Ljava/util/UUID;->randomUUID()Ljava/util/UUID;

    move-result-object v1

    invoke-virtual {v1}, Ljava/util/UUID;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, ".xinjian.invalid"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    iput-object v0, p0, Ltt/xinjian/cn/ProjectPreview;->host:Ljava/lang/String;

    .line 39
    new-instance v0, Ljava/util/concurrent/atomic/AtomicInteger;

    const/16 v1, 0x60

    invoke-direct {v0, v1}, Ljava/util/concurrent/atomic/AtomicInteger;-><init>(I)V

    iput-object v0, p0, Ltt/xinjian/cn/ProjectPreview;->resourceTrace:Ljava/util/concurrent/atomic/AtomicInteger;

    .line 40
    new-instance v0, Ljava/util/concurrent/atomic/AtomicInteger;

    const/16 v1, 0x20

    invoke-direct {v0, v1}, Ljava/util/concurrent/atomic/AtomicInteger;-><init>(I)V

    iput-object v0, p0, Ltt/xinjian/cn/ProjectPreview;->consoleTrace:Ljava/util/concurrent/atomic/AtomicInteger;

    return-void
.end method

.method static synthetic access$000(Ltt/xinjian/cn/ProjectPreview;)Ljava/util/concurrent/atomic/AtomicInteger;
    .locals 0

    .line 29
    iget-object p0, p0, Ltt/xinjian/cn/ProjectPreview;->consoleTrace:Ljava/util/concurrent/atomic/AtomicInteger;

    return-object p0
.end method

.method static synthetic access$100(Ltt/xinjian/cn/ProjectPreview;)Ljava/lang/String;
    .locals 0

    .line 29
    iget-object p0, p0, Ltt/xinjian/cn/ProjectPreview;->host:Ljava/lang/String;

    return-object p0
.end method

.method static synthetic access$200(Ltt/xinjian/cn/ProjectPreview;Landroid/net/Uri;)Ljava/lang/String;
    .locals 0

    .line 29
    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectPreview;->tracePath(Landroid/net/Uri;)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method static synthetic access$300(Ljava/lang/String;)Ljava/lang/String;
    .locals 0

    .line 29
    invoke-static {p0}, Ltt/xinjian/cn/ProjectPreview;->shortLine(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method static synthetic access$400(Ltt/xinjian/cn/ProjectPreview;Landroid/net/Uri;)Z
    .locals 0

    .line 29
    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectPreview;->local(Landroid/net/Uri;)Z

    move-result p0

    return p0
.end method

.method static synthetic access$500(Ltt/xinjian/cn/ProjectPreview;Landroid/net/Uri;Ljava/lang/String;)Landroid/webkit/WebResourceResponse;
    .locals 0

    .line 29
    invoke-direct {p0, p1, p2}, Ltt/xinjian/cn/ProjectPreview;->intercept(Landroid/net/Uri;Ljava/lang/String;)Landroid/webkit/WebResourceResponse;

    move-result-object p0

    return-object p0
.end method

.method static freeze(Ljava/io/File;)Ltt/xinjian/cn/ProjectPreview;
    .locals 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 52
    new-instance v0, Ltt/xinjian/cn/ProjectPreview;

    invoke-direct {v0}, Ltt/xinjian/cn/ProjectPreview;-><init>()V

    .line 53
    const-string v1, ""

    invoke-direct {v0, p0, p0, v1}, Ltt/xinjian/cn/ProjectPreview;->read(Ljava/io/File;Ljava/io/File;Ljava/lang/String;)V

    .line 54
    return-object v0
.end method

.method private intercept(Landroid/net/Uri;Ljava/lang/String;)Landroid/webkit/WebResourceResponse;
    .locals 13

    .line 153
    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectPreview;->local(Landroid/net/Uri;)Z

    move-result v0

    const/4 v1, 0x0

    if-eqz v0, :cond_0

    invoke-virtual {p1}, Landroid/net/Uri;->getPath()Ljava/lang/String;

    move-result-object v0

    goto :goto_0

    :cond_0
    move-object v0, v1

    .line 154
    :goto_0
    const-string v2, "GET"

    invoke-virtual {v2, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    const/4 v3, 0x0

    if-eqz v2, :cond_1

    if-eqz v0, :cond_1

    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v2

    const/4 v4, 0x1

    if-le v2, v4, :cond_1

    invoke-virtual {v0, v3}, Ljava/lang/String;->charAt(I)C

    move-result v2

    const/16 v5, 0x2f

    if-ne v2, v5, :cond_1

    .line 155
    iget-object v2, p0, Ltt/xinjian/cn/ProjectPreview;->assets:Ljava/util/Map;

    invoke-virtual {v0, v4}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v0

    invoke-interface {v2, v0}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ltt/xinjian/cn/ProjectPreview$Asset;

    goto :goto_1

    :cond_1
    move-object v0, v1

    .line 156
    :goto_1
    if-nez v0, :cond_2

    const-string v2, "text/plain"

    goto :goto_2

    :cond_2
    iget-object v2, v0, Ltt/xinjian/cn/ProjectPreview$Asset;->type:Ljava/lang/String;

    .line 157
    :goto_2
    const-string v4, "text/"

    invoke-virtual {v2, v4}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v4

    const-string v5, "UTF-8"

    if-nez v4, :cond_4

    const-string v4, "application/json"

    invoke-virtual {v4, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v4

    if-nez v4, :cond_4

    const-string v4, "image/svg+xml"

    invoke-virtual {v4, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v4

    if-eqz v4, :cond_3

    goto :goto_3

    .line 158
    :cond_3
    move-object v8, v1

    goto :goto_4

    :cond_4
    :goto_3
    move-object v8, v5

    .line 159
    :goto_4
    const/16 v4, 0xc8

    if-nez v0, :cond_5

    const/16 v6, 0x194

    const/16 v9, 0x194

    goto :goto_5

    :cond_5
    const/16 v9, 0xc8

    .line 160
    :goto_5
    if-nez v0, :cond_6

    new-array v0, v3, [B

    goto :goto_6

    :cond_6
    iget-object v0, v0, Ltt/xinjian/cn/ProjectPreview$Asset;->bytes:[B

    .line 161
    :goto_6
    new-instance v11, Ljava/util/HashMap;

    invoke-direct {v11}, Ljava/util/HashMap;-><init>()V

    .line 162
    const-string v3, "Content-Security-Policy"

    const-string v6, "default-src \'none\'; script-src \'self\' \'unsafe-inline\'; style-src \'self\' \'unsafe-inline\'; img-src \'self\' data: blob:; font-src \'self\' data:; media-src \'self\' blob:; connect-src \'self\'; frame-src \'none\'; worker-src \'none\'; frame-ancestors \'none\'; form-action \'none\'; base-uri \'none\'; object-src \'none\'"

    invoke-interface {v11, v3, v6}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 163
    const-string v3, "X-Content-Type-Options"

    const-string v6, "nosniff"

    invoke-interface {v11, v3, v6}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 164
    const-string v3, "Cache-Control"

    const-string v6, "no-store"

    invoke-interface {v11, v3, v6}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 165
    nop

    .line 166
    nop

    .line 167
    const-string v3, "text/javascript"

    invoke-virtual {v3, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_7

    .line 170
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, "; charset="

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    .line 171
    const-string v3, "Content-Type"

    invoke-interface {v11, v3, v2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 172
    move-object v7, v1

    goto :goto_7

    .line 167
    :cond_7
    move-object v7, v2

    .line 174
    :goto_7
    const/4 v1, 0x3

    const-string v3, "XinJianPreview"

    invoke-static {v3, v1}, Landroid/util/Log;->isLoggable(Ljava/lang/String;I)Z

    move-result v1

    if-eqz v1, :cond_8

    iget-object v1, p0, Ltt/xinjian/cn/ProjectPreview;->resourceTrace:Ljava/util/concurrent/atomic/AtomicInteger;

    invoke-virtual {v1}, Ljava/util/concurrent/atomic/AtomicInteger;->getAndDecrement()I

    move-result v1

    if-lez v1, :cond_8

    .line 175
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    iget-object v5, p0, Ltt/xinjian/cn/ProjectPreview;->host:Ljava/lang/String;

    invoke-virtual {v1, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v5, " "

    invoke-virtual {v1, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectPreview;->tracePath(Landroid/net/Uri;)Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1, v9}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, " bytes="

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    array-length p2, v0

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {v3, p1}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    .line 177
    :cond_8
    new-instance p1, Landroid/webkit/WebResourceResponse;

    if-ne v9, v4, :cond_9

    const-string p2, "OK"

    goto :goto_8

    :cond_9
    const-string p2, "Not Found"

    :goto_8
    move-object v10, p2

    new-instance v12, Ljava/io/ByteArrayInputStream;

    invoke-direct {v12, v0}, Ljava/io/ByteArrayInputStream;-><init>([B)V

    move-object v6, p1

    invoke-direct/range {v6 .. v12}, Landroid/webkit/WebResourceResponse;-><init>(Ljava/lang/String;Ljava/lang/String;ILjava/lang/String;Ljava/util/Map;Ljava/io/InputStream;)V

    return-object p1
.end method

.method static isDocument(Ljava/lang/String;)Z
    .locals 1

    .line 49
    const-string v0, "text/html"

    invoke-static {p0}, Ltt/xinjian/cn/ProjectPreview;->type(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    return p0
.end method

.method static synthetic lambda$show$0(Landroid/webkit/WebView;Landroid/content/DialogInterface;)V
    .locals 0

    .line 126
    invoke-virtual {p0}, Landroid/webkit/WebView;->stopLoading()V

    invoke-virtual {p0}, Landroid/webkit/WebView;->destroy()V

    return-void
.end method

.method private local(Landroid/net/Uri;)Z
    .locals 2

    .line 140
    const-string v0, "https"

    invoke-virtual {p1}, Landroid/net/Uri;->getScheme()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    iget-object v0, p0, Ltt/xinjian/cn/ProjectPreview;->host:Ljava/lang/String;

    invoke-virtual {p1}, Landroid/net/Uri;->getAuthority()Ljava/lang/String;

    move-result-object p1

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

.method private read(Ljava/io/File;Ljava/io/File;Ljava/lang/String;)V
    .locals 12
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 58
    invoke-virtual {p2}, Ljava/io/File;->listFiles()[Ljava/io/File;

    move-result-object p2

    .line 59
    if-eqz p2, :cond_9

    .line 60
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {p1}, Ljava/io/File;->getCanonicalPath()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    sget-object v1, Ljava/io/File;->separator:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 61
    array-length v1, p2

    const/4 v2, 0x0

    const/4 v3, 0x0

    :goto_0
    if-ge v3, v1, :cond_8

    aget-object v4, p2, v3

    .line 62
    invoke-virtual {v4}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object v5

    .line 63
    const-string v6, "."

    invoke-virtual {v5, v6}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v6

    if-nez v6, :cond_7

    invoke-virtual {v4}, Ljava/io/File;->getCanonicalPath()Ljava/lang/String;

    move-result-object v6

    new-instance v7, Ljava/lang/StringBuilder;

    invoke-direct {v7}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v7, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v7, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v7, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v7}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v7

    invoke-virtual {v6, v7}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v6

    if-nez v6, :cond_0

    goto/16 :goto_4

    .line 64
    :cond_0
    new-instance v6, Ljava/lang/StringBuilder;

    invoke-direct {v6}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v6, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    .line 65
    invoke-virtual {v4}, Ljava/io/File;->isDirectory()Z

    move-result v7

    if-eqz v7, :cond_1

    .line 66
    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    const/16 v6, 0x2f

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(C)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    invoke-direct {p0, p1, v4, v5}, Ltt/xinjian/cn/ProjectPreview;->read(Ljava/io/File;Ljava/io/File;Ljava/lang/String;)V

    .line 67
    goto/16 :goto_4

    .line 69
    :cond_1
    invoke-static {v5}, Ltt/xinjian/cn/ProjectPreview;->type(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    .line 70
    if-eqz v5, :cond_7

    invoke-virtual {v4}, Ljava/io/File;->isFile()Z

    move-result v7

    if-nez v7, :cond_2

    goto/16 :goto_4

    .line 71
    :cond_2
    iget-object v7, p0, Ltt/xinjian/cn/ProjectPreview;->assets:Ljava/util/Map;

    invoke-interface {v7}, Ljava/util/Map;->size()I

    move-result v7

    const/16 v8, 0x200

    if-ge v7, v8, :cond_6

    invoke-virtual {v4}, Ljava/io/File;->length()J

    move-result-wide v7

    iget v9, p0, Ltt/xinjian/cn/ProjectPreview;->total:I

    int-to-long v9, v9

    add-long/2addr v7, v9

    const-wide/32 v9, 0x1000000

    cmp-long v11, v7, v9

    if-gtz v11, :cond_6

    .line 72
    new-instance v7, Ljava/io/FileInputStream;

    invoke-direct {v7, v4}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V

    :try_start_0
    new-instance v4, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v4}, Ljava/io/ByteArrayOutputStream;-><init>()V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    .line 73
    const/16 v8, 0x4000

    :try_start_1
    new-array v8, v8, [B

    .line 75
    :goto_1
    invoke-virtual {v7, v8}, Ljava/io/FileInputStream;->read([B)I

    move-result v9

    if-ltz v9, :cond_5

    .line 76
    if-nez v9, :cond_3

    goto :goto_1

    .line 77
    :cond_3
    iget v10, p0, Ltt/xinjian/cn/ProjectPreview;->total:I

    add-int/2addr v10, v9

    iput v10, p0, Ltt/xinjian/cn/ProjectPreview;->total:I

    .line 78
    iget v10, p0, Ltt/xinjian/cn/ProjectPreview;->total:I

    const/high16 v11, 0x1000000

    if-gt v10, v11, :cond_4

    .line 79
    invoke-virtual {v4, v8, v2, v9}, Ljava/io/ByteArrayOutputStream;->write([BII)V

    goto :goto_1

    .line 78
    :cond_4
    new-instance p1, Ljava/io/IOException;

    const-string p2, "\u9884\u89c8\u8d44\u6e90\u8d85\u8fc7 16 MiB"

    invoke-direct {p1, p2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 81
    :cond_5
    iget-object v8, p0, Ltt/xinjian/cn/ProjectPreview;->assets:Ljava/util/Map;

    new-instance v9, Ltt/xinjian/cn/ProjectPreview$Asset;

    invoke-virtual {v4}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object v10

    invoke-direct {v9, v5, v10}, Ltt/xinjian/cn/ProjectPreview$Asset;-><init>(Ljava/lang/String;[B)V

    invoke-interface {v8, v6, v9}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 82
    :try_start_2
    invoke-virtual {v4}, Ljava/io/ByteArrayOutputStream;->close()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    invoke-virtual {v7}, Ljava/io/FileInputStream;->close()V

    goto :goto_4

    .line 72
    :catchall_0
    move-exception p1

    :try_start_3
    invoke-virtual {v4}, Ljava/io/ByteArrayOutputStream;->close()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_1

    goto :goto_2

    :catchall_1
    move-exception p2

    :try_start_4
    invoke-virtual {p1, p2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_2
    throw p1
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_2

    :catchall_2
    move-exception p1

    :try_start_5
    invoke-virtual {v7}, Ljava/io/FileInputStream;->close()V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_3

    goto :goto_3

    :catchall_3
    move-exception p2

    invoke-virtual {p1, p2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_3
    throw p1

    .line 71
    :cond_6
    new-instance p1, Ljava/io/IOException;

    const-string p2, "\u9884\u89c8\u8d44\u6e90\u8d85\u8fc7 16 MiB \u6216 512 \u9879"

    invoke-direct {p1, p2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 61
    :cond_7
    :goto_4
    add-int/lit8 v3, v3, 0x1

    goto/16 :goto_0

    .line 84
    :cond_8
    return-void

    .line 59
    :cond_9
    new-instance p1, Ljava/io/IOException;

    const-string p2, "\u65e0\u6cd5\u8bfb\u53d6\u9884\u89c8\u76ee\u5f55"

    invoke-direct {p1, p2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private static shortLine(Ljava/lang/String;)Ljava/lang/String;
    .locals 2

    .line 148
    if-nez p0, :cond_0

    const-string p0, ""

    return-object p0

    .line 149
    :cond_0
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v0

    const/16 v1, 0x1e0

    invoke-static {v0, v1}, Ljava/lang/Math;->min(II)I

    move-result v0

    const/4 v1, 0x0

    invoke-virtual {p0, v1, v0}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object p0

    const/16 v0, 0xa

    const/16 v1, 0x20

    invoke-virtual {p0, v0, v1}, Ljava/lang/String;->replace(CC)Ljava/lang/String;

    move-result-object p0

    const/16 v0, 0xd

    invoke-virtual {p0, v0, v1}, Ljava/lang/String;->replace(CC)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private tracePath(Landroid/net/Uri;)Ljava/lang/String;
    .locals 1

    .line 144
    invoke-direct {p0, p1}, Ltt/xinjian/cn/ProjectPreview;->local(Landroid/net/Uri;)Z

    move-result v0

    if-eqz v0, :cond_0

    invoke-virtual {p1}, Landroid/net/Uri;->getPath()Ljava/lang/String;

    move-result-object p1

    invoke-static {p1}, Ltt/xinjian/cn/ProjectPreview;->shortLine(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    goto :goto_0

    :cond_0
    const-string p1, "(outside preview)"

    :goto_0
    return-object p1
.end method

.method private static type(Ljava/lang/String;)Ljava/lang/String;
    .locals 3

    .line 182
    const/16 v0, 0x2e

    invoke-virtual {p0, v0}, Ljava/lang/String;->lastIndexOf(I)I

    move-result v0

    .line 183
    const/4 v1, 0x0

    if-gez v0, :cond_0

    return-object v1

    .line 184
    :cond_0
    const/4 v2, 0x1

    add-int/2addr v0, v2

    invoke-virtual {p0, v0}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object p0

    sget-object v0, Ljava/util/Locale;->ROOT:Ljava/util/Locale;

    invoke-virtual {p0, v0}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/String;->hashCode()I

    move-result v0

    sparse-switch v0, :sswitch_data_0

    :cond_1
    goto/16 :goto_0

    :sswitch_0
    const-string v0, "woff2"

    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_1

    const/16 v2, 0xf

    goto/16 :goto_1

    :sswitch_1
    const-string v0, "woff"

    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_1

    const/16 v2, 0xe

    goto/16 :goto_1

    :sswitch_2
    const-string v0, "webp"

    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_1

    const/16 v2, 0xb

    goto/16 :goto_1

    :sswitch_3
    const-string v0, "json"

    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_1

    const/4 v2, 0x5

    goto/16 :goto_1

    :sswitch_4
    const-string v0, "jpeg"

    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_1

    const/16 v2, 0x9

    goto/16 :goto_1

    :sswitch_5
    const-string v0, "html"

    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_1

    const/4 v2, 0x0

    goto/16 :goto_1

    :sswitch_6
    const-string v0, "txt"

    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_1

    const/4 v2, 0x6

    goto/16 :goto_1

    :sswitch_7
    const-string v0, "ttf"

    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_1

    const/16 v2, 0x10

    goto/16 :goto_1

    :sswitch_8
    const-string v0, "svg"

    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_1

    const/16 v2, 0xc

    goto/16 :goto_1

    :sswitch_9
    const-string v0, "png"

    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_1

    const/4 v2, 0x7

    goto :goto_1

    :sswitch_a
    const-string v0, "mp4"

    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_1

    const/16 v2, 0x12

    goto :goto_1

    :sswitch_b
    const-string v0, "mp3"

    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_1

    const/16 v2, 0x11

    goto :goto_1

    :sswitch_c
    const-string v0, "mjs"

    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_1

    const/4 v2, 0x3

    goto :goto_1

    :sswitch_d
    const-string v0, "jpg"

    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_1

    const/16 v2, 0x8

    goto :goto_1

    :sswitch_e
    const-string v0, "ico"

    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_1

    const/16 v2, 0xd

    goto :goto_1

    :sswitch_f
    const-string v0, "htm"

    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_1

    goto :goto_1

    :sswitch_10
    const-string v0, "gif"

    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_1

    const/16 v2, 0xa

    goto :goto_1

    :sswitch_11
    const-string v0, "css"

    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_1

    const/4 v2, 0x4

    goto :goto_1

    :sswitch_12
    const-string v0, "js"

    invoke-virtual {p0, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_1

    const/4 v2, 0x2

    goto :goto_1

    :goto_0
    const/4 v2, -0x1

    :goto_1
    packed-switch v2, :pswitch_data_0

    .line 201
    return-object v1

    .line 200
    :pswitch_0
    const-string p0, "video/mp4"

    return-object p0

    .line 199
    :pswitch_1
    const-string p0, "audio/mpeg"

    return-object p0

    .line 198
    :pswitch_2
    const-string p0, "font/ttf"

    return-object p0

    .line 197
    :pswitch_3
    const-string p0, "font/woff2"

    return-object p0

    .line 196
    :pswitch_4
    const-string p0, "font/woff"

    return-object p0

    .line 195
    :pswitch_5
    const-string p0, "image/x-icon"

    return-object p0

    .line 194
    :pswitch_6
    const-string p0, "image/svg+xml"

    return-object p0

    .line 193
    :pswitch_7
    const-string p0, "image/webp"

    return-object p0

    .line 192
    :pswitch_8
    const-string p0, "image/gif"

    return-object p0

    .line 191
    :pswitch_9
    const-string p0, "image/jpeg"

    return-object p0

    .line 190
    :pswitch_a
    const-string p0, "image/png"

    return-object p0

    .line 189
    :pswitch_b
    const-string p0, "text/plain"

    return-object p0

    .line 188
    :pswitch_c
    const-string p0, "application/json"

    return-object p0

    .line 187
    :pswitch_d
    const-string p0, "text/css"

    return-object p0

    .line 186
    :pswitch_e
    const-string p0, "text/javascript"

    return-object p0

    .line 185
    :pswitch_f
    const-string p0, "text/html"

    return-object p0

    nop

    :sswitch_data_0
    .sparse-switch
        0xd49 -> :sswitch_12
        0x18203 -> :sswitch_11
        0x18fc4 -> :sswitch_10
        0x194e1 -> :sswitch_f
        0x19695 -> :sswitch_e
        0x19be1 -> :sswitch_d
        0x1a676 -> :sswitch_c
        0x1a6f0 -> :sswitch_b
        0x1a6f1 -> :sswitch_a
        0x1b229 -> :sswitch_9
        0x1be64 -> :sswitch_8
        0x1c1e6 -> :sswitch_7
        0x1c270 -> :sswitch_6
        0x3107ab -> :sswitch_5
        0x31e068 -> :sswitch_4
        0x31ece8 -> :sswitch_3
        0x379f9c -> :sswitch_2
        0x37c598 -> :sswitch_1
        0x6c0ed9a -> :sswitch_0
    .end sparse-switch

    :pswitch_data_0
    .packed-switch 0x0
        :pswitch_f
        :pswitch_f
        :pswitch_e
        :pswitch_e
        :pswitch_d
        :pswitch_c
        :pswitch_b
        :pswitch_a
        :pswitch_9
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


# virtual methods
.method contains(Ljava/lang/String;)Z
    .locals 1

    .line 86
    iget-object v0, p0, Ltt/xinjian/cn/ProjectPreview;->assets:Ljava/util/Map;

    invoke-interface {v0, p1}, Ljava/util/Map;->containsKey(Ljava/lang/Object;)Z

    move-result p1

    return p1
.end method

.method show(Landroid/app/Activity;Ljava/lang/String;)V
    .locals 8

    .line 89
    const-string v0, "XinJianPreview"

    invoke-virtual {p1}, Landroid/app/Activity;->isFinishing()Z

    move-result v1

    if-nez v1, :cond_3

    invoke-virtual {p0, p2}, Ltt/xinjian/cn/ProjectPreview;->contains(Ljava/lang/String;)Z

    move-result v1

    if-nez v1, :cond_0

    goto/16 :goto_2

    .line 91
    :cond_0
    const/4 v1, 0x0

    :try_start_0
    new-instance v2, Landroid/app/Dialog;

    const v3, 0x1030241

    invoke-direct {v2, p1, v3}, Landroid/app/Dialog;-><init>(Landroid/content/Context;I)V

    .line 92
    new-instance v3, Landroid/webkit/WebView;

    invoke-direct {v3, p1}, Landroid/webkit/WebView;-><init>(Landroid/content/Context;)V

    .line 93
    const/4 v4, -0x1

    invoke-virtual {v3, v4}, Landroid/webkit/WebView;->setBackgroundColor(I)V

    .line 94
    invoke-virtual {v3}, Landroid/webkit/WebView;->getSettings()Landroid/webkit/WebSettings;

    move-result-object v4

    .line 95
    const/4 v5, 0x1

    invoke-virtual {v4, v5}, Landroid/webkit/WebSettings;->setJavaScriptEnabled(Z)V

    .line 96
    invoke-virtual {v4, v1}, Landroid/webkit/WebSettings;->setDomStorageEnabled(Z)V

    .line 97
    invoke-virtual {v4, v1}, Landroid/webkit/WebSettings;->setAllowFileAccess(Z)V

    .line 98
    invoke-virtual {v4, v1}, Landroid/webkit/WebSettings;->setAllowContentAccess(Z)V

    .line 99
    invoke-virtual {v4, v1}, Landroid/webkit/WebSettings;->setJavaScriptCanOpenWindowsAutomatically(Z)V

    .line 100
    invoke-virtual {v4, v1}, Landroid/webkit/WebSettings;->setSupportMultipleWindows(Z)V

    .line 101
    invoke-virtual {v4, v5}, Landroid/webkit/WebSettings;->setMixedContentMode(I)V

    .line 102
    invoke-virtual {v4, v5}, Landroid/webkit/WebSettings;->setBlockNetworkLoads(Z)V

    .line 103
    new-instance v4, Ltt/xinjian/cn/ProjectPreview$1;

    invoke-direct {v4, p0}, Ltt/xinjian/cn/ProjectPreview$1;-><init>(Ltt/xinjian/cn/ProjectPreview;)V

    invoke-virtual {v3, v4}, Landroid/webkit/WebView;->setWebChromeClient(Landroid/webkit/WebChromeClient;)V

    .line 115
    new-instance v4, Ltt/xinjian/cn/ProjectPreview$2;

    invoke-direct {v4, p0}, Ltt/xinjian/cn/ProjectPreview$2;-><init>(Ltt/xinjian/cn/ProjectPreview;)V

    invoke-virtual {v3, v4}, Landroid/webkit/WebView;->setWebViewClient(Landroid/webkit/WebViewClient;)V

    .line 125
    invoke-virtual {v2, v3}, Landroid/app/Dialog;->setContentView(Landroid/view/View;)V

    .line 126
    new-instance v4, Ltt/xinjian/cn/ProjectPreview$$ExternalSyntheticLambda0;

    invoke-direct {v4, v3}, Ltt/xinjian/cn/ProjectPreview$$ExternalSyntheticLambda0;-><init>(Landroid/webkit/WebView;)V

    invoke-virtual {v2, v4}, Landroid/app/Dialog;->setOnDismissListener(Landroid/content/DialogInterface$OnDismissListener;)V

    .line 127
    invoke-virtual {v2}, Landroid/app/Dialog;->show()V

    .line 128
    new-instance v2, Landroid/net/Uri$Builder;

    invoke-direct {v2}, Landroid/net/Uri$Builder;-><init>()V

    const-string v4, "https"

    invoke-virtual {v2, v4}, Landroid/net/Uri$Builder;->scheme(Ljava/lang/String;)Landroid/net/Uri$Builder;

    move-result-object v2

    iget-object v4, p0, Ltt/xinjian/cn/ProjectPreview;->host:Ljava/lang/String;

    invoke-virtual {v2, v4}, Landroid/net/Uri$Builder;->authority(Ljava/lang/String;)Landroid/net/Uri$Builder;

    move-result-object v2

    .line 129
    const-string v4, "/"

    invoke-virtual {p2, v4}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v4

    array-length v5, v4

    const/4 v6, 0x0

    :goto_0
    if-ge v6, v5, :cond_1

    aget-object v7, v4, v6

    invoke-virtual {v2, v7}, Landroid/net/Uri$Builder;->appendPath(Ljava/lang/String;)Landroid/net/Uri$Builder;

    add-int/lit8 v6, v6, 0x1

    goto :goto_0

    .line 130
    :cond_1
    const/4 v4, 0x3

    invoke-static {v0, v4}, Landroid/util/Log;->isLoggable(Ljava/lang/String;I)Z

    move-result v4

    if-eqz v4, :cond_2

    .line 131
    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    iget-object v5, p0, Ltt/xinjian/cn/ProjectPreview;->host:Ljava/lang/String;

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    const-string v5, " snapshot "

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-static {p2}, Ltt/xinjian/cn/ProjectPreview;->shortLine(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {v4, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    const-string v4, " assets="

    invoke-virtual {p2, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    iget-object v4, p0, Ltt/xinjian/cn/ProjectPreview;->assets:Ljava/util/Map;

    invoke-interface {v4}, Ljava/util/Map;->size()I

    move-result v4

    invoke-virtual {p2, v4}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p2

    const-string v4, " bytes="

    invoke-virtual {p2, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    iget v4, p0, Ltt/xinjian/cn/ProjectPreview;->total:I

    invoke-virtual {p2, v4}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-static {v0, p2}, Landroid/util/Log;->d(Ljava/lang/String;Ljava/lang/String;)I

    .line 133
    :cond_2
    invoke-virtual {v2}, Landroid/net/Uri$Builder;->build()Landroid/net/Uri;

    move-result-object p2

    invoke-virtual {p2}, Landroid/net/Uri;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-virtual {v3, p2}, Landroid/webkit/WebView;->loadUrl(Ljava/lang/String;)V
    :try_end_0
    .catch Ljava/lang/RuntimeException; {:try_start_0 .. :try_end_0} :catch_0

    .line 136
    goto :goto_1

    .line 134
    :catch_0
    move-exception p2

    .line 135
    const-string p2, "\u65e0\u6cd5\u6253\u5f00\u5de5\u7a0b\u9884\u89c8"

    invoke-static {p1, p2, v1}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object p1

    invoke-virtual {p1}, Landroid/widget/Toast;->show()V

    .line 137
    :goto_1
    return-void

    .line 89
    :cond_3
    :goto_2
    return-void
.end method
