.class final Ltt/xinjian/cn/GitWorkspace$Job;
.super Ljava/lang/Object;
.source "GitWorkspace.java"

# interfaces
.implements Lorg/eclipse/jgit/lib/ProgressMonitor;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Ltt/xinjian/cn/GitWorkspace;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "Job"
.end annotation


# instance fields
.field volatile cancelled:Z

.field volatile completed:I

.field volatile done:Z

.field volatile error:Ljava/lang/String;

.field final files:Ljava/io/File;

.field lastSizeCheck:J

.field final operation:Ljava/lang/String;

.field volatile oversized:Z

.field volatile phase:Ljava/lang/String;

.field final project:Ljava/lang/String;

.field volatile result:Ljava/lang/Object;

.field volatile sealed:Z

.field volatile total:I


# direct methods
.method constructor <init>(Ljava/lang/String;Ljava/lang/String;Ljava/io/File;)V
    .locals 1

    .line 98
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 92
    const-string v0, "\u7b49\u5f85\u8fd0\u884c"

    iput-object v0, p0, Ltt/xinjian/cn/GitWorkspace$Job;->phase:Ljava/lang/String;

    .line 99
    iput-object p1, p0, Ltt/xinjian/cn/GitWorkspace$Job;->operation:Ljava/lang/String;

    .line 100
    iput-object p2, p0, Ltt/xinjian/cn/GitWorkspace$Job;->project:Ljava/lang/String;

    .line 101
    iput-object p3, p0, Ltt/xinjian/cn/GitWorkspace$Job;->files:Ljava/io/File;

    .line 102
    return-void
.end method

.method private static packBytes(Ljava/io/File;)J
    .locals 6

    .line 131
    nop

    .line 132
    invoke-virtual {p0}, Ljava/io/File;->listFiles()[Ljava/io/File;

    move-result-object p0

    .line 133
    const-wide/16 v0, 0x0

    if-eqz p0, :cond_1

    array-length v2, p0

    const/4 v3, 0x0

    :goto_0
    if-ge v3, v2, :cond_1

    aget-object v4, p0, v3

    .line 134
    invoke-virtual {v4}, Ljava/io/File;->isFile()Z

    move-result v5

    if-eqz v5, :cond_0

    invoke-virtual {v4}, Ljava/io/File;->length()J

    move-result-wide v4

    add-long/2addr v0, v4

    .line 133
    :cond_0
    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    .line 136
    :cond_1
    return-wide v0
.end method


# virtual methods
.method public beginTask(Ljava/lang/String;I)V
    .locals 0

    .line 104
    iput-object p1, p0, Ltt/xinjian/cn/GitWorkspace$Job;->phase:Ljava/lang/String;

    const/4 p1, 0x0

    iput p1, p0, Ltt/xinjian/cn/GitWorkspace$Job;->completed:I

    iput p2, p0, Ltt/xinjian/cn/GitWorkspace$Job;->total:I

    return-void
.end method

.method declared-synchronized cancel()Z
    .locals 1

    monitor-enter p0

    .line 118
    :try_start_0
    iget-boolean v0, p0, Ltt/xinjian/cn/GitWorkspace$Job;->sealed:Z

    if-nez v0, :cond_1

    iget-boolean v0, p0, Ltt/xinjian/cn/GitWorkspace$Job;->done:Z

    if-eqz v0, :cond_0

    goto :goto_0

    .line 119
    :cond_0
    const/4 v0, 0x1

    iput-boolean v0, p0, Ltt/xinjian/cn/GitWorkspace$Job;->cancelled:Z
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 120
    monitor-exit p0

    return v0

    .line 118
    :cond_1
    :goto_0
    monitor-exit p0

    const/4 v0, 0x0

    return v0

    .line 117
    :catchall_0
    move-exception v0

    :try_start_1
    monitor-exit p0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw v0
.end method

.method check()V
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 127
    iget-boolean v0, p0, Ltt/xinjian/cn/GitWorkspace$Job;->oversized:Z

    if-nez v0, :cond_1

    .line 128
    invoke-virtual {p0}, Ltt/xinjian/cn/GitWorkspace$Job;->isCancelled()Z

    move-result v0

    if-nez v0, :cond_0

    .line 129
    return-void

    .line 128
    :cond_0
    const-string v0, "\u64cd\u4f5c\u5df2\u53d6\u6d88\u3002"

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->access$000(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object v0

    throw v0

    .line 127
    :cond_1
    const-string v0, "Git \u5bf9\u8c61\u8d85\u8fc7 128 MiB \u9650\u5236\u3002"

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->access$000(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object v0

    throw v0
.end method

.method public endTask()V
    .locals 0

    .line 106
    return-void
.end method

.method public isCancelled()Z
    .locals 7

    .line 109
    iget-boolean v0, p0, Ltt/xinjian/cn/GitWorkspace$Job;->sealed:Z

    const/4 v1, 0x1

    const/4 v2, 0x0

    if-nez v0, :cond_2

    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace$Job;->files:Ljava/io/File;

    if-eqz v0, :cond_2

    invoke-static {}, Ljava/lang/System;->nanoTime()J

    move-result-wide v3

    iget-wide v5, p0, Ltt/xinjian/cn/GitWorkspace$Job;->lastSizeCheck:J

    sub-long/2addr v3, v5

    const-wide/32 v5, 0x14dc9380

    cmp-long v0, v3, v5

    if-lez v0, :cond_2

    .line 110
    invoke-static {}, Ljava/lang/System;->nanoTime()J

    move-result-wide v3

    iput-wide v3, p0, Ltt/xinjian/cn/GitWorkspace$Job;->lastSizeCheck:J

    .line 111
    new-instance v0, Ljava/io/File;

    iget-object v3, p0, Ltt/xinjian/cn/GitWorkspace$Job;->files:Ljava/io/File;

    const-string v4, ".git/objects"

    invoke-direct {v0, v3, v4}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 112
    new-instance v3, Ljava/io/File;

    const-string v4, "pack"

    invoke-direct {v3, v0, v4}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-static {v3}, Ltt/xinjian/cn/GitWorkspace$Job;->packBytes(Ljava/io/File;)J

    move-result-wide v3

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace$Job;->packBytes(Ljava/io/File;)J

    move-result-wide v5

    add-long/2addr v3, v5

    .line 113
    iget-boolean v0, p0, Ltt/xinjian/cn/GitWorkspace$Job;->oversized:Z

    if-nez v0, :cond_1

    const-wide/32 v5, 0x8000000

    cmp-long v0, v3, v5

    if-lez v0, :cond_0

    goto :goto_0

    :cond_0
    const/4 v0, 0x0

    goto :goto_1

    :cond_1
    :goto_0
    const/4 v0, 0x1

    :goto_1
    iput-boolean v0, p0, Ltt/xinjian/cn/GitWorkspace$Job;->oversized:Z

    .line 115
    :cond_2
    iget-boolean v0, p0, Ltt/xinjian/cn/GitWorkspace$Job;->sealed:Z

    if-nez v0, :cond_4

    iget-boolean v0, p0, Ltt/xinjian/cn/GitWorkspace$Job;->cancelled:Z

    if-nez v0, :cond_3

    iget-boolean v0, p0, Ltt/xinjian/cn/GitWorkspace$Job;->oversized:Z

    if-eqz v0, :cond_4

    :cond_3
    goto :goto_2

    :cond_4
    const/4 v1, 0x0

    :goto_2
    return v1
.end method

.method declared-synchronized seal()V
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    monitor-enter p0

    .line 123
    :try_start_0
    invoke-virtual {p0}, Ltt/xinjian/cn/GitWorkspace$Job;->check()V

    .line 124
    const/4 v0, 0x1

    iput-boolean v0, p0, Ltt/xinjian/cn/GitWorkspace$Job;->sealed:Z
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 125
    monitor-exit p0

    return-void

    .line 122
    :catchall_0
    move-exception v0

    :try_start_1
    monitor-exit p0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw v0
.end method

.method public showDuration(Z)V
    .locals 0

    .line 107
    return-void
.end method

.method public start(I)V
    .locals 0

    .line 103
    return-void
.end method

.method public update(I)V
    .locals 1

    .line 105
    iget v0, p0, Ltt/xinjian/cn/GitWorkspace$Job;->completed:I

    add-int/2addr v0, p1

    iput v0, p0, Ltt/xinjian/cn/GitWorkspace$Job;->completed:I

    return-void
.end method
