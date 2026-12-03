.class final Ltt/xinjian/cn/ProjectPreview$Asset;
.super Ljava/lang/Object;
.source "ProjectPreview.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Ltt/xinjian/cn/ProjectPreview;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "Asset"
.end annotation


# instance fields
.field final bytes:[B

.field final type:Ljava/lang/String;


# direct methods
.method constructor <init>(Ljava/lang/String;[B)V
    .locals 0

    .line 38
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Ltt/xinjian/cn/ProjectPreview$Asset;->type:Ljava/lang/String;

    iput-object p2, p0, Ltt/xinjian/cn/ProjectPreview$Asset;->bytes:[B

    return-void
.end method
