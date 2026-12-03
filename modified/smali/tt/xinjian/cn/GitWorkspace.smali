.class final Ltt/xinjian/cn/GitWorkspace;
.super Ljava/lang/Object;
.source "GitWorkspace.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Ltt/xinjian/cn/GitWorkspace$Job;
    }
.end annotation


# static fields
.field private static final API:I = 0x1e

.field private static final MAX_BLOB:J = 0x800000L

.field private static final MAX_FILES:I = 0x1000

.field private static final MAX_PACK:J = 0x8000000L

.field private static final MAX_TREE:J = 0x4000000L

.field private static final WORK:Ljava/util/concurrent/ExecutorService;

.field private static configured:Z


# instance fields
.field private final github:Ltt/xinjian/cn/GitHubAccess;

.field private final jobs:Ljava/util/Map;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ltt/xinjian/cn/GitWorkspace$Job;",
            ">;"
        }
    .end annotation
.end field

.field private final privateRoot:Ljava/io/File;

.field private final projects:Ltt/xinjian/cn/ProjectFiles;


# direct methods
.method public static synthetic $r8$lambda$_BedPwPyFijkSgTLlesjakBklN4(Ljava/lang/String;)Z
    .locals 0

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->sensitive(Ljava/lang/String;)Z

    move-result p0

    return p0
.end method

.method public static synthetic $r8$lambda$szDFmoVNRoRWuX07WKHCQNpUiqk(Lorg/eclipse/jgit/transport/Transport;)V
    .locals 0

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->network(Lorg/eclipse/jgit/transport/Transport;)V

    return-void
.end method

.method static constructor <clinit>()V
    .locals 1

    .line 50
    invoke-static {}, Ljava/util/concurrent/Executors;->newSingleThreadExecutor()Ljava/util/concurrent/ExecutorService;

    move-result-object v0

    sput-object v0, Ltt/xinjian/cn/GitWorkspace;->WORK:Ljava/util/concurrent/ExecutorService;

    return-void
.end method

.method constructor <init>(Ltt/xinjian/cn/ProjectFiles;Landroid/app/Activity;)V
    .locals 1

    .line 57
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 55
    new-instance v0, Ljava/util/LinkedHashMap;

    invoke-direct {v0}, Ljava/util/LinkedHashMap;-><init>()V

    iput-object v0, p0, Ltt/xinjian/cn/GitWorkspace;->jobs:Ljava/util/Map;

    .line 58
    iput-object p1, p0, Ltt/xinjian/cn/GitWorkspace;->projects:Ltt/xinjian/cn/ProjectFiles;

    .line 59
    invoke-virtual {p2}, Landroid/app/Activity;->getFilesDir()Ljava/io/File;

    move-result-object p1

    iput-object p1, p0, Ltt/xinjian/cn/GitWorkspace;->privateRoot:Ljava/io/File;

    .line 60
    new-instance p1, Ltt/xinjian/cn/GitHubAccess;

    invoke-direct {p1, p2}, Ltt/xinjian/cn/GitHubAccess;-><init>(Landroid/app/Activity;)V

    iput-object p1, p0, Ltt/xinjian/cn/GitWorkspace;->github:Ltt/xinjian/cn/GitHubAccess;

    .line 61
    return-void
.end method

.method static synthetic access$000(Ljava/lang/String;)Ljava/io/IOException;
    .locals 0

    .line 44
    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    return-object p0
.end method

.method private static allowedRef(Lorg/eclipse/jgit/lib/Repository;Ljava/lang/String;)Z
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 736
    const-string v0, "refs/heads/"

    invoke-virtual {p1, v0}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v0

    if-nez v0, :cond_0

    const-string v0, "refs/remotes/"

    invoke-virtual {p1, v0}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_1

    .line 737
    :cond_0
    invoke-static {p1}, Lorg/eclipse/jgit/lib/Repository;->isValidRefName(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_1

    invoke-virtual {p0, p1}, Lorg/eclipse/jgit/lib/Repository;->exactRef(Ljava/lang/String;)Lorg/eclipse/jgit/lib/Ref;

    move-result-object p0

    if-eqz p0, :cond_1

    const/4 p0, 0x1

    goto :goto_0

    :cond_1
    const/4 p0, 0x0

    .line 736
    :goto_0
    return p0
.end method

.method private static array(Ljava/util/Collection;)Lorg/json/JSONArray;
    .locals 2
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/Collection<",
            "Ljava/lang/String;",
            ">;)",
            "Lorg/json/JSONArray;"
        }
    .end annotation

    .line 468
    new-instance v0, Lorg/json/JSONArray;

    new-instance v1, Ljava/util/TreeSet;

    invoke-direct {v1, p0}, Ljava/util/TreeSet;-><init>(Ljava/util/Collection;)V

    invoke-direct {v0, v1}, Lorg/json/JSONArray;-><init>(Ljava/util/Collection;)V

    return-object v0
.end method

.method static available()Z
    .locals 2

    .line 63
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x1e

    if-lt v0, v1, :cond_0

    const/4 v0, 0x1

    goto :goto_0

    :cond_0
    const/4 v0, 0x0

    :goto_0
    return v0
.end method

.method private static branch(Ljava/lang/String;)Ljava/lang/String;
    .locals 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 422
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v0

    const/16 v1, 0x78

    if-gt v0, v1, :cond_0

    const-string v0, "-"

    invoke-virtual {p0, v0}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v0

    if-nez v0, :cond_0

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "refs/heads/"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Lorg/eclipse/jgit/lib/Repository;->isValidRefName(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_0

    .line 425
    return-object p0

    .line 423
    :cond_0
    const-string p0, "\u5206\u652f\u540d\u79f0\u65e0\u6548\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0
.end method

.method private static branches(Lorg/eclipse/jgit/lib/Repository;)Lorg/json/JSONArray;
    .locals 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 545
    new-instance v0, Lorg/json/JSONArray;

    invoke-direct {v0}, Lorg/json/JSONArray;-><init>()V

    .line 546
    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/Repository;->getRefDatabase()Lorg/eclipse/jgit/lib/RefDatabase;

    move-result-object v1

    const-string v2, "refs/heads/"

    const-string v3, "refs/remotes/"

    filled-new-array {v2, v3}, [Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Lorg/eclipse/jgit/lib/RefDatabase;->getRefsByPrefix([Ljava/lang/String;)Ljava/util/List;

    move-result-object v1

    invoke-interface {v1}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v1

    :goto_0
    invoke-interface {v1}, Ljava/util/Iterator;->hasNext()Z

    move-result v2

    if-eqz v2, :cond_1

    invoke-interface {v1}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Lorg/eclipse/jgit/lib/Ref;

    .line 547
    invoke-interface {v2}, Lorg/eclipse/jgit/lib/Ref;->isSymbolic()Z

    move-result v4

    if-eqz v4, :cond_0

    goto :goto_0

    .line 548
    :cond_0
    new-instance v4, Lorg/json/JSONObject;

    invoke-direct {v4}, Lorg/json/JSONObject;-><init>()V

    const-string v5, "ref"

    invoke-interface {v2}, Lorg/eclipse/jgit/lib/Ref;->getName()Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v4, v5, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v4

    invoke-interface {v2}, Lorg/eclipse/jgit/lib/Ref;->getName()Ljava/lang/String;

    move-result-object v5

    invoke-static {v5}, Lorg/eclipse/jgit/lib/Repository;->shortenRefName(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    const-string v6, "name"

    invoke-virtual {v4, v6, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v4

    .line 549
    invoke-interface {v2}, Lorg/eclipse/jgit/lib/Ref;->getName()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/Repository;->getFullBranch()Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v5, v6}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5

    const-string v6, "current"

    invoke-virtual {v4, v6, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v4

    invoke-interface {v2}, Lorg/eclipse/jgit/lib/Ref;->getName()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v2, v3}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v2

    const-string v5, "remote"

    invoke-virtual {v4, v5, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v2

    .line 548
    invoke-virtual {v0, v2}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;

    .line 550
    goto :goto_0

    .line 551
    :cond_1
    return-object v0
.end method

.method private static clean(Lorg/eclipse/jgit/api/Git;)V
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 730
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Git;->status()Lorg/eclipse/jgit/api/StatusCommand;

    move-result-object v0

    invoke-virtual {v0}, Lorg/eclipse/jgit/api/StatusCommand;->call()Lorg/eclipse/jgit/api/Status;

    move-result-object v0

    invoke-virtual {v0}, Lorg/eclipse/jgit/api/Status;->isClean()Z

    move-result v0

    if-eqz v0, :cond_0

    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Git;->getRepository()Lorg/eclipse/jgit/lib/Repository;

    move-result-object p0

    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/Repository;->getRepositoryState()Lorg/eclipse/jgit/lib/RepositoryState;

    move-result-object p0

    sget-object v0, Lorg/eclipse/jgit/lib/RepositoryState;->SAFE:Lorg/eclipse/jgit/lib/RepositoryState;

    if-ne p0, v0, :cond_0

    .line 733
    return-void

    .line 731
    :cond_0
    const-string p0, "\u5f53\u524d\u5de5\u4f5c\u533a\u6709\u672a\u63d0\u4ea4\u4fee\u6539\u6216\u5408\u5e76\u4efb\u52a1\uff0c\u8bf7\u5148\u5904\u7406\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0
.end method

.method private cloneProject(Ltt/xinjian/cn/GitWorkspace$Job;Lorg/json/JSONObject;Ljava/io/File;)Ljava/lang/Object;
    .locals 8
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 329
    const-string v0, "remote"

    if-nez p3, :cond_0

    const-string v1, "url"

    invoke-virtual {p2, v1}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-static {v1}, Ltt/xinjian/cn/GitWorkspace;->remoteUrl(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    goto :goto_0

    :cond_0
    invoke-virtual {p3}, Ljava/io/File;->toURI()Ljava/net/URI;

    move-result-object v1

    invoke-virtual {v1}, Ljava/net/URI;->toASCIIString()Ljava/lang/String;

    move-result-object v1

    .line 330
    :goto_0
    invoke-static {}, Lorg/eclipse/jgit/api/Git;->cloneRepository()Lorg/eclipse/jgit/api/CloneCommand;

    move-result-object v2

    invoke-virtual {v2, v1}, Lorg/eclipse/jgit/api/CloneCommand;->setURI(Ljava/lang/String;)Lorg/eclipse/jgit/api/CloneCommand;

    move-result-object v2

    iget-object v3, p1, Ltt/xinjian/cn/GitWorkspace$Job;->files:Ljava/io/File;

    invoke-virtual {v2, v3}, Lorg/eclipse/jgit/api/CloneCommand;->setDirectory(Ljava/io/File;)Lorg/eclipse/jgit/api/CloneCommand;

    move-result-object v2

    .line 331
    invoke-virtual {v2, p1}, Lorg/eclipse/jgit/api/CloneCommand;->setProgressMonitor(Lorg/eclipse/jgit/lib/ProgressMonitor;)Lorg/eclipse/jgit/api/CloneCommand;

    move-result-object v2

    const/4 v3, 0x1

    invoke-virtual {v2, v3}, Lorg/eclipse/jgit/api/CloneCommand;->setNoCheckout(Z)Lorg/eclipse/jgit/api/CloneCommand;

    move-result-object v2

    const/4 v4, 0x0

    invoke-virtual {v2, v4}, Lorg/eclipse/jgit/api/CloneCommand;->setCloneSubmodules(Z)Lorg/eclipse/jgit/api/CloneCommand;

    move-result-object v2

    const/16 v4, 0x19

    invoke-virtual {v2, v4}, Lorg/eclipse/jgit/api/CloneCommand;->setTimeout(I)Lorg/eclipse/jgit/api/GitCommand;

    move-result-object v2

    check-cast v2, Lorg/eclipse/jgit/api/CloneCommand;

    .line 332
    if-nez p3, :cond_1

    new-instance v4, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda0;

    invoke-direct {v4}, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda0;-><init>()V

    goto :goto_1

    :cond_1
    new-instance v4, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda1;

    invoke-direct {v4}, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda1;-><init>()V

    :goto_1
    invoke-virtual {v2, v4}, Lorg/eclipse/jgit/api/CloneCommand;->setTransportConfigCallback(Lorg/eclipse/jgit/api/TransportConfigCallback;)Lorg/eclipse/jgit/api/GitCommand;

    move-result-object v2

    check-cast v2, Lorg/eclipse/jgit/api/CloneCommand;

    .line 336
    const-string v4, "branch"

    invoke-virtual {p2, v4}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v5

    .line 337
    invoke-virtual {v5}, Ljava/lang/String;->isEmpty()Z

    move-result v6

    if-nez v6, :cond_2

    new-instance v6, Ljava/lang/StringBuilder;

    invoke-direct {v6}, Ljava/lang/StringBuilder;-><init>()V

    const-string v7, "refs/heads/"

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-static {v5}, Ltt/xinjian/cn/GitWorkspace;->branch(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v6, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v2, v5}, Lorg/eclipse/jgit/api/CloneCommand;->setBranch(Ljava/lang/String;)Lorg/eclipse/jgit/api/CloneCommand;

    .line 338
    :cond_2
    if-nez p3, :cond_3

    const-string v5, "shallow"

    invoke-virtual {p2, v5}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result v5

    if-eqz v5, :cond_3

    invoke-virtual {v2, v3}, Lorg/eclipse/jgit/api/CloneCommand;->setDepth(I)Lorg/eclipse/jgit/api/CloneCommand;

    .line 339
    :cond_3
    if-nez p3, :cond_4

    const-string v5, "authenticated"

    invoke-virtual {p2, v5}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result v5

    if-eqz v5, :cond_4

    invoke-direct {p0, v1}, Ltt/xinjian/cn/GitWorkspace;->credentials(Ljava/lang/String;)Lorg/eclipse/jgit/transport/CredentialsProvider;

    move-result-object v1

    invoke-virtual {v2, v1}, Lorg/eclipse/jgit/api/CloneCommand;->setCredentialsProvider(Lorg/eclipse/jgit/transport/CredentialsProvider;)Lorg/eclipse/jgit/api/GitCommand;

    .line 340
    :cond_4
    invoke-virtual {v2}, Lorg/eclipse/jgit/api/CloneCommand;->call()Lorg/eclipse/jgit/api/Git;

    move-result-object v1

    .line 341
    :try_start_0
    invoke-virtual {v1}, Lorg/eclipse/jgit/api/Git;->getRepository()Lorg/eclipse/jgit/lib/Repository;

    move-result-object v2

    .line 342
    invoke-static {v2}, Ltt/xinjian/cn/GitWorkspace;->configureRepository(Lorg/eclipse/jgit/lib/Repository;)V

    .line 343
    if-eqz p3, :cond_6

    .line 344
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object p3

    .line 345
    const-string v5, "origin"

    invoke-virtual {p3, v0, v5}, Lorg/eclipse/jgit/lib/StoredConfig;->unsetSection(Ljava/lang/String;Ljava/lang/String;)V

    .line 346
    invoke-virtual {p3, v4}, Lorg/eclipse/jgit/lib/StoredConfig;->getSubsections(Ljava/lang/String;)Ljava/util/Set;

    move-result-object v5

    invoke-interface {v5}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object v5

    :goto_2
    invoke-interface {v5}, Ljava/util/Iterator;->hasNext()Z

    move-result v6

    if-eqz v6, :cond_5

    invoke-interface {v5}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v6

    check-cast v6, Ljava/lang/String;

    .line 347
    invoke-virtual {p3, v4, v6, v0}, Lorg/eclipse/jgit/lib/StoredConfig;->unset(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 348
    const-string v7, "merge"

    invoke-virtual {p3, v4, v6, v7}, Lorg/eclipse/jgit/lib/StoredConfig;->unset(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 349
    goto :goto_2

    .line 350
    :cond_5
    invoke-virtual {p3}, Lorg/eclipse/jgit/lib/StoredConfig;->save()V

    .line 352
    :cond_6
    const-string p3, "HEAD^{tree}"

    invoke-virtual {v2, p3}, Lorg/eclipse/jgit/lib/Repository;->resolve(Ljava/lang/String;)Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object p3

    .line 353
    if-eqz p3, :cond_7

    .line 354
    invoke-static {v2, p3}, Ltt/xinjian/cn/GitWorkspace;->validateTree(Lorg/eclipse/jgit/lib/Repository;Lorg/eclipse/jgit/lib/ObjectId;)V

    .line 355
    invoke-virtual {p1}, Ltt/xinjian/cn/GitWorkspace$Job;->check()V

    .line 356
    new-instance v0, Lorg/eclipse/jgit/dircache/DirCacheCheckout;

    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/Repository;->lockDirCache()Lorg/eclipse/jgit/dircache/DirCache;

    move-result-object v4

    invoke-direct {v0, v2, v4, p3}, Lorg/eclipse/jgit/dircache/DirCacheCheckout;-><init>(Lorg/eclipse/jgit/lib/Repository;Lorg/eclipse/jgit/dircache/DirCache;Lorg/eclipse/jgit/lib/ObjectId;)V

    .line 357
    invoke-virtual {v0, v3}, Lorg/eclipse/jgit/dircache/DirCacheCheckout;->setFailOnConflict(Z)V

    .line 358
    invoke-virtual {v0}, Lorg/eclipse/jgit/dircache/DirCacheCheckout;->checkout()Z
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 360
    :cond_7
    if-eqz v1, :cond_8

    invoke-virtual {v1}, Lorg/eclipse/jgit/api/Git;->close()V

    .line 361
    :cond_8
    invoke-virtual {p1}, Ltt/xinjian/cn/GitWorkspace$Job;->seal()V

    .line 362
    iget-object p3, p0, Ltt/xinjian/cn/GitWorkspace;->projects:Ltt/xinjian/cn/ProjectFiles;

    iget-object p1, p1, Ltt/xinjian/cn/GitWorkspace$Job;->files:Ljava/io/File;

    invoke-virtual {p1}, Ljava/io/File;->getParentFile()Ljava/io/File;

    move-result-object p1

    const-string v0, "name"

    invoke-virtual {p2, v0}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p3, p1, p2}, Ltt/xinjian/cn/ProjectFiles;->publishClone(Ljava/io/File;Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object p1

    return-object p1

    .line 340
    :catchall_0
    move-exception p1

    if-eqz v1, :cond_9

    :try_start_1
    invoke-virtual {v1}, Lorg/eclipse/jgit/api/Git;->close()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    goto :goto_3

    :catchall_1
    move-exception p2

    invoke-virtual {p1, p2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_9
    :goto_3
    throw p1
.end method

.method private static commit(Lorg/eclipse/jgit/revwalk/RevWalk;Ljava/lang/String;)Lorg/eclipse/jgit/revwalk/RevCommit;
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 562
    invoke-static {p1}, Lorg/eclipse/jgit/lib/ObjectId;->isId(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_0

    .line 563
    invoke-static {p1}, Lorg/eclipse/jgit/lib/ObjectId;->fromString(Ljava/lang/String;)Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object p1

    invoke-virtual {p0, p1}, Lorg/eclipse/jgit/revwalk/RevWalk;->parseCommit(Lorg/eclipse/jgit/lib/AnyObjectId;)Lorg/eclipse/jgit/revwalk/RevCommit;

    move-result-object p0

    return-object p0

    .line 562
    :cond_0
    const-string p0, "\u63d0\u4ea4 SHA \u65e0\u6548\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0
.end method

.method private static declared-synchronized configure(Ljava/io/File;)V
    .locals 3

    const-class v0, Ltt/xinjian/cn/GitWorkspace;

    monitor-enter v0

    .line 66
    :try_start_0
    sget-boolean v1, Ltt/xinjian/cn/GitWorkspace;->configured:Z
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-eqz v1, :cond_0

    monitor-exit v0

    return-void

    .line 67
    :cond_0
    :try_start_1
    new-instance v1, Ltt/xinjian/cn/GitWorkspace$1;

    invoke-static {}, Lorg/eclipse/jgit/util/SystemReader;->getInstance()Lorg/eclipse/jgit/util/SystemReader;

    move-result-object v2

    invoke-direct {v1, v2, p0}, Ltt/xinjian/cn/GitWorkspace$1;-><init>(Lorg/eclipse/jgit/util/SystemReader;Ljava/io/File;)V

    invoke-static {v1}, Lorg/eclipse/jgit/util/SystemReader;->setInstance(Lorg/eclipse/jgit/util/SystemReader;)V

    .line 81
    const/4 p0, 0x1

    sput-boolean p0, Ltt/xinjian/cn/GitWorkspace;->configured:Z
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 82
    monitor-exit v0

    return-void

    .line 65
    :catchall_0
    move-exception p0

    :try_start_2
    monitor-exit v0
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    throw p0
.end method

.method private static configureRepository(Lorg/eclipse/jgit/lib/Repository;)V
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 366
    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object p0

    .line 367
    const-string v0, "hooksPath"

    const-string v1, "/dev/null"

    const-string v2, "core"

    const/4 v3, 0x0

    invoke-virtual {p0, v2, v3, v0, v1}, Lorg/eclipse/jgit/lib/StoredConfig;->setString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 368
    const-string v0, "symlinks"

    const/4 v1, 0x0

    invoke-virtual {p0, v2, v3, v0, v1}, Lorg/eclipse/jgit/lib/StoredConfig;->setBoolean(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Z)V

    .line 369
    const-string v0, "filemode"

    invoke-virtual {p0, v2, v3, v0, v1}, Lorg/eclipse/jgit/lib/StoredConfig;->setBoolean(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Z)V

    .line 370
    const-string v0, "gc"

    const-string v2, "auto"

    invoke-virtual {p0, v0, v3, v2, v1}, Lorg/eclipse/jgit/lib/StoredConfig;->setInt(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;I)V

    .line 371
    const-string v0, "followRedirects"

    const-string v1, "false"

    const-string v2, "http"

    invoke-virtual {p0, v2, v3, v0, v1}, Lorg/eclipse/jgit/lib/StoredConfig;->setString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 372
    const-string v0, "sslVerify"

    const/4 v1, 0x1

    invoke-virtual {p0, v2, v3, v0, v1}, Lorg/eclipse/jgit/lib/StoredConfig;->setBoolean(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Z)V

    .line 373
    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/StoredConfig;->save()V

    .line 374
    return-void
.end method

.method private static conflict(Lorg/eclipse/jgit/lib/Repository;Ljava/lang/String;)Lorg/json/JSONObject;
    .locals 8
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 616
    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/Repository;->readDirCache()Lorg/eclipse/jgit/dircache/DirCache;

    move-result-object v0

    .line 617
    new-instance v1, Lorg/json/JSONObject;

    invoke-direct {v1}, Lorg/json/JSONObject;-><init>()V

    .line 618
    const/4 v2, 0x0

    const/4 v3, 0x0

    :goto_0
    invoke-virtual {v0}, Lorg/eclipse/jgit/dircache/DirCache;->getEntryCount()I

    move-result v4

    if-ge v3, v4, :cond_3

    .line 619
    invoke-virtual {v0, v3}, Lorg/eclipse/jgit/dircache/DirCache;->getEntry(I)Lorg/eclipse/jgit/dircache/DirCacheEntry;

    move-result-object v4

    .line 620
    invoke-virtual {v4}, Lorg/eclipse/jgit/dircache/DirCacheEntry;->getPathString()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {p1, v5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5

    if-eqz v5, :cond_2

    invoke-virtual {v4}, Lorg/eclipse/jgit/dircache/DirCacheEntry;->getStage()I

    move-result v5

    if-nez v5, :cond_0

    goto :goto_1

    .line 621
    :cond_0
    invoke-virtual {v4}, Lorg/eclipse/jgit/dircache/DirCacheEntry;->getObjectId()Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object v5

    invoke-virtual {p0, v5}, Lorg/eclipse/jgit/lib/Repository;->open(Lorg/eclipse/jgit/lib/AnyObjectId;)Lorg/eclipse/jgit/lib/ObjectLoader;

    move-result-object v5

    const/high16 v6, 0x40000

    invoke-virtual {v5, v6}, Lorg/eclipse/jgit/lib/ObjectLoader;->getBytes(I)[B

    move-result-object v5

    .line 622
    new-instance v6, Ljava/lang/String;

    sget-object v7, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-direct {v6, v5, v7}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V

    .line 623
    invoke-virtual {v6, v2}, Ljava/lang/String;->indexOf(I)I

    move-result v5

    if-gez v5, :cond_1

    .line 624
    invoke-virtual {v4}, Lorg/eclipse/jgit/dircache/DirCacheEntry;->getStage()I

    move-result v4

    invoke-static {v4}, Ljava/lang/String;->valueOf(I)Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v1, v4, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    goto :goto_1

    .line 623
    :cond_1
    const-string p0, "\u4e8c\u8fdb\u5236\u51b2\u7a81\u53ef\u5728\u9009\u62e9\u89e3\u51b3\u65b9\u5f0f\u65f6\u5904\u7406\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0

    .line 618
    :cond_2
    :goto_1
    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    .line 626
    :cond_3
    return-object v1
.end method

.method private static createText(Ljava/io/File;Ljava/lang/String;)V
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 324
    invoke-virtual {p0}, Ljava/io/File;->createNewFile()Z

    move-result v0

    if-nez v0, :cond_0

    return-void

    .line 325
    :cond_0
    new-instance v0, Ljava/io/FileOutputStream;

    invoke-direct {v0, p0}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V

    :try_start_0
    sget-object p0, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {p1, p0}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p0

    invoke-virtual {v0, p0}, Ljava/io/FileOutputStream;->write([B)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    invoke-virtual {v0}, Ljava/io/FileOutputStream;->close()V

    .line 326
    return-void

    .line 325
    :catchall_0
    move-exception p0

    :try_start_1
    invoke-virtual {v0}, Ljava/io/FileOutputStream;->close()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    goto :goto_0

    :catchall_1
    move-exception p1

    invoke-virtual {p0, p1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_0
    throw p0
.end method

.method private credentials(Ljava/lang/String;)Lorg/eclipse/jgit/transport/CredentialsProvider;
    .locals 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 401
    new-instance v0, Ljava/net/URI;

    invoke-direct {v0, p1}, Ljava/net/URI;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0}, Ljava/net/URI;->getHost()Ljava/lang/String;

    move-result-object p1

    const-string v0, "github.com"

    invoke-virtual {v0, p1}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result p1

    const/4 v0, 0x0

    if-nez p1, :cond_0

    return-object v0

    .line 402
    :cond_0
    iget-object p1, p0, Ltt/xinjian/cn/GitWorkspace;->github:Ltt/xinjian/cn/GitHubAccess;

    invoke-virtual {p1}, Ltt/xinjian/cn/GitHubAccess;->token()Ljava/lang/String;

    move-result-object p1

    .line 403
    if-nez p1, :cond_1

    goto :goto_0

    :cond_1
    new-instance v0, Lorg/eclipse/jgit/transport/UsernamePasswordCredentialsProvider;

    const-string v1, "x-access-token"

    invoke-direct {v0, v1, p1}, Lorg/eclipse/jgit/transport/UsernamePasswordCredentialsProvider;-><init>(Ljava/lang/String;Ljava/lang/String;)V

    :goto_0
    return-object v0
.end method

.method private static diff(Lorg/eclipse/jgit/lib/Repository;Lorg/json/JSONObject;)Lorg/json/JSONObject;
    .locals 11
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 567
    const-string v0, "path"

    const-string v1, "commit"

    const-string v2, "mode"

    const-string v3, "work"

    invoke-virtual {p1, v2, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    .line 568
    new-instance v4, Lorg/eclipse/jgit/revwalk/RevWalk;

    invoke-direct {v4, p0}, Lorg/eclipse/jgit/revwalk/RevWalk;-><init>(Lorg/eclipse/jgit/lib/Repository;)V

    .line 570
    :try_start_0
    new-instance v5, Lorg/json/JSONObject;

    invoke-direct {v5}, Lorg/json/JSONObject;-><init>()V

    .line 571
    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v6

    const/4 v7, 0x0

    if-eqz v6, :cond_3

    .line 572
    invoke-virtual {p1, v1}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-static {v4, v1}, Ltt/xinjian/cn/GitWorkspace;->commit(Lorg/eclipse/jgit/revwalk/RevWalk;Ljava/lang/String;)Lorg/eclipse/jgit/revwalk/RevCommit;

    move-result-object v1

    .line 573
    const-string v2, "base"

    invoke-virtual {p1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    .line 574
    invoke-virtual {v2}, Ljava/lang/String;->isEmpty()Z

    move-result v3

    const/4 v6, 0x0

    if-eqz v3, :cond_1

    invoke-virtual {v1}, Lorg/eclipse/jgit/revwalk/RevCommit;->getParentCount()I

    move-result v2

    if-nez v2, :cond_0

    move-object v2, v6

    goto :goto_0

    :cond_0
    invoke-virtual {v1, v7}, Lorg/eclipse/jgit/revwalk/RevCommit;->getParent(I)Lorg/eclipse/jgit/revwalk/RevCommit;

    move-result-object v2

    invoke-virtual {v4, v2}, Lorg/eclipse/jgit/revwalk/RevWalk;->parseCommit(Lorg/eclipse/jgit/lib/AnyObjectId;)Lorg/eclipse/jgit/revwalk/RevCommit;

    move-result-object v2

    goto :goto_0

    .line 575
    :cond_1
    invoke-static {v4, v2}, Ltt/xinjian/cn/GitWorkspace;->commit(Lorg/eclipse/jgit/revwalk/RevWalk;Ljava/lang/String;)Lorg/eclipse/jgit/revwalk/RevCommit;

    move-result-object v2

    .line 576
    :goto_0
    if-nez v2, :cond_2

    goto :goto_1

    :cond_2
    invoke-virtual {v2}, Lorg/eclipse/jgit/revwalk/RevCommit;->getTree()Lorg/eclipse/jgit/revwalk/RevTree;

    move-result-object v6

    :goto_1
    invoke-static {p0, v6}, Ltt/xinjian/cn/GitWorkspace;->tree(Lorg/eclipse/jgit/lib/Repository;Lorg/eclipse/jgit/lib/ObjectId;)Lorg/eclipse/jgit/treewalk/AbstractTreeIterator;

    move-result-object v2

    .line 577
    invoke-virtual {v1}, Lorg/eclipse/jgit/revwalk/RevCommit;->getTree()Lorg/eclipse/jgit/revwalk/RevTree;

    move-result-object v3

    invoke-static {p0, v3}, Ltt/xinjian/cn/GitWorkspace;->tree(Lorg/eclipse/jgit/lib/Repository;Lorg/eclipse/jgit/lib/ObjectId;)Lorg/eclipse/jgit/treewalk/AbstractTreeIterator;

    move-result-object v3

    .line 578
    const-string v6, "message"

    invoke-virtual {v1}, Lorg/eclipse/jgit/revwalk/RevCommit;->getFullMessage()Ljava/lang/String;

    move-result-object v1

    const/16 v8, 0x1000

    invoke-static {v1, v8}, Ltt/xinjian/cn/GitWorkspace;->shortText(Ljava/lang/String;I)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v5, v6, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 579
    goto :goto_4

    :cond_3
    const-string v1, "index"

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    const-string v6, "HEAD^{tree}"

    if-eqz v1, :cond_4

    .line 580
    :try_start_1
    invoke-virtual {p0, v6}, Lorg/eclipse/jgit/lib/Repository;->resolve(Ljava/lang/String;)Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object v1

    invoke-static {p0, v1}, Ltt/xinjian/cn/GitWorkspace;->tree(Lorg/eclipse/jgit/lib/Repository;Lorg/eclipse/jgit/lib/ObjectId;)Lorg/eclipse/jgit/treewalk/AbstractTreeIterator;

    move-result-object v2

    .line 581
    new-instance v3, Lorg/eclipse/jgit/dircache/DirCacheIterator;

    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/Repository;->readDirCache()Lorg/eclipse/jgit/dircache/DirCache;

    move-result-object v1

    invoke-direct {v3, v1}, Lorg/eclipse/jgit/dircache/DirCacheIterator;-><init>(Lorg/eclipse/jgit/dircache/DirCache;)V

    goto :goto_4

    .line 582
    :cond_4
    invoke-virtual {v3, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_2

    const-string v3, "head"

    if-nez v1, :cond_6

    :try_start_2
    invoke-virtual {v3, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_5

    goto :goto_2

    .line 586
    :cond_5
    const-string p0, "\u672a\u77e5\u5dee\u5f02\u6765\u6e90\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0

    .line 583
    :cond_6
    :goto_2
    invoke-virtual {v3, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_7

    invoke-virtual {p0, v6}, Lorg/eclipse/jgit/lib/Repository;->resolve(Ljava/lang/String;)Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object v1

    invoke-static {p0, v1}, Ltt/xinjian/cn/GitWorkspace;->tree(Lorg/eclipse/jgit/lib/Repository;Lorg/eclipse/jgit/lib/ObjectId;)Lorg/eclipse/jgit/treewalk/AbstractTreeIterator;

    move-result-object v1

    move-object v2, v1

    goto :goto_3

    .line 584
    :cond_7
    new-instance v1, Lorg/eclipse/jgit/dircache/DirCacheIterator;

    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/Repository;->readDirCache()Lorg/eclipse/jgit/dircache/DirCache;

    move-result-object v2

    invoke-direct {v1, v2}, Lorg/eclipse/jgit/dircache/DirCacheIterator;-><init>(Lorg/eclipse/jgit/dircache/DirCache;)V

    move-object v2, v1

    .line 585
    :goto_3
    new-instance v3, Lorg/eclipse/jgit/treewalk/FileTreeIterator;

    invoke-direct {v3, p0}, Lorg/eclipse/jgit/treewalk/FileTreeIterator;-><init>(Lorg/eclipse/jgit/lib/Repository;)V

    .line 588
    :goto_4
    new-instance v1, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v1}, Ljava/io/ByteArrayOutputStream;-><init>()V

    .line 589
    new-instance v6, Lorg/eclipse/jgit/diff/DiffFormatter;

    invoke-direct {v6, v1}, Lorg/eclipse/jgit/diff/DiffFormatter;-><init>(Ljava/io/OutputStream;)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    .line 590
    :try_start_3
    invoke-virtual {v6, p0}, Lorg/eclipse/jgit/diff/DiffFormatter;->setRepository(Lorg/eclipse/jgit/lib/Repository;)V

    .line 591
    const-string p0, "expanded"

    invoke-virtual {p1, p0}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result p0

    if-eqz p0, :cond_8

    const/16 p0, 0x10

    goto :goto_5

    :cond_8
    const/4 p0, 0x3

    :goto_5
    invoke-virtual {v6, p0}, Lorg/eclipse/jgit/diff/DiffFormatter;->setContext(I)V

    .line 592
    const/high16 p0, 0x80000

    invoke-virtual {v6, p0}, Lorg/eclipse/jgit/diff/DiffFormatter;->setBinaryFileThreshold(I)V

    .line 593
    invoke-virtual {p1, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    .line 594
    invoke-virtual {p0}, Ljava/lang/String;->isEmpty()Z

    move-result p1

    if-nez p1, :cond_9

    .line 595
    invoke-static {p0}, Ltt/xinjian/cn/ProjectFiles;->validatePath(Ljava/lang/String;)V

    .line 596
    invoke-static {p0}, Lorg/eclipse/jgit/treewalk/filter/PathFilter;->create(Ljava/lang/String;)Lorg/eclipse/jgit/treewalk/filter/PathFilter;

    move-result-object p1

    invoke-virtual {v6, p1}, Lorg/eclipse/jgit/diff/DiffFormatter;->setPathFilter(Lorg/eclipse/jgit/treewalk/filter/TreeFilter;)V

    .line 598
    :cond_9
    invoke-virtual {v6, v2, v3}, Lorg/eclipse/jgit/diff/DiffFormatter;->scan(Lorg/eclipse/jgit/treewalk/AbstractTreeIterator;Lorg/eclipse/jgit/treewalk/AbstractTreeIterator;)Ljava/util/List;

    move-result-object p1

    .line 599
    new-instance v2, Lorg/json/JSONArray;

    invoke-direct {v2}, Lorg/json/JSONArray;-><init>()V

    .line 600
    invoke-interface {p1}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v3

    :goto_6
    invoke-interface {v3}, Ljava/util/Iterator;->hasNext()Z

    move-result v8

    if-eqz v8, :cond_b

    invoke-interface {v3}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v8

    check-cast v8, Lorg/eclipse/jgit/diff/DiffEntry;

    .line 601
    invoke-virtual {v8}, Lorg/eclipse/jgit/diff/DiffEntry;->getChangeType()Lorg/eclipse/jgit/diff/DiffEntry$ChangeType;

    move-result-object v9

    sget-object v10, Lorg/eclipse/jgit/diff/DiffEntry$ChangeType;->DELETE:Lorg/eclipse/jgit/diff/DiffEntry$ChangeType;

    if-ne v9, v10, :cond_a

    invoke-virtual {v8}, Lorg/eclipse/jgit/diff/DiffEntry;->getOldPath()Ljava/lang/String;

    move-result-object v9

    goto :goto_7

    :cond_a
    invoke-virtual {v8}, Lorg/eclipse/jgit/diff/DiffEntry;->getNewPath()Ljava/lang/String;

    move-result-object v9

    .line 602
    :goto_7
    new-instance v10, Lorg/json/JSONObject;

    invoke-direct {v10}, Lorg/json/JSONObject;-><init>()V

    invoke-virtual {v10, v0, v9}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v9

    const-string v10, "kind"

    invoke-virtual {v8}, Lorg/eclipse/jgit/diff/DiffEntry;->getChangeType()Lorg/eclipse/jgit/diff/DiffEntry$ChangeType;

    move-result-object v8

    invoke-virtual {v8}, Lorg/eclipse/jgit/diff/DiffEntry$ChangeType;->name()Ljava/lang/String;

    move-result-object v8

    invoke-virtual {v9, v10, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v8

    invoke-virtual {v2, v8}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;

    .line 603
    goto :goto_6

    .line 604
    :cond_b
    invoke-virtual {p0}, Ljava/lang/String;->isEmpty()Z

    move-result p0

    const v0, 0x28000

    if-nez p0, :cond_e

    invoke-interface {p1}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object p0

    :goto_8
    invoke-interface {p0}, Ljava/util/Iterator;->hasNext()Z

    move-result p1

    if-eqz p1, :cond_e

    invoke-interface {p0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Lorg/eclipse/jgit/diff/DiffEntry;

    .line 605
    invoke-virtual {v1}, Ljava/io/ByteArrayOutputStream;->size()I

    move-result v3

    if-le v3, v0, :cond_c

    goto :goto_9

    .line 606
    :cond_c
    invoke-virtual {p1}, Lorg/eclipse/jgit/diff/DiffEntry;->getOldMode()Lorg/eclipse/jgit/lib/FileMode;

    move-result-object v3

    sget-object v8, Lorg/eclipse/jgit/lib/FileMode;->SYMLINK:Lorg/eclipse/jgit/lib/FileMode;

    if-eq v3, v8, :cond_d

    invoke-virtual {p1}, Lorg/eclipse/jgit/diff/DiffEntry;->getNewMode()Lorg/eclipse/jgit/lib/FileMode;

    move-result-object v3

    sget-object v8, Lorg/eclipse/jgit/lib/FileMode;->SYMLINK:Lorg/eclipse/jgit/lib/FileMode;

    if-eq v3, v8, :cond_d

    invoke-virtual {v6, p1}, Lorg/eclipse/jgit/diff/DiffFormatter;->format(Lorg/eclipse/jgit/diff/DiffEntry;)V

    .line 607
    :cond_d
    goto :goto_8

    .line 608
    :cond_e
    :goto_9
    const-string p0, "files"

    invoke-virtual {v5, p0, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p0

    const-string p1, "patch"

    const-string v2, "UTF-8"

    .line 609
    invoke-virtual {v1, v2}, Ljava/io/ByteArrayOutputStream;->toString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-static {v2, v0}, Ltt/xinjian/cn/GitWorkspace;->shortText(Ljava/lang/String;I)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {p0, p1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p0

    const-string p1, "truncated"

    .line 610
    invoke-virtual {v1}, Ljava/io/ByteArrayOutputStream;->size()I

    move-result v1

    if-le v1, v0, :cond_f

    const/4 v7, 0x1

    :cond_f
    invoke-virtual {p0, p1, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object p0
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    .line 611
    :try_start_4
    invoke-virtual {v6}, Lorg/eclipse/jgit/diff/DiffFormatter;->close()V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_2

    .line 612
    invoke-virtual {v4}, Lorg/eclipse/jgit/revwalk/RevWalk;->close()V

    .line 608
    return-object p0

    .line 589
    :catchall_0
    move-exception p0

    :try_start_5
    invoke-virtual {v6}, Lorg/eclipse/jgit/diff/DiffFormatter;->close()V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_1

    goto :goto_a

    :catchall_1
    move-exception p1

    :try_start_6
    invoke-virtual {p0, p1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_a
    throw p0
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_2

    .line 568
    :catchall_2
    move-exception p0

    :try_start_7
    invoke-virtual {v4}, Lorg/eclipse/jgit/revwalk/RevWalk;->close()V
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_3

    goto :goto_b

    :catchall_3
    move-exception p1

    invoke-virtual {p0, p1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_b
    throw p0
.end method

.method private static failure(Ljava/lang/String;)Ljava/io/IOException;
    .locals 1

    .line 189
    new-instance v0, Ljava/io/IOException;

    invoke-direct {v0, p0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    return-object v0
.end method

.method private static history(Lorg/eclipse/jgit/api/Git;Lorg/json/JSONObject;)Lorg/json/JSONArray;
    .locals 8
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 520
    new-instance v0, Lorg/json/JSONArray;

    invoke-direct {v0}, Lorg/json/JSONArray;-><init>()V

    .line 521
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Git;->getRepository()Lorg/eclipse/jgit/lib/Repository;

    move-result-object p0

    .line 522
    const-string v1, "HEAD"

    invoke-virtual {p0, v1}, Lorg/eclipse/jgit/lib/Repository;->resolve(Ljava/lang/String;)Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object v2

    if-nez v2, :cond_0

    return-object v0

    .line 523
    :cond_0
    const-string v2, "offset"

    invoke-virtual {p1, v2}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;)I

    move-result v2

    const/16 v3, 0x2710

    invoke-static {v3, v2}, Ljava/lang/Math;->min(II)I

    move-result v2

    const/4 v3, 0x0

    invoke-static {v3, v2}, Ljava/lang/Math;->max(II)I

    move-result v2

    .line 524
    const-string v3, "limit"

    const/16 v4, 0x14

    invoke-virtual {p1, v3, v4}, Lorg/json/JSONObject;->optInt(Ljava/lang/String;I)I

    move-result p1

    const/16 v3, 0x1e

    invoke-static {v3, p1}, Ljava/lang/Math;->min(II)I

    move-result p1

    const/4 v3, 0x1

    invoke-static {v3, p1}, Ljava/lang/Math;->max(II)I

    move-result p1

    .line 525
    new-instance v3, Lorg/eclipse/jgit/revwalk/RevWalk;

    invoke-direct {v3, p0}, Lorg/eclipse/jgit/revwalk/RevWalk;-><init>(Lorg/eclipse/jgit/lib/Repository;)V

    .line 526
    :try_start_0
    invoke-virtual {p0, v1}, Lorg/eclipse/jgit/lib/Repository;->resolve(Ljava/lang/String;)Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object p0

    invoke-virtual {v3, p0}, Lorg/eclipse/jgit/revwalk/RevWalk;->parseCommit(Lorg/eclipse/jgit/lib/AnyObjectId;)Lorg/eclipse/jgit/revwalk/RevCommit;

    move-result-object p0

    invoke-virtual {v3, p0}, Lorg/eclipse/jgit/revwalk/RevWalk;->markStart(Lorg/eclipse/jgit/revwalk/RevCommit;)V

    .line 527
    invoke-virtual {v3}, Lorg/eclipse/jgit/revwalk/RevWalk;->iterator()Ljava/util/Iterator;

    move-result-object p0

    :goto_0
    invoke-interface {p0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-eqz v1, :cond_3

    invoke-interface {p0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Lorg/eclipse/jgit/revwalk/RevCommit;

    .line 528
    add-int/lit8 v4, v2, -0x1

    if-lez v2, :cond_1

    goto :goto_1

    .line 529
    :cond_1
    invoke-virtual {v1}, Lorg/eclipse/jgit/revwalk/RevCommit;->getAuthorIdent()Lorg/eclipse/jgit/lib/PersonIdent;

    move-result-object v2

    .line 530
    new-instance v5, Lorg/json/JSONObject;

    invoke-direct {v5}, Lorg/json/JSONObject;-><init>()V

    const-string v6, "id"

    invoke-virtual {v1}, Lorg/eclipse/jgit/revwalk/RevCommit;->getName()Ljava/lang/String;

    move-result-object v7

    invoke-virtual {v5, v6, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v5

    const-string v6, "subject"

    .line 531
    invoke-virtual {v1}, Lorg/eclipse/jgit/revwalk/RevCommit;->getShortMessage()Ljava/lang/String;

    move-result-object v1

    const/16 v7, 0xf0

    invoke-static {v1, v7}, Ltt/xinjian/cn/GitWorkspace;->shortText(Ljava/lang/String;I)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v5, v6, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const-string v5, "author"

    .line 532
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/PersonIdent;->getName()Ljava/lang/String;

    move-result-object v6

    const/16 v7, 0x78

    invoke-static {v6, v7}, Ltt/xinjian/cn/GitWorkspace;->shortText(Ljava/lang/String;I)Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v1, v5, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const-string v5, "date"

    .line 533
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/PersonIdent;->getWhenAsInstant()Ljava/time/Instant;

    move-result-object v2

    invoke-virtual {v2}, Ljava/time/Instant;->toEpochMilli()J

    move-result-wide v6

    invoke-virtual {v1, v5, v6, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object v1

    .line 530
    invoke-virtual {v0, v1}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;

    .line 534
    invoke-virtual {v0}, Lorg/json/JSONArray;->length()I

    move-result v1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-ne v1, p1, :cond_2

    goto :goto_2

    .line 535
    :cond_2
    nop

    .line 527
    :goto_1
    move v2, v4

    goto :goto_0

    .line 536
    :cond_3
    :goto_2
    invoke-virtual {v3}, Lorg/eclipse/jgit/revwalk/RevWalk;->close()V

    .line 537
    return-object v0

    .line 525
    :catchall_0
    move-exception p0

    :try_start_1
    invoke-virtual {v3}, Lorg/eclipse/jgit/revwalk/RevWalk;->close()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    goto :goto_3

    :catchall_1
    move-exception p1

    invoke-virtual {p0, p1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_3
    throw p0
.end method

.method private static init(Ltt/xinjian/cn/GitWorkspace$Job;Lorg/json/JSONObject;Ljava/io/File;)Ljava/lang/Object;
    .locals 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 305
    invoke-virtual {p2}, Ljava/io/File;->exists()Z

    move-result p2

    if-nez p2, :cond_4

    .line 306
    const-string p2, "branch"

    const-string v0, "main"

    invoke-virtual {p1, p2, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-static {p2}, Ltt/xinjian/cn/GitWorkspace;->branch(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    .line 307
    invoke-virtual {p0}, Ltt/xinjian/cn/GitWorkspace$Job;->seal()V

    .line 308
    invoke-static {}, Lorg/eclipse/jgit/api/Git;->init()Lorg/eclipse/jgit/api/InitCommand;

    move-result-object v0

    iget-object v1, p0, Ltt/xinjian/cn/GitWorkspace$Job;->files:Ljava/io/File;

    invoke-virtual {v0, v1}, Lorg/eclipse/jgit/api/InitCommand;->setDirectory(Ljava/io/File;)Lorg/eclipse/jgit/api/InitCommand;

    move-result-object v0

    invoke-virtual {v0, p2}, Lorg/eclipse/jgit/api/InitCommand;->setInitialBranch(Ljava/lang/String;)Lorg/eclipse/jgit/api/InitCommand;

    move-result-object p2

    invoke-virtual {p2}, Lorg/eclipse/jgit/api/InitCommand;->call()Lorg/eclipse/jgit/api/Git;

    move-result-object p2

    .line 309
    :try_start_0
    invoke-virtual {p2}, Lorg/eclipse/jgit/api/Git;->getRepository()Lorg/eclipse/jgit/lib/Repository;

    move-result-object v0

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->configureRepository(Lorg/eclipse/jgit/lib/Repository;)V

    .line 310
    invoke-virtual {p2}, Lorg/eclipse/jgit/api/Git;->getRepository()Lorg/eclipse/jgit/lib/Repository;

    move-result-object v0

    invoke-static {v0, p1}, Ltt/xinjian/cn/GitWorkspace;->setIdentity(Lorg/eclipse/jgit/lib/Repository;Lorg/json/JSONObject;)V

    .line 311
    const-string v0, "readme"

    invoke-virtual {p1, v0}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_0

    .line 312
    new-instance v0, Ljava/io/File;

    iget-object v1, p0, Ltt/xinjian/cn/GitWorkspace$Job;->files:Ljava/io/File;

    const-string v2, "README.md"

    invoke-direct {v0, v1, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "# "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, "title"

    const-string v3, "\u5de5\u7a0b"

    invoke-virtual {p1, v2, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    const-string v3, "[\\r\\n]"

    const-string v4, " "

    invoke-virtual {v2, v3, v4}, Ljava/lang/String;->replaceAll(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, "\n"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {v0, v1}, Ltt/xinjian/cn/GitWorkspace;->createText(Ljava/io/File;Ljava/lang/String;)V

    .line 314
    :cond_0
    const-string v0, "ignore"

    invoke-virtual {p1, v0}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_1

    .line 315
    new-instance p1, Ljava/io/File;

    iget-object p0, p0, Ltt/xinjian/cn/GitWorkspace$Job;->files:Ljava/io/File;

    const-string v0, ".gitignore"

    invoke-direct {p1, p0, v0}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    const-string p0, ".DS_Store\n.env\n.env.*\n!.env.example\n*.jks\n*.keystore\n*.p12\n*.pfx\n*.pem\n*.key\nnode_modules/\n__pycache__/\n.venv/\n*.pyc\n*.class\n.gradle/\nbuild/\ndist/\n"

    invoke-static {p1, p0}, Ltt/xinjian/cn/GitWorkspace;->createText(Ljava/io/File;Ljava/lang/String;)V

    .line 319
    :cond_1
    invoke-static {p2}, Ltt/xinjian/cn/GitWorkspace;->status(Lorg/eclipse/jgit/api/Git;)Lorg/json/JSONObject;

    move-result-object p0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 320
    if-eqz p2, :cond_2

    invoke-virtual {p2}, Lorg/eclipse/jgit/api/Git;->close()V

    .line 319
    :cond_2
    return-object p0

    .line 308
    :catchall_0
    move-exception p0

    if-eqz p2, :cond_3

    :try_start_1
    invoke-virtual {p2}, Lorg/eclipse/jgit/api/Git;->close()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    goto :goto_0

    :catchall_1
    move-exception p1

    invoke-virtual {p0, p1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_3
    :goto_0
    throw p0

    .line 305
    :cond_4
    const-string p0, "\u5de5\u7a0b\u5df2\u5305\u542b Git \u4ed3\u5e93\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0
.end method

.method private static isMerging(Lorg/eclipse/jgit/lib/Repository;)Z
    .locals 2

    .line 752
    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/Repository;->getRepositoryState()Lorg/eclipse/jgit/lib/RepositoryState;

    move-result-object v0

    sget-object v1, Lorg/eclipse/jgit/lib/RepositoryState;->MERGING:Lorg/eclipse/jgit/lib/RepositoryState;

    if-eq v0, v1, :cond_1

    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/Repository;->getRepositoryState()Lorg/eclipse/jgit/lib/RepositoryState;

    move-result-object p0

    sget-object v0, Lorg/eclipse/jgit/lib/RepositoryState;->MERGING_RESOLVED:Lorg/eclipse/jgit/lib/RepositoryState;

    if-ne p0, v0, :cond_0

    goto :goto_0

    :cond_0
    const/4 p0, 0x0

    goto :goto_1

    :cond_1
    :goto_0
    const/4 p0, 0x1

    :goto_1
    return p0
.end method

.method static synthetic lambda$busy$0(Ljava/lang/String;Ltt/xinjian/cn/GitWorkspace$Job;)Z
    .locals 1

    .line 138
    iget-boolean v0, p1, Ltt/xinjian/cn/GitWorkspace$Job;->done:Z

    if-nez v0, :cond_0

    iget-object p1, p1, Ltt/xinjian/cn/GitWorkspace$Job;->project:Ljava/lang/String;

    invoke-virtual {p1, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_0

    const/4 p0, 0x1

    goto :goto_0

    :cond_0
    const/4 p0, 0x0

    :goto_0
    return p0
.end method

.method static synthetic lambda$cloneProject$4(Lorg/eclipse/jgit/transport/Transport;)V
    .locals 1

    .line 333
    instance-of v0, p0, Lorg/eclipse/jgit/transport/TransportBundle;

    if-eqz v0, :cond_0

    .line 334
    const/4 v0, 0x1

    invoke-virtual {p0, v0}, Lorg/eclipse/jgit/transport/Transport;->setCheckFetchedObjects(Z)V

    .line 335
    return-void

    .line 333
    :cond_0
    new-instance p0, Ljava/lang/IllegalArgumentException;

    const-string v0, "Git Bundle \u683c\u5f0f\u65e0\u6548\u3002"

    invoke-direct {p0, v0}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method static synthetic lambda$locksProject$1(Ljava/lang/String;Ltt/xinjian/cn/GitWorkspace$Job;)Z
    .locals 6

    .line 142
    iget-boolean v0, p1, Ltt/xinjian/cn/GitWorkspace$Job;->done:Z

    if-nez v0, :cond_0

    iget-object v0, p1, Ltt/xinjian/cn/GitWorkspace$Job;->project:Ljava/lang/String;

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_0

    const-string v4, "resolve"

    const-string v5, "abortMerge"

    const-string v0, "init"

    const-string v1, "checkout"

    const-string v2, "pull"

    const-string v3, "merge"

    filled-new-array/range {v0 .. v5}, [Ljava/lang/String;

    move-result-object p0

    .line 143
    invoke-static {p0}, Ljava/util/Arrays;->asList([Ljava/lang/Object;)Ljava/util/List;

    move-result-object p0

    iget-object p1, p1, Ltt/xinjian/cn/GitWorkspace$Job;->operation:Ljava/lang/String;

    invoke-interface {p0, p1}, Ljava/util/List;->contains(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_0

    const/4 p0, 0x1

    goto :goto_0

    :cond_0
    const/4 p0, 0x0

    .line 142
    :goto_0
    return p0
.end method

.method private static makeCommit(Lorg/eclipse/jgit/api/Git;Lorg/json/JSONObject;)Lorg/json/JSONObject;
    .locals 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 711
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Git;->getRepository()Lorg/eclipse/jgit/lib/Repository;

    move-result-object v0

    .line 712
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Git;->status()Lorg/eclipse/jgit/api/StatusCommand;

    move-result-object v1

    invoke-virtual {v1}, Lorg/eclipse/jgit/api/StatusCommand;->call()Lorg/eclipse/jgit/api/Status;

    move-result-object v1

    .line 713
    invoke-static {v1}, Ltt/xinjian/cn/GitWorkspace;->staged(Lorg/eclipse/jgit/api/Status;)Ljava/util/Set;

    move-result-object v2

    .line 714
    invoke-virtual {v1}, Lorg/eclipse/jgit/api/Status;->getConflicting()Ljava/util/Set;

    move-result-object v3

    invoke-interface {v3}, Ljava/util/Set;->isEmpty()Z

    move-result v3

    if-eqz v3, :cond_9

    .line 715
    invoke-interface {v2}, Ljava/util/Set;->isEmpty()Z

    move-result v3

    if-eqz v3, :cond_1

    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->getRepositoryState()Lorg/eclipse/jgit/lib/RepositoryState;

    move-result-object v3

    sget-object v4, Lorg/eclipse/jgit/lib/RepositoryState;->MERGING_RESOLVED:Lorg/eclipse/jgit/lib/RepositoryState;

    if-ne v3, v4, :cond_0

    goto :goto_0

    :cond_0
    const-string p0, "\u8bf7\u5148\u6682\u5b58\u5e0c\u671b\u63d0\u4ea4\u7684\u6587\u4ef6\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0

    .line 716
    :cond_1
    :goto_0
    invoke-interface {v2}, Ljava/util/Set;->isEmpty()Z

    move-result v3

    if-nez v3, :cond_3

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->stageSignature(Lorg/eclipse/jgit/lib/Repository;)Ljava/lang/String;

    move-result-object v3

    const-string v4, "signature"

    invoke-virtual {p1, v4}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_2

    goto :goto_1

    :cond_2
    const-string p0, "\u6682\u5b58\u533a\u5df2\u53d8\u5316\uff0c\u8bf7\u91cd\u65b0\u68c0\u67e5\u63d0\u4ea4\u8303\u56f4\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0

    .line 717
    :cond_3
    :goto_1
    invoke-interface {v2}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object v2

    :cond_4
    :goto_2
    invoke-interface {v2}, Ljava/util/Iterator;->hasNext()Z

    move-result v3

    if-eqz v3, :cond_6

    invoke-interface {v2}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Ljava/lang/String;

    invoke-static {v3}, Ltt/xinjian/cn/GitWorkspace;->sensitive(Ljava/lang/String;)Z

    move-result v4

    if-eqz v4, :cond_4

    invoke-virtual {v1}, Lorg/eclipse/jgit/api/Status;->getRemoved()Ljava/util/Set;

    move-result-object v4

    invoke-interface {v4, v3}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_5

    goto :goto_2

    :cond_5
    const-string p0, "\u6682\u5b58\u533a\u542b\u654f\u611f\u6587\u4ef6\u3002\u8bf7\u5148\u53d6\u6d88\u6682\u5b58\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0

    .line 718
    :cond_6
    const-string v1, "message"

    invoke-virtual {p1, v1}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v1

    .line 719
    invoke-virtual {v1}, Ljava/lang/String;->isEmpty()Z

    move-result v2

    if-nez v2, :cond_8

    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v2

    const/16 v3, 0xfa0

    if-gt v2, v3, :cond_8

    const/4 v2, 0x0

    invoke-virtual {v1, v2}, Ljava/lang/String;->indexOf(I)I

    move-result v2

    if-gez v2, :cond_8

    .line 720
    invoke-static {v0, p1}, Ltt/xinjian/cn/GitWorkspace;->setIdentity(Lorg/eclipse/jgit/lib/Repository;Lorg/json/JSONObject;)V

    .line 721
    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object p1

    .line 722
    const-string v0, "name"

    const-string v2, "user"

    const/4 v3, 0x0

    invoke-virtual {p1, v2, v3, v0}, Lorg/eclipse/jgit/lib/StoredConfig;->getString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    const-string v4, "email"

    invoke-virtual {p1, v2, v3, v4}, Lorg/eclipse/jgit/lib/StoredConfig;->getString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 723
    if-eqz v0, :cond_7

    if-eqz p1, :cond_7

    .line 724
    new-instance v2, Lorg/eclipse/jgit/lib/PersonIdent;

    invoke-direct {v2, v0, p1}, Lorg/eclipse/jgit/lib/PersonIdent;-><init>(Ljava/lang/String;Ljava/lang/String;)V

    .line 725
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Git;->commit()Lorg/eclipse/jgit/api/CommitCommand;

    move-result-object p1

    invoke-virtual {p1, v1}, Lorg/eclipse/jgit/api/CommitCommand;->setMessage(Ljava/lang/String;)Lorg/eclipse/jgit/api/CommitCommand;

    move-result-object p1

    invoke-virtual {p1, v2}, Lorg/eclipse/jgit/api/CommitCommand;->setAuthor(Lorg/eclipse/jgit/lib/PersonIdent;)Lorg/eclipse/jgit/api/CommitCommand;

    move-result-object p1

    invoke-virtual {p1, v2}, Lorg/eclipse/jgit/api/CommitCommand;->setCommitter(Lorg/eclipse/jgit/lib/PersonIdent;)Lorg/eclipse/jgit/api/CommitCommand;

    move-result-object p1

    invoke-virtual {p1}, Lorg/eclipse/jgit/api/CommitCommand;->call()Lorg/eclipse/jgit/revwalk/RevCommit;

    move-result-object p1

    .line 726
    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->status(Lorg/eclipse/jgit/api/Git;)Lorg/json/JSONObject;

    move-result-object p0

    const-string v0, "commit"

    invoke-virtual {p1}, Lorg/eclipse/jgit/revwalk/RevCommit;->getName()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p0, v0, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p0

    return-object p0

    .line 723
    :cond_7
    const-string p0, "\u8bf7\u5148\u914d\u7f6e\u63d0\u4ea4\u59d3\u540d\u548c\u90ae\u7bb1\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0

    .line 719
    :cond_8
    const-string p0, "\u8bf7\u8f93\u5165 1 \u5230 4000 \u5b57\u7684\u63d0\u4ea4\u8bf4\u660e\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0

    .line 714
    :cond_9
    const-string p0, "\u4ecd\u6709\u672a\u89e3\u51b3\u7684\u51b2\u7a81\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0
.end method

.method private static merge(Lorg/eclipse/jgit/api/Git;Ljava/lang/String;Z)Lorg/json/JSONObject;
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 741
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Git;->getRepository()Lorg/eclipse/jgit/lib/Repository;

    move-result-object v0

    .line 742
    invoke-static {v0, p1}, Ltt/xinjian/cn/GitWorkspace;->allowedRef(Lorg/eclipse/jgit/lib/Repository;Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_1

    .line 743
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, "^{tree}"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Lorg/eclipse/jgit/lib/Repository;->resolve(Ljava/lang/String;)Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object v1

    .line 744
    invoke-static {v0, v1}, Ltt/xinjian/cn/GitWorkspace;->validateTree(Lorg/eclipse/jgit/lib/Repository;Lorg/eclipse/jgit/lib/ObjectId;)V

    .line 745
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Git;->merge()Lorg/eclipse/jgit/api/MergeCommand;

    move-result-object v1

    invoke-virtual {v0, p1}, Lorg/eclipse/jgit/lib/Repository;->exactRef(Ljava/lang/String;)Lorg/eclipse/jgit/lib/Ref;

    move-result-object p1

    invoke-virtual {v1, p1}, Lorg/eclipse/jgit/api/MergeCommand;->include(Lorg/eclipse/jgit/lib/Ref;)Lorg/eclipse/jgit/api/MergeCommand;

    move-result-object p1

    .line 746
    if-eqz p2, :cond_0

    sget-object p2, Lorg/eclipse/jgit/api/MergeCommand$FastForwardMode;->FF_ONLY:Lorg/eclipse/jgit/api/MergeCommand$FastForwardMode;

    goto :goto_0

    :cond_0
    sget-object p2, Lorg/eclipse/jgit/api/MergeCommand$FastForwardMode;->FF:Lorg/eclipse/jgit/api/MergeCommand$FastForwardMode;

    :goto_0
    invoke-virtual {p1, p2}, Lorg/eclipse/jgit/api/MergeCommand;->setFastForward(Lorg/eclipse/jgit/api/MergeCommand$FastForwardMode;)Lorg/eclipse/jgit/api/MergeCommand;

    move-result-object p1

    .line 747
    const/4 p2, 0x0

    invoke-virtual {p1, p2}, Lorg/eclipse/jgit/api/MergeCommand;->setCommit(Z)Lorg/eclipse/jgit/api/MergeCommand;

    move-result-object p1

    invoke-virtual {p1}, Lorg/eclipse/jgit/api/MergeCommand;->call()Lorg/eclipse/jgit/api/MergeResult;

    move-result-object p1

    .line 748
    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->status(Lorg/eclipse/jgit/api/Git;)Lorg/json/JSONObject;

    move-result-object p0

    invoke-virtual {p1}, Lorg/eclipse/jgit/api/MergeResult;->getMergeStatus()Lorg/eclipse/jgit/api/MergeResult$MergeStatus;

    move-result-object p1

    invoke-virtual {p1}, Lorg/eclipse/jgit/api/MergeResult$MergeStatus;->name()Ljava/lang/String;

    move-result-object p1

    const-string p2, "mergeResult"

    invoke-virtual {p0, p2, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p0

    return-object p0

    .line 742
    :cond_1
    const-string p0, "\u76ee\u6807\u5206\u652f\u4e0d\u5b58\u5728\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0
.end method

.method private static message(Ltt/xinjian/cn/GitWorkspace$Job;Ljava/lang/Throwable;)Ljava/lang/String;
    .locals 1

    .line 192
    iget-boolean v0, p0, Ltt/xinjian/cn/GitWorkspace$Job;->oversized:Z

    if-eqz v0, :cond_0

    const-string p0, "Git \u5bf9\u8c61\u8d85\u8fc7 128 MiB \u9650\u5236\u3002"

    return-object p0

    .line 193
    :cond_0
    iget-boolean p0, p0, Ltt/xinjian/cn/GitWorkspace$Job;->cancelled:Z

    if-eqz p0, :cond_1

    const-string p0, "\u64cd\u4f5c\u5df2\u53d6\u6d88\u3002"

    return-object p0

    .line 194
    :cond_1
    instance-of p0, p1, Ljava/lang/LinkageError;

    if-eqz p0, :cond_2

    new-instance p0, Ljava/lang/StringBuilder;

    invoke-direct {p0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v0, "\u5f53\u524d Android \u7f3a\u5c11 Git \u5f15\u64ce\u6240\u9700\u7ec4\u4ef6\uff1a"

    invoke-virtual {p0, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p1}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 195
    :cond_2
    invoke-virtual {p1}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object p0

    .line 196
    if-nez p0, :cond_3

    const-string p0, "Git \u64cd\u4f5c\u5931\u8d25\u3002"

    return-object p0

    .line 197
    :cond_3
    invoke-virtual {p1}, Ljava/lang/Throwable;->getCause()Ljava/lang/Throwable;

    move-result-object p1

    .line 198
    instance-of v0, p1, Ljava/net/UnknownHostException;

    if-eqz v0, :cond_4

    const-string p0, "\u65e0\u6cd5\u89e3\u6790\u8fdc\u7a0b\u4e3b\u673a\uff0c\u8bf7\u68c0\u67e5\u7f51\u7edc\u3002"

    return-object p0

    .line 199
    :cond_4
    instance-of v0, p1, Ljavax/net/ssl/SSLException;

    if-eqz v0, :cond_5

    const-string p0, "\u65e0\u6cd5\u9a8c\u8bc1\u8fdc\u7a0b HTTPS \u8fde\u63a5\u3002"

    return-object p0

    .line 200
    :cond_5
    instance-of p1, p1, Ljava/net/SocketTimeoutException;

    if-eqz p1, :cond_6

    const-string p0, "\u8fdc\u7a0b Git \u8fde\u63a5\u8d85\u65f6\u3002"

    return-object p0

    .line 201
    :cond_6
    const-string p1, "(?i)https?://[^\\s]+"

    const-string v0, "[\u8fdc\u7a0b\u5730\u5740]"

    invoke-virtual {p0, p1, v0}, Ljava/lang/String;->replaceAll(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    .line 202
    const-string p1, "\\b(?:github_pat_[\\w]{20,}|gh[pousr]_[A-Za-z0-9]{24,})"

    const-string v0, "[\u51ed\u636e]"

    invoke-virtual {p0, p1, v0}, Ljava/lang/String;->replaceAll(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    .line 203
    const-string p1, "[\\r\\n\\p{Cntrl}]"

    const-string v0, " "

    invoke-virtual {p0, p1, v0}, Ljava/lang/String;->replaceAll(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    .line 204
    const/16 p1, 0xf0

    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v0

    invoke-static {p1, v0}, Ljava/lang/Math;->min(II)I

    move-result p1

    const/4 v0, 0x0

    invoke-virtual {p0, v0, p1}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private mutate(Lorg/eclipse/jgit/api/Git;Lorg/json/JSONObject;Ltt/xinjian/cn/GitWorkspace$Job;)Ljava/lang/Object;
    .locals 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 630
    invoke-virtual {p1}, Lorg/eclipse/jgit/api/Git;->getRepository()Lorg/eclipse/jgit/lib/Repository;

    move-result-object v0

    .line 632
    const-string v1, "fetch"

    iget-object v2, p3, Ltt/xinjian/cn/GitWorkspace$Job;->operation:Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_a

    const-string v1, "pull"

    iget-object v2, p3, Ltt/xinjian/cn/GitWorkspace$Job;->operation:Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_a

    const-string v1, "push"

    iget-object v2, p3, Ltt/xinjian/cn/GitWorkspace$Job;->operation:Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_0

    goto/16 :goto_5

    .line 635
    :cond_0
    invoke-virtual {p3}, Ltt/xinjian/cn/GitWorkspace$Job;->seal()V

    .line 636
    iget-object p3, p3, Ltt/xinjian/cn/GitWorkspace$Job;->operation:Ljava/lang/String;

    invoke-virtual {p3}, Ljava/lang/String;->hashCode()I

    move-result v1

    const/4 v2, 0x1

    const/4 v3, 0x0

    sparse-switch v1, :sswitch_data_0

    :cond_1
    goto/16 :goto_0

    :sswitch_0
    const-string v1, "checkout"

    invoke-virtual {p3, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p3

    if-eqz p3, :cond_1

    const/16 p3, 0x8

    goto/16 :goto_1

    :sswitch_1
    const-string v1, "resolve"

    invoke-virtual {p3, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p3

    if-eqz p3, :cond_1

    const/16 p3, 0xb

    goto/16 :goto_1

    :sswitch_2
    const-string v1, "createBranch"

    invoke-virtual {p3, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p3

    if-eqz p3, :cond_1

    const/4 p3, 0x5

    goto/16 :goto_1

    :sswitch_3
    const-string v1, "merge"

    invoke-virtual {p3, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p3

    if-eqz p3, :cond_1

    const/16 p3, 0x9

    goto :goto_1

    :sswitch_4
    const-string v1, "add"

    invoke-virtual {p3, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p3

    if-eqz p3, :cond_1

    const/4 p3, 0x0

    goto :goto_1

    :sswitch_5
    const-string v1, "identity"

    invoke-virtual {p3, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p3

    if-eqz p3, :cond_1

    const/4 p3, 0x3

    goto :goto_1

    :sswitch_6
    const-string v1, "unstage"

    invoke-virtual {p3, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p3

    if-eqz p3, :cond_1

    const/4 p3, 0x2

    goto :goto_1

    :sswitch_7
    const-string v1, "renameBranch"

    invoke-virtual {p3, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p3

    if-eqz p3, :cond_1

    const/4 p3, 0x6

    goto :goto_1

    :sswitch_8
    const-string v1, "remote"

    invoke-virtual {p3, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p3

    if-eqz p3, :cond_1

    const/16 p3, 0xa

    goto :goto_1

    :sswitch_9
    const-string v1, "abortMerge"

    invoke-virtual {p3, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p3

    if-eqz p3, :cond_1

    const/16 p3, 0xc

    goto :goto_1

    :sswitch_a
    const-string v1, "deleteBranch"

    invoke-virtual {p3, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p3

    if-eqz p3, :cond_1

    const/4 p3, 0x7

    goto :goto_1

    :sswitch_b
    const-string v1, "commit"

    invoke-virtual {p3, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p3

    if-eqz p3, :cond_1

    const/4 p3, 0x4

    goto :goto_1

    :sswitch_c
    const-string v1, "addAll"

    invoke-virtual {p3, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p3

    if-eqz p3, :cond_1

    const/4 p3, 0x1

    goto :goto_1

    :goto_0
    const/4 p3, -0x1

    :goto_1
    const-string v1, "HEAD"

    const-string v4, "branch"

    packed-switch p3, :pswitch_data_0

    .line 698
    const-string p1, "\u672a\u77e5 Git \u64cd\u4f5c\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1

    .line 694
    :pswitch_0
    const-string p3, "confirmed"

    invoke-virtual {p2, p3}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result p2

    if-eqz p2, :cond_2

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->isMerging(Lorg/eclipse/jgit/lib/Repository;)Z

    move-result p2

    if-eqz p2, :cond_2

    .line 696
    invoke-virtual {p1}, Lorg/eclipse/jgit/api/Git;->reset()Lorg/eclipse/jgit/api/ResetCommand;

    move-result-object p2

    sget-object p3, Lorg/eclipse/jgit/api/ResetCommand$ResetType;->HARD:Lorg/eclipse/jgit/api/ResetCommand$ResetType;

    invoke-virtual {p2, p3}, Lorg/eclipse/jgit/api/ResetCommand;->setMode(Lorg/eclipse/jgit/api/ResetCommand$ResetType;)Lorg/eclipse/jgit/api/ResetCommand;

    move-result-object p2

    invoke-virtual {p2, v1}, Lorg/eclipse/jgit/api/ResetCommand;->setRef(Ljava/lang/String;)Lorg/eclipse/jgit/api/ResetCommand;

    move-result-object p2

    invoke-virtual {p2}, Lorg/eclipse/jgit/api/ResetCommand;->call()Lorg/eclipse/jgit/lib/Ref;

    .line 697
    goto/16 :goto_4

    .line 694
    :cond_2
    const-string p1, "\u8bf7\u786e\u8ba4\u4e2d\u6b62\u5f53\u524d\u5408\u5e76\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1

    .line 691
    :pswitch_1
    invoke-static {p1, p2}, Ltt/xinjian/cn/GitWorkspace;->resolveConflict(Lorg/eclipse/jgit/api/Git;Lorg/json/JSONObject;)V

    .line 692
    goto/16 :goto_4

    .line 688
    :pswitch_2
    const-string p3, "url"

    invoke-virtual {p2, p3}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-static {p2}, Ltt/xinjian/cn/GitWorkspace;->remoteUrl(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-static {v0, p2}, Ltt/xinjian/cn/GitWorkspace;->setRemote(Lorg/eclipse/jgit/lib/Repository;Ljava/lang/String;)V

    .line 689
    goto/16 :goto_4

    .line 685
    :pswitch_3
    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->clean(Lorg/eclipse/jgit/api/Git;)V

    .line 686
    const-string p3, "ref"

    invoke-virtual {p2, p3}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-static {p1, p2, v3}, Ltt/xinjian/cn/GitWorkspace;->merge(Lorg/eclipse/jgit/api/Git;Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object p1

    return-object p1

    .line 677
    :pswitch_4
    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->clean(Lorg/eclipse/jgit/api/Git;)V

    .line 678
    invoke-virtual {p2, v4}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-static {p2}, Ltt/xinjian/cn/GitWorkspace;->branch(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    .line 679
    new-instance p3, Ljava/lang/StringBuilder;

    invoke-direct {p3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "refs/heads/"

    invoke-virtual {p3, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p3

    invoke-virtual {p3, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p3

    invoke-virtual {p3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p3

    invoke-virtual {v0, p3}, Lorg/eclipse/jgit/lib/Repository;->exactRef(Ljava/lang/String;)Lorg/eclipse/jgit/lib/Ref;

    move-result-object p3

    .line 680
    if-eqz p3, :cond_3

    .line 681
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-interface {p3}, Lorg/eclipse/jgit/lib/Ref;->getName()Ljava/lang/String;

    move-result-object p3

    invoke-virtual {v1, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p3

    const-string v1, "^{tree}"

    invoke-virtual {p3, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p3

    invoke-virtual {p3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p3

    invoke-virtual {v0, p3}, Lorg/eclipse/jgit/lib/Repository;->resolve(Ljava/lang/String;)Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object p3

    invoke-static {v0, p3}, Ltt/xinjian/cn/GitWorkspace;->validateTree(Lorg/eclipse/jgit/lib/Repository;Lorg/eclipse/jgit/lib/ObjectId;)V

    .line 682
    invoke-virtual {p1}, Lorg/eclipse/jgit/api/Git;->checkout()Lorg/eclipse/jgit/api/CheckoutCommand;

    move-result-object p3

    invoke-virtual {p3, p2}, Lorg/eclipse/jgit/api/CheckoutCommand;->setName(Ljava/lang/String;)Lorg/eclipse/jgit/api/CheckoutCommand;

    move-result-object p2

    invoke-virtual {p2}, Lorg/eclipse/jgit/api/CheckoutCommand;->call()Lorg/eclipse/jgit/lib/Ref;

    .line 683
    goto/16 :goto_4

    .line 680
    :cond_3
    const-string p1, "\u672c\u5730\u5206\u652f\u4e0d\u5b58\u5728\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1

    .line 674
    :pswitch_5
    invoke-virtual {p1}, Lorg/eclipse/jgit/api/Git;->branchDelete()Lorg/eclipse/jgit/api/DeleteBranchCommand;

    move-result-object p3

    invoke-virtual {p2, v4}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-static {p2}, Ltt/xinjian/cn/GitWorkspace;->branch(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    filled-new-array {p2}, [Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p3, p2}, Lorg/eclipse/jgit/api/DeleteBranchCommand;->setBranchNames([Ljava/lang/String;)Lorg/eclipse/jgit/api/DeleteBranchCommand;

    move-result-object p2

    invoke-virtual {p2, v3}, Lorg/eclipse/jgit/api/DeleteBranchCommand;->setForce(Z)Lorg/eclipse/jgit/api/DeleteBranchCommand;

    move-result-object p2

    invoke-virtual {p2}, Lorg/eclipse/jgit/api/DeleteBranchCommand;->call()Ljava/util/List;

    .line 675
    goto/16 :goto_4

    .line 671
    :pswitch_6
    invoke-virtual {p1}, Lorg/eclipse/jgit/api/Git;->branchRename()Lorg/eclipse/jgit/api/RenameBranchCommand;

    move-result-object p3

    invoke-virtual {p2, v4}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->branch(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p3, v0}, Lorg/eclipse/jgit/api/RenameBranchCommand;->setOldName(Ljava/lang/String;)Lorg/eclipse/jgit/api/RenameBranchCommand;

    move-result-object p3

    const-string v0, "target"

    invoke-virtual {p2, v0}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-static {p2}, Ltt/xinjian/cn/GitWorkspace;->branch(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p3, p2}, Lorg/eclipse/jgit/api/RenameBranchCommand;->setNewName(Ljava/lang/String;)Lorg/eclipse/jgit/api/RenameBranchCommand;

    move-result-object p2

    invoke-virtual {p2}, Lorg/eclipse/jgit/api/RenameBranchCommand;->call()Lorg/eclipse/jgit/lib/Ref;

    .line 672
    goto/16 :goto_4

    .line 664
    :pswitch_7
    invoke-virtual {p2, v4}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p3

    invoke-static {p3}, Ltt/xinjian/cn/GitWorkspace;->branch(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p3

    .line 665
    const-string v1, "start"

    invoke-virtual {p2, v1}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    .line 666
    invoke-virtual {p2}, Ljava/lang/String;->isEmpty()Z

    move-result v1

    if-nez v1, :cond_5

    invoke-static {p2}, Lorg/eclipse/jgit/lib/ObjectId;->isId(Ljava/lang/String;)Z

    move-result v1

    if-nez v1, :cond_5

    invoke-static {v0, p2}, Ltt/xinjian/cn/GitWorkspace;->allowedRef(Lorg/eclipse/jgit/lib/Repository;Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_4

    goto :goto_2

    :cond_4
    const-string p1, "\u627e\u4e0d\u5230\u8d77\u59cb\u5f15\u7528\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1

    .line 667
    :cond_5
    :goto_2
    invoke-virtual {p2}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_6

    invoke-virtual {p1}, Lorg/eclipse/jgit/api/Git;->branchCreate()Lorg/eclipse/jgit/api/CreateBranchCommand;

    move-result-object p2

    invoke-virtual {p2, p3}, Lorg/eclipse/jgit/api/CreateBranchCommand;->setName(Ljava/lang/String;)Lorg/eclipse/jgit/api/CreateBranchCommand;

    move-result-object p2

    invoke-virtual {p2}, Lorg/eclipse/jgit/api/CreateBranchCommand;->call()Lorg/eclipse/jgit/lib/Ref;

    goto/16 :goto_4

    .line 668
    :cond_6
    invoke-virtual {p1}, Lorg/eclipse/jgit/api/Git;->branchCreate()Lorg/eclipse/jgit/api/CreateBranchCommand;

    move-result-object v0

    invoke-virtual {v0, p3}, Lorg/eclipse/jgit/api/CreateBranchCommand;->setName(Ljava/lang/String;)Lorg/eclipse/jgit/api/CreateBranchCommand;

    move-result-object p3

    invoke-virtual {p3, p2}, Lorg/eclipse/jgit/api/CreateBranchCommand;->setStartPoint(Ljava/lang/String;)Lorg/eclipse/jgit/api/CreateBranchCommand;

    move-result-object p2

    invoke-virtual {p2}, Lorg/eclipse/jgit/api/CreateBranchCommand;->call()Lorg/eclipse/jgit/lib/Ref;

    .line 669
    goto/16 :goto_4

    .line 662
    :pswitch_8
    invoke-static {p1, p2}, Ltt/xinjian/cn/GitWorkspace;->makeCommit(Lorg/eclipse/jgit/api/Git;Lorg/json/JSONObject;)Lorg/json/JSONObject;

    move-result-object p1

    return-object p1

    .line 659
    :pswitch_9
    invoke-static {v0, p2}, Ltt/xinjian/cn/GitWorkspace;->setIdentity(Lorg/eclipse/jgit/lib/Repository;Lorg/json/JSONObject;)V

    .line 660
    goto/16 :goto_4

    .line 653
    :pswitch_a
    invoke-static {p2}, Ltt/xinjian/cn/GitWorkspace;->path(Lorg/json/JSONObject;)Ljava/lang/String;

    move-result-object p2

    .line 654
    invoke-virtual {p1}, Lorg/eclipse/jgit/api/Git;->status()Lorg/eclipse/jgit/api/StatusCommand;

    move-result-object p3

    invoke-virtual {p3}, Lorg/eclipse/jgit/api/StatusCommand;->call()Lorg/eclipse/jgit/api/Status;

    move-result-object p3

    invoke-virtual {p3}, Lorg/eclipse/jgit/api/Status;->getConflicting()Ljava/util/Set;

    move-result-object p3

    invoke-interface {p3, p2}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result p3

    if-nez p3, :cond_8

    .line 655
    invoke-virtual {v0, v1}, Lorg/eclipse/jgit/lib/Repository;->resolve(Ljava/lang/String;)Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object p3

    if-nez p3, :cond_7

    invoke-virtual {p1}, Lorg/eclipse/jgit/api/Git;->rm()Lorg/eclipse/jgit/api/RmCommand;

    move-result-object p3

    invoke-virtual {p3, v2}, Lorg/eclipse/jgit/api/RmCommand;->setCached(Z)Lorg/eclipse/jgit/api/RmCommand;

    move-result-object p3

    invoke-virtual {p3, p2}, Lorg/eclipse/jgit/api/RmCommand;->addFilepattern(Ljava/lang/String;)Lorg/eclipse/jgit/api/RmCommand;

    move-result-object p2

    invoke-virtual {p2}, Lorg/eclipse/jgit/api/RmCommand;->call()Lorg/eclipse/jgit/dircache/DirCache;

    goto :goto_4

    .line 656
    :cond_7
    invoke-virtual {p1}, Lorg/eclipse/jgit/api/Git;->reset()Lorg/eclipse/jgit/api/ResetCommand;

    move-result-object p3

    invoke-virtual {p3, v1}, Lorg/eclipse/jgit/api/ResetCommand;->setRef(Ljava/lang/String;)Lorg/eclipse/jgit/api/ResetCommand;

    move-result-object p3

    invoke-virtual {p3, p2}, Lorg/eclipse/jgit/api/ResetCommand;->addPath(Ljava/lang/String;)Lorg/eclipse/jgit/api/ResetCommand;

    move-result-object p2

    invoke-virtual {p2}, Lorg/eclipse/jgit/api/ResetCommand;->call()Lorg/eclipse/jgit/lib/Ref;

    .line 657
    goto :goto_4

    .line 654
    :cond_8
    const-string p1, "\u8bf7\u5148\u89e3\u51b3\u8be5\u6587\u4ef6\u7684\u5408\u5e76\u51b2\u7a81\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1

    .line 641
    :pswitch_b
    invoke-virtual {p1}, Lorg/eclipse/jgit/api/Git;->status()Lorg/eclipse/jgit/api/StatusCommand;

    move-result-object p2

    invoke-virtual {p2}, Lorg/eclipse/jgit/api/StatusCommand;->call()Lorg/eclipse/jgit/api/Status;

    move-result-object p2

    .line 642
    new-instance p3, Ljava/util/TreeSet;

    invoke-virtual {p2}, Lorg/eclipse/jgit/api/Status;->getModified()Ljava/util/Set;

    move-result-object v0

    invoke-direct {p3, v0}, Ljava/util/TreeSet;-><init>(Ljava/util/Collection;)V

    .line 643
    invoke-virtual {p2}, Lorg/eclipse/jgit/api/Status;->getMissing()Ljava/util/Set;

    move-result-object v0

    invoke-interface {p3, v0}, Ljava/util/Set;->addAll(Ljava/util/Collection;)Z

    .line 644
    invoke-virtual {p2}, Lorg/eclipse/jgit/api/Status;->getUntracked()Ljava/util/Set;

    move-result-object p2

    invoke-interface {p3, p2}, Ljava/util/Set;->addAll(Ljava/util/Collection;)Z

    .line 645
    new-instance p2, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda4;

    invoke-direct {p2}, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda4;-><init>()V

    invoke-interface {p3, p2}, Ljava/util/Set;->removeIf(Ljava/util/function/Predicate;)Z

    .line 646
    invoke-interface {p3}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object p2

    :goto_3
    invoke-interface {p2}, Ljava/util/Iterator;->hasNext()Z

    move-result p3

    if-eqz p3, :cond_9

    invoke-interface {p2}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object p3

    check-cast p3, Ljava/lang/String;

    .line 647
    invoke-static {p3}, Ltt/xinjian/cn/ProjectFiles;->validatePath(Ljava/lang/String;)V

    .line 648
    invoke-static {p1, p3}, Ltt/xinjian/cn/GitWorkspace;->stage(Lorg/eclipse/jgit/api/Git;Ljava/lang/String;)V

    .line 649
    goto :goto_3

    .line 650
    :cond_9
    goto :goto_4

    .line 638
    :pswitch_c
    invoke-static {p2}, Ltt/xinjian/cn/GitWorkspace;->path(Lorg/json/JSONObject;)Ljava/lang/String;

    move-result-object p2

    invoke-static {p1, p2}, Ltt/xinjian/cn/GitWorkspace;->stage(Lorg/eclipse/jgit/api/Git;Ljava/lang/String;)V

    .line 639
    nop

    .line 700
    :goto_4
    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->status(Lorg/eclipse/jgit/api/Git;)Lorg/json/JSONObject;

    move-result-object p1

    return-object p1

    .line 633
    :cond_a
    :goto_5
    invoke-direct {p0, p1, p2, p3}, Ltt/xinjian/cn/GitWorkspace;->sync(Lorg/eclipse/jgit/api/Git;Lorg/json/JSONObject;Ltt/xinjian/cn/GitWorkspace$Job;)Lorg/json/JSONObject;

    move-result-object p1

    return-object p1

    nop

    :sswitch_data_0
    .sparse-switch
        -0x54ca46c0 -> :sswitch_c
        -0x50c0d6c9 -> :sswitch_b
        -0x4a7394d3 -> :sswitch_a
        -0x4a71f118 -> :sswitch_9
        -0x37b507ba -> :sswitch_8
        -0x1e639d80 -> :sswitch_7
        -0x108713fb -> :sswitch_6
        -0x8178f42 -> :sswitch_5
        0x178a1 -> :sswitch_4
        0x62fa438 -> :sswitch_3
        0x3e6405be -> :sswitch_2
        0x416881ec -> :sswitch_1
        0x5b9b4d46 -> :sswitch_0
    .end sparse-switch

    :pswitch_data_0
    .packed-switch 0x0
        :pswitch_c
        :pswitch_b
        :pswitch_a
        :pswitch_9
        :pswitch_8
        :pswitch_7
        :pswitch_6
        :pswitch_5
        :pswitch_4
        :pswitch_3
        :pswitch_2
        :pswitch_1
        :pswitch_0
    .end packed-switch
.end method

.method private static network(Lorg/eclipse/jgit/transport/Transport;)V
    .locals 3

    .line 377
    const/4 v0, 0x1

    invoke-virtual {p0, v0}, Lorg/eclipse/jgit/transport/Transport;->setCheckFetchedObjects(Z)V

    .line 378
    instance-of v0, p0, Lorg/eclipse/jgit/transport/TransportHttp;

    if-eqz v0, :cond_0

    .line 379
    invoke-virtual {p0}, Lorg/eclipse/jgit/transport/Transport;->getURI()Lorg/eclipse/jgit/transport/URIish;

    move-result-object v0

    invoke-virtual {v0}, Lorg/eclipse/jgit/transport/URIish;->getHost()Ljava/lang/String;

    move-result-object v0

    .line 380
    new-instance v1, Lorg/eclipse/jgit/transport/http/JDKHttpConnectionFactory;

    invoke-direct {v1}, Lorg/eclipse/jgit/transport/http/JDKHttpConnectionFactory;-><init>()V

    .line 381
    check-cast p0, Lorg/eclipse/jgit/transport/TransportHttp;

    new-instance v2, Ltt/xinjian/cn/GitWorkspace$2;

    invoke-direct {v2, v0, v1}, Ltt/xinjian/cn/GitWorkspace$2;-><init>(Ljava/lang/String;Lorg/eclipse/jgit/transport/http/JDKHttpConnectionFactory;)V

    invoke-virtual {p0, v2}, Lorg/eclipse/jgit/transport/TransportHttp;->setHttpConnectionFactory(Lorg/eclipse/jgit/transport/http/HttpConnectionFactory;)V

    .line 398
    return-void

    .line 378
    :cond_0
    new-instance p0, Ljava/lang/IllegalArgumentException;

    const-string v0, "\u4ec5\u5141\u8bb8 HTTPS Git \u8fde\u63a5\u3002"

    invoke-direct {p0, v0}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method private static path(Lorg/json/JSONObject;)Ljava/lang/String;
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 429
    const-string v0, "path"

    invoke-virtual {p0, v0}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    .line 430
    invoke-static {p0}, Ltt/xinjian/cn/ProjectFiles;->validatePath(Ljava/lang/String;)V

    .line 431
    return-object p0
.end method

.method static remoteUrl(Ljava/lang/String;)Ljava/lang/String;
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 407
    new-instance v0, Ljava/net/URI;

    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    invoke-direct {v0, p0}, Ljava/net/URI;-><init>(Ljava/lang/String;)V

    .line 408
    invoke-virtual {v0}, Ljava/net/URI;->getHost()Ljava/lang/String;

    move-result-object p0

    .line 409
    invoke-virtual {v0}, Ljava/net/URI;->getRawPath()Ljava/lang/String;

    move-result-object v1

    .line 410
    const-string v2, "https"

    invoke-virtual {v0}, Ljava/net/URI;->getScheme()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v2, v3}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result v2

    if-eqz v2, :cond_1

    if-eqz p0, :cond_1

    const-string v2, "."

    invoke-virtual {p0, v2}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v2

    if-eqz v2, :cond_1

    .line 411
    const-string v2, "[0-9.]+"

    invoke-virtual {p0, v2}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v2

    if-nez v2, :cond_1

    const-string v2, ".local"

    invoke-virtual {p0, v2}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v2

    if-nez v2, :cond_1

    const-string v2, ".localhost"

    invoke-virtual {p0, v2}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v2

    if-nez v2, :cond_1

    .line 412
    const-string v2, ".internal"

    invoke-virtual {p0, v2}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result p0

    if-nez p0, :cond_1

    invoke-virtual {v0}, Ljava/net/URI;->getPort()I

    move-result p0

    const/4 v2, -0x1

    if-eq p0, v2, :cond_0

    invoke-virtual {v0}, Ljava/net/URI;->getPort()I

    move-result p0

    const/16 v2, 0x1bb

    if-ne p0, v2, :cond_1

    .line 413
    :cond_0
    invoke-virtual {v0}, Ljava/net/URI;->getRawUserInfo()Ljava/lang/String;

    move-result-object p0

    if-nez p0, :cond_1

    invoke-virtual {v0}, Ljava/net/URI;->getRawQuery()Ljava/lang/String;

    move-result-object p0

    if-nez p0, :cond_1

    invoke-virtual {v0}, Ljava/net/URI;->getRawFragment()Ljava/lang/String;

    move-result-object p0

    if-nez p0, :cond_1

    if-eqz v1, :cond_1

    .line 414
    const-string p0, "/[A-Za-z0-9_.~/-]{1,500}"

    invoke-virtual {v1, p0}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result p0

    if-eqz p0, :cond_1

    const-string p0, "//"

    invoke-virtual {v1, p0}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result p0

    if-nez p0, :cond_1

    .line 415
    invoke-virtual {v0}, Ljava/net/URI;->normalize()Ljava/net/URI;

    move-result-object p0

    invoke-virtual {p0}, Ljava/net/URI;->getRawPath()Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_1

    const-string p0, "/."

    invoke-virtual {v1, p0}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result p0

    if-nez p0, :cond_1

    .line 418
    invoke-virtual {v0}, Ljava/net/URI;->toASCIIString()Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 416
    :cond_1
    const-string p0, "\u8bf7\u8f93\u5165\u4e0d\u542b\u8d26\u53f7\u3001\u4ee4\u724c\u6216\u53c2\u6570\u7684 HTTPS Git \u4ed3\u5e93\u5730\u5740\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0
.end method

.method private static resolveConflict(Lorg/eclipse/jgit/api/Git;Lorg/json/JSONObject;)V
    .locals 6
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 756
    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->path(Lorg/json/JSONObject;)Ljava/lang/String;

    move-result-object v0

    .line 757
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Git;->status()Lorg/eclipse/jgit/api/StatusCommand;

    move-result-object v1

    invoke-virtual {v1}, Lorg/eclipse/jgit/api/StatusCommand;->call()Lorg/eclipse/jgit/api/Status;

    move-result-object v1

    invoke-virtual {v1}, Lorg/eclipse/jgit/api/Status;->getConflicting()Ljava/util/Set;

    move-result-object v1

    invoke-interface {v1, v0}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_7

    .line 758
    const-string v1, "side"

    const-string v2, "manual"

    invoke-virtual {p1, v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 759
    invoke-virtual {v2, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_0

    .line 760
    invoke-static {p0, v0}, Ltt/xinjian/cn/GitWorkspace;->stage(Lorg/eclipse/jgit/api/Git;Ljava/lang/String;)V

    .line 761
    return-void

    .line 763
    :cond_0
    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->sensitive(Ljava/lang/String;)Z

    move-result v1

    if-nez v1, :cond_6

    .line 765
    const-string v1, "ours"

    invoke-virtual {v1, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    const/4 v2, 0x2

    if-eqz v1, :cond_1

    const/4 p1, 0x2

    goto :goto_0

    .line 766
    :cond_1
    const-string v1, "theirs"

    invoke-virtual {v1, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_5

    const/4 p1, 0x3

    .line 768
    :goto_0
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Git;->getRepository()Lorg/eclipse/jgit/lib/Repository;

    move-result-object v1

    invoke-virtual {v1}, Lorg/eclipse/jgit/lib/Repository;->readDirCache()Lorg/eclipse/jgit/dircache/DirCache;

    move-result-object v1

    .line 769
    const/4 v3, 0x0

    :goto_1
    invoke-virtual {v1}, Lorg/eclipse/jgit/dircache/DirCache;->getEntryCount()I

    move-result v4

    if-ge v3, v4, :cond_4

    .line 770
    invoke-virtual {v1, v3}, Lorg/eclipse/jgit/dircache/DirCache;->getEntry(I)Lorg/eclipse/jgit/dircache/DirCacheEntry;

    move-result-object v4

    .line 771
    invoke-virtual {v4}, Lorg/eclipse/jgit/dircache/DirCacheEntry;->getPathString()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v5, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5

    if-eqz v5, :cond_3

    invoke-virtual {v4}, Lorg/eclipse/jgit/dircache/DirCacheEntry;->getStage()I

    move-result v4

    if-ne v4, p1, :cond_3

    .line 772
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Git;->checkout()Lorg/eclipse/jgit/api/CheckoutCommand;

    move-result-object v1

    if-ne p1, v2, :cond_2

    sget-object p1, Lorg/eclipse/jgit/api/CheckoutCommand$Stage;->OURS:Lorg/eclipse/jgit/api/CheckoutCommand$Stage;

    goto :goto_2

    .line 773
    :cond_2
    sget-object p1, Lorg/eclipse/jgit/api/CheckoutCommand$Stage;->THEIRS:Lorg/eclipse/jgit/api/CheckoutCommand$Stage;

    .line 772
    :goto_2
    invoke-virtual {v1, p1}, Lorg/eclipse/jgit/api/CheckoutCommand;->setStage(Lorg/eclipse/jgit/api/CheckoutCommand$Stage;)Lorg/eclipse/jgit/api/CheckoutCommand;

    move-result-object p1

    .line 773
    invoke-virtual {p1, v0}, Lorg/eclipse/jgit/api/CheckoutCommand;->addPath(Ljava/lang/String;)Lorg/eclipse/jgit/api/CheckoutCommand;

    move-result-object p1

    invoke-virtual {p1}, Lorg/eclipse/jgit/api/CheckoutCommand;->call()Lorg/eclipse/jgit/lib/Ref;

    .line 774
    invoke-static {p0, v0}, Ltt/xinjian/cn/GitWorkspace;->stage(Lorg/eclipse/jgit/api/Git;Ljava/lang/String;)V

    .line 775
    return-void

    .line 769
    :cond_3
    add-int/lit8 v3, v3, 0x1

    goto :goto_1

    .line 778
    :cond_4
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Git;->rm()Lorg/eclipse/jgit/api/RmCommand;

    move-result-object p0

    invoke-virtual {p0, v0}, Lorg/eclipse/jgit/api/RmCommand;->addFilepattern(Ljava/lang/String;)Lorg/eclipse/jgit/api/RmCommand;

    move-result-object p0

    invoke-virtual {p0}, Lorg/eclipse/jgit/api/RmCommand;->call()Lorg/eclipse/jgit/dircache/DirCache;

    .line 779
    return-void

    .line 767
    :cond_5
    const-string p0, "\u672a\u77e5\u51b2\u7a81\u89e3\u51b3\u65b9\u5f0f\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0

    .line 763
    :cond_6
    const-string p0, "\u6b64\u6587\u4ef6\u53ef\u80fd\u542b\u6709\u5bc6\u94a5\uff0c\u8bf7\u5728\u786e\u8ba4\u5b89\u5168\u540e\u624b\u52a8\u5904\u7406\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0

    .line 757
    :cond_7
    const-string p0, "\u8be5\u6587\u4ef6\u6ca1\u6709\u5408\u5e76\u51b2\u7a81\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0
.end method

.method private run(Ltt/xinjian/cn/GitWorkspace$Job;Lorg/json/JSONObject;)Ljava/lang/Object;
    .locals 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 208
    iget-object v0, p1, Ltt/xinjian/cn/GitWorkspace$Job;->files:Ljava/io/File;

    if-nez v0, :cond_0

    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace;->github:Ltt/xinjian/cn/GitHubAccess;

    iget-object p1, p1, Ltt/xinjian/cn/GitWorkspace$Job;->operation:Ljava/lang/String;

    invoke-virtual {v0, p1, p2}, Ltt/xinjian/cn/GitHubAccess;->dispatch(Ljava/lang/String;Lorg/json/JSONObject;)Ljava/lang/Object;

    move-result-object p1

    return-object p1

    .line 209
    :cond_0
    const-string v0, "clone"

    iget-object v1, p1, Ltt/xinjian/cn/GitWorkspace$Job;->operation:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_1

    const/4 v0, 0x0

    invoke-direct {p0, p1, p2, v0}, Ltt/xinjian/cn/GitWorkspace;->cloneProject(Ltt/xinjian/cn/GitWorkspace$Job;Lorg/json/JSONObject;Ljava/io/File;)Ljava/lang/Object;

    move-result-object p1

    return-object p1

    .line 210
    :cond_1
    const-string v0, "bundle"

    iget-object v1, p1, Ltt/xinjian/cn/GitWorkspace$Job;->operation:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_3

    .line 211
    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace;->projects:Ltt/xinjian/cn/ProjectFiles;

    const-string v1, "token"

    invoke-virtual {p2, v1}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ltt/xinjian/cn/ProjectFiles;->takeBundle(Ljava/lang/String;)Ljava/io/File;

    move-result-object v0

    .line 213
    :try_start_0
    new-instance v1, Ljava/io/BufferedInputStream;

    new-instance v2, Ljava/io/FileInputStream;

    invoke-direct {v2, v0}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V

    invoke-direct {v1, v2}, Ljava/io/BufferedInputStream;-><init>(Ljava/io/InputStream;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    .line 214
    const/16 v2, 0x10

    :try_start_1
    new-array v3, v2, [B

    .line 215
    invoke-virtual {v1, v3}, Ljava/io/BufferedInputStream;->read([B)I

    move-result v4

    if-ne v4, v2, :cond_2

    new-instance v2, Ljava/lang/String;

    sget-object v4, Ljava/nio/charset/StandardCharsets;->US_ASCII:Ljava/nio/charset/Charset;

    invoke-direct {v2, v3, v4}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V

    const-string v3, "# v[23] git bundle\\n"

    invoke-virtual {v2, v3}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v2
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    if-eqz v2, :cond_2

    .line 218
    :try_start_2
    invoke-virtual {v1}, Ljava/io/BufferedInputStream;->close()V

    .line 219
    invoke-direct {p0, p1, p2, v0}, Ltt/xinjian/cn/GitWorkspace;->cloneProject(Ltt/xinjian/cn/GitWorkspace$Job;Lorg/json/JSONObject;Ljava/io/File;)Ljava/lang/Object;

    move-result-object p1
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    .line 220
    invoke-virtual {v0}, Ljava/io/File;->delete()Z

    .line 219
    return-object p1

    .line 216
    :cond_2
    :try_start_3
    const-string p1, "\u8bf7\u9009\u62e9\u6807\u51c6 Git Bundle \u6587\u4ef6\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    .line 213
    :catchall_0
    move-exception p1

    :try_start_4
    invoke-virtual {v1}, Ljava/io/BufferedInputStream;->close()V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_1

    goto :goto_0

    :catchall_1
    move-exception p2

    :try_start_5
    invoke-virtual {p1, p2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_0
    throw p1
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_2

    .line 220
    :catchall_2
    move-exception p1

    invoke-virtual {v0}, Ljava/io/File;->delete()Z

    throw p1

    .line 222
    :cond_3
    const-string v0, "search"

    iget-object v1, p1, Ltt/xinjian/cn/GitWorkspace$Job;->operation:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_4

    invoke-static {p1, p2}, Ltt/xinjian/cn/GitWorkspace;->search(Ltt/xinjian/cn/GitWorkspace$Job;Lorg/json/JSONObject;)Lorg/json/JSONObject;

    move-result-object p1

    return-object p1

    .line 223
    :cond_4
    new-instance v0, Ljava/io/File;

    iget-object v1, p1, Ltt/xinjian/cn/GitWorkspace$Job;->files:Ljava/io/File;

    const-string v2, ".git"

    invoke-direct {v0, v1, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 224
    invoke-virtual {v0}, Ljava/io/File;->exists()Z

    move-result v1

    if-eqz v1, :cond_6

    invoke-virtual {v0}, Ljava/io/File;->isDirectory()Z

    move-result v1

    if-eqz v1, :cond_5

    invoke-virtual {v0}, Ljava/io/File;->getCanonicalFile()Ljava/io/File;

    move-result-object v1

    invoke-virtual {v0}, Ljava/io/File;->getAbsoluteFile()Ljava/io/File;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/io/File;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_5

    goto :goto_1

    .line 225
    :cond_5
    const-string p1, "Git \u5143\u6570\u636e\u76ee\u5f55\u65e0\u6548\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1

    .line 227
    :cond_6
    :goto_1
    const-string v1, "init"

    iget-object v2, p1, Ltt/xinjian/cn/GitWorkspace$Job;->operation:Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_7

    invoke-static {p1, p2, v0}, Ltt/xinjian/cn/GitWorkspace;->init(Ltt/xinjian/cn/GitWorkspace$Job;Lorg/json/JSONObject;Ljava/io/File;)Ljava/lang/Object;

    move-result-object p1

    return-object p1

    .line 228
    :cond_7
    invoke-virtual {v0}, Ljava/io/File;->isDirectory()Z

    move-result v1

    const/4 v2, 0x0

    const-string v3, "status"

    if-nez v1, :cond_8

    iget-object v1, p1, Ltt/xinjian/cn/GitWorkspace$Job;->operation:Ljava/lang/String;

    invoke-virtual {v3, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_8

    new-instance p1, Lorg/json/JSONObject;

    invoke-direct {p1}, Lorg/json/JSONObject;-><init>()V

    const-string p2, "initialized"

    invoke-virtual {p1, p2, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object p1

    return-object p1

    .line 229
    :cond_8
    new-instance v1, Lorg/eclipse/jgit/storage/file/FileRepositoryBuilder;

    invoke-direct {v1}, Lorg/eclipse/jgit/storage/file/FileRepositoryBuilder;-><init>()V

    invoke-virtual {v1, v0}, Lorg/eclipse/jgit/storage/file/FileRepositoryBuilder;->setGitDir(Ljava/io/File;)Lorg/eclipse/jgit/lib/BaseRepositoryBuilder;

    move-result-object v0

    check-cast v0, Lorg/eclipse/jgit/storage/file/FileRepositoryBuilder;

    iget-object v1, p1, Ltt/xinjian/cn/GitWorkspace$Job;->files:Ljava/io/File;

    invoke-virtual {v0, v1}, Lorg/eclipse/jgit/storage/file/FileRepositoryBuilder;->setWorkTree(Ljava/io/File;)Lorg/eclipse/jgit/lib/BaseRepositoryBuilder;

    move-result-object v0

    check-cast v0, Lorg/eclipse/jgit/storage/file/FileRepositoryBuilder;

    const/4 v1, 0x1

    invoke-virtual {v0, v1}, Lorg/eclipse/jgit/storage/file/FileRepositoryBuilder;->setMustExist(Z)Lorg/eclipse/jgit/lib/BaseRepositoryBuilder;

    move-result-object v0

    check-cast v0, Lorg/eclipse/jgit/storage/file/FileRepositoryBuilder;

    invoke-virtual {v0}, Lorg/eclipse/jgit/storage/file/FileRepositoryBuilder;->build()Lorg/eclipse/jgit/lib/Repository;

    move-result-object v0

    .line 230
    :try_start_6
    new-instance v4, Lorg/eclipse/jgit/api/Git;

    invoke-direct {v4, v0}, Lorg/eclipse/jgit/api/Git;-><init>(Lorg/eclipse/jgit/lib/Repository;)V

    .line 231
    iget-object v5, p1, Ltt/xinjian/cn/GitWorkspace$Job;->operation:Ljava/lang/String;

    invoke-virtual {v5}, Ljava/lang/String;->hashCode()I

    move-result v6

    sparse-switch v6, :sswitch_data_0

    :cond_9
    goto :goto_2

    :sswitch_0
    const-string v1, "diff"

    invoke-virtual {v5, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_9

    const/4 v2, 0x2

    goto :goto_3

    :sswitch_1
    const-string v2, "log"

    invoke-virtual {v5, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_9

    const/4 v2, 0x1

    goto :goto_3

    :sswitch_2
    const-string v1, "branches"

    invoke-virtual {v5, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_9

    const/4 v2, 0x3

    goto :goto_3

    :sswitch_3
    const-string v1, "conflict"

    invoke-virtual {v5, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_9

    const/4 v2, 0x4

    goto :goto_3

    :sswitch_4
    invoke-virtual {v5, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_9

    goto :goto_3

    :goto_2
    const/4 v2, -0x1

    :goto_3
    packed-switch v2, :pswitch_data_0

    .line 237
    invoke-direct {p0, v4, p2, p1}, Ltt/xinjian/cn/GitWorkspace;->mutate(Lorg/eclipse/jgit/api/Git;Lorg/json/JSONObject;Ltt/xinjian/cn/GitWorkspace$Job;)Ljava/lang/Object;

    move-result-object p1

    goto :goto_4

    .line 236
    :pswitch_0
    invoke-static {p2}, Ltt/xinjian/cn/GitWorkspace;->path(Lorg/json/JSONObject;)Ljava/lang/String;

    move-result-object p1

    invoke-static {v0, p1}, Ltt/xinjian/cn/GitWorkspace;->conflict(Lorg/eclipse/jgit/lib/Repository;Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object p1
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_3

    .line 239
    if-eqz v0, :cond_a

    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->close()V

    .line 236
    :cond_a
    return-object p1

    .line 235
    :pswitch_1
    :try_start_7
    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->branches(Lorg/eclipse/jgit/lib/Repository;)Lorg/json/JSONArray;

    move-result-object p1
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_3

    .line 239
    if-eqz v0, :cond_b

    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->close()V

    .line 235
    :cond_b
    return-object p1

    .line 234
    :pswitch_2
    :try_start_8
    invoke-static {v0, p2}, Ltt/xinjian/cn/GitWorkspace;->diff(Lorg/eclipse/jgit/lib/Repository;Lorg/json/JSONObject;)Lorg/json/JSONObject;

    move-result-object p1
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_3

    .line 239
    if-eqz v0, :cond_c

    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->close()V

    .line 234
    :cond_c
    return-object p1

    .line 233
    :pswitch_3
    :try_start_9
    invoke-static {v4, p2}, Ltt/xinjian/cn/GitWorkspace;->history(Lorg/eclipse/jgit/api/Git;Lorg/json/JSONObject;)Lorg/json/JSONArray;

    move-result-object p1
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_3

    .line 239
    if-eqz v0, :cond_d

    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->close()V

    .line 233
    :cond_d
    return-object p1

    .line 232
    :pswitch_4
    :try_start_a
    invoke-static {v4}, Ltt/xinjian/cn/GitWorkspace;->status(Lorg/eclipse/jgit/api/Git;)Lorg/json/JSONObject;

    move-result-object p1
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_3

    .line 239
    if-eqz v0, :cond_e

    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->close()V

    .line 232
    :cond_e
    return-object p1

    .line 239
    :goto_4
    if-eqz v0, :cond_f

    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->close()V

    .line 237
    :cond_f
    return-object p1

    .line 229
    :catchall_3
    move-exception p1

    if-eqz v0, :cond_10

    :try_start_b
    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->close()V
    :try_end_b
    .catchall {:try_start_b .. :try_end_b} :catchall_4

    goto :goto_5

    :catchall_4
    move-exception p2

    invoke-virtual {p1, p2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_10
    :goto_5
    throw p1

    :sswitch_data_0
    .sparse-switch
        -0x3532300e -> :sswitch_4
        -0x2292d42e -> :sswitch_3
        -0x183ae30 -> :sswitch_2
        0x1a344 -> :sswitch_1
        0x2f0c05 -> :sswitch_0
    .end sparse-switch

    :pswitch_data_0
    .packed-switch 0x0
        :pswitch_4
        :pswitch_3
        :pswitch_2
        :pswitch_1
        :pswitch_0
    .end packed-switch
.end method

.method private static search(Ltt/xinjian/cn/GitWorkspace$Job;Lorg/json/JSONObject;)Lorg/json/JSONObject;
    .locals 19
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 243
    move-object/from16 v1, p0

    move-object/from16 v0, p1

    const-string v2, "query"

    invoke-virtual {v0, v2}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    .line 244
    invoke-virtual {v2}, Ljava/lang/String;->isEmpty()Z

    move-result v3

    if-nez v3, :cond_13

    invoke-virtual {v2}, Ljava/lang/String;->length()I

    move-result v3

    const/16 v4, 0x80

    if-gt v3, v4, :cond_13

    const-string v3, "\n"

    invoke-virtual {v2, v3}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v3

    if-nez v3, :cond_13

    .line 245
    const-string v3, "folder"

    invoke-virtual {v0, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    .line 246
    invoke-virtual {v3}, Ljava/lang/String;->isEmpty()Z

    move-result v4

    if-nez v4, :cond_0

    invoke-static {v3}, Ltt/xinjian/cn/ProjectFiles;->validatePath(Ljava/lang/String;)V

    .line 247
    :cond_0
    iget-object v4, v1, Ltt/xinjian/cn/GitWorkspace$Job;->files:Ljava/io/File;

    new-instance v5, Ljava/io/File;

    invoke-direct {v5, v4, v3}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 248
    invoke-virtual {v5}, Ljava/io/File;->isDirectory()Z

    move-result v3

    if-eqz v3, :cond_12

    invoke-virtual {v5}, Ljava/io/File;->getCanonicalFile()Ljava/io/File;

    move-result-object v3

    invoke-virtual {v5}, Ljava/io/File;->getAbsoluteFile()Ljava/io/File;

    move-result-object v6

    invoke-virtual {v3, v6}, Ljava/io/File;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_12

    .line 251
    const-string v3, "caseSensitive"

    invoke-virtual {v0, v3}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result v3

    const/4 v6, 0x0

    if-eqz v3, :cond_1

    const/4 v3, 0x0

    goto :goto_0

    .line 252
    :cond_1
    const/16 v3, 0x42

    .line 253
    :goto_0
    invoke-static {v2}, Ljava/util/regex/Pattern;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    .line 254
    const-string v7, "whole"

    invoke-virtual {v0, v7}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result v7

    if-eqz v7, :cond_2

    new-instance v7, Ljava/lang/StringBuilder;

    invoke-direct {v7}, Ljava/lang/StringBuilder;-><init>()V

    const-string v8, "(?<![\\p{L}\\p{N}_])"

    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v7, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v7, "(?![\\p{L}\\p{N}_])"

    invoke-virtual {v2, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    .line 255
    :cond_2
    invoke-static {v2, v3}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;I)Ljava/util/regex/Pattern;

    move-result-object v2

    .line 256
    const-string v3, "file"

    invoke-virtual {v0, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    sget-object v3, Ljava/util/Locale;->ROOT:Ljava/util/Locale;

    invoke-virtual {v0, v3}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object v3

    .line 257
    new-instance v7, Ljava/util/ArrayDeque;

    invoke-direct {v7}, Ljava/util/ArrayDeque;-><init>()V

    .line 258
    invoke-interface {v7, v5}, Ljava/util/Deque;->add(Ljava/lang/Object;)Z

    .line 259
    new-instance v5, Lorg/json/JSONArray;

    invoke-direct {v5}, Lorg/json/JSONArray;-><init>()V

    .line 260
    nop

    .line 261
    nop

    .line 262
    const-string v0, "\u641c\u7d22\u5de5\u7a0b\u6587\u4ef6"

    invoke-virtual {v1, v0, v6}, Ltt/xinjian/cn/GitWorkspace$Job;->beginTask(Ljava/lang/String;I)V

    const-wide/16 v8, 0x0

    const/4 v0, 0x0

    .line 263
    :goto_1
    invoke-interface {v7}, Ljava/util/Deque;->isEmpty()Z

    move-result v10

    const/4 v11, 0x1

    if-nez v10, :cond_11

    invoke-virtual {v5}, Lorg/json/JSONArray;->length()I

    move-result v10

    const/16 v12, 0x1f4

    if-ge v10, v12, :cond_11

    const/16 v10, 0x1000

    if-ge v0, v10, :cond_11

    const-wide/32 v13, 0x2000000

    cmp-long v15, v8, v13

    if-gtz v15, :cond_11

    .line 264
    invoke-virtual/range {p0 .. p0}, Ltt/xinjian/cn/GitWorkspace$Job;->check()V

    .line 265
    invoke-interface {v7}, Ljava/util/Deque;->removeFirst()Ljava/lang/Object;

    move-result-object v13

    check-cast v13, Ljava/io/File;

    .line 266
    add-int/lit8 v14, v0, 0x1

    if-le v14, v11, :cond_4

    invoke-virtual {v13}, Ljava/io/File;->getCanonicalFile()Ljava/io/File;

    move-result-object v0

    invoke-virtual {v13}, Ljava/io/File;->getAbsoluteFile()Ljava/io/File;

    move-result-object v15

    invoke-virtual {v0, v15}, Ljava/io/File;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_3

    .line 267
    invoke-virtual {v13}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object v0

    const-string v15, "(?i)(\\.git|node_modules|dist|build|target|\\.gradle|\\.venv|__pycache__)"

    invoke-virtual {v0, v15}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_4

    move-object/from16 v17, v2

    goto/16 :goto_c

    .line 266
    :cond_3
    move-object/from16 v17, v2

    goto/16 :goto_c

    .line 268
    :cond_4
    invoke-virtual {v13}, Ljava/io/File;->isDirectory()Z

    move-result v0

    if-eqz v0, :cond_8

    .line 269
    invoke-virtual {v13}, Ljava/io/File;->listFiles()[Ljava/io/File;

    move-result-object v0

    .line 270
    if-eqz v0, :cond_7

    .line 271
    new-instance v11, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda5;

    invoke-direct {v11}, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda5;-><init>()V

    invoke-static {v11}, Ljava/util/Comparator;->comparing(Ljava/util/function/Function;)Ljava/util/Comparator;

    move-result-object v11

    invoke-static {v0, v11}, Ljava/util/Arrays;->sort([Ljava/lang/Object;Ljava/util/Comparator;)V

    .line 272
    array-length v11, v0

    const/4 v12, 0x0

    :goto_2
    if-ge v12, v11, :cond_6

    aget-object v13, v0, v12

    invoke-interface {v7}, Ljava/util/Deque;->size()I

    move-result v15

    if-ge v15, v10, :cond_5

    invoke-interface {v7, v13}, Ljava/util/Deque;->addLast(Ljava/lang/Object;)V

    :cond_5
    add-int/lit8 v12, v12, 0x1

    goto :goto_2

    :cond_6
    move-object/from16 v17, v2

    goto/16 :goto_c

    .line 270
    :cond_7
    move-object/from16 v17, v2

    goto/16 :goto_c

    .line 276
    :cond_8
    invoke-virtual {v13}, Ljava/io/File;->length()J

    move-result-wide v15

    const-wide/32 v17, 0x100000

    cmp-long v0, v15, v17

    if-gtz v0, :cond_10

    invoke-virtual {v13}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object v0

    sget-object v10, Ljava/util/Locale;->ROOT:Ljava/util/Locale;

    invoke-virtual {v0, v10}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v0, v3}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v0

    if-nez v0, :cond_9

    move-object/from16 v17, v2

    goto/16 :goto_c

    .line 277
    :cond_9
    invoke-virtual {v4}, Ljava/io/File;->toPath()Ljava/nio/file/Path;

    move-result-object v0

    invoke-virtual {v13}, Ljava/io/File;->toPath()Ljava/nio/file/Path;

    move-result-object v10

    invoke-interface {v0, v10}, Ljava/nio/file/Path;->relativize(Ljava/nio/file/Path;)Ljava/nio/file/Path;

    move-result-object v0

    invoke-interface {v0}, Ljava/nio/file/Path;->toString()Ljava/lang/String;

    move-result-object v0

    .line 278
    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->sensitive(Ljava/lang/String;)Z

    move-result v10

    if-eqz v10, :cond_a

    move-object/from16 v17, v2

    goto/16 :goto_c

    .line 279
    :cond_a
    :try_start_0
    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->validatePath(Ljava/lang/String;)V
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_2

    .line 280
    invoke-virtual {v13}, Ljava/io/File;->length()J

    move-result-wide v15

    add-long/2addr v8, v15

    .line 281
    invoke-virtual {v1, v11}, Ltt/xinjian/cn/GitWorkspace$Job;->update(I)V

    .line 282
    new-instance v10, Lorg/json/JSONArray;

    invoke-direct {v10}, Lorg/json/JSONArray;-><init>()V

    .line 283
    :try_start_1
    new-instance v15, Ljava/io/BufferedReader;

    new-instance v12, Ljava/io/InputStreamReader;

    new-instance v6, Ljava/io/FileInputStream;

    invoke-direct {v6, v13}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V

    sget-object v13, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    .line 284
    invoke-virtual {v13}, Ljava/nio/charset/Charset;->newDecoder()Ljava/nio/charset/CharsetDecoder;

    move-result-object v13

    invoke-direct {v12, v6, v13}, Ljava/io/InputStreamReader;-><init>(Ljava/io/InputStream;Ljava/nio/charset/CharsetDecoder;)V

    invoke-direct {v15, v12}, Ljava/io/BufferedReader;-><init>(Ljava/io/Reader;)V
    :try_end_1
    .catch Ljava/nio/charset/CharacterCodingException; {:try_start_1 .. :try_end_1} :catch_1

    .line 286
    nop

    .line 287
    const/4 v6, 0x0

    .line 288
    :goto_3
    :try_start_2
    invoke-virtual {v15}, Ljava/io/BufferedReader;->readLine()Ljava/lang/String;

    move-result-object v12

    if-eqz v12, :cond_e

    .line 289
    add-int/2addr v6, v11

    rem-int/lit16 v13, v6, 0x80
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    if-nez v13, :cond_b

    :try_start_3
    invoke-virtual/range {p0 .. p0}, Ltt/xinjian/cn/GitWorkspace$Job;->check()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    goto :goto_4

    .line 283
    :catchall_0
    move-exception v0

    move-object v1, v0

    move-object/from16 v17, v2

    goto/16 :goto_9

    .line 290
    :cond_b
    :goto_4
    const/4 v13, 0x0

    :try_start_4
    invoke-virtual {v12, v13}, Ljava/lang/String;->indexOf(I)I

    move-result v17

    if-ltz v17, :cond_c

    move-object/from16 v17, v2

    goto :goto_6

    .line 291
    :cond_c
    invoke-virtual {v2, v12}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object v13

    .line 292
    invoke-virtual {v13}, Ljava/util/regex/Matcher;->find()Z

    move-result v17

    if-eqz v17, :cond_d

    invoke-virtual {v10}, Lorg/json/JSONArray;->length()I

    move-result v17

    invoke-virtual {v5}, Lorg/json/JSONArray;->length()I

    move-result v18

    add-int v11, v17, v18

    const/16 v1, 0x1f4

    if-ge v11, v1, :cond_d

    .line 293
    invoke-virtual {v13}, Ljava/util/regex/Matcher;->start()I

    move-result v11

    add-int/lit8 v11, v11, -0x2c

    const/4 v1, 0x0

    invoke-static {v1, v11}, Ljava/lang/Math;->max(II)I

    move-result v11

    .line 294
    new-instance v1, Lorg/json/JSONObject;

    invoke-direct {v1}, Lorg/json/JSONObject;-><init>()V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_2

    move-object/from16 v17, v2

    :try_start_5
    const-string v2, "path"

    invoke-virtual {v1, v2, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const-string v2, "line"

    invoke-virtual {v1, v2, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v1

    const-string v2, "column"

    invoke-virtual {v13}, Ljava/util/regex/Matcher;->start()I

    move-result v13

    const/16 v18, 0x1

    add-int/lit8 v13, v13, 0x1

    invoke-virtual {v1, v2, v13}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v1

    const-string v2, "text"

    .line 295
    invoke-virtual {v12, v11}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v11

    const/16 v12, 0xc8

    invoke-static {v11, v12}, Ltt/xinjian/cn/GitWorkspace;->shortText(Ljava/lang/String;I)Ljava/lang/String;

    move-result-object v11

    invoke-virtual {v1, v2, v11}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    .line 294
    invoke-virtual {v10, v1}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;

    goto :goto_5

    .line 292
    :cond_d
    move-object/from16 v17, v2

    .line 297
    :goto_5
    move-object/from16 v1, p0

    move-object/from16 v2, v17

    const/4 v11, 0x1

    goto :goto_3

    .line 288
    :cond_e
    move-object/from16 v17, v2

    const/4 v11, 0x0

    .line 298
    :goto_6
    if-nez v11, :cond_f

    const/4 v13, 0x0

    :goto_7
    invoke-virtual {v10}, Lorg/json/JSONArray;->length()I

    move-result v0

    if-ge v13, v0, :cond_f

    invoke-virtual {v10, v13}, Lorg/json/JSONArray;->get(I)Ljava/lang/Object;

    move-result-object v0

    invoke-virtual {v5, v0}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_1

    add-int/lit8 v13, v13, 0x1

    goto :goto_7

    .line 283
    :catchall_1
    move-exception v0

    goto :goto_8

    .line 299
    :cond_f
    :try_start_6
    invoke-virtual {v15}, Ljava/io/BufferedReader;->close()V
    :try_end_6
    .catch Ljava/nio/charset/CharacterCodingException; {:try_start_6 .. :try_end_6} :catch_0

    goto :goto_b

    :catch_0
    move-exception v0

    goto :goto_b

    .line 283
    :catchall_2
    move-exception v0

    move-object/from16 v17, v2

    :goto_8
    move-object v1, v0

    :goto_9
    :try_start_7
    invoke-virtual {v15}, Ljava/io/BufferedReader;->close()V
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_3

    goto :goto_a

    :catchall_3
    move-exception v0

    move-object v2, v0

    :try_start_8
    invoke-virtual {v1, v2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_a
    throw v1
    :try_end_8
    .catch Ljava/nio/charset/CharacterCodingException; {:try_start_8 .. :try_end_8} :catch_0

    .line 299
    :catch_1
    move-exception v0

    move-object/from16 v17, v2

    .line 300
    :goto_b
    move-object/from16 v1, p0

    move v0, v14

    move-object/from16 v2, v17

    const/4 v6, 0x0

    goto/16 :goto_1

    .line 279
    :catch_2
    move-exception v0

    move-object/from16 v17, v2

    goto :goto_c

    .line 276
    :cond_10
    move-object/from16 v17, v2

    .line 263
    :goto_c
    move-object/from16 v1, p0

    move v0, v14

    move-object/from16 v2, v17

    const/4 v6, 0x0

    goto/16 :goto_1

    .line 301
    :cond_11
    new-instance v0, Lorg/json/JSONObject;

    invoke-direct {v0}, Lorg/json/JSONObject;-><init>()V

    const-string v1, "matches"

    invoke-virtual {v0, v1, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    invoke-interface {v7}, Ljava/util/Deque;->isEmpty()Z

    move-result v1

    const/4 v2, 0x1

    xor-int/2addr v1, v2

    const-string v2, "truncated"

    invoke-virtual {v0, v2, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v0

    return-object v0

    .line 249
    :cond_12
    const-string v0, "\u641c\u7d22\u76ee\u5f55\u4e0d\u5b58\u5728\u3002"

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object v0

    throw v0

    .line 244
    :cond_13
    const-string v0, "\u8bf7\u8f93\u5165 1 \u5230 128 \u5b57\u7684\u641c\u7d22\u8bcd\u3002"

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object v0

    throw v0
.end method

.method private static sensitive(Ljava/lang/String;)Z
    .locals 5

    .line 458
    sget-object v0, Ljava/util/Locale;->ROOT:Ljava/util/Locale;

    invoke-virtual {p0, v0}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object p0

    const-string v0, "/"

    invoke-virtual {p0, v0}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object p0

    array-length v0, p0

    const/4 v1, 0x0

    const/4 v2, 0x0

    :goto_0
    if-ge v2, v0, :cond_3

    aget-object v3, p0, v2

    .line 459
    const-string v4, ".local"

    invoke-virtual {v3, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v4

    if-nez v4, :cond_2

    const-string v4, ".env"

    invoke-virtual {v3, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v4

    if-nez v4, :cond_2

    .line 460
    const-string v4, ".env."

    invoke-virtual {v3, v4}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v4

    if-eqz v4, :cond_0

    const-string v4, ".env.example"

    invoke-virtual {v3, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v4

    if-eqz v4, :cond_2

    .line 461
    :cond_0
    const-string v4, ".*\\.(jks|keystore|p12|pfx|pem|key)"

    invoke-virtual {v3, v4}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v4

    if-nez v4, :cond_2

    .line 462
    const-string v4, "id_rsa"

    invoke-virtual {v3, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v4

    if-nez v4, :cond_2

    const-string v4, "id_ed25519"

    invoke-virtual {v3, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_1

    goto :goto_1

    .line 458
    :cond_1
    add-int/lit8 v2, v2, 0x1

    goto :goto_0

    .line 462
    :cond_2
    :goto_1
    const/4 p0, 0x1

    return p0

    .line 464
    :cond_3
    return v1
.end method

.method private static setIdentity(Lorg/eclipse/jgit/lib/Repository;Lorg/json/JSONObject;)V
    .locals 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 509
    const-string v0, "author"

    invoke-virtual {p1, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v0

    const-string v1, "email"

    invoke-virtual {p1, v1}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p1

    .line 510
    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v2

    if-eqz v2, :cond_0

    invoke-virtual {p1}, Ljava/lang/String;->isEmpty()Z

    move-result v2

    if-eqz v2, :cond_0

    return-void

    .line 511
    :cond_0
    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v2

    const/16 v3, 0x78

    if-gt v2, v3, :cond_1

    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v2

    if-nez v2, :cond_1

    const-string v2, "(?s).*[<>\\p{Cntrl}].*"

    invoke-virtual {v0, v2}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v2

    if-nez v2, :cond_1

    .line 512
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v2

    const/16 v3, 0xc8

    if-gt v2, v3, :cond_1

    const-string v2, "[^\\s<>@]+@[^\\s<>@]+"

    invoke-virtual {p1, v2}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v2

    if-eqz v2, :cond_1

    .line 513
    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object p0

    .line 514
    const-string v2, "name"

    const-string v3, "user"

    const/4 v4, 0x0

    invoke-virtual {p0, v3, v4, v2, v0}, Lorg/eclipse/jgit/lib/StoredConfig;->setString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 515
    invoke-virtual {p0, v3, v4, v1, p1}, Lorg/eclipse/jgit/lib/StoredConfig;->setString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 516
    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/StoredConfig;->save()V

    .line 517
    return-void

    .line 512
    :cond_1
    const-string p0, "\u8bf7\u586b\u5199\u6709\u6548\u7684\u63d0\u4ea4\u59d3\u540d\u548c\u90ae\u7bb1\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0
.end method

.method private static setRemote(Lorg/eclipse/jgit/lib/Repository;Ljava/lang/String;)V
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 782
    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object p0

    .line 783
    const-string v0, "url"

    const-string v1, "remote"

    const-string v2, "origin"

    invoke-virtual {p0, v1, v2, v0, p1}, Lorg/eclipse/jgit/lib/StoredConfig;->setString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 784
    const-string p1, "fetch"

    const-string v0, "+refs/heads/*:refs/remotes/origin/*"

    invoke-virtual {p0, v1, v2, p1, v0}, Lorg/eclipse/jgit/lib/StoredConfig;->setString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 785
    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/StoredConfig;->save()V

    .line 786
    return-void
.end method

.method private static shortText(Ljava/lang/String;I)Ljava/lang/String;
    .locals 1

    .line 541
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v0

    invoke-static {p1, v0}, Ljava/lang/Math;->min(II)I

    move-result p1

    const/4 v0, 0x0

    invoke-virtual {p0, v0, p1}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private static stage(Lorg/eclipse/jgit/api/Git;Ljava/lang/String;)V
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 704
    new-instance v0, Ljava/io/File;

    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Git;->getRepository()Lorg/eclipse/jgit/lib/Repository;

    move-result-object v1

    invoke-virtual {v1}, Lorg/eclipse/jgit/lib/Repository;->getWorkTree()Ljava/io/File;

    move-result-object v1

    invoke-direct {v0, v1, p1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 705
    invoke-virtual {v0}, Ljava/io/File;->exists()Z

    move-result v1

    if-eqz v1, :cond_1

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->sensitive(Ljava/lang/String;)Z

    move-result v1

    if-nez v1, :cond_0

    goto :goto_0

    :cond_0
    const-string p0, "\u6587\u4ef6\u53ef\u80fd\u542b\u5bc6\u94a5\u6216\u672c\u5730\u914d\u7f6e\uff0c\u4fe1\u7b3a\u6682\u5b58\u64cd\u4f5c\u5df2\u8df3\u8fc7\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0

    .line 706
    :cond_1
    :goto_0
    invoke-virtual {v0}, Ljava/io/File;->isDirectory()Z

    move-result v1

    if-nez v1, :cond_2

    invoke-virtual {v0}, Ljava/io/File;->getCanonicalFile()Ljava/io/File;

    move-result-object v1

    invoke-virtual {v0}, Ljava/io/File;->getAbsoluteFile()Ljava/io/File;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/io/File;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_2

    .line 707
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Git;->add()Lorg/eclipse/jgit/api/AddCommand;

    move-result-object p0

    invoke-virtual {v0}, Ljava/io/File;->exists()Z

    move-result v0

    xor-int/lit8 v0, v0, 0x1

    invoke-virtual {p0, v0}, Lorg/eclipse/jgit/api/AddCommand;->setUpdate(Z)Lorg/eclipse/jgit/api/AddCommand;

    move-result-object p0

    invoke-virtual {p0, p1}, Lorg/eclipse/jgit/api/AddCommand;->addFilepattern(Ljava/lang/String;)Lorg/eclipse/jgit/api/AddCommand;

    move-result-object p0

    invoke-virtual {p0}, Lorg/eclipse/jgit/api/AddCommand;->call()Lorg/eclipse/jgit/dircache/DirCache;

    .line 708
    return-void

    .line 706
    :cond_2
    const-string p0, "\u4ec5\u652f\u6301\u6682\u5b58\u5de5\u7a0b\u4e2d\u7684\u666e\u901a\u6587\u4ef6\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0
.end method

.method private static stageSignature(Lorg/eclipse/jgit/lib/Repository;)Ljava/lang/String;
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 479
    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/Repository;->getIndexFile()Ljava/io/File;

    move-result-object p0

    invoke-virtual {p0}, Ljava/io/File;->toPath()Ljava/nio/file/Path;

    move-result-object p0

    invoke-static {p0}, Ljava/nio/file/Files;->readAllBytes(Ljava/nio/file/Path;)[B

    move-result-object p0

    .line 480
    const-string v0, "SHA-256"

    invoke-static {v0}, Ljava/security/MessageDigest;->getInstance(Ljava/lang/String;)Ljava/security/MessageDigest;

    move-result-object v0

    invoke-virtual {v0, p0}, Ljava/security/MessageDigest;->digest([B)[B

    move-result-object p0

    .line 481
    const/4 v0, 0x2

    invoke-static {p0, v0}, Landroid/util/Base64;->encodeToString([BI)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private static staged(Lorg/eclipse/jgit/api/Status;)Ljava/util/Set;
    .locals 2
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lorg/eclipse/jgit/api/Status;",
            ")",
            "Ljava/util/Set<",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation

    .line 472
    new-instance v0, Ljava/util/TreeSet;

    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Status;->getAdded()Ljava/util/Set;

    move-result-object v1

    invoke-direct {v0, v1}, Ljava/util/TreeSet;-><init>(Ljava/util/Collection;)V

    .line 473
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Status;->getChanged()Ljava/util/Set;

    move-result-object v1

    invoke-interface {v0, v1}, Ljava/util/Set;->addAll(Ljava/util/Collection;)Z

    .line 474
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Status;->getRemoved()Ljava/util/Set;

    move-result-object p0

    invoke-interface {v0, p0}, Ljava/util/Set;->addAll(Ljava/util/Collection;)Z

    .line 475
    return-object v0
.end method

.method private static status(Lorg/eclipse/jgit/api/Git;)Lorg/json/JSONObject;
    .locals 9
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 485
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Git;->getRepository()Lorg/eclipse/jgit/lib/Repository;

    move-result-object v0

    .line 486
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Git;->status()Lorg/eclipse/jgit/api/StatusCommand;

    move-result-object p0

    invoke-virtual {p0}, Lorg/eclipse/jgit/api/StatusCommand;->call()Lorg/eclipse/jgit/api/Status;

    move-result-object p0

    .line 487
    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->getBranch()Ljava/lang/String;

    move-result-object v1

    .line 488
    invoke-static {v0, v1}, Lorg/eclipse/jgit/lib/BranchTrackingStatus;->of(Lorg/eclipse/jgit/lib/Repository;Ljava/lang/String;)Lorg/eclipse/jgit/lib/BranchTrackingStatus;

    move-result-object v2

    .line 489
    new-instance v3, Ljava/util/TreeSet;

    invoke-direct {v3}, Ljava/util/TreeSet;-><init>()V

    .line 490
    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->readDirCache()Lorg/eclipse/jgit/dircache/DirCache;

    move-result-object v4

    .line 491
    const/4 v5, 0x0

    const/4 v6, 0x0

    :goto_0
    invoke-virtual {v4}, Lorg/eclipse/jgit/dircache/DirCache;->getEntryCount()I

    move-result v7

    if-ge v6, v7, :cond_1

    .line 492
    invoke-virtual {v4, v6}, Lorg/eclipse/jgit/dircache/DirCache;->getEntry(I)Lorg/eclipse/jgit/dircache/DirCacheEntry;

    move-result-object v7

    invoke-virtual {v7}, Lorg/eclipse/jgit/dircache/DirCacheEntry;->getPathString()Ljava/lang/String;

    move-result-object v7

    .line 493
    invoke-static {v7}, Ltt/xinjian/cn/GitWorkspace;->sensitive(Ljava/lang/String;)Z

    move-result v8

    if-eqz v8, :cond_0

    invoke-interface {v3, v7}, Ljava/util/Set;->add(Ljava/lang/Object;)Z

    .line 491
    :cond_0
    add-int/lit8 v6, v6, 0x1

    goto :goto_0

    .line 495
    :cond_1
    new-instance v4, Lorg/json/JSONObject;

    invoke-direct {v4}, Lorg/json/JSONObject;-><init>()V

    const-string v6, "initialized"

    const/4 v7, 0x1

    invoke-virtual {v4, v6, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v4

    const-string v6, "branch"

    invoke-virtual {v4, v6, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const-string v4, "clean"

    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Status;->isClean()Z

    move-result v6

    invoke-virtual {v1, v4, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v1

    .line 496
    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->getRepositoryState()Lorg/eclipse/jgit/lib/RepositoryState;

    move-result-object v4

    invoke-virtual {v4}, Lorg/eclipse/jgit/lib/RepositoryState;->name()Ljava/lang/String;

    move-result-object v4

    const-string v6, "mode"

    invoke-virtual {v1, v6, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object v4

    const-string v6, "origin"

    const-string v7, "url"

    const-string v8, "remote"

    invoke-virtual {v4, v8, v6, v7}, Lorg/eclipse/jgit/lib/StoredConfig;->getString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v1, v8, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    .line 497
    const-string v4, ""

    if-nez v2, :cond_2

    move-object v6, v4

    goto :goto_1

    :cond_2
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/BranchTrackingStatus;->getRemoteTrackingBranch()Ljava/lang/String;

    move-result-object v6

    :goto_1
    const-string v7, "tracking"

    invoke-virtual {v1, v7, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    .line 498
    if-nez v2, :cond_3

    const/4 v6, 0x0

    goto :goto_2

    :cond_3
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/BranchTrackingStatus;->getAheadCount()I

    move-result v6

    :goto_2
    const-string v7, "ahead"

    invoke-virtual {v1, v7, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v1

    .line 499
    if-nez v2, :cond_4

    goto :goto_3

    :cond_4
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/BranchTrackingStatus;->getBehindCount()I

    move-result v5

    :goto_3
    const-string v2, "behind"

    invoke-virtual {v1, v2, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v1

    .line 500
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Status;->getAdded()Ljava/util/Set;

    move-result-object v2

    invoke-static {v2}, Ltt/xinjian/cn/GitWorkspace;->array(Ljava/util/Collection;)Lorg/json/JSONArray;

    move-result-object v2

    const-string v5, "added"

    invoke-virtual {v1, v5, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Status;->getChanged()Ljava/util/Set;

    move-result-object v2

    invoke-static {v2}, Ltt/xinjian/cn/GitWorkspace;->array(Ljava/util/Collection;)Lorg/json/JSONArray;

    move-result-object v2

    const-string v5, "changed"

    invoke-virtual {v1, v5, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    .line 501
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Status;->getRemoved()Ljava/util/Set;

    move-result-object v2

    invoke-static {v2}, Ltt/xinjian/cn/GitWorkspace;->array(Ljava/util/Collection;)Lorg/json/JSONArray;

    move-result-object v2

    const-string v5, "removed"

    invoke-virtual {v1, v5, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Status;->getModified()Ljava/util/Set;

    move-result-object v2

    invoke-static {v2}, Ltt/xinjian/cn/GitWorkspace;->array(Ljava/util/Collection;)Lorg/json/JSONArray;

    move-result-object v2

    const-string v5, "modified"

    invoke-virtual {v1, v5, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    .line 502
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Status;->getMissing()Ljava/util/Set;

    move-result-object v2

    invoke-static {v2}, Ltt/xinjian/cn/GitWorkspace;->array(Ljava/util/Collection;)Lorg/json/JSONArray;

    move-result-object v2

    const-string v5, "missing"

    invoke-virtual {v1, v5, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Status;->getUntracked()Ljava/util/Set;

    move-result-object v2

    invoke-static {v2}, Ltt/xinjian/cn/GitWorkspace;->array(Ljava/util/Collection;)Lorg/json/JSONArray;

    move-result-object v2

    const-string v5, "untracked"

    invoke-virtual {v1, v5, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    .line 503
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Status;->getIgnoredNotInIndex()Ljava/util/Set;

    move-result-object v2

    invoke-static {v2}, Ltt/xinjian/cn/GitWorkspace;->array(Ljava/util/Collection;)Lorg/json/JSONArray;

    move-result-object v2

    const-string v5, "ignored"

    invoke-virtual {v1, v5, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Status;->getConflicting()Ljava/util/Set;

    move-result-object v2

    invoke-static {v2}, Ltt/xinjian/cn/GitWorkspace;->array(Ljava/util/Collection;)Lorg/json/JSONArray;

    move-result-object v2

    const-string v5, "conflicts"

    invoke-virtual {v1, v5, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    .line 504
    invoke-static {v3}, Ltt/xinjian/cn/GitWorkspace;->array(Ljava/util/Collection;)Lorg/json/JSONArray;

    move-result-object v2

    const-string v3, "sensitive"

    invoke-virtual {v1, v3, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    .line 505
    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->staged(Lorg/eclipse/jgit/api/Status;)Ljava/util/Set;

    move-result-object p0

    invoke-interface {p0}, Ljava/util/Set;->isEmpty()Z

    move-result p0

    if-eqz p0, :cond_5

    goto :goto_4

    :cond_5
    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->stageSignature(Lorg/eclipse/jgit/lib/Repository;)Ljava/lang/String;

    move-result-object v4

    :goto_4
    const-string p0, "signature"

    invoke-virtual {v1, p0, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p0

    .line 495
    return-object p0
.end method

.method private sync(Lorg/eclipse/jgit/api/Git;Lorg/json/JSONObject;Ltt/xinjian/cn/GitWorkspace$Job;)Lorg/json/JSONObject;
    .locals 16
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 789
    move-object/from16 v0, p2

    move-object/from16 v1, p3

    invoke-virtual/range {p1 .. p1}, Lorg/eclipse/jgit/api/Git;->getRepository()Lorg/eclipse/jgit/lib/Repository;

    move-result-object v2

    .line 790
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object v3

    const-string v4, "remote"

    const-string v5, "origin"

    const-string v6, "url"

    invoke-virtual {v3, v4, v5, v6}, Lorg/eclipse/jgit/lib/StoredConfig;->getString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    .line 791
    if-eqz v3, :cond_c

    .line 792
    invoke-static {v3}, Ltt/xinjian/cn/GitWorkspace;->remoteUrl(Ljava/lang/String;)Ljava/lang/String;

    .line 793
    move-object/from16 v7, p0

    invoke-direct {v7, v3}, Ltt/xinjian/cn/GitWorkspace;->credentials(Ljava/lang/String;)Lorg/eclipse/jgit/transport/CredentialsProvider;

    move-result-object v8

    .line 794
    const-string v9, "push"

    iget-object v10, v1, Ltt/xinjian/cn/GitWorkspace$Job;->operation:Ljava/lang/String;

    invoke-virtual {v9, v10}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v9

    const-string v10, "merge"

    const/4 v11, 0x1

    const-string v13, "refs/heads/"

    const-string v14, "branch"

    if-eqz v9, :cond_6

    .line 795
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/Repository;->getBranch()Ljava/lang/String;

    move-result-object v9

    .line 796
    invoke-virtual {v0, v6}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v3, v6}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_5

    invoke-virtual {v0, v14}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v9, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_5

    .line 797
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/Repository;->getFullBranch()Ljava/lang/String;

    move-result-object v3

    new-instance v6, Ljava/lang/StringBuilder;

    invoke-direct {v6}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v6, v13}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v3, v6}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_5

    const-string v3, "HEAD"

    invoke-virtual {v2, v3}, Lorg/eclipse/jgit/lib/Repository;->resolve(Ljava/lang/String;)Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object v3

    if-eqz v3, :cond_5

    .line 800
    invoke-virtual/range {p3 .. p3}, Ltt/xinjian/cn/GitWorkspace$Job;->seal()V

    .line 801
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v3, v13}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    .line 804
    nop

    .line 802
    invoke-virtual/range {p1 .. p1}, Lorg/eclipse/jgit/api/Git;->push()Lorg/eclipse/jgit/api/PushCommand;

    move-result-object v6

    invoke-virtual {v6, v5}, Lorg/eclipse/jgit/api/PushCommand;->setRemote(Ljava/lang/String;)Lorg/eclipse/jgit/api/PushCommand;

    move-result-object v6

    new-array v11, v11, [Lorg/eclipse/jgit/transport/RefSpec;

    new-instance v13, Lorg/eclipse/jgit/transport/RefSpec;

    new-instance v15, Ljava/lang/StringBuilder;

    invoke-direct {v15}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v15, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v15

    const-string v12, ":"

    invoke-virtual {v15, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v12

    invoke-virtual {v12, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v12

    invoke-virtual {v12}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v12

    invoke-direct {v13, v12}, Lorg/eclipse/jgit/transport/RefSpec;-><init>(Ljava/lang/String;)V

    const/4 v12, 0x0

    aput-object v13, v11, v12

    invoke-virtual {v6, v11}, Lorg/eclipse/jgit/api/PushCommand;->setRefSpecs([Lorg/eclipse/jgit/transport/RefSpec;)Lorg/eclipse/jgit/api/PushCommand;

    move-result-object v6

    .line 803
    invoke-virtual {v6, v8}, Lorg/eclipse/jgit/api/PushCommand;->setCredentialsProvider(Lorg/eclipse/jgit/transport/CredentialsProvider;)Lorg/eclipse/jgit/api/GitCommand;

    move-result-object v6

    check-cast v6, Lorg/eclipse/jgit/api/PushCommand;

    .line 804
    const/16 v8, 0x19

    invoke-virtual {v6, v8}, Lorg/eclipse/jgit/api/PushCommand;->setTimeout(I)Lorg/eclipse/jgit/api/GitCommand;

    move-result-object v6

    check-cast v6, Lorg/eclipse/jgit/api/PushCommand;

    invoke-virtual {v6, v1}, Lorg/eclipse/jgit/api/PushCommand;->setProgressMonitor(Lorg/eclipse/jgit/lib/ProgressMonitor;)Lorg/eclipse/jgit/api/PushCommand;

    move-result-object v1

    new-instance v6, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda0;

    invoke-direct {v6}, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda0;-><init>()V

    invoke-virtual {v1, v6}, Lorg/eclipse/jgit/api/PushCommand;->setTransportConfigCallback(Lorg/eclipse/jgit/api/TransportConfigCallback;)Lorg/eclipse/jgit/api/GitCommand;

    move-result-object v1

    check-cast v1, Lorg/eclipse/jgit/api/PushCommand;

    invoke-virtual {v1}, Lorg/eclipse/jgit/api/PushCommand;->call()Ljava/lang/Iterable;

    move-result-object v1

    invoke-interface {v1}, Ljava/lang/Iterable;->iterator()Ljava/util/Iterator;

    move-result-object v1

    :goto_0
    invoke-interface {v1}, Ljava/util/Iterator;->hasNext()Z

    move-result v6

    if-eqz v6, :cond_3

    invoke-interface {v1}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v6

    check-cast v6, Lorg/eclipse/jgit/transport/PushResult;

    .line 805
    invoke-virtual {v6}, Lorg/eclipse/jgit/transport/PushResult;->getRemoteUpdates()Ljava/util/Collection;

    move-result-object v6

    invoke-interface {v6}, Ljava/util/Collection;->iterator()Ljava/util/Iterator;

    move-result-object v6

    :goto_1
    invoke-interface {v6}, Ljava/util/Iterator;->hasNext()Z

    move-result v8

    if-eqz v8, :cond_2

    invoke-interface {v6}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v8

    check-cast v8, Lorg/eclipse/jgit/transport/RemoteRefUpdate;

    .line 806
    invoke-virtual {v8}, Lorg/eclipse/jgit/transport/RemoteRefUpdate;->getStatus()Lorg/eclipse/jgit/transport/RemoteRefUpdate$Status;

    move-result-object v11

    sget-object v12, Lorg/eclipse/jgit/transport/RemoteRefUpdate$Status;->OK:Lorg/eclipse/jgit/transport/RemoteRefUpdate$Status;

    if-eq v11, v12, :cond_1

    invoke-virtual {v8}, Lorg/eclipse/jgit/transport/RemoteRefUpdate;->getStatus()Lorg/eclipse/jgit/transport/RemoteRefUpdate$Status;

    move-result-object v11

    sget-object v12, Lorg/eclipse/jgit/transport/RemoteRefUpdate$Status;->UP_TO_DATE:Lorg/eclipse/jgit/transport/RemoteRefUpdate$Status;

    if-ne v11, v12, :cond_0

    goto :goto_2

    .line 807
    :cond_0
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "\u8fdc\u7a0b\u62d2\u7edd\u63a8\u9001\uff1a"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v8}, Lorg/eclipse/jgit/transport/RemoteRefUpdate;->getStatus()Lorg/eclipse/jgit/transport/RemoteRefUpdate$Status;

    move-result-object v1

    invoke-virtual {v1}, Lorg/eclipse/jgit/transport/RemoteRefUpdate$Status;->name()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object v0

    throw v0

    .line 809
    :cond_1
    :goto_2
    goto :goto_1

    .line 810
    :cond_2
    goto :goto_0

    .line 811
    :cond_3
    const-string v1, "upstream"

    invoke-virtual {v0, v1}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_4

    .line 812
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object v0

    invoke-virtual {v0, v14, v9, v4, v5}, Lorg/eclipse/jgit/lib/StoredConfig;->setString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 813
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object v0

    invoke-virtual {v0, v14, v9, v10, v3}, Lorg/eclipse/jgit/lib/StoredConfig;->setString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 814
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object v0

    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/StoredConfig;->save()V

    .line 816
    :cond_4
    invoke-static/range {p1 .. p1}, Ltt/xinjian/cn/GitWorkspace;->status(Lorg/eclipse/jgit/api/Git;)Lorg/json/JSONObject;

    move-result-object v0

    return-object v0

    .line 798
    :cond_5
    const-string v0, "\u63a8\u9001\u76ee\u6807\u6709\u53d8\u5316\u6216\u5f53\u524d\u5206\u652f\u8fd8\u6ca1\u6709\u63d0\u4ea4\uff0c\u8bf7\u91cd\u65b0\u786e\u8ba4\u3002"

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object v0

    throw v0

    .line 818
    :cond_6
    iget-object v0, v1, Ltt/xinjian/cn/GitWorkspace$Job;->operation:Ljava/lang/String;

    const-string v3, "pull"

    invoke-virtual {v3, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_7

    invoke-static/range {p1 .. p1}, Ltt/xinjian/cn/GitWorkspace;->clean(Lorg/eclipse/jgit/api/Git;)V

    .line 819
    :cond_7
    invoke-virtual/range {p1 .. p1}, Lorg/eclipse/jgit/api/Git;->fetch()Lorg/eclipse/jgit/api/FetchCommand;

    move-result-object v0

    invoke-virtual {v0, v5}, Lorg/eclipse/jgit/api/FetchCommand;->setRemote(Ljava/lang/String;)Lorg/eclipse/jgit/api/FetchCommand;

    move-result-object v0

    const/16 v6, 0x19

    invoke-virtual {v0, v6}, Lorg/eclipse/jgit/api/FetchCommand;->setTimeout(I)Lorg/eclipse/jgit/api/GitCommand;

    move-result-object v0

    check-cast v0, Lorg/eclipse/jgit/api/FetchCommand;

    invoke-virtual {v0, v1}, Lorg/eclipse/jgit/api/FetchCommand;->setProgressMonitor(Lorg/eclipse/jgit/lib/ProgressMonitor;)Lorg/eclipse/jgit/api/FetchCommand;

    move-result-object v0

    .line 820
    invoke-virtual {v0, v8}, Lorg/eclipse/jgit/api/FetchCommand;->setCredentialsProvider(Lorg/eclipse/jgit/transport/CredentialsProvider;)Lorg/eclipse/jgit/api/GitCommand;

    move-result-object v0

    check-cast v0, Lorg/eclipse/jgit/api/FetchCommand;

    new-instance v6, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda0;

    invoke-direct {v6}, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda0;-><init>()V

    .line 821
    invoke-virtual {v0, v6}, Lorg/eclipse/jgit/api/FetchCommand;->setTransportConfigCallback(Lorg/eclipse/jgit/api/TransportConfigCallback;)Lorg/eclipse/jgit/api/GitCommand;

    move-result-object v0

    check-cast v0, Lorg/eclipse/jgit/api/FetchCommand;

    invoke-virtual {v0}, Lorg/eclipse/jgit/api/FetchCommand;->call()Lorg/eclipse/jgit/transport/FetchResult;

    .line 822
    iget-object v0, v1, Ltt/xinjian/cn/GitWorkspace$Job;->operation:Ljava/lang/String;

    invoke-virtual {v3, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_8

    invoke-virtual/range {p3 .. p3}, Ltt/xinjian/cn/GitWorkspace$Job;->check()V

    invoke-static/range {p1 .. p1}, Ltt/xinjian/cn/GitWorkspace;->status(Lorg/eclipse/jgit/api/Git;)Lorg/json/JSONObject;

    move-result-object v0

    return-object v0

    .line 823
    :cond_8
    invoke-virtual/range {p3 .. p3}, Ltt/xinjian/cn/GitWorkspace$Job;->seal()V

    .line 824
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/Repository;->getBranch()Ljava/lang/String;

    move-result-object v0

    .line 825
    invoke-static {v2, v0}, Lorg/eclipse/jgit/lib/BranchTrackingStatus;->of(Lorg/eclipse/jgit/lib/Repository;Ljava/lang/String;)Lorg/eclipse/jgit/lib/BranchTrackingStatus;

    move-result-object v1

    .line 826
    const-string v3, "refs/remotes/origin/"

    if-nez v1, :cond_9

    new-instance v6, Ljava/lang/StringBuilder;

    invoke-direct {v6}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v6, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    goto :goto_3

    :cond_9
    invoke-virtual {v1}, Lorg/eclipse/jgit/lib/BranchTrackingStatus;->getRemoteTrackingBranch()Ljava/lang/String;

    move-result-object v6

    .line 827
    :goto_3
    invoke-virtual {v6, v3}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v3

    if-eqz v3, :cond_b

    invoke-virtual {v2, v6}, Lorg/eclipse/jgit/lib/Repository;->exactRef(Ljava/lang/String;)Lorg/eclipse/jgit/lib/Ref;

    move-result-object v3

    if-eqz v3, :cond_b

    .line 830
    move-object/from16 v3, p1

    invoke-static {v3, v6, v11}, Ltt/xinjian/cn/GitWorkspace;->merge(Lorg/eclipse/jgit/api/Git;Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v6

    .line 831
    if-nez v1, :cond_a

    const-string v1, "ALREADY_UP_TO_DATE"

    const-string v8, "FAST_FORWARD"

    filled-new-array {v1, v8}, [Ljava/lang/String;

    move-result-object v1

    invoke-static {v1}, Ljava/util/Arrays;->asList([Ljava/lang/Object;)Ljava/util/List;

    move-result-object v1

    const-string v8, "mergeResult"

    invoke-virtual {v6, v8}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v9

    invoke-interface {v1, v9}, Ljava/util/List;->contains(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_a

    .line 832
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object v1

    invoke-virtual {v1, v14, v0, v4, v5}, Lorg/eclipse/jgit/lib/StoredConfig;->setString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 833
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object v1

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v4, v13}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v1, v14, v0, v10, v4}, Lorg/eclipse/jgit/lib/StoredConfig;->setString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 834
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object v0

    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/StoredConfig;->save()V

    .line 835
    invoke-static/range {p1 .. p1}, Ltt/xinjian/cn/GitWorkspace;->status(Lorg/eclipse/jgit/api/Git;)Lorg/json/JSONObject;

    move-result-object v0

    invoke-virtual {v6, v8}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v8, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    return-object v0

    .line 837
    :cond_a
    return-object v6

    .line 828
    :cond_b
    const-string v0, "\u6ca1\u6709\u53ef\u5feb\u8fdb\u7684 origin \u8ddf\u8e2a\u5206\u652f\u3002"

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object v0

    throw v0

    .line 791
    :cond_c
    move-object/from16 v7, p0

    const-string v0, "\u8bf7\u5148\u8bbe\u7f6e origin \u8fdc\u7a0b\u5730\u5740\u3002"

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object v0

    throw v0
.end method

.method private static tree(Lorg/eclipse/jgit/lib/Repository;Lorg/eclipse/jgit/lib/ObjectId;)Lorg/eclipse/jgit/treewalk/AbstractTreeIterator;
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 555
    if-nez p1, :cond_0

    new-instance p0, Lorg/eclipse/jgit/treewalk/EmptyTreeIterator;

    invoke-direct {p0}, Lorg/eclipse/jgit/treewalk/EmptyTreeIterator;-><init>()V

    return-object p0

    .line 556
    :cond_0
    new-instance v0, Lorg/eclipse/jgit/treewalk/CanonicalTreeParser;

    invoke-direct {v0}, Lorg/eclipse/jgit/treewalk/CanonicalTreeParser;-><init>()V

    .line 557
    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/Repository;->newObjectReader()Lorg/eclipse/jgit/lib/ObjectReader;

    move-result-object p0

    :try_start_0
    invoke-virtual {v0, p0, p1}, Lorg/eclipse/jgit/treewalk/CanonicalTreeParser;->reset(Lorg/eclipse/jgit/lib/ObjectReader;Lorg/eclipse/jgit/lib/AnyObjectId;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-eqz p0, :cond_1

    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/ObjectReader;->close()V

    .line 558
    :cond_1
    return-object v0

    .line 557
    :catchall_0
    move-exception p1

    if-eqz p0, :cond_2

    :try_start_1
    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/ObjectReader;->close()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    goto :goto_0

    :catchall_1
    move-exception p0

    invoke-virtual {p1, p0}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_2
    :goto_0
    throw p1
.end method

.method private static validateTree(Lorg/eclipse/jgit/lib/Repository;Lorg/eclipse/jgit/lib/ObjectId;)V
    .locals 11
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 435
    nop

    .line 436
    nop

    .line 437
    new-instance v0, Ljava/util/HashMap;

    invoke-direct {v0}, Ljava/util/HashMap;-><init>()V

    .line 438
    new-instance v1, Lorg/eclipse/jgit/treewalk/TreeWalk;

    invoke-direct {v1, p0}, Lorg/eclipse/jgit/treewalk/TreeWalk;-><init>(Lorg/eclipse/jgit/lib/Repository;)V

    .line 439
    :try_start_0
    invoke-virtual {v1, p1}, Lorg/eclipse/jgit/treewalk/TreeWalk;->addTree(Lorg/eclipse/jgit/lib/AnyObjectId;)I

    .line 440
    const/4 p1, 0x1

    invoke-virtual {v1, p1}, Lorg/eclipse/jgit/treewalk/TreeWalk;->setRecursive(Z)V

    const-wide/16 v2, 0x0

    const/4 v4, 0x0

    const/4 v5, 0x0

    .line 441
    :goto_0
    invoke-virtual {v1}, Lorg/eclipse/jgit/treewalk/TreeWalk;->next()Z

    move-result v6

    if-eqz v6, :cond_3

    .line 442
    invoke-virtual {v1}, Lorg/eclipse/jgit/treewalk/TreeWalk;->getPathString()Ljava/lang/String;

    move-result-object v6

    .line 443
    invoke-static {v6}, Ltt/xinjian/cn/ProjectFiles;->validatePath(Ljava/lang/String;)V

    .line 444
    invoke-virtual {v1, v4}, Lorg/eclipse/jgit/treewalk/TreeWalk;->getFileMode(I)Lorg/eclipse/jgit/lib/FileMode;

    move-result-object v7

    .line 445
    sget-object v8, Lorg/eclipse/jgit/lib/FileMode;->REGULAR_FILE:Lorg/eclipse/jgit/lib/FileMode;

    if-eq v7, v8, :cond_1

    sget-object v8, Lorg/eclipse/jgit/lib/FileMode;->EXECUTABLE_FILE:Lorg/eclipse/jgit/lib/FileMode;

    if-ne v7, v8, :cond_0

    goto :goto_1

    .line 446
    :cond_0
    const-string p0, "\u4ed3\u5e93\u5305\u542b\u7b26\u53f7\u94fe\u63a5\u6216\u5b50\u6a21\u5757\uff0c\u65e0\u6cd5\u68c0\u51fa\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0

    .line 448
    :cond_1
    :goto_1
    invoke-static {v0, v6}, Ltt/xinjian/cn/ProjectFiles;->rejectCaseConflict(Ljava/util/Map;Ljava/lang/String;)V

    .line 449
    invoke-virtual {v1, v4}, Lorg/eclipse/jgit/treewalk/TreeWalk;->getObjectId(I)Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object v6

    const/4 v7, 0x3

    invoke-virtual {p0, v6, v7}, Lorg/eclipse/jgit/lib/Repository;->open(Lorg/eclipse/jgit/lib/AnyObjectId;I)Lorg/eclipse/jgit/lib/ObjectLoader;

    move-result-object v6

    invoke-virtual {v6}, Lorg/eclipse/jgit/lib/ObjectLoader;->getSize()J

    move-result-wide v6

    .line 450
    const-wide/32 v8, 0x800000

    cmp-long v10, v6, v8

    if-gtz v10, :cond_2

    add-long/2addr v2, v6

    const-wide/32 v6, 0x4000000

    cmp-long v8, v2, v6

    if-gtz v8, :cond_2

    add-int/2addr v5, p1

    const/16 v6, 0x1000

    if-gt v5, v6, :cond_2

    invoke-interface {v0}, Ljava/util/Map;->size()I

    move-result v7

    if-gt v7, v6, :cond_2

    .line 453
    goto :goto_0

    .line 451
    :cond_2
    const-string p0, "\u5de5\u4f5c\u533a\u9650 4096 \u9879\u300164 MiB\uff0c\u5355\u6587\u4ef6\u9650 8 MiB\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 454
    :cond_3
    invoke-virtual {v1}, Lorg/eclipse/jgit/treewalk/TreeWalk;->close()V

    .line 455
    return-void

    .line 438
    :catchall_0
    move-exception p0

    :try_start_1
    invoke-virtual {v1}, Lorg/eclipse/jgit/treewalk/TreeWalk;->close()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    goto :goto_2

    :catchall_1
    move-exception p1

    invoke-virtual {p0, p1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_2
    throw p0
.end method


# virtual methods
.method declared-synchronized busy(Ljava/lang/String;)Z
    .locals 2

    monitor-enter p0

    .line 138
    :try_start_0
    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace;->jobs:Ljava/util/Map;

    invoke-interface {v0}, Ljava/util/Map;->values()Ljava/util/Collection;

    move-result-object v0

    invoke-interface {v0}, Ljava/util/Collection;->stream()Ljava/util/stream/Stream;

    move-result-object v0

    new-instance v1, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda6;

    invoke-direct {v1, p1}, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda6;-><init>(Ljava/lang/String;)V

    invoke-interface {v0, v1}, Ljava/util/stream/Stream;->anyMatch(Ljava/util/function/Predicate;)Z

    move-result p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    monitor-exit p0

    return p1

    .line 138
    :catchall_0
    move-exception p1

    :try_start_1
    monitor-exit p0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw p1
.end method

.method declared-synchronized cancel(Ljava/lang/String;)Z
    .locals 1

    monitor-enter p0

    .line 185
    :try_start_0
    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace;->jobs:Ljava/util/Map;

    invoke-interface {v0, p1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ltt/xinjian/cn/GitWorkspace$Job;

    .line 186
    if-eqz p1, :cond_0

    invoke-virtual {p1}, Ltt/xinjian/cn/GitWorkspace$Job;->cancel()Z

    move-result p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-eqz p1, :cond_0

    const/4 p1, 0x1

    goto :goto_0

    :cond_0
    const/4 p1, 0x0

    :goto_0
    monitor-exit p0

    return p1

    .line 184
    :catchall_0
    move-exception p1

    :try_start_1
    monitor-exit p0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw p1
.end method

.method synthetic lambda$start$2$tt-xinjian-cn-GitWorkspace(Ljava/util/Map$Entry;)Z
    .locals 2

    .line 149
    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace;->jobs:Ljava/util/Map;

    invoke-interface {v0}, Ljava/util/Map;->size()I

    move-result v0

    const/16 v1, 0x18

    if-le v0, v1, :cond_0

    invoke-interface {p1}, Ljava/util/Map$Entry;->getValue()Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ltt/xinjian/cn/GitWorkspace$Job;

    iget-boolean p1, p1, Ltt/xinjian/cn/GitWorkspace$Job;->done:Z

    if-eqz p1, :cond_0

    const/4 p1, 0x1

    goto :goto_0

    :cond_0
    const/4 p1, 0x0

    :goto_0
    return p1
.end method

.method synthetic lambda$start$3$tt-xinjian-cn-GitWorkspace(Ltt/xinjian/cn/GitWorkspace$Job;Lorg/json/JSONObject;ZLjava/io/File;)V
    .locals 2

    .line 159
    const/4 v0, 0x1

    :try_start_0
    iget-object v1, p0, Ltt/xinjian/cn/GitWorkspace;->privateRoot:Ljava/io/File;

    invoke-static {v1}, Ltt/xinjian/cn/GitWorkspace;->configure(Ljava/io/File;)V

    .line 160
    invoke-virtual {p1}, Ltt/xinjian/cn/GitWorkspace$Job;->check()V

    .line 161
    invoke-direct {p0, p1, p2}, Ltt/xinjian/cn/GitWorkspace;->run(Ltt/xinjian/cn/GitWorkspace$Job;Lorg/json/JSONObject;)Ljava/lang/Object;

    move-result-object p2

    iput-object p2, p1, Ltt/xinjian/cn/GitWorkspace$Job;->result:Ljava/lang/Object;
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_1
    .catch Ljava/lang/LinkageError; {:try_start_0 .. :try_end_0} :catch_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 165
    if-eqz p3, :cond_0

    goto :goto_1

    :catchall_0
    move-exception p2

    goto :goto_2

    .line 162
    :catch_0
    move-exception p2

    goto :goto_0

    :catch_1
    move-exception p2

    .line 163
    :goto_0
    :try_start_1
    invoke-static {p1, p2}, Ltt/xinjian/cn/GitWorkspace;->message(Ltt/xinjian/cn/GitWorkspace$Job;Ljava/lang/Throwable;)Ljava/lang/String;

    move-result-object p2

    iput-object p2, p1, Ltt/xinjian/cn/GitWorkspace$Job;->error:Ljava/lang/String;
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 165
    if-eqz p3, :cond_0

    :goto_1
    invoke-virtual {p4}, Ljava/io/File;->getParentFile()Ljava/io/File;

    move-result-object p2

    invoke-static {p2}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    .line 166
    :cond_0
    iput-boolean v0, p1, Ltt/xinjian/cn/GitWorkspace$Job;->done:Z

    .line 167
    nop

    .line 168
    return-void

    .line 165
    :goto_2
    if-eqz p3, :cond_1

    invoke-virtual {p4}, Ljava/io/File;->getParentFile()Ljava/io/File;

    move-result-object p3

    invoke-static {p3}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    .line 166
    :cond_1
    iput-boolean v0, p1, Ltt/xinjian/cn/GitWorkspace$Job;->done:Z

    .line 167
    throw p2
.end method

.method declared-synchronized locksProject(Ljava/lang/String;)Z
    .locals 2

    monitor-enter p0

    .line 142
    :try_start_0
    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace;->jobs:Ljava/util/Map;

    invoke-interface {v0}, Ljava/util/Map;->values()Ljava/util/Collection;

    move-result-object v0

    invoke-interface {v0}, Ljava/util/Collection;->stream()Ljava/util/stream/Stream;

    move-result-object v0

    new-instance v1, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda7;

    invoke-direct {v1, p1}, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda7;-><init>(Ljava/lang/String;)V

    invoke-interface {v0, v1}, Ljava/util/stream/Stream;->anyMatch(Ljava/util/function/Predicate;)Z

    move-result p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    monitor-exit p0

    return p1

    .line 142
    :catchall_0
    move-exception p1

    :try_start_1
    monitor-exit p0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw p1
.end method

.method declared-synchronized poll(Ljava/lang/String;)Lorg/json/JSONObject;
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    monitor-enter p0

    .line 173
    :try_start_0
    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace;->jobs:Ljava/util/Map;

    invoke-interface {v0, p1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ltt/xinjian/cn/GitWorkspace$Job;

    .line 174
    if-eqz v0, :cond_2

    .line 175
    new-instance v1, Lorg/json/JSONObject;

    invoke-direct {v1}, Lorg/json/JSONObject;-><init>()V

    const-string v2, "done"

    iget-boolean v3, v0, Ltt/xinjian/cn/GitWorkspace$Job;->done:Z

    invoke-virtual {v1, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v1

    const-string v2, "phase"

    iget-object v3, v0, Ltt/xinjian/cn/GitWorkspace$Job;->phase:Ljava/lang/String;

    invoke-virtual {v1, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const-string v2, "completed"

    iget v3, v0, Ltt/xinjian/cn/GitWorkspace$Job;->completed:I

    .line 176
    invoke-virtual {v1, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v1

    const-string v2, "total"

    iget v3, v0, Ltt/xinjian/cn/GitWorkspace$Job;->total:I

    invoke-virtual {v1, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v1

    const-string v2, "cancellable"

    iget-boolean v3, v0, Ltt/xinjian/cn/GitWorkspace$Job;->sealed:Z

    if-nez v3, :cond_0

    iget-boolean v3, v0, Ltt/xinjian/cn/GitWorkspace$Job;->done:Z

    if-nez v3, :cond_0

    const/4 v3, 0x1

    goto :goto_0

    :cond_0
    const/4 v3, 0x0

    :goto_0
    invoke-virtual {v1, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v1

    .line 177
    iget-boolean v2, v0, Ltt/xinjian/cn/GitWorkspace$Job;->done:Z

    if-eqz v2, :cond_1

    .line 178
    const-string v2, "result"

    iget-object v3, v0, Ltt/xinjian/cn/GitWorkspace$Job;->result:Ljava/lang/Object;

    invoke-virtual {v1, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v2

    const-string v3, "error"

    iget-object v0, v0, Ltt/xinjian/cn/GitWorkspace$Job;->error:Ljava/lang/String;

    invoke-virtual {v2, v3, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 179
    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace;->jobs:Ljava/util/Map;

    invoke-interface {v0, p1}, Ljava/util/Map;->remove(Ljava/lang/Object;)Ljava/lang/Object;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 181
    :cond_1
    monitor-exit p0

    return-object v1

    .line 174
    :cond_2
    :try_start_1
    const-string p1, "Git \u4efb\u52a1\u5df2\u5931\u6548\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1

    .line 172
    :catchall_0
    move-exception p1

    monitor-exit p0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw p1
.end method

.method declared-synchronized start(Ljava/lang/String;Ljava/lang/String;Lorg/json/JSONObject;)Ljava/lang/String;
    .locals 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    monitor-enter p0

    .line 147
    :try_start_0
    invoke-static {}, Ltt/xinjian/cn/GitWorkspace;->available()Z

    move-result v0

    if-eqz v0, :cond_6

    .line 148
    invoke-virtual {p0, p2}, Ltt/xinjian/cn/GitWorkspace;->busy(Ljava/lang/String;)Z

    move-result v0

    if-nez v0, :cond_5

    .line 149
    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace;->jobs:Ljava/util/Map;

    invoke-interface {v0}, Ljava/util/Map;->entrySet()Ljava/util/Set;

    move-result-object v0

    new-instance v1, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda2;

    invoke-direct {v1, p0}, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda2;-><init>(Ltt/xinjian/cn/GitWorkspace;)V

    invoke-interface {v0, v1}, Ljava/util/Set;->removeIf(Ljava/util/function/Predicate;)Z

    .line 150
    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace;->jobs:Ljava/util/Map;

    invoke-interface {v0}, Ljava/util/Map;->size()I

    move-result v0

    const/16 v1, 0x20

    if-ge v0, v1, :cond_4

    .line 151
    const-string v0, "clone"

    invoke-virtual {p1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_1

    const-string v0, "bundle"

    invoke-virtual {p1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    goto :goto_0

    :cond_0
    const/4 v0, 0x0

    const/4 v5, 0x0

    goto :goto_1

    :cond_1
    :goto_0
    const/4 v0, 0x1

    const/4 v5, 0x1

    .line 152
    :goto_1
    const-string v0, "github"

    invoke-virtual {p1, v0}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_2

    const-string v0, "@github"

    invoke-virtual {v0, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_2

    const/4 v0, 0x0

    move-object v6, v0

    goto :goto_3

    .line 153
    :cond_2
    if-eqz v5, :cond_3

    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace;->projects:Ltt/xinjian/cn/ProjectFiles;

    const-string v1, "name"

    invoke-virtual {p3, v1}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ltt/xinjian/cn/ProjectFiles;->stageClone(Ljava/lang/String;)Ljava/io/File;

    move-result-object v0

    goto :goto_2

    :cond_3
    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace;->projects:Ltt/xinjian/cn/ProjectFiles;

    invoke-virtual {v0, p2}, Ltt/xinjian/cn/ProjectFiles;->gitFiles(Ljava/lang/String;)Ljava/io/File;

    move-result-object v0

    :goto_2
    move-object v6, v0

    .line 154
    :goto_3
    invoke-static {}, Ljava/util/UUID;->randomUUID()Ljava/util/UUID;

    move-result-object v0

    invoke-virtual {v0}, Ljava/util/UUID;->toString()Ljava/lang/String;

    move-result-object v0

    .line 155
    new-instance v3, Ltt/xinjian/cn/GitWorkspace$Job;

    invoke-direct {v3, p1, p2, v6}, Ltt/xinjian/cn/GitWorkspace$Job;-><init>(Ljava/lang/String;Ljava/lang/String;Ljava/io/File;)V

    .line 156
    iget-object p1, p0, Ltt/xinjian/cn/GitWorkspace;->jobs:Ljava/util/Map;

    invoke-interface {p1, v0, v3}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 157
    sget-object p1, Ltt/xinjian/cn/GitWorkspace;->WORK:Ljava/util/concurrent/ExecutorService;

    new-instance p2, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda3;

    move-object v1, p2

    move-object v2, p0

    move-object v4, p3

    invoke-direct/range {v1 .. v6}, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda3;-><init>(Ltt/xinjian/cn/GitWorkspace;Ltt/xinjian/cn/GitWorkspace$Job;Lorg/json/JSONObject;ZLjava/io/File;)V

    invoke-interface {p1, p2}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 169
    monitor-exit p0

    return-object v0

    .line 150
    :cond_4
    :try_start_1
    const-string p1, "Git \u961f\u5217\u5df2\u6ee1\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1

    .line 148
    :cond_5
    const-string p1, "\u5de5\u7a0b\u5df2\u6709 Git \u64cd\u4f5c\u6b63\u5728\u6267\u884c\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1

    .line 147
    :cond_6
    const-string p1, "\u5de5\u7a0b Git \u9700\u8981 Android 11 \u6216\u66f4\u65b0\u7248\u672c\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1

    .line 146
    :catchall_0
    move-exception p1

    monitor-exit p0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw p1
.end method
