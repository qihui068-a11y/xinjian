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

    .line 115
    iput-object p1, p0, Ltt/xinjian/cn/ProjectPreview$2;->this$0:Ltt/xinjian/cn/ProjectPreview;

    invoke-direct {p0}, Landroid/webkit/WebViewClient;-><init>()V

    return-void
.end method


# virtual methods
.method public shouldInterceptRequest(Landroid/webkit/WebView;Landroid/webkit/WebResourceRequest;)Landroid/webkit/WebResourceResponse;
    .locals 1

    .line 119
    iget-object p1, p0, Ltt/xinjian/cn/ProjectPreview$2;->this$0:Ltt/xinjian/cn/ProjectPreview;

    invoke-interface {p2}, Landroid/webkit/WebResourceRequest;->getUrl()Landroid/net/Uri;

    move-result-object v0

    invoke-interface {p2}, Landroid/webkit/WebResourceRequest;->getMethod()Ljava/lang/String;

    move-result-object p2

    invoke-static {p1, v0, p2}, Ltt/xinjian/cn/ProjectPreview;->access$500(Ltt/xinjian/cn/ProjectPreview;Landroid/net/Uri;Ljava/lang/String;)Landroid/webkit/WebResourceResponse;

    move-result-object p1

    return-object p1
.end method

.method public shouldInterceptRequest(Landroid/webkit/WebView;Ljava/lang/String;)Landroid/webkit/WebResourceResponse;
    .locals 1

    .line 122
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

    .line 117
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

    .line 116
    iget-object p1, p0, Ltt/xinjian/cn/ProjectPreview$2;->this$0:Ltt/xinjian/cn/ProjectPreview;

    invoke-static {p2}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object p2

    invoke-static {p1, p2}, Ltt/xinjian/cn/ProjectPreview;->access$400(Ltt/xinjian/cn/ProjectPreview;Landroid/net/Uri;)Z

    move-result p1

    xor-int/lit8 p1, p1, 0x1

    return p1
.end method
