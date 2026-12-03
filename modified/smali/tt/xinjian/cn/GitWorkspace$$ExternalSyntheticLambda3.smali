.class public final synthetic Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda3;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/lang/Runnable;


# instance fields
.field public final synthetic f$0:Ltt/xinjian/cn/GitWorkspace;

.field public final synthetic f$1:Ltt/xinjian/cn/GitWorkspace$Job;

.field public final synthetic f$2:Lorg/json/JSONObject;

.field public final synthetic f$3:Z

.field public final synthetic f$4:Ljava/io/File;


# direct methods
.method public synthetic constructor <init>(Ltt/xinjian/cn/GitWorkspace;Ltt/xinjian/cn/GitWorkspace$Job;Lorg/json/JSONObject;ZLjava/io/File;)V
    .locals 0

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda3;->f$0:Ltt/xinjian/cn/GitWorkspace;

    iput-object p2, p0, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda3;->f$1:Ltt/xinjian/cn/GitWorkspace$Job;

    iput-object p3, p0, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda3;->f$2:Lorg/json/JSONObject;

    iput-boolean p4, p0, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda3;->f$3:Z

    iput-object p5, p0, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda3;->f$4:Ljava/io/File;

    return-void
.end method


# virtual methods
.method public final run()V
    .locals 5

    .line 0
    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda3;->f$0:Ltt/xinjian/cn/GitWorkspace;

    iget-object v1, p0, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda3;->f$1:Ltt/xinjian/cn/GitWorkspace$Job;

    iget-object v2, p0, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda3;->f$2:Lorg/json/JSONObject;

    iget-boolean v3, p0, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda3;->f$3:Z

    iget-object v4, p0, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda3;->f$4:Ljava/io/File;

    invoke-virtual {v0, v1, v2, v3, v4}, Ltt/xinjian/cn/GitWorkspace;->lambda$start$3$tt-xinjian-cn-GitWorkspace(Ltt/xinjian/cn/GitWorkspace$Job;Lorg/json/JSONObject;ZLjava/io/File;)V

    return-void
.end method
