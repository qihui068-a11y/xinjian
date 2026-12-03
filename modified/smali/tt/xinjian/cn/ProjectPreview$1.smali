.class Ltt/xinjian/cn/ProjectPreview$1;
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


# direct methods
.method constructor <init>(Ltt/xinjian/cn/ProjectPreview;)V
    .locals 0
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x8010
        }
        names = {
            null
        }
    .end annotation

    .line 95
    iput-object p1, p0, Ltt/xinjian/cn/ProjectPreview$1;->this$0:Ltt/xinjian/cn/ProjectPreview;

    invoke-direct {p0}, Landroid/webkit/WebViewClient;-><init>()V

    return-void
.end method


# virtual methods
.method public shouldInterceptRequest(Landroid/webkit/WebView;Landroid/webkit/WebResourceRequest;)Landroid/webkit/WebResourceResponse;
    .locals 1

    .line 99
    const-string p1, "GET"

    invoke-interface {p2}, Landroid/webkit/WebResourceRequest;->getMethod()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-nez p1, :cond_0

    const/4 p1, 0x0

    invoke-static {p1}, Ltt/xinjian/cn/ProjectPreview;->access$100(Ltt/xinjian/cn/ProjectPreview$Asset;)Landroid/webkit/WebResourceResponse;

    move-result-object p1

    return-object p1

    .line 100
    :cond_0
    iget-object p1, p0, Ltt/xinjian/cn/ProjectPreview$1;->this$0:Ltt/xinjian/cn/ProjectPreview;

    invoke-interface {p2}, Landroid/webkit/WebResourceRequest;->getUrl()Landroid/net/Uri;

    move-result-object p2

    invoke-static {p1, p2}, Ltt/xinjian/cn/ProjectPreview;->access$200(Ltt/xinjian/cn/ProjectPreview;Landroid/net/Uri;)Landroid/webkit/WebResourceResponse;

    move-result-object p1

    return-object p1
.end method

.method public shouldInterceptRequest(Landroid/webkit/WebView;Ljava/lang/String;)Landroid/webkit/WebResourceResponse;
    .locals 0

    .line 102
    iget-object p1, p0, Ltt/xinjian/cn/ProjectPreview$1;->this$0:Ltt/xinjian/cn/ProjectPreview;

    invoke-static {p2}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object p2

    invoke-static {p1, p2}, Ltt/xinjian/cn/ProjectPreview;->access$200(Ltt/xinjian/cn/ProjectPreview;Landroid/net/Uri;)Landroid/webkit/WebResourceResponse;

    move-result-object p1

    return-object p1
.end method

.method public shouldOverrideUrlLoading(Landroid/webkit/WebView;Landroid/webkit/WebResourceRequest;)Z
    .locals 0

    .line 97
    iget-object p1, p0, Ltt/xinjian/cn/ProjectPreview$1;->this$0:Ltt/xinjian/cn/ProjectPreview;

    invoke-interface {p2}, Landroid/webkit/WebResourceRequest;->getUrl()Landroid/net/Uri;

    move-result-object p2

    invoke-static {p1, p2}, Ltt/xinjian/cn/ProjectPreview;->access$000(Ltt/xinjian/cn/ProjectPreview;Landroid/net/Uri;)Z

    move-result p1

    xor-int/lit8 p1, p1, 0x1

    return p1
.end method

.method public shouldOverrideUrlLoading(Landroid/webkit/WebView;Ljava/lang/String;)Z
    .locals 0

    .line 96
    iget-object p1, p0, Ltt/xinjian/cn/ProjectPreview$1;->this$0:Ltt/xinjian/cn/ProjectPreview;

    invoke-static {p2}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object p2

    invoke-static {p1, p2}, Ltt/xinjian/cn/ProjectPreview;->access$000(Ltt/xinjian/cn/ProjectPreview;Landroid/net/Uri;)Z

    move-result p1

    xor-int/lit8 p1, p1, 0x1

    return p1
.end method
