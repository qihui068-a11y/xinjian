.class public final synthetic Ltt/xinjian/cn/ProjectPreview$$ExternalSyntheticLambda1;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Landroid/content/DialogInterface$OnDismissListener;


# instance fields
.field public final synthetic f$0:Landroid/webkit/WebView;


# direct methods
.method public synthetic constructor <init>(Landroid/webkit/WebView;)V
    .locals 0

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Ltt/xinjian/cn/ProjectPreview$$ExternalSyntheticLambda1;->f$0:Landroid/webkit/WebView;

    return-void
.end method


# virtual methods
.method public final onDismiss(Landroid/content/DialogInterface;)V
    .locals 1

    .line 0
    iget-object v0, p0, Ltt/xinjian/cn/ProjectPreview$$ExternalSyntheticLambda1;->f$0:Landroid/webkit/WebView;

    invoke-static {v0, p1}, Ltt/xinjian/cn/ProjectPreview;->lambda$show$1(Landroid/webkit/WebView;Landroid/content/DialogInterface;)V

    return-void
.end method
