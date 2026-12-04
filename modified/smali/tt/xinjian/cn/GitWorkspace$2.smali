.class Ltt/xinjian/cn/GitWorkspace$2;
.super Ljava/lang/Object;
.source "GitWorkspace.java"

# interfaces
.implements Lorg/eclipse/jgit/transport/http/HttpConnectionFactory;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ltt/xinjian/cn/GitWorkspace;->network(Lorg/eclipse/jgit/transport/Transport;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$delegate:Lorg/eclipse/jgit/transport/http/JDKHttpConnectionFactory;

.field final synthetic val$host:Ljava/lang/String;


# direct methods
.method constructor <init>(Ljava/lang/String;Lorg/eclipse/jgit/transport/http/JDKHttpConnectionFactory;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 396
    iput-object p1, p0, Ltt/xinjian/cn/GitWorkspace$2;->val$host:Ljava/lang/String;

    iput-object p2, p0, Ltt/xinjian/cn/GitWorkspace$2;->val$delegate:Lorg/eclipse/jgit/transport/http/JDKHttpConnectionFactory;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public create(Ljava/net/URL;)Lorg/eclipse/jgit/transport/http/HttpConnection;
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 397
    const/4 v0, 0x0

    invoke-virtual {p0, p1, v0}, Ltt/xinjian/cn/GitWorkspace$2;->create(Ljava/net/URL;Ljava/net/Proxy;)Lorg/eclipse/jgit/transport/http/HttpConnection;

    move-result-object p1

    return-object p1
.end method

.method public create(Ljava/net/URL;Ljava/net/Proxy;)Lorg/eclipse/jgit/transport/http/HttpConnection;
    .locals 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 399
    const-string v0, "https"

    invoke-virtual {p1}, Ljava/net/URL;->getProtocol()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_5

    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace$2;->val$host:Ljava/lang/String;

    invoke-virtual {p1}, Ljava/net/URL;->getHost()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_5

    .line 400
    invoke-virtual {p1}, Ljava/net/URL;->getUserInfo()Ljava/lang/String;

    move-result-object v0

    if-nez v0, :cond_5

    invoke-virtual {p1}, Ljava/net/URL;->getPort()I

    move-result v0

    const/4 v1, -0x1

    if-eq v0, v1, :cond_0

    invoke-virtual {p1}, Ljava/net/URL;->getPort()I

    move-result v0

    const/16 v1, 0x1bb

    if-ne v0, v1, :cond_5

    .line 403
    :cond_0
    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace$2;->val$host:Ljava/lang/String;

    invoke-static {v0}, Ljava/net/InetAddress;->getAllByName(Ljava/lang/String;)[Ljava/net/InetAddress;

    move-result-object v0

    array-length v1, v0

    const/4 v2, 0x0

    const/4 v3, 0x0

    :goto_0
    if-ge v3, v1, :cond_3

    aget-object v4, v0, v3

    .line 404
    invoke-virtual {v4}, Ljava/net/InetAddress;->isAnyLocalAddress()Z

    move-result v5

    if-nez v5, :cond_2

    invoke-virtual {v4}, Ljava/net/InetAddress;->isLoopbackAddress()Z

    move-result v5

    if-nez v5, :cond_2

    invoke-virtual {v4}, Ljava/net/InetAddress;->isLinkLocalAddress()Z

    move-result v5

    if-nez v5, :cond_2

    .line 405
    invoke-virtual {v4}, Ljava/net/InetAddress;->isSiteLocalAddress()Z

    move-result v5

    if-nez v5, :cond_2

    invoke-virtual {v4}, Ljava/net/InetAddress;->isMulticastAddress()Z

    move-result v5

    if-nez v5, :cond_2

    .line 406
    invoke-virtual {v4}, Ljava/net/InetAddress;->getAddress()[B

    move-result-object v5

    array-length v5, v5

    const/16 v6, 0x10

    if-ne v5, v6, :cond_1

    invoke-virtual {v4}, Ljava/net/InetAddress;->getAddress()[B

    move-result-object v4

    aget-byte v4, v4, v2

    and-int/lit16 v4, v4, 0xfe

    const/16 v5, 0xfc

    if-eq v4, v5, :cond_2

    .line 403
    :cond_1
    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    .line 407
    :cond_2
    const-string p1, "\u8fdc\u7a0b\u4ed3\u5e93\u5730\u5740\u6307\u5411\u672c\u5730\u7f51\u7edc\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->access$000(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1

    .line 410
    :cond_3
    if-nez p2, :cond_4

    iget-object p2, p0, Ltt/xinjian/cn/GitWorkspace$2;->val$delegate:Lorg/eclipse/jgit/transport/http/JDKHttpConnectionFactory;

    invoke-virtual {p2, p1}, Lorg/eclipse/jgit/transport/http/JDKHttpConnectionFactory;->create(Ljava/net/URL;)Lorg/eclipse/jgit/transport/http/HttpConnection;

    move-result-object p1

    goto :goto_1

    :cond_4
    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace$2;->val$delegate:Lorg/eclipse/jgit/transport/http/JDKHttpConnectionFactory;

    invoke-virtual {v0, p1, p2}, Lorg/eclipse/jgit/transport/http/JDKHttpConnectionFactory;->create(Ljava/net/URL;Ljava/net/Proxy;)Lorg/eclipse/jgit/transport/http/HttpConnection;

    move-result-object p1

    :goto_1
    return-object p1

    .line 401
    :cond_5
    const-string p1, "\u8fdc\u7a0b Git \u91cd\u5b9a\u5411\u5230\u672a\u7ecf\u6388\u6743\u7684\u5730\u5740\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->access$000(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1
.end method
