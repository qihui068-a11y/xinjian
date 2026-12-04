.class final Ltt/xinjian/cn/GitHubAccess$HttpError;
.super Ljava/io/IOException;
.source "GitHubAccess.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Ltt/xinjian/cn/GitHubAccess;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x18
    name = "HttpError"
.end annotation


# instance fields
.field final retry:J

.field final status:I


# direct methods
.method constructor <init>(ILjava/lang/String;J)V
    .locals 0

    .line 57
    invoke-direct {p0, p2}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    iput p1, p0, Ltt/xinjian/cn/GitHubAccess$HttpError;->status:I

    iput-wide p3, p0, Ltt/xinjian/cn/GitHubAccess$HttpError;->retry:J

    return-void
.end method
