.class Ltt/xinjian/cn/ProjectPreview$2;
.super Landroid/webkit/WebViewClient;
.source "ProjectPreview.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ltt/xinjian/cn/ProjectPreview;->show(Landroid/app/Activity;Ljava/lang/String;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Ltt/xinjian/cn/ProjectPreview;

.field final synthetic val$dialog:Landroid/app/Dialog;

.field final synthetic val$reportedMissingScript:Ljava/util/concurrent/atomic/AtomicBoolean;

.field final synthetic val$warning:Landroid/widget/TextView;


# direct methods
.method constructor <init>(Ltt/xinjian/cn/ProjectPreview;Ljava/util/concurrent/atomic/AtomicBoolean;Landroid/widget/TextView;Landroid/app/Dialog;)V
    .locals 0
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x8010,
            0x1010,
            0x1010,
            0x1010
        }
        names = {
            null,
            null,
            null,
            null
        }
    .end annotation

    .line 133
    iput-object p2, p0, Ltt/xinjian/cn/ProjectPreview$2;->val$reportedMissingScript:Ljava/util/concurrent/atomic/AtomicBoolean;

    iput-object p3, p0, Ltt/xinjian/cn/ProjectPreview$2;->val$warning:Landroid/widget/TextView;

    iput-object p4, p0, Ltt/xinjian/cn/ProjectPreview$2;->val$dialog:Landroid/app/Dialog;

    iput-object p1, p0, Ltt/xinjian/cn/ProjectPreview$2;->this$0:Ltt/xinjian/cn/ProjectPreview;

    invoke-direct {p0}, Landroid/webkit/WebViewClient;-><init>()V

    return-void
.end method

.method static synthetic lambda$shouldInterceptRequest$0(Landroid/app/Dialog;Landroid/widget/TextView;Ljava/lang/String;)V
    .locals 0

    .line 145
    invoke-virtual {p0}, Landroid/app/Dialog;->isShowing()Z

    move-result p0

    if-nez p0, :cond_0

    return-void

    .line 146
    :cond_0
    invoke-virtual {p1, p2}, Landroid/widget/TextView;->setText(Ljava/lang/CharSequence;)V

    .line 147
    const/4 p0, 0x0

    invoke-virtual {p1, p0}, Landroid/widget/TextView;->setVisibility(I)V

    .line 148
    return-void
.end method


# virtual methods
.method public shouldInterceptRequest(Landroid/webkit/WebView;Landroid/webkit/WebResourceRequest;)Landroid/webkit/WebResourceResponse;
    .locals 4

    .line 137
    invoke-interface {p2}, Landroid/webkit/WebResourceRequest;->getUrl()Landroid/net/Uri;

    move-result-object p1

    .line 138
    iget-object v0, p0, Ltt/xinjian/cn/ProjectPreview$2;->this$0:Ltt/xinjian/cn/ProjectPreview;

    invoke-interface {p2}, Landroid/webkit/WebResourceRequest;->getMethod()Ljava/lang/String;

    move-result-object v1

    invoke-static {v0, p1, v1}, Ltt/xinjian/cn/ProjectPreview;->access$500(Ltt/xinjian/cn/ProjectPreview;Landroid/net/Uri;Ljava/lang/String;)Landroid/webkit/WebResourceResponse;

    move-result-object v0

    .line 139
    invoke-virtual {p1}, Landroid/net/Uri;->getPath()Ljava/lang/String;

    move-result-object v1

    .line 140
    invoke-virtual {v0}, Landroid/webkit/WebResourceResponse;->getStatusCode()I

    move-result v2

    const/16 v3, 0x194

    if-ne v2, v3, :cond_0

    iget-object v2, p0, Ltt/xinjian/cn/ProjectPreview$2;->this$0:Ltt/xinjian/cn/ProjectPreview;

    invoke-static {v2, p1}, Ltt/xinjian/cn/ProjectPreview;->access$400(Ltt/xinjian/cn/ProjectPreview;Landroid/net/Uri;)Z

    move-result p1

    if-eqz p1, :cond_0

    const-string p1, "GET"

    invoke-interface {p2}, Landroid/webkit/WebResourceRequest;->getMethod()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {p1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_0

    .line 141
    invoke-interface {p2}, Landroid/webkit/WebResourceRequest;->isForMainFrame()Z

    move-result p1

    if-nez p1, :cond_0

    if-eqz v1, :cond_0

    const-string p1, "text/javascript"

    invoke-static {v1}, Ltt/xinjian/cn/ProjectPreview;->access$600(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p1, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_0

    iget-object p1, p0, Ltt/xinjian/cn/ProjectPreview$2;->val$reportedMissingScript:Ljava/util/concurrent/atomic/AtomicBoolean;

    .line 142
    const/4 p2, 0x0

    const/4 v2, 0x1

    invoke-virtual {p1, p2, v2}, Ljava/util/concurrent/atomic/AtomicBoolean;->compareAndSet(ZZ)Z

    move-result p1

    if-eqz p1, :cond_0

    .line 143
    iget-object p1, p0, Ltt/xinjian/cn/ProjectPreview$2;->this$0:Ltt/xinjian/cn/ProjectPreview;

    invoke-static {p1, v1}, Ltt/xinjian/cn/ProjectPreview;->access$700(Ltt/xinjian/cn/ProjectPreview;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 144
    iget-object p2, p0, Ltt/xinjian/cn/ProjectPreview$2;->val$warning:Landroid/widget/TextView;

    iget-object v1, p0, Ltt/xinjian/cn/ProjectPreview$2;->val$dialog:Landroid/app/Dialog;

    iget-object v2, p0, Ltt/xinjian/cn/ProjectPreview$2;->val$warning:Landroid/widget/TextView;

    new-instance v3, Ltt/xinjian/cn/ProjectPreview$2$$ExternalSyntheticLambda0;

    invoke-direct {v3, v1, v2, p1}, Ltt/xinjian/cn/ProjectPreview$2$$ExternalSyntheticLambda0;-><init>(Landroid/app/Dialog;Landroid/widget/TextView;Ljava/lang/String;)V

    invoke-virtual {p2, v3}, Landroid/widget/TextView;->post(Ljava/lang/Runnable;)Z

    .line 150
    :cond_0
    return-object v0
.end method

.method public shouldInterceptRequest(Landroid/webkit/WebView;Ljava/lang/String;)Landroid/webkit/WebResourceResponse;
    .locals 1

    .line 153
    iget-object p1, p0, Ltt/xinjian/cn/ProjectPreview$2;->this$0:Ltt/xinjian/cn/ProjectPreview;

    invoke-static {p2}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object p2

    const-string v0, "GET"

    invoke-static {p1, p2, v0}, Ltt/xinjian/cn/ProjectPreview;->access$500(Ltt/xinjian/cn/ProjectPreview;Landroid/net/Uri;Ljava/lang/String;)Landroid/webkit/WebResourceResponse;

    move-result-object p1

    return-object p1
.end method

.method public shouldOverrideUrlLoading(Landroid/webkit/WebView;Landroid/webkit/WebResourceRequest;)Z
    .locals 0

    .line 135
    iget-object p1, p0, Ltt/xinjian/cn/ProjectPreview$2;->this$0:Ltt/xinjian/cn/ProjectPreview;

    invoke-interface {p2}, Landroid/webkit/WebResourceRequest;->getUrl()Landroid/net/Uri;

    move-result-object p2

    invoke-static {p1, p2}, Ltt/xinjian/cn/ProjectPreview;->access$400(Ltt/xinjian/cn/ProjectPreview;Landroid/net/Uri;)Z

    move-result p1

    xor-int/lit8 p1, p1, 0x1

    return p1
.end method

.method public shouldOverrideUrlLoading(Landroid/webkit/WebView;Ljava/lang/String;)Z
    .locals 0

    .line 134
    iget-object p1, p0, Ltt/xinjian/cn/ProjectPreview$2;->this$0:Ltt/xinjian/cn/ProjectPreview;

    invoke-static {p2}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object p2

    invoke-static {p1, p2}, Ltt/xinjian/cn/ProjectPreview;->access$400(Ltt/xinjian/cn/ProjectPreview;Landroid/net/Uri;)Z

    move-result p1

    xor-int/lit8 p1, p1, 0x1

    return p1
.end method
