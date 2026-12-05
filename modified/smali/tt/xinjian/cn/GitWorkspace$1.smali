.class Ltt/xinjian/cn/GitWorkspace$1;
.super Lorg/eclipse/jgit/util/SystemReader$Delegate;
.source "GitWorkspace.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ltt/xinjian/cn/GitWorkspace;->configure(Ljava/io/File;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$root:Ljava/io/File;


# direct methods
.method constructor <init>(Lorg/eclipse/jgit/util/SystemReader;Ljava/io/File;)V
    .locals 0

    .line 70
    iput-object p2, p0, Ltt/xinjian/cn/GitWorkspace$1;->val$root:Ljava/io/File;

    invoke-direct {p0, p1}, Lorg/eclipse/jgit/util/SystemReader$Delegate;-><init>(Lorg/eclipse/jgit/util/SystemReader;)V

    return-void
.end method


# virtual methods
.method public getenv(Ljava/lang/String;)Ljava/lang/String;
    .locals 1

    .line 72
    const-string v0, "GIT_CONFIG_NOSYSTEM"

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_0

    const-string p1, "1"

    goto :goto_0

    :cond_0
    const/4 p1, 0x0

    :goto_0
    return-object p1
.end method

.method public openJGitConfig(Lorg/eclipse/jgit/lib/Config;Lorg/eclipse/jgit/util/FS;)Lorg/eclipse/jgit/storage/file/FileBasedConfig;
    .locals 4

    .line 81
    new-instance v0, Lorg/eclipse/jgit/storage/file/FileBasedConfig;

    new-instance v1, Ljava/io/File;

    iget-object v2, p0, Ltt/xinjian/cn/GitWorkspace$1;->val$root:Ljava/io/File;

    const-string v3, "jgit.config"

    invoke-direct {v1, v2, v3}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-direct {v0, p1, v1, p2}, Lorg/eclipse/jgit/storage/file/FileBasedConfig;-><init>(Lorg/eclipse/jgit/lib/Config;Ljava/io/File;Lorg/eclipse/jgit/util/FS;)V

    return-object v0
.end method

.method public openSystemConfig(Lorg/eclipse/jgit/lib/Config;Lorg/eclipse/jgit/util/FS;)Lorg/eclipse/jgit/storage/file/FileBasedConfig;
    .locals 4

    .line 75
    new-instance v0, Lorg/eclipse/jgit/storage/file/FileBasedConfig;

    new-instance v1, Ljava/io/File;

    iget-object v2, p0, Ltt/xinjian/cn/GitWorkspace$1;->val$root:Ljava/io/File;

    const-string v3, "system.gitconfig"

    invoke-direct {v1, v2, v3}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-direct {v0, p1, v1, p2}, Lorg/eclipse/jgit/storage/file/FileBasedConfig;-><init>(Lorg/eclipse/jgit/lib/Config;Ljava/io/File;Lorg/eclipse/jgit/util/FS;)V

    return-object v0
.end method

.method public openUserConfig(Lorg/eclipse/jgit/lib/Config;Lorg/eclipse/jgit/util/FS;)Lorg/eclipse/jgit/storage/file/FileBasedConfig;
    .locals 4

    .line 78
    new-instance v0, Lorg/eclipse/jgit/storage/file/FileBasedConfig;

    new-instance v1, Ljava/io/File;

    iget-object v2, p0, Ltt/xinjian/cn/GitWorkspace$1;->val$root:Ljava/io/File;

    const-string v3, "user.gitconfig"

    invoke-direct {v1, v2, v3}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-direct {v0, p1, v1, p2}, Lorg/eclipse/jgit/storage/file/FileBasedConfig;-><init>(Lorg/eclipse/jgit/lib/Config;Ljava/io/File;Lorg/eclipse/jgit/util/FS;)V

    return-object v0
.end method
