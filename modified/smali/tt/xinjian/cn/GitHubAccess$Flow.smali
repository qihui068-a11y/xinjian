.class final Ltt/xinjian/cn/GitHubAccess$Flow;
.super Ljava/lang/Object;
.source "GitHubAccess.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Ltt/xinjian/cn/GitHubAccess;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "Flow"
.end annotation


# instance fields
.field final client:Ljava/lang/String;

.field final deviceCode:Ljava/lang/String;

.field final expires:J

.field final id:Ljava/lang/String;

.field interval:J

.field nextPoll:J


# direct methods
.method constructor <init>(Ljava/lang/String;Ljava/lang/String;JII)V
    .locals 2

    .line 45
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 39
    invoke-static {}, Ljava/util/UUID;->randomUUID()Ljava/util/UUID;

    move-result-object v0

    invoke-virtual {v0}, Ljava/util/UUID;->toString()Ljava/lang/String;

    move-result-object v0

    iput-object v0, p0, Ltt/xinjian/cn/GitHubAccess$Flow;->id:Ljava/lang/String;

    .line 46
    iput-object p1, p0, Ltt/xinjian/cn/GitHubAccess$Flow;->client:Ljava/lang/String;

    .line 47
    iput-object p2, p0, Ltt/xinjian/cn/GitHubAccess$Flow;->deviceCode:Ljava/lang/String;

    .line 48
    int-to-long p1, p5

    const-wide/16 v0, 0x3e8

    mul-long p1, p1, v0

    add-long/2addr p1, p3

    iput-wide p1, p0, Ltt/xinjian/cn/GitHubAccess$Flow;->expires:J

    .line 49
    int-to-long p1, p6

    mul-long p1, p1, v0

    iput-wide p1, p0, Ltt/xinjian/cn/GitHubAccess$Flow;->interval:J

    .line 50
    iget-wide p1, p0, Ltt/xinjian/cn/GitHubAccess$Flow;->interval:J

    add-long/2addr p3, p1

    iput-wide p3, p0, Ltt/xinjian/cn/GitHubAccess$Flow;->nextPoll:J

    .line 51
    return-void
.end method
