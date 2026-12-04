.class Ltt/xinjian/cn/GitWorkspace$3;
.super Ljava/io/FilterOutputStream;
.source "GitWorkspace.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ltt/xinjian/cn/GitWorkspace;->exportHistory(Ljava/io/File;Ljava/io/File;J)Ljava/lang/String;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Ltt/xinjian/cn/GitWorkspace;

.field final synthetic val$limit:J

.field written:J


# direct methods
.method constructor <init>(Ltt/xinjian/cn/GitWorkspace;Ljava/io/OutputStream;J)V
    .locals 0
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x8010,
            0x0,
            0x1010
        }
        names = {
            null,
            null,
            null
        }
    .end annotation

    .line 540
    iput-wide p3, p0, Ltt/xinjian/cn/GitWorkspace$3;->val$limit:J

    iput-object p1, p0, Ltt/xinjian/cn/GitWorkspace$3;->this$0:Ltt/xinjian/cn/GitWorkspace;

    invoke-direct {p0, p2}, Ljava/io/FilterOutputStream;-><init>(Ljava/io/OutputStream;)V

    return-void
.end method


# virtual methods
.method public write(I)V
    .locals 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 547
    iget-wide v0, p0, Ltt/xinjian/cn/GitWorkspace$3;->written:J

    const-wide/16 v2, 0x1

    add-long/2addr v0, v2

    iput-wide v0, p0, Ltt/xinjian/cn/GitWorkspace$3;->written:J

    iget-wide v2, p0, Ltt/xinjian/cn/GitWorkspace$3;->val$limit:J

    cmp-long v4, v0, v2

    if-gtz v4, :cond_0

    .line 548
    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace$3;->out:Ljava/io/OutputStream;

    invoke-virtual {v0, p1}, Ljava/io/OutputStream;->write(I)V

    .line 549
    return-void

    .line 547
    :cond_0
    const-string p1, "Git \u5386\u53f2\u8d85\u8fc7 ZIP \u5bb9\u91cf\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->access$000(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1
.end method

.method public write([BII)V
    .locals 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 543
    iget-wide v0, p0, Ltt/xinjian/cn/GitWorkspace$3;->written:J

    int-to-long v2, p3

    add-long/2addr v0, v2

    iput-wide v0, p0, Ltt/xinjian/cn/GitWorkspace$3;->written:J

    iget-wide v2, p0, Ltt/xinjian/cn/GitWorkspace$3;->val$limit:J

    cmp-long v4, v0, v2

    if-gtz v4, :cond_0

    .line 544
    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace$3;->out:Ljava/io/OutputStream;

    invoke-virtual {v0, p1, p2, p3}, Ljava/io/OutputStream;->write([BII)V

    .line 545
    return-void

    .line 543
    :cond_0
    const-string p1, "Git \u5386\u53f2\u8d85\u8fc7 ZIP \u5bb9\u91cf\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->access$000(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1
.end method
