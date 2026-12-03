.class public final synthetic Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda2;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/util/function/Predicate;


# instance fields
.field public final synthetic f$0:Ltt/xinjian/cn/GitWorkspace;


# direct methods
.method public synthetic constructor <init>(Ltt/xinjian/cn/GitWorkspace;)V
    .locals 0

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda2;->f$0:Ltt/xinjian/cn/GitWorkspace;

    return-void
.end method


# virtual methods
.method public final test(Ljava/lang/Object;)Z
    .locals 1

    .line 0
    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda2;->f$0:Ltt/xinjian/cn/GitWorkspace;

    check-cast p1, Ljava/util/Map$Entry;

    invoke-virtual {v0, p1}, Ltt/xinjian/cn/GitWorkspace;->lambda$start$2$tt-xinjian-cn-GitWorkspace(Ljava/util/Map$Entry;)Z

    move-result p1

    return p1
.end method
