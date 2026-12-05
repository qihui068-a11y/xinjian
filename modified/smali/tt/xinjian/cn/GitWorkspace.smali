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

    .line 53
    invoke-static {}, Ljava/util/concurrent/Executors;->newSingleThreadExecutor()Ljava/util/concurrent/ExecutorService;

    move-result-object v0

    sput-object v0, Ltt/xinjian/cn/GitWorkspace;->WORK:Ljava/util/concurrent/ExecutorService;

    return-void
.end method

.method constructor <init>(Ltt/xinjian/cn/ProjectFiles;Landroid/app/Activity;)V
    .locals 1

    .line 60
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 58
    new-instance v0, Ljava/util/LinkedHashMap;

    invoke-direct {v0}, Ljava/util/LinkedHashMap;-><init>()V

    iput-object v0, p0, Ltt/xinjian/cn/GitWorkspace;->jobs:Ljava/util/Map;

    .line 61
    iput-object p1, p0, Ltt/xinjian/cn/GitWorkspace;->projects:Ltt/xinjian/cn/ProjectFiles;

    .line 62
    invoke-virtual {p2}, Landroid/app/Activity;->getFilesDir()Ljava/io/File;

    move-result-object p1

    iput-object p1, p0, Ltt/xinjian/cn/GitWorkspace;->privateRoot:Ljava/io/File;

    .line 63
    new-instance p1, Ltt/xinjian/cn/GitHubAccess;

    invoke-direct {p1, p2}, Ltt/xinjian/cn/GitHubAccess;-><init>(Landroid/app/Activity;)V

    iput-object p1, p0, Ltt/xinjian/cn/GitWorkspace;->github:Ltt/xinjian/cn/GitHubAccess;

    .line 64
    return-void
.end method

.method static synthetic access$000(Ljava/lang/String;)Ljava/io/IOException;
    .locals 0

    .line 47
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

    .line 878
    const-string v0, "refs/heads/"

    invoke-virtual {p1, v0}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v0

    if-nez v0, :cond_0

    const-string v0, "refs/remotes/"

    invoke-virtual {p1, v0}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_1

    .line 879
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

    .line 878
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

    .line 579
    new-instance v0, Lorg/json/JSONArray;

    new-instance v1, Ljava/util/TreeSet;

    invoke-direct {v1, p0}, Ljava/util/TreeSet;-><init>(Ljava/util/Collection;)V

    invoke-direct {v0, v1}, Lorg/json/JSONArray;-><init>(Ljava/util/Collection;)V

    return-object v0
.end method

.method static available()Z
    .locals 2

    .line 66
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

    .line 443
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

    .line 446
    return-object p0

    .line 444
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

    .line 662
    new-instance v0, Lorg/json/JSONArray;

    invoke-direct {v0}, Lorg/json/JSONArray;-><init>()V

    .line 663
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

    .line 664
    invoke-interface {v2}, Lorg/eclipse/jgit/lib/Ref;->isSymbolic()Z

    move-result v4

    if-eqz v4, :cond_0

    goto :goto_0

    .line 665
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

    .line 666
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

    .line 665
    invoke-virtual {v0, v2}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;

    .line 667
    goto :goto_0

    .line 668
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

    .line 872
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

    .line 875
    return-void

    .line 873
    :cond_0
    const-string p0, "\u5f53\u524d\u5de5\u4f5c\u533a\u6709\u672a\u63d0\u4ea4\u4fee\u6539\u6216\u5408\u5e76\u4efb\u52a1\uff0c\u8bf7\u5148\u5904\u7406\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0
.end method

.method private cloneProject(Ltt/xinjian/cn/GitWorkspace$Job;Lorg/json/JSONObject;Ljava/io/File;)Ljava/lang/Object;
    .locals 10
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 341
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

    .line 342
    :goto_0
    invoke-static {}, Lorg/eclipse/jgit/api/Git;->cloneRepository()Lorg/eclipse/jgit/api/CloneCommand;

    move-result-object v2

    invoke-virtual {v2, v1}, Lorg/eclipse/jgit/api/CloneCommand;->setURI(Ljava/lang/String;)Lorg/eclipse/jgit/api/CloneCommand;

    move-result-object v2

    iget-object v3, p1, Ltt/xinjian/cn/GitWorkspace$Job;->files:Ljava/io/File;

    invoke-virtual {v2, v3}, Lorg/eclipse/jgit/api/CloneCommand;->setDirectory(Ljava/io/File;)Lorg/eclipse/jgit/api/CloneCommand;

    move-result-object v2

    .line 343
    invoke-virtual {v2, p1}, Lorg/eclipse/jgit/api/CloneCommand;->setProgressMonitor(Lorg/eclipse/jgit/lib/ProgressMonitor;)Lorg/eclipse/jgit/api/CloneCommand;

    move-result-object v2

    const/4 v3, 0x1

    invoke-virtual {v2, v3}, Lorg/eclipse/jgit/api/CloneCommand;->setNoCheckout(Z)Lorg/eclipse/jgit/api/CloneCommand;

    move-result-object v2

    const/4 v4, 0x0

    invoke-virtual {v2, v4}, Lorg/eclipse/jgit/api/CloneCommand;->setCloneSubmodules(Z)Lorg/eclipse/jgit/api/CloneCommand;

    move-result-object v2

    const/16 v5, 0x19

    invoke-virtual {v2, v5}, Lorg/eclipse/jgit/api/CloneCommand;->setTimeout(I)Lorg/eclipse/jgit/api/GitCommand;

    move-result-object v2

    check-cast v2, Lorg/eclipse/jgit/api/CloneCommand;

    .line 344
    if-nez p3, :cond_1

    new-instance v5, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda0;

    invoke-direct {v5}, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda0;-><init>()V

    goto :goto_1

    :cond_1
    new-instance v5, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda1;

    invoke-direct {v5}, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda1;-><init>()V

    :goto_1
    invoke-virtual {v2, v5}, Lorg/eclipse/jgit/api/CloneCommand;->setTransportConfigCallback(Lorg/eclipse/jgit/api/TransportConfigCallback;)Lorg/eclipse/jgit/api/GitCommand;

    move-result-object v2

    check-cast v2, Lorg/eclipse/jgit/api/CloneCommand;

    .line 348
    const-string v5, "branch"

    invoke-virtual {p2, v5}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v6}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v6

    .line 349
    invoke-virtual {v6}, Ljava/lang/String;->isEmpty()Z

    move-result v7

    if-nez v7, :cond_2

    new-instance v7, Ljava/lang/StringBuilder;

    invoke-direct {v7}, Ljava/lang/StringBuilder;-><init>()V

    const-string v8, "refs/heads/"

    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-static {v6}, Ltt/xinjian/cn/GitWorkspace;->branch(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v7, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v2, v6}, Lorg/eclipse/jgit/api/CloneCommand;->setBranch(Ljava/lang/String;)Lorg/eclipse/jgit/api/CloneCommand;

    .line 350
    :cond_2
    if-nez p3, :cond_3

    const-string v6, "shallow"

    invoke-virtual {p2, v6}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result v6

    if-eqz v6, :cond_3

    invoke-virtual {v2, v3}, Lorg/eclipse/jgit/api/CloneCommand;->setDepth(I)Lorg/eclipse/jgit/api/CloneCommand;

    .line 351
    :cond_3
    if-nez p3, :cond_4

    const-string v6, "authenticated"

    invoke-virtual {p2, v6}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result v6

    if-eqz v6, :cond_4

    const/4 v4, 0x1

    .line 352
    :cond_4
    if-eqz v4, :cond_5

    invoke-direct {p0, v1, v3}, Ltt/xinjian/cn/GitWorkspace;->credentials(Ljava/lang/String;Z)Lorg/eclipse/jgit/transport/CredentialsProvider;

    move-result-object v1

    invoke-virtual {v2, v1}, Lorg/eclipse/jgit/api/CloneCommand;->setCredentialsProvider(Lorg/eclipse/jgit/transport/CredentialsProvider;)Lorg/eclipse/jgit/api/GitCommand;

    .line 353
    :cond_5
    invoke-virtual {v2}, Lorg/eclipse/jgit/api/CloneCommand;->call()Lorg/eclipse/jgit/api/Git;

    move-result-object v1

    .line 354
    :try_start_0
    invoke-virtual {v1}, Lorg/eclipse/jgit/api/Git;->getRepository()Lorg/eclipse/jgit/lib/Repository;

    move-result-object v2

    .line 355
    invoke-static {v2}, Ltt/xinjian/cn/GitWorkspace;->configureRepository(Lorg/eclipse/jgit/lib/Repository;)V

    .line 356
    if-nez p3, :cond_6

    .line 357
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object v6

    const-string v7, "xinjian"

    const-string v8, "githubAuth"

    const/4 v9, 0x0

    invoke-virtual {v6, v7, v9, v8, v4}, Lorg/eclipse/jgit/lib/StoredConfig;->setBoolean(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Z)V

    .line 358
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object v4

    invoke-virtual {v4}, Lorg/eclipse/jgit/lib/StoredConfig;->save()V

    .line 360
    :cond_6
    if-eqz p3, :cond_8

    .line 361
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object p3

    .line 362
    const-string v4, "origin"

    invoke-virtual {p3, v0, v4}, Lorg/eclipse/jgit/lib/StoredConfig;->unsetSection(Ljava/lang/String;Ljava/lang/String;)V

    .line 363
    invoke-virtual {p3, v5}, Lorg/eclipse/jgit/lib/StoredConfig;->getSubsections(Ljava/lang/String;)Ljava/util/Set;

    move-result-object v4

    invoke-interface {v4}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object v4

    :goto_2
    invoke-interface {v4}, Ljava/util/Iterator;->hasNext()Z

    move-result v6

    if-eqz v6, :cond_7

    invoke-interface {v4}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v6

    check-cast v6, Ljava/lang/String;

    .line 364
    invoke-virtual {p3, v5, v6, v0}, Lorg/eclipse/jgit/lib/StoredConfig;->unset(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 365
    const-string v7, "merge"

    invoke-virtual {p3, v5, v6, v7}, Lorg/eclipse/jgit/lib/StoredConfig;->unset(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 366
    goto :goto_2

    .line 367
    :cond_7
    invoke-virtual {p3}, Lorg/eclipse/jgit/lib/StoredConfig;->save()V

    .line 369
    :cond_8
    const-string p3, "HEAD^{tree}"

    invoke-virtual {v2, p3}, Lorg/eclipse/jgit/lib/Repository;->resolve(Ljava/lang/String;)Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object p3

    .line 370
    if-eqz p3, :cond_9

    .line 371
    invoke-static {v2, p3}, Ltt/xinjian/cn/GitWorkspace;->validateTree(Lorg/eclipse/jgit/lib/Repository;Lorg/eclipse/jgit/lib/ObjectId;)V

    .line 372
    invoke-virtual {p1}, Ltt/xinjian/cn/GitWorkspace$Job;->check()V

    .line 373
    new-instance v0, Lorg/eclipse/jgit/dircache/DirCacheCheckout;

    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/Repository;->lockDirCache()Lorg/eclipse/jgit/dircache/DirCache;

    move-result-object v4

    invoke-direct {v0, v2, v4, p3}, Lorg/eclipse/jgit/dircache/DirCacheCheckout;-><init>(Lorg/eclipse/jgit/lib/Repository;Lorg/eclipse/jgit/dircache/DirCache;Lorg/eclipse/jgit/lib/ObjectId;)V

    .line 374
    invoke-virtual {v0, v3}, Lorg/eclipse/jgit/dircache/DirCacheCheckout;->setFailOnConflict(Z)V

    .line 375
    invoke-virtual {v0}, Lorg/eclipse/jgit/dircache/DirCacheCheckout;->checkout()Z
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 377
    :cond_9
    if-eqz v1, :cond_a

    invoke-virtual {v1}, Lorg/eclipse/jgit/api/Git;->close()V

    .line 378
    :cond_a
    invoke-virtual {p1}, Ltt/xinjian/cn/GitWorkspace$Job;->seal()V

    .line 379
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

    .line 353
    :catchall_0
    move-exception p1

    if-eqz v1, :cond_b

    :try_start_1
    invoke-virtual {v1}, Lorg/eclipse/jgit/api/Git;->close()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    goto :goto_3

    :catchall_1
    move-exception p2

    invoke-virtual {p1, p2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_b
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

    .line 679
    invoke-static {p1}, Lorg/eclipse/jgit/lib/ObjectId;->isId(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_0

    .line 680
    invoke-static {p1}, Lorg/eclipse/jgit/lib/ObjectId;->fromString(Ljava/lang/String;)Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object p1

    invoke-virtual {p0, p1}, Lorg/eclipse/jgit/revwalk/RevWalk;->parseCommit(Lorg/eclipse/jgit/lib/AnyObjectId;)Lorg/eclipse/jgit/revwalk/RevCommit;

    move-result-object p0

    return-object p0

    .line 679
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

    .line 69
    :try_start_0
    sget-boolean v1, Ltt/xinjian/cn/GitWorkspace;->configured:Z
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-eqz v1, :cond_0

    monitor-exit v0

    return-void

    .line 70
    :cond_0
    :try_start_1
    new-instance v1, Ltt/xinjian/cn/GitWorkspace$1;

    invoke-static {}, Lorg/eclipse/jgit/util/SystemReader;->getInstance()Lorg/eclipse/jgit/util/SystemReader;

    move-result-object v2

    invoke-direct {v1, v2, p0}, Ltt/xinjian/cn/GitWorkspace$1;-><init>(Lorg/eclipse/jgit/util/SystemReader;Ljava/io/File;)V

    invoke-static {v1}, Lorg/eclipse/jgit/util/SystemReader;->setInstance(Lorg/eclipse/jgit/util/SystemReader;)V

    .line 84
    const/4 p0, 0x1

    sput-boolean p0, Ltt/xinjian/cn/GitWorkspace;->configured:Z
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 85
    monitor-exit v0

    return-void

    .line 68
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

    .line 383
    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object p0

    .line 384
    const-string v0, "hooksPath"

    const-string v1, "/dev/null"

    const-string v2, "core"

    const/4 v3, 0x0

    invoke-virtual {p0, v2, v3, v0, v1}, Lorg/eclipse/jgit/lib/StoredConfig;->setString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 385
    const-string v0, "symlinks"

    const/4 v1, 0x0

    invoke-virtual {p0, v2, v3, v0, v1}, Lorg/eclipse/jgit/lib/StoredConfig;->setBoolean(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Z)V

    .line 386
    const-string v0, "filemode"

    invoke-virtual {p0, v2, v3, v0, v1}, Lorg/eclipse/jgit/lib/StoredConfig;->setBoolean(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Z)V

    .line 387
    const-string v0, "gc"

    const-string v2, "auto"

    invoke-virtual {p0, v0, v3, v2, v1}, Lorg/eclipse/jgit/lib/StoredConfig;->setInt(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;I)V

    .line 388
    const-string v0, "followRedirects"

    const-string v1, "false"

    const-string v2, "http"

    invoke-virtual {p0, v2, v3, v0, v1}, Lorg/eclipse/jgit/lib/StoredConfig;->setString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 389
    const-string v0, "sslVerify"

    const/4 v1, 0x1

    invoke-virtual {p0, v2, v3, v0, v1}, Lorg/eclipse/jgit/lib/StoredConfig;->setBoolean(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Z)V

    .line 390
    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/StoredConfig;->save()V

    .line 391
    return-void
.end method

.method private static conflict(Lorg/eclipse/jgit/lib/Repository;Ljava/lang/String;)Lorg/json/JSONObject;
    .locals 8
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 748
    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/Repository;->readDirCache()Lorg/eclipse/jgit/dircache/DirCache;

    move-result-object v0

    .line 749
    new-instance v1, Lorg/json/JSONObject;

    invoke-direct {v1}, Lorg/json/JSONObject;-><init>()V

    .line 750
    const/4 v2, 0x0

    const/4 v3, 0x0

    :goto_0
    invoke-virtual {v0}, Lorg/eclipse/jgit/dircache/DirCache;->getEntryCount()I

    move-result v4

    if-ge v3, v4, :cond_3

    .line 751
    invoke-virtual {v0, v3}, Lorg/eclipse/jgit/dircache/DirCache;->getEntry(I)Lorg/eclipse/jgit/dircache/DirCacheEntry;

    move-result-object v4

    .line 752
    invoke-virtual {v4}, Lorg/eclipse/jgit/dircache/DirCacheEntry;->getPathString()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {p1, v5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5

    if-eqz v5, :cond_2

    invoke-virtual {v4}, Lorg/eclipse/jgit/dircache/DirCacheEntry;->getStage()I

    move-result v5

    if-nez v5, :cond_0

    goto :goto_1

    .line 753
    :cond_0
    invoke-virtual {v4}, Lorg/eclipse/jgit/dircache/DirCacheEntry;->getObjectId()Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object v5

    invoke-virtual {p0, v5}, Lorg/eclipse/jgit/lib/Repository;->open(Lorg/eclipse/jgit/lib/AnyObjectId;)Lorg/eclipse/jgit/lib/ObjectLoader;

    move-result-object v5

    const/high16 v6, 0x40000

    invoke-virtual {v5, v6}, Lorg/eclipse/jgit/lib/ObjectLoader;->getBytes(I)[B

    move-result-object v5

    .line 754
    new-instance v6, Ljava/lang/String;

    sget-object v7, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-direct {v6, v5, v7}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V

    .line 755
    invoke-virtual {v6, v2}, Ljava/lang/String;->indexOf(I)I

    move-result v5

    if-gez v5, :cond_1

    .line 756
    invoke-virtual {v4}, Lorg/eclipse/jgit/dircache/DirCacheEntry;->getStage()I

    move-result v4

    invoke-static {v4}, Ljava/lang/String;->valueOf(I)Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v1, v4, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    goto :goto_1

    .line 755
    :cond_1
    const-string p0, "\u4e8c\u8fdb\u5236\u51b2\u7a81\u53ef\u5728\u9009\u62e9\u89e3\u51b3\u65b9\u5f0f\u65f6\u5904\u7406\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0

    .line 750
    :cond_2
    :goto_1
    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    .line 758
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

    .line 336
    invoke-virtual {p0}, Ljava/io/File;->createNewFile()Z

    move-result v0

    if-nez v0, :cond_0

    return-void

    .line 337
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

    .line 338
    return-void

    .line 337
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

.method private credentials(Ljava/lang/String;Z)Lorg/eclipse/jgit/transport/CredentialsProvider;
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 418
    new-instance v0, Ljava/net/URI;

    invoke-direct {v0, p1}, Ljava/net/URI;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0}, Ljava/net/URI;->getHost()Ljava/lang/String;

    move-result-object p1

    const-string v0, "github.com"

    invoke-virtual {v0, p1}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result p1

    const/4 v0, 0x0

    if-nez p1, :cond_1

    .line 419
    if-nez p2, :cond_0

    .line 420
    return-object v0

    .line 419
    :cond_0
    const-string p1, "GitHub \u767b\u5f55\u53ea\u80fd\u7528\u4e8e github.com \u7684\u4ed3\u5e93\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1

    .line 422
    :cond_1
    iget-object p1, p0, Ltt/xinjian/cn/GitWorkspace;->github:Ltt/xinjian/cn/GitHubAccess;

    invoke-virtual {p1}, Ltt/xinjian/cn/GitHubAccess;->token()Ljava/lang/String;

    move-result-object p1

    .line 423
    if-eqz p2, :cond_3

    if-eqz p1, :cond_2

    goto :goto_0

    :cond_2
    const-string p1, "\u8bf7\u5148\u901a\u8fc7\u5de5\u7a0b\u7ba1\u7406\u4e2d\u7684 GitHub \u9762\u677f\u767b\u5f55\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1

    .line 424
    :cond_3
    :goto_0
    if-nez p1, :cond_4

    goto :goto_1

    :cond_4
    new-instance v0, Lorg/eclipse/jgit/transport/UsernamePasswordCredentialsProvider;

    const-string p2, "x-access-token"

    invoke-direct {v0, p2, p1}, Lorg/eclipse/jgit/transport/UsernamePasswordCredentialsProvider;-><init>(Ljava/lang/String;Ljava/lang/String;)V

    :goto_1
    return-object v0
.end method

.method private static diff(Lorg/eclipse/jgit/lib/Repository;Lorg/json/JSONObject;)Lorg/json/JSONObject;
    .locals 11
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 684
    const-string v0, "path"

    const-string v1, "commit"

    const-string v2, "mode"

    const-string v3, "work"

    invoke-virtual {p1, v2, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    .line 685
    new-instance v4, Lorg/eclipse/jgit/revwalk/RevWalk;

    invoke-direct {v4, p0}, Lorg/eclipse/jgit/revwalk/RevWalk;-><init>(Lorg/eclipse/jgit/lib/Repository;)V

    .line 687
    :try_start_0
    new-instance v5, Lorg/json/JSONObject;

    invoke-direct {v5}, Lorg/json/JSONObject;-><init>()V

    .line 688
    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v6

    const/4 v7, 0x0

    if-eqz v6, :cond_3

    .line 689
    invoke-virtual {p1, v1}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-static {v4, v1}, Ltt/xinjian/cn/GitWorkspace;->commit(Lorg/eclipse/jgit/revwalk/RevWalk;Ljava/lang/String;)Lorg/eclipse/jgit/revwalk/RevCommit;

    move-result-object v1

    .line 690
    const-string v2, "base"

    invoke-virtual {p1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    .line 691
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

    .line 692
    :cond_1
    invoke-static {v4, v2}, Ltt/xinjian/cn/GitWorkspace;->commit(Lorg/eclipse/jgit/revwalk/RevWalk;Ljava/lang/String;)Lorg/eclipse/jgit/revwalk/RevCommit;

    move-result-object v2

    .line 693
    :goto_0
    if-nez v2, :cond_2

    goto :goto_1

    :cond_2
    invoke-virtual {v2}, Lorg/eclipse/jgit/revwalk/RevCommit;->getTree()Lorg/eclipse/jgit/revwalk/RevTree;

    move-result-object v6

    :goto_1
    invoke-static {p0, v6}, Ltt/xinjian/cn/GitWorkspace;->tree(Lorg/eclipse/jgit/lib/Repository;Lorg/eclipse/jgit/lib/ObjectId;)Lorg/eclipse/jgit/treewalk/AbstractTreeIterator;

    move-result-object v2

    .line 694
    invoke-virtual {v1}, Lorg/eclipse/jgit/revwalk/RevCommit;->getTree()Lorg/eclipse/jgit/revwalk/RevTree;

    move-result-object v3

    invoke-static {p0, v3}, Ltt/xinjian/cn/GitWorkspace;->tree(Lorg/eclipse/jgit/lib/Repository;Lorg/eclipse/jgit/lib/ObjectId;)Lorg/eclipse/jgit/treewalk/AbstractTreeIterator;

    move-result-object v3

    .line 695
    const-string v6, "message"

    invoke-virtual {v1}, Lorg/eclipse/jgit/revwalk/RevCommit;->getFullMessage()Ljava/lang/String;

    move-result-object v1

    const/16 v8, 0x1000

    invoke-static {v1, v8}, Ltt/xinjian/cn/GitWorkspace;->shortText(Ljava/lang/String;I)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v5, v6, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 696
    goto :goto_4

    :cond_3
    const-string v1, "index"

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    const-string v6, "HEAD^{tree}"

    if-eqz v1, :cond_4

    .line 697
    :try_start_1
    invoke-virtual {p0, v6}, Lorg/eclipse/jgit/lib/Repository;->resolve(Ljava/lang/String;)Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object v1

    invoke-static {p0, v1}, Ltt/xinjian/cn/GitWorkspace;->tree(Lorg/eclipse/jgit/lib/Repository;Lorg/eclipse/jgit/lib/ObjectId;)Lorg/eclipse/jgit/treewalk/AbstractTreeIterator;

    move-result-object v2

    .line 698
    new-instance v3, Lorg/eclipse/jgit/dircache/DirCacheIterator;

    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/Repository;->readDirCache()Lorg/eclipse/jgit/dircache/DirCache;

    move-result-object v1

    invoke-direct {v3, v1}, Lorg/eclipse/jgit/dircache/DirCacheIterator;-><init>(Lorg/eclipse/jgit/dircache/DirCache;)V

    goto :goto_4

    .line 699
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

    .line 703
    :cond_5
    const-string p0, "\u672a\u77e5\u5dee\u5f02\u6765\u6e90\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0

    .line 700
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

    .line 701
    :cond_7
    new-instance v1, Lorg/eclipse/jgit/dircache/DirCacheIterator;

    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/Repository;->readDirCache()Lorg/eclipse/jgit/dircache/DirCache;

    move-result-object v2

    invoke-direct {v1, v2}, Lorg/eclipse/jgit/dircache/DirCacheIterator;-><init>(Lorg/eclipse/jgit/dircache/DirCache;)V

    move-object v2, v1

    .line 702
    :goto_3
    new-instance v3, Lorg/eclipse/jgit/treewalk/FileTreeIterator;

    invoke-direct {v3, p0}, Lorg/eclipse/jgit/treewalk/FileTreeIterator;-><init>(Lorg/eclipse/jgit/lib/Repository;)V

    .line 705
    :goto_4
    new-instance v1, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v1}, Ljava/io/ByteArrayOutputStream;-><init>()V

    .line 706
    new-instance v6, Lorg/eclipse/jgit/diff/DiffFormatter;

    invoke-direct {v6, v1}, Lorg/eclipse/jgit/diff/DiffFormatter;-><init>(Ljava/io/OutputStream;)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    .line 707
    :try_start_3
    invoke-virtual {v6, p0}, Lorg/eclipse/jgit/diff/DiffFormatter;->setRepository(Lorg/eclipse/jgit/lib/Repository;)V

    .line 708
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

    .line 709
    const/high16 p0, 0x80000

    invoke-virtual {v6, p0}, Lorg/eclipse/jgit/diff/DiffFormatter;->setBinaryFileThreshold(I)V

    .line 710
    invoke-virtual {p1, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    .line 711
    invoke-virtual {p0}, Ljava/lang/String;->isEmpty()Z

    move-result p1

    if-nez p1, :cond_9

    .line 712
    invoke-static {p0}, Ltt/xinjian/cn/ProjectFiles;->validatePath(Ljava/lang/String;)V

    .line 713
    invoke-static {p0}, Lorg/eclipse/jgit/treewalk/filter/PathFilter;->create(Ljava/lang/String;)Lorg/eclipse/jgit/treewalk/filter/PathFilter;

    move-result-object p1

    invoke-virtual {v6, p1}, Lorg/eclipse/jgit/diff/DiffFormatter;->setPathFilter(Lorg/eclipse/jgit/treewalk/filter/TreeFilter;)V

    .line 715
    :cond_9
    invoke-virtual {v6, v2, v3}, Lorg/eclipse/jgit/diff/DiffFormatter;->scan(Lorg/eclipse/jgit/treewalk/AbstractTreeIterator;Lorg/eclipse/jgit/treewalk/AbstractTreeIterator;)Ljava/util/List;

    move-result-object p1

    .line 716
    new-instance v2, Lorg/json/JSONArray;

    invoke-direct {v2}, Lorg/json/JSONArray;-><init>()V

    .line 717
    invoke-interface {p1}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v3

    :goto_6
    invoke-interface {v3}, Ljava/util/Iterator;->hasNext()Z

    move-result v8

    if-eqz v8, :cond_b

    invoke-interface {v3}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v8

    check-cast v8, Lorg/eclipse/jgit/diff/DiffEntry;

    .line 718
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

    .line 719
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

    .line 720
    goto :goto_6

    .line 721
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

    .line 722
    invoke-virtual {v1}, Ljava/io/ByteArrayOutputStream;->size()I

    move-result v3

    if-le v3, v0, :cond_c

    goto :goto_9

    .line 723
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

    .line 724
    :cond_d
    goto :goto_8

    .line 725
    :cond_e
    :goto_9
    const-string p0, "files"

    invoke-virtual {v5, p0, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p0

    const-string p1, "patch"

    const-string v2, "UTF-8"

    .line 726
    invoke-virtual {v1, v2}, Ljava/io/ByteArrayOutputStream;->toString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-static {v2, v0}, Ltt/xinjian/cn/GitWorkspace;->shortText(Ljava/lang/String;I)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {p0, p1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p0

    const-string p1, "truncated"

    .line 727
    invoke-virtual {v1}, Ljava/io/ByteArrayOutputStream;->size()I

    move-result v1

    if-le v1, v0, :cond_f

    const/4 v7, 0x1

    :cond_f
    invoke-virtual {p0, p1, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object p0
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    .line 728
    :try_start_4
    invoke-virtual {v6}, Lorg/eclipse/jgit/diff/DiffFormatter;->close()V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_2

    .line 729
    invoke-virtual {v4}, Lorg/eclipse/jgit/revwalk/RevWalk;->close()V

    .line 725
    return-object p0

    .line 706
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

    .line 685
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

    .line 198
    new-instance v0, Ljava/io/IOException;

    invoke-direct {v0, p0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    return-object v0
.end method

.method private static headName(Lorg/eclipse/jgit/lib/Repository;)Ljava/lang/String;
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 957
    const-string v0, "HEAD"

    invoke-virtual {p0, v0}, Lorg/eclipse/jgit/lib/Repository;->resolve(Ljava/lang/String;)Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object p0

    .line 958
    if-nez p0, :cond_0

    const-string p0, ""

    goto :goto_0

    :cond_0
    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/ObjectId;->name()Ljava/lang/String;

    move-result-object p0

    :goto_0
    return-object p0
.end method

.method private static history(Lorg/eclipse/jgit/api/Git;Lorg/json/JSONObject;)Lorg/json/JSONArray;
    .locals 8
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 637
    new-instance v0, Lorg/json/JSONArray;

    invoke-direct {v0}, Lorg/json/JSONArray;-><init>()V

    .line 638
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Git;->getRepository()Lorg/eclipse/jgit/lib/Repository;

    move-result-object p0

    .line 639
    const-string v1, "HEAD"

    invoke-virtual {p0, v1}, Lorg/eclipse/jgit/lib/Repository;->resolve(Ljava/lang/String;)Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object v2

    if-nez v2, :cond_0

    return-object v0

    .line 640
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

    .line 641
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

    .line 642
    new-instance v3, Lorg/eclipse/jgit/revwalk/RevWalk;

    invoke-direct {v3, p0}, Lorg/eclipse/jgit/revwalk/RevWalk;-><init>(Lorg/eclipse/jgit/lib/Repository;)V

    .line 643
    :try_start_0
    invoke-virtual {p0, v1}, Lorg/eclipse/jgit/lib/Repository;->resolve(Ljava/lang/String;)Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object p0

    invoke-virtual {v3, p0}, Lorg/eclipse/jgit/revwalk/RevWalk;->parseCommit(Lorg/eclipse/jgit/lib/AnyObjectId;)Lorg/eclipse/jgit/revwalk/RevCommit;

    move-result-object p0

    invoke-virtual {v3, p0}, Lorg/eclipse/jgit/revwalk/RevWalk;->markStart(Lorg/eclipse/jgit/revwalk/RevCommit;)V

    .line 644
    invoke-virtual {v3}, Lorg/eclipse/jgit/revwalk/RevWalk;->iterator()Ljava/util/Iterator;

    move-result-object p0

    :goto_0
    invoke-interface {p0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-eqz v1, :cond_3

    invoke-interface {p0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Lorg/eclipse/jgit/revwalk/RevCommit;

    .line 645
    add-int/lit8 v4, v2, -0x1

    if-lez v2, :cond_1

    goto :goto_1

    .line 646
    :cond_1
    invoke-virtual {v1}, Lorg/eclipse/jgit/revwalk/RevCommit;->getAuthorIdent()Lorg/eclipse/jgit/lib/PersonIdent;

    move-result-object v2

    .line 647
    new-instance v5, Lorg/json/JSONObject;

    invoke-direct {v5}, Lorg/json/JSONObject;-><init>()V

    const-string v6, "id"

    invoke-virtual {v1}, Lorg/eclipse/jgit/revwalk/RevCommit;->getName()Ljava/lang/String;

    move-result-object v7

    invoke-virtual {v5, v6, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v5

    const-string v6, "subject"

    .line 648
    invoke-virtual {v1}, Lorg/eclipse/jgit/revwalk/RevCommit;->getShortMessage()Ljava/lang/String;

    move-result-object v1

    const/16 v7, 0xf0

    invoke-static {v1, v7}, Ltt/xinjian/cn/GitWorkspace;->shortText(Ljava/lang/String;I)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v5, v6, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const-string v5, "author"

    .line 649
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/PersonIdent;->getName()Ljava/lang/String;

    move-result-object v6

    const/16 v7, 0x78

    invoke-static {v6, v7}, Ltt/xinjian/cn/GitWorkspace;->shortText(Ljava/lang/String;I)Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v1, v5, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const-string v5, "date"

    .line 650
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/PersonIdent;->getWhenAsInstant()Ljava/time/Instant;

    move-result-object v2

    invoke-virtual {v2}, Ljava/time/Instant;->toEpochMilli()J

    move-result-wide v6

    invoke-virtual {v1, v5, v6, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object v1

    .line 647
    invoke-virtual {v0, v1}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;

    .line 651
    invoke-virtual {v0}, Lorg/json/JSONArray;->length()I

    move-result v1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-ne v1, p1, :cond_2

    goto :goto_2

    .line 652
    :cond_2
    nop

    .line 644
    :goto_1
    move v2, v4

    goto :goto_0

    .line 653
    :cond_3
    :goto_2
    invoke-virtual {v3}, Lorg/eclipse/jgit/revwalk/RevWalk;->close()V

    .line 654
    return-object v0

    .line 642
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

.method private static historyRefs(Lorg/eclipse/jgit/lib/Repository;)Ljava/util/List;
    .locals 3
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lorg/eclipse/jgit/lib/Repository;",
            ")",
            "Ljava/util/List<",
            "Lorg/eclipse/jgit/lib/Ref;",
            ">;"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 483
    new-instance v0, Ljava/util/ArrayList;

    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/Repository;->getRefDatabase()Lorg/eclipse/jgit/lib/RefDatabase;

    move-result-object p0

    const-string v1, "refs/heads/"

    const-string v2, "refs/tags/"

    filled-new-array {v1, v2}, [Ljava/lang/String;

    move-result-object v1

    invoke-virtual {p0, v1}, Lorg/eclipse/jgit/lib/RefDatabase;->getRefsByPrefix([Ljava/lang/String;)Ljava/util/List;

    move-result-object p0

    invoke-direct {v0, p0}, Ljava/util/ArrayList;-><init>(Ljava/util/Collection;)V

    .line 484
    invoke-interface {v0}, Ljava/util/List;->isEmpty()Z

    move-result p0

    if-nez p0, :cond_0

    invoke-interface {v0}, Ljava/util/List;->size()I

    move-result p0

    const/16 v1, 0x60

    if-gt p0, v1, :cond_0

    .line 485
    return-object v0

    .line 484
    :cond_0
    const-string p0, "\u5907\u4efd Git \u5386\u53f2\u6700\u591a\u652f\u6301 96 \u4e2a\u672c\u5730\u5206\u652f\u53ca\u6807\u7b7e\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0
.end method

.method private static init(Ltt/xinjian/cn/GitWorkspace$Job;Lorg/json/JSONObject;Ljava/io/File;)Ljava/lang/Object;
    .locals 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 317
    invoke-virtual {p2}, Ljava/io/File;->exists()Z

    move-result p2

    if-nez p2, :cond_4

    .line 318
    const-string p2, "branch"

    const-string v0, "main"

    invoke-virtual {p1, p2, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-static {p2}, Ltt/xinjian/cn/GitWorkspace;->branch(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    .line 319
    invoke-virtual {p0}, Ltt/xinjian/cn/GitWorkspace$Job;->seal()V

    .line 320
    invoke-static {}, Lorg/eclipse/jgit/api/Git;->init()Lorg/eclipse/jgit/api/InitCommand;

    move-result-object v0

    iget-object v1, p0, Ltt/xinjian/cn/GitWorkspace$Job;->files:Ljava/io/File;

    invoke-virtual {v0, v1}, Lorg/eclipse/jgit/api/InitCommand;->setDirectory(Ljava/io/File;)Lorg/eclipse/jgit/api/InitCommand;

    move-result-object v0

    invoke-virtual {v0, p2}, Lorg/eclipse/jgit/api/InitCommand;->setInitialBranch(Ljava/lang/String;)Lorg/eclipse/jgit/api/InitCommand;

    move-result-object p2

    invoke-virtual {p2}, Lorg/eclipse/jgit/api/InitCommand;->call()Lorg/eclipse/jgit/api/Git;

    move-result-object p2

    .line 321
    :try_start_0
    invoke-virtual {p2}, Lorg/eclipse/jgit/api/Git;->getRepository()Lorg/eclipse/jgit/lib/Repository;

    move-result-object v0

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->configureRepository(Lorg/eclipse/jgit/lib/Repository;)V

    .line 322
    invoke-virtual {p2}, Lorg/eclipse/jgit/api/Git;->getRepository()Lorg/eclipse/jgit/lib/Repository;

    move-result-object v0

    invoke-static {v0, p1}, Ltt/xinjian/cn/GitWorkspace;->setIdentity(Lorg/eclipse/jgit/lib/Repository;Lorg/json/JSONObject;)V

    .line 323
    const-string v0, "readme"

    invoke-virtual {p1, v0}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_0

    .line 324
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

    .line 326
    :cond_0
    const-string v0, "ignore"

    invoke-virtual {p1, v0}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_1

    .line 327
    new-instance p1, Ljava/io/File;

    iget-object p0, p0, Ltt/xinjian/cn/GitWorkspace$Job;->files:Ljava/io/File;

    const-string v0, ".gitignore"

    invoke-direct {p1, p0, v0}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    const-string p0, ".DS_Store\n.env\n.env.*\n!.env.example\n*.jks\n*.keystore\n*.p12\n*.pfx\n*.pem\n*.key\nnode_modules/\n__pycache__/\n.venv/\n*.pyc\n*.class\n.gradle/\nbuild/\ndist/\n"

    invoke-static {p1, p0}, Ltt/xinjian/cn/GitWorkspace;->createText(Ljava/io/File;Ljava/lang/String;)V

    .line 331
    :cond_1
    invoke-static {p2}, Ltt/xinjian/cn/GitWorkspace;->status(Lorg/eclipse/jgit/api/Git;)Lorg/json/JSONObject;

    move-result-object p0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 332
    if-eqz p2, :cond_2

    invoke-virtual {p2}, Lorg/eclipse/jgit/api/Git;->close()V

    .line 331
    :cond_2
    return-object p0

    .line 320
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

    .line 317
    :cond_4
    const-string p0, "\u5de5\u7a0b\u5df2\u5305\u542b Git \u4ed3\u5e93\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0
.end method

.method private static isMerging(Lorg/eclipse/jgit/lib/Repository;)Z
    .locals 2

    .line 894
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

    .line 141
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

    .line 345
    instance-of v0, p0, Lorg/eclipse/jgit/transport/TransportBundle;

    if-eqz v0, :cond_0

    .line 346
    const/4 v0, 0x1

    invoke-virtual {p0, v0}, Lorg/eclipse/jgit/transport/Transport;->setCheckFetchedObjects(Z)V

    .line 347
    return-void

    .line 345
    :cond_0
    new-instance p0, Ljava/lang/IllegalArgumentException;

    const-string v0, "Git Bundle \u683c\u5f0f\u65e0\u6548\u3002"

    invoke-direct {p0, v0}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method static synthetic lambda$locksProject$1(Ljava/lang/String;Ltt/xinjian/cn/GitWorkspace$Job;)Z
    .locals 6

    .line 151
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

    .line 152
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

    .line 151
    :goto_0
    return p0
.end method

.method static synthetic lambda$restoreHistory$5(Lorg/eclipse/jgit/transport/Transport;)V
    .locals 1

    .line 569
    instance-of v0, p0, Lorg/eclipse/jgit/transport/TransportBundle;

    if-eqz v0, :cond_0

    .line 570
    const/4 v0, 0x1

    invoke-virtual {p0, v0}, Lorg/eclipse/jgit/transport/Transport;->setCheckFetchedObjects(Z)V

    .line 571
    return-void

    .line 569
    :cond_0
    new-instance p0, Ljava/lang/IllegalArgumentException;

    const-string v0, "\u5386\u53f2\u6587\u4ef6\u5fc5\u987b\u4e3a Git Bundle\u3002"

    invoke-direct {p0, v0}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method private static localBranch(Lorg/eclipse/jgit/lib/Repository;)Ljava/lang/String;
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 935
    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/Repository;->getBranch()Ljava/lang/String;

    move-result-object v0

    .line 936
    if-eqz v0, :cond_0

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "refs/heads/"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/Repository;->getFullBranch()Ljava/lang/String;

    move-result-object p0

    invoke-virtual {v1, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_0

    .line 937
    return-object v0

    .line 936
    :cond_0
    const-string p0, "\u8bf7\u5148\u5207\u6362\u5230\u672c\u5730\u5206\u652f\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0
.end method

.method private static makeCommit(Lorg/eclipse/jgit/api/Git;Lorg/json/JSONObject;)Lorg/json/JSONObject;
    .locals 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 853
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Git;->getRepository()Lorg/eclipse/jgit/lib/Repository;

    move-result-object v0

    .line 854
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Git;->status()Lorg/eclipse/jgit/api/StatusCommand;

    move-result-object v1

    invoke-virtual {v1}, Lorg/eclipse/jgit/api/StatusCommand;->call()Lorg/eclipse/jgit/api/Status;

    move-result-object v1

    .line 855
    invoke-static {v1}, Ltt/xinjian/cn/GitWorkspace;->staged(Lorg/eclipse/jgit/api/Status;)Ljava/util/Set;

    move-result-object v2

    .line 856
    invoke-virtual {v1}, Lorg/eclipse/jgit/api/Status;->getConflicting()Ljava/util/Set;

    move-result-object v3

    invoke-interface {v3}, Ljava/util/Set;->isEmpty()Z

    move-result v3

    if-eqz v3, :cond_9

    .line 857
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

    .line 858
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

    .line 859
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

    .line 860
    :cond_6
    const-string v1, "message"

    invoke-virtual {p1, v1}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v1

    .line 861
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

    .line 862
    invoke-static {v0, p1}, Ltt/xinjian/cn/GitWorkspace;->setIdentity(Lorg/eclipse/jgit/lib/Repository;Lorg/json/JSONObject;)V

    .line 863
    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object p1

    .line 864
    const-string v0, "name"

    const-string v2, "user"

    const/4 v3, 0x0

    invoke-virtual {p1, v2, v3, v0}, Lorg/eclipse/jgit/lib/StoredConfig;->getString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    const-string v4, "email"

    invoke-virtual {p1, v2, v3, v4}, Lorg/eclipse/jgit/lib/StoredConfig;->getString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 865
    if-eqz v0, :cond_7

    if-eqz p1, :cond_7

    .line 866
    new-instance v2, Lorg/eclipse/jgit/lib/PersonIdent;

    invoke-direct {v2, v0, p1}, Lorg/eclipse/jgit/lib/PersonIdent;-><init>(Ljava/lang/String;Ljava/lang/String;)V

    .line 867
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

    .line 868
    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->status(Lorg/eclipse/jgit/api/Git;)Lorg/json/JSONObject;

    move-result-object p0

    const-string v0, "commit"

    invoke-virtual {p1}, Lorg/eclipse/jgit/revwalk/RevCommit;->getName()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p0, v0, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p0

    return-object p0

    .line 865
    :cond_7
    const-string p0, "\u8bf7\u5148\u914d\u7f6e\u63d0\u4ea4\u59d3\u540d\u548c\u90ae\u7bb1\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0

    .line 861
    :cond_8
    const-string p0, "\u8bf7\u8f93\u5165 1 \u5230 4000 \u5b57\u7684\u63d0\u4ea4\u8bf4\u660e\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0

    .line 856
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

    .line 883
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Git;->getRepository()Lorg/eclipse/jgit/lib/Repository;

    move-result-object v0

    .line 884
    invoke-static {v0, p1}, Ltt/xinjian/cn/GitWorkspace;->allowedRef(Lorg/eclipse/jgit/lib/Repository;Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_1

    .line 885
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

    .line 886
    invoke-static {v0, v1}, Ltt/xinjian/cn/GitWorkspace;->validateTree(Lorg/eclipse/jgit/lib/Repository;Lorg/eclipse/jgit/lib/ObjectId;)V

    .line 887
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Git;->merge()Lorg/eclipse/jgit/api/MergeCommand;

    move-result-object v1

    invoke-virtual {v0, p1}, Lorg/eclipse/jgit/lib/Repository;->exactRef(Ljava/lang/String;)Lorg/eclipse/jgit/lib/Ref;

    move-result-object p1

    invoke-virtual {v1, p1}, Lorg/eclipse/jgit/api/MergeCommand;->include(Lorg/eclipse/jgit/lib/Ref;)Lorg/eclipse/jgit/api/MergeCommand;

    move-result-object p1

    .line 888
    if-eqz p2, :cond_0

    sget-object p2, Lorg/eclipse/jgit/api/MergeCommand$FastForwardMode;->FF_ONLY:Lorg/eclipse/jgit/api/MergeCommand$FastForwardMode;

    goto :goto_0

    :cond_0
    sget-object p2, Lorg/eclipse/jgit/api/MergeCommand$FastForwardMode;->FF:Lorg/eclipse/jgit/api/MergeCommand$FastForwardMode;

    :goto_0
    invoke-virtual {p1, p2}, Lorg/eclipse/jgit/api/MergeCommand;->setFastForward(Lorg/eclipse/jgit/api/MergeCommand$FastForwardMode;)Lorg/eclipse/jgit/api/MergeCommand;

    move-result-object p1

    .line 889
    const/4 p2, 0x0

    invoke-virtual {p1, p2}, Lorg/eclipse/jgit/api/MergeCommand;->setCommit(Z)Lorg/eclipse/jgit/api/MergeCommand;

    move-result-object p1

    invoke-virtual {p1}, Lorg/eclipse/jgit/api/MergeCommand;->call()Lorg/eclipse/jgit/api/MergeResult;

    move-result-object p1

    .line 890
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

    .line 884
    :cond_1
    const-string p0, "\u76ee\u6807\u5206\u652f\u4e0d\u5b58\u5728\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0
.end method

.method private static message(Ltt/xinjian/cn/GitWorkspace$Job;Ljava/lang/Throwable;)Ljava/lang/String;
    .locals 1

    .line 201
    iget-boolean v0, p0, Ltt/xinjian/cn/GitWorkspace$Job;->oversized:Z

    if-eqz v0, :cond_0

    const-string p0, "Git \u5bf9\u8c61\u8d85\u8fc7 128 MiB \u9650\u5236\u3002"

    return-object p0

    .line 202
    :cond_0
    iget-boolean v0, p0, Ltt/xinjian/cn/GitWorkspace$Job;->cancelled:Z

    if-eqz v0, :cond_1

    const-string p0, "\u64cd\u4f5c\u5df2\u53d6\u6d88\u3002"

    return-object p0

    .line 203
    :cond_1
    instance-of v0, p1, Ljava/lang/LinkageError;

    if-eqz v0, :cond_2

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

    .line 204
    :cond_2
    iget-object p0, p0, Ltt/xinjian/cn/GitWorkspace$Job;->files:Ljava/io/File;

    if-nez p0, :cond_3

    instance-of p0, p1, Ljava/io/IOException;

    if-nez p0, :cond_3

    const-string p0, "\u65e0\u6cd5\u8bfb\u53d6 GitHub \u54cd\u5e94\uff0c\u8bf7\u7a0d\u540e\u91cd\u8bd5\u3002"

    return-object p0

    .line 205
    :cond_3
    invoke-virtual {p1}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object p0

    .line 206
    if-nez p0, :cond_4

    const-string p0, "Git \u64cd\u4f5c\u5931\u8d25\u3002"

    return-object p0

    .line 207
    :cond_4
    invoke-virtual {p1}, Ljava/lang/Throwable;->getCause()Ljava/lang/Throwable;

    move-result-object p1

    .line 208
    instance-of v0, p1, Ljava/net/UnknownHostException;

    if-eqz v0, :cond_5

    const-string p0, "\u65e0\u6cd5\u89e3\u6790\u8fdc\u7a0b\u4e3b\u673a\uff0c\u8bf7\u68c0\u67e5\u7f51\u7edc\u3002"

    return-object p0

    .line 209
    :cond_5
    instance-of v0, p1, Ljavax/net/ssl/SSLException;

    if-eqz v0, :cond_6

    const-string p0, "\u65e0\u6cd5\u9a8c\u8bc1\u8fdc\u7a0b HTTPS \u8fde\u63a5\u3002"

    return-object p0

    .line 210
    :cond_6
    instance-of p1, p1, Ljava/net/SocketTimeoutException;

    if-eqz p1, :cond_7

    const-string p0, "\u8fdc\u7a0b Git \u8fde\u63a5\u8d85\u65f6\u3002"

    return-object p0

    .line 211
    :cond_7
    const-string p1, "(?i)https?://[^\\s]+"

    const-string v0, "[\u8fdc\u7a0b\u5730\u5740]"

    invoke-virtual {p0, p1, v0}, Ljava/lang/String;->replaceAll(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    .line 212
    const-string p1, "\\b(?:github_pat_[\\w]{20,}|gh[pousr]_[A-Za-z0-9]{24,})"

    const-string v0, "[\u51ed\u636e]"

    invoke-virtual {p0, p1, v0}, Ljava/lang/String;->replaceAll(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    .line 213
    const-string p1, "[\\r\\n\\p{Cntrl}]"

    const-string v0, " "

    invoke-virtual {p0, p1, v0}, Ljava/lang/String;->replaceAll(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    .line 214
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
    .locals 8
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 762
    invoke-virtual {p1}, Lorg/eclipse/jgit/api/Git;->getRepository()Lorg/eclipse/jgit/lib/Repository;

    move-result-object v0

    .line 764
    const-string v1, "fetch"

    iget-object v2, p3, Ltt/xinjian/cn/GitWorkspace$Job;->operation:Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_b

    const-string v1, "pull"

    iget-object v2, p3, Ltt/xinjian/cn/GitWorkspace$Job;->operation:Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_b

    const-string v1, "push"

    iget-object v2, p3, Ltt/xinjian/cn/GitWorkspace$Job;->operation:Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_0

    goto/16 :goto_5

    .line 767
    :cond_0
    invoke-virtual {p3}, Ltt/xinjian/cn/GitWorkspace$Job;->seal()V

    .line 768
    iget-object p3, p3, Ltt/xinjian/cn/GitWorkspace$Job;->operation:Ljava/lang/String;

    invoke-virtual {p3}, Ljava/lang/String;->hashCode()I

    move-result v1

    const/4 v2, 0x1

    const-string v3, "remote"

    const/4 v4, 0x0

    sparse-switch v1, :sswitch_data_0

    :cond_1
    goto/16 :goto_0

    :sswitch_0
    const-string v1, "upstream"

    invoke-virtual {p3, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p3

    if-eqz p3, :cond_1

    const/16 p3, 0xb

    goto/16 :goto_1

    :sswitch_1
    const-string v1, "checkout"

    invoke-virtual {p3, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p3

    if-eqz p3, :cond_1

    const/16 p3, 0x8

    goto/16 :goto_1

    :sswitch_2
    const-string v1, "resolve"

    invoke-virtual {p3, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p3

    if-eqz p3, :cond_1

    const/16 p3, 0xc

    goto/16 :goto_1

    :sswitch_3
    const-string v1, "createBranch"

    invoke-virtual {p3, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p3

    if-eqz p3, :cond_1

    const/4 p3, 0x5

    goto/16 :goto_1

    :sswitch_4
    const-string v1, "merge"

    invoke-virtual {p3, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p3

    if-eqz p3, :cond_1

    const/16 p3, 0x9

    goto :goto_1

    :sswitch_5
    const-string v1, "add"

    invoke-virtual {p3, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p3

    if-eqz p3, :cond_1

    const/4 p3, 0x0

    goto :goto_1

    :sswitch_6
    const-string v1, "identity"

    invoke-virtual {p3, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p3

    if-eqz p3, :cond_1

    const/4 p3, 0x3

    goto :goto_1

    :sswitch_7
    const-string v1, "unstage"

    invoke-virtual {p3, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p3

    if-eqz p3, :cond_1

    const/4 p3, 0x2

    goto :goto_1

    :sswitch_8
    const-string v1, "renameBranch"

    invoke-virtual {p3, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p3

    if-eqz p3, :cond_1

    const/4 p3, 0x6

    goto :goto_1

    :sswitch_9
    invoke-virtual {p3, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p3

    if-eqz p3, :cond_1

    const/16 p3, 0xa

    goto :goto_1

    :sswitch_a
    const-string v1, "abortMerge"

    invoke-virtual {p3, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p3

    if-eqz p3, :cond_1

    const/16 p3, 0xd

    goto :goto_1

    :sswitch_b
    const-string v1, "deleteBranch"

    invoke-virtual {p3, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p3

    if-eqz p3, :cond_1

    const/4 p3, 0x7

    goto :goto_1

    :sswitch_c
    const-string v1, "commit"

    invoke-virtual {p3, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p3

    if-eqz p3, :cond_1

    const/4 p3, 0x4

    goto :goto_1

    :sswitch_d
    const-string v1, "addAll"

    invoke-virtual {p3, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p3

    if-eqz p3, :cond_1

    const/4 p3, 0x1

    goto :goto_1

    :goto_0
    const/4 p3, -0x1

    :goto_1
    const-string v1, "url"

    const-string v5, "target"

    const-string v6, "HEAD"

    const-string v7, "branch"

    packed-switch p3, :pswitch_data_0

    .line 840
    const-string p1, "\u672a\u77e5 Git \u64cd\u4f5c\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1

    .line 836
    :pswitch_0
    const-string p3, "confirmed"

    invoke-virtual {p2, p3}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result p2

    if-eqz p2, :cond_2

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->isMerging(Lorg/eclipse/jgit/lib/Repository;)Z

    move-result p2

    if-eqz p2, :cond_2

    .line 838
    invoke-virtual {p1}, Lorg/eclipse/jgit/api/Git;->reset()Lorg/eclipse/jgit/api/ResetCommand;

    move-result-object p2

    sget-object p3, Lorg/eclipse/jgit/api/ResetCommand$ResetType;->HARD:Lorg/eclipse/jgit/api/ResetCommand$ResetType;

    invoke-virtual {p2, p3}, Lorg/eclipse/jgit/api/ResetCommand;->setMode(Lorg/eclipse/jgit/api/ResetCommand$ResetType;)Lorg/eclipse/jgit/api/ResetCommand;

    move-result-object p2

    invoke-virtual {p2, v6}, Lorg/eclipse/jgit/api/ResetCommand;->setRef(Ljava/lang/String;)Lorg/eclipse/jgit/api/ResetCommand;

    move-result-object p2

    invoke-virtual {p2}, Lorg/eclipse/jgit/api/ResetCommand;->call()Lorg/eclipse/jgit/lib/Ref;

    .line 839
    goto/16 :goto_4

    .line 836
    :cond_2
    const-string p1, "\u8bf7\u786e\u8ba4\u4e2d\u6b62\u5f53\u524d\u5408\u5e76\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1

    .line 833
    :pswitch_1
    invoke-static {p1, p2}, Ltt/xinjian/cn/GitWorkspace;->resolveConflict(Lorg/eclipse/jgit/api/Git;Lorg/json/JSONObject;)V

    .line 834
    goto/16 :goto_4

    .line 825
    :pswitch_2
    invoke-virtual {p2, v5}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-static {p2}, Ltt/xinjian/cn/GitWorkspace;->branch(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    .line 826
    new-instance p3, Ljava/lang/StringBuilder;

    invoke-direct {p3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "refs/remotes/origin/"

    invoke-virtual {p3, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p3

    invoke-virtual {p3, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p3

    invoke-virtual {p3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p3

    invoke-virtual {v0, p3}, Lorg/eclipse/jgit/lib/Repository;->exactRef(Ljava/lang/String;)Lorg/eclipse/jgit/lib/Ref;

    move-result-object p3

    if-eqz p3, :cond_3

    .line 827
    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object p3

    const-string v2, "origin"

    invoke-virtual {p3, v3, v2, v1}, Lorg/eclipse/jgit/lib/StoredConfig;->getString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p3

    if-eqz p3, :cond_3

    .line 830
    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->localBranch(Lorg/eclipse/jgit/lib/Repository;)Ljava/lang/String;

    move-result-object p3

    invoke-static {v0, p3, p2}, Ltt/xinjian/cn/GitWorkspace;->setUpstream(Lorg/eclipse/jgit/lib/Repository;Ljava/lang/String;Ljava/lang/String;)V

    .line 831
    goto/16 :goto_4

    .line 828
    :cond_3
    const-string p1, "\u8bf7\u5148 Fetch \u5bf9\u5e94\u7684 origin \u5206\u652f\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1

    .line 820
    :pswitch_3
    invoke-virtual {p2, v1}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p3

    invoke-static {p3}, Ltt/xinjian/cn/GitWorkspace;->remoteUrl(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p3

    invoke-static {v0, p3}, Ltt/xinjian/cn/GitWorkspace;->setRemote(Lorg/eclipse/jgit/lib/Repository;Ljava/lang/String;)V

    .line 821
    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object p3

    const-string v1, "authenticated"

    invoke-virtual {p2, v1}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result p2

    const-string v1, "xinjian"

    const/4 v2, 0x0

    const-string v3, "githubAuth"

    invoke-virtual {p3, v1, v2, v3, p2}, Lorg/eclipse/jgit/lib/StoredConfig;->setBoolean(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Z)V

    .line 822
    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object p2

    invoke-virtual {p2}, Lorg/eclipse/jgit/lib/StoredConfig;->save()V

    .line 823
    goto/16 :goto_4

    .line 817
    :pswitch_4
    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->clean(Lorg/eclipse/jgit/api/Git;)V

    .line 818
    const-string p3, "ref"

    invoke-virtual {p2, p3}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-static {p1, p2, v4}, Ltt/xinjian/cn/GitWorkspace;->merge(Lorg/eclipse/jgit/api/Git;Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object p1

    return-object p1

    .line 809
    :pswitch_5
    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->clean(Lorg/eclipse/jgit/api/Git;)V

    .line 810
    invoke-virtual {p2, v7}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-static {p2}, Ltt/xinjian/cn/GitWorkspace;->branch(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    .line 811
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

    .line 812
    if-eqz p3, :cond_4

    .line 813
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

    .line 814
    invoke-virtual {p1}, Lorg/eclipse/jgit/api/Git;->checkout()Lorg/eclipse/jgit/api/CheckoutCommand;

    move-result-object p3

    invoke-virtual {p3, p2}, Lorg/eclipse/jgit/api/CheckoutCommand;->setName(Ljava/lang/String;)Lorg/eclipse/jgit/api/CheckoutCommand;

    move-result-object p2

    invoke-virtual {p2}, Lorg/eclipse/jgit/api/CheckoutCommand;->call()Lorg/eclipse/jgit/lib/Ref;

    .line 815
    goto/16 :goto_4

    .line 812
    :cond_4
    const-string p1, "\u672c\u5730\u5206\u652f\u4e0d\u5b58\u5728\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1

    .line 806
    :pswitch_6
    invoke-virtual {p1}, Lorg/eclipse/jgit/api/Git;->branchDelete()Lorg/eclipse/jgit/api/DeleteBranchCommand;

    move-result-object p3

    invoke-virtual {p2, v7}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-static {p2}, Ltt/xinjian/cn/GitWorkspace;->branch(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    filled-new-array {p2}, [Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p3, p2}, Lorg/eclipse/jgit/api/DeleteBranchCommand;->setBranchNames([Ljava/lang/String;)Lorg/eclipse/jgit/api/DeleteBranchCommand;

    move-result-object p2

    invoke-virtual {p2, v4}, Lorg/eclipse/jgit/api/DeleteBranchCommand;->setForce(Z)Lorg/eclipse/jgit/api/DeleteBranchCommand;

    move-result-object p2

    invoke-virtual {p2}, Lorg/eclipse/jgit/api/DeleteBranchCommand;->call()Ljava/util/List;

    .line 807
    goto/16 :goto_4

    .line 803
    :pswitch_7
    invoke-virtual {p1}, Lorg/eclipse/jgit/api/Git;->branchRename()Lorg/eclipse/jgit/api/RenameBranchCommand;

    move-result-object p3

    invoke-virtual {p2, v7}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->branch(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p3, v0}, Lorg/eclipse/jgit/api/RenameBranchCommand;->setOldName(Ljava/lang/String;)Lorg/eclipse/jgit/api/RenameBranchCommand;

    move-result-object p3

    invoke-virtual {p2, v5}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-static {p2}, Ltt/xinjian/cn/GitWorkspace;->branch(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p3, p2}, Lorg/eclipse/jgit/api/RenameBranchCommand;->setNewName(Ljava/lang/String;)Lorg/eclipse/jgit/api/RenameBranchCommand;

    move-result-object p2

    invoke-virtual {p2}, Lorg/eclipse/jgit/api/RenameBranchCommand;->call()Lorg/eclipse/jgit/lib/Ref;

    .line 804
    goto/16 :goto_4

    .line 796
    :pswitch_8
    invoke-virtual {p2, v7}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p3

    invoke-static {p3}, Ltt/xinjian/cn/GitWorkspace;->branch(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p3

    .line 797
    const-string v1, "start"

    invoke-virtual {p2, v1}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    .line 798
    invoke-virtual {p2}, Ljava/lang/String;->isEmpty()Z

    move-result v1

    if-nez v1, :cond_6

    invoke-static {p2}, Lorg/eclipse/jgit/lib/ObjectId;->isId(Ljava/lang/String;)Z

    move-result v1

    if-nez v1, :cond_6

    invoke-static {v0, p2}, Ltt/xinjian/cn/GitWorkspace;->allowedRef(Lorg/eclipse/jgit/lib/Repository;Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_5

    goto :goto_2

    :cond_5
    const-string p1, "\u627e\u4e0d\u5230\u8d77\u59cb\u5f15\u7528\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1

    .line 799
    :cond_6
    :goto_2
    invoke-virtual {p2}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_7

    invoke-virtual {p1}, Lorg/eclipse/jgit/api/Git;->branchCreate()Lorg/eclipse/jgit/api/CreateBranchCommand;

    move-result-object p2

    invoke-virtual {p2, p3}, Lorg/eclipse/jgit/api/CreateBranchCommand;->setName(Ljava/lang/String;)Lorg/eclipse/jgit/api/CreateBranchCommand;

    move-result-object p2

    invoke-virtual {p2}, Lorg/eclipse/jgit/api/CreateBranchCommand;->call()Lorg/eclipse/jgit/lib/Ref;

    goto/16 :goto_4

    .line 800
    :cond_7
    invoke-virtual {p1}, Lorg/eclipse/jgit/api/Git;->branchCreate()Lorg/eclipse/jgit/api/CreateBranchCommand;

    move-result-object v0

    invoke-virtual {v0, p3}, Lorg/eclipse/jgit/api/CreateBranchCommand;->setName(Ljava/lang/String;)Lorg/eclipse/jgit/api/CreateBranchCommand;

    move-result-object p3

    invoke-virtual {p3, p2}, Lorg/eclipse/jgit/api/CreateBranchCommand;->setStartPoint(Ljava/lang/String;)Lorg/eclipse/jgit/api/CreateBranchCommand;

    move-result-object p2

    invoke-virtual {p2}, Lorg/eclipse/jgit/api/CreateBranchCommand;->call()Lorg/eclipse/jgit/lib/Ref;

    .line 801
    goto/16 :goto_4

    .line 794
    :pswitch_9
    invoke-static {p1, p2}, Ltt/xinjian/cn/GitWorkspace;->makeCommit(Lorg/eclipse/jgit/api/Git;Lorg/json/JSONObject;)Lorg/json/JSONObject;

    move-result-object p1

    return-object p1

    .line 791
    :pswitch_a
    invoke-static {v0, p2}, Ltt/xinjian/cn/GitWorkspace;->setIdentity(Lorg/eclipse/jgit/lib/Repository;Lorg/json/JSONObject;)V

    .line 792
    goto/16 :goto_4

    .line 785
    :pswitch_b
    invoke-static {p2}, Ltt/xinjian/cn/GitWorkspace;->path(Lorg/json/JSONObject;)Ljava/lang/String;

    move-result-object p2

    .line 786
    invoke-virtual {p1}, Lorg/eclipse/jgit/api/Git;->status()Lorg/eclipse/jgit/api/StatusCommand;

    move-result-object p3

    invoke-virtual {p3}, Lorg/eclipse/jgit/api/StatusCommand;->call()Lorg/eclipse/jgit/api/Status;

    move-result-object p3

    invoke-virtual {p3}, Lorg/eclipse/jgit/api/Status;->getConflicting()Ljava/util/Set;

    move-result-object p3

    invoke-interface {p3, p2}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result p3

    if-nez p3, :cond_9

    .line 787
    invoke-virtual {v0, v6}, Lorg/eclipse/jgit/lib/Repository;->resolve(Ljava/lang/String;)Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object p3

    if-nez p3, :cond_8

    invoke-virtual {p1}, Lorg/eclipse/jgit/api/Git;->rm()Lorg/eclipse/jgit/api/RmCommand;

    move-result-object p3

    invoke-virtual {p3, v2}, Lorg/eclipse/jgit/api/RmCommand;->setCached(Z)Lorg/eclipse/jgit/api/RmCommand;

    move-result-object p3

    invoke-virtual {p3, p2}, Lorg/eclipse/jgit/api/RmCommand;->addFilepattern(Ljava/lang/String;)Lorg/eclipse/jgit/api/RmCommand;

    move-result-object p2

    invoke-virtual {p2}, Lorg/eclipse/jgit/api/RmCommand;->call()Lorg/eclipse/jgit/dircache/DirCache;

    goto :goto_4

    .line 788
    :cond_8
    invoke-virtual {p1}, Lorg/eclipse/jgit/api/Git;->reset()Lorg/eclipse/jgit/api/ResetCommand;

    move-result-object p3

    invoke-virtual {p3, v6}, Lorg/eclipse/jgit/api/ResetCommand;->setRef(Ljava/lang/String;)Lorg/eclipse/jgit/api/ResetCommand;

    move-result-object p3

    invoke-virtual {p3, p2}, Lorg/eclipse/jgit/api/ResetCommand;->addPath(Ljava/lang/String;)Lorg/eclipse/jgit/api/ResetCommand;

    move-result-object p2

    invoke-virtual {p2}, Lorg/eclipse/jgit/api/ResetCommand;->call()Lorg/eclipse/jgit/lib/Ref;

    .line 789
    goto :goto_4

    .line 786
    :cond_9
    const-string p1, "\u8bf7\u5148\u89e3\u51b3\u8be5\u6587\u4ef6\u7684\u5408\u5e76\u51b2\u7a81\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1

    .line 773
    :pswitch_c
    invoke-virtual {p1}, Lorg/eclipse/jgit/api/Git;->status()Lorg/eclipse/jgit/api/StatusCommand;

    move-result-object p2

    invoke-virtual {p2}, Lorg/eclipse/jgit/api/StatusCommand;->call()Lorg/eclipse/jgit/api/Status;

    move-result-object p2

    .line 774
    new-instance p3, Ljava/util/TreeSet;

    invoke-virtual {p2}, Lorg/eclipse/jgit/api/Status;->getModified()Ljava/util/Set;

    move-result-object v0

    invoke-direct {p3, v0}, Ljava/util/TreeSet;-><init>(Ljava/util/Collection;)V

    .line 775
    invoke-virtual {p2}, Lorg/eclipse/jgit/api/Status;->getMissing()Ljava/util/Set;

    move-result-object v0

    invoke-interface {p3, v0}, Ljava/util/Set;->addAll(Ljava/util/Collection;)Z

    .line 776
    invoke-virtual {p2}, Lorg/eclipse/jgit/api/Status;->getUntracked()Ljava/util/Set;

    move-result-object p2

    invoke-interface {p3, p2}, Ljava/util/Set;->addAll(Ljava/util/Collection;)Z

    .line 777
    new-instance p2, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda4;

    invoke-direct {p2}, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda4;-><init>()V

    invoke-interface {p3, p2}, Ljava/util/Set;->removeIf(Ljava/util/function/Predicate;)Z

    .line 778
    invoke-interface {p3}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object p2

    :goto_3
    invoke-interface {p2}, Ljava/util/Iterator;->hasNext()Z

    move-result p3

    if-eqz p3, :cond_a

    invoke-interface {p2}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object p3

    check-cast p3, Ljava/lang/String;

    .line 779
    invoke-static {p3}, Ltt/xinjian/cn/ProjectFiles;->validatePath(Ljava/lang/String;)V

    .line 780
    invoke-static {p1, p3}, Ltt/xinjian/cn/GitWorkspace;->stage(Lorg/eclipse/jgit/api/Git;Ljava/lang/String;)V

    .line 781
    goto :goto_3

    .line 782
    :cond_a
    goto :goto_4

    .line 770
    :pswitch_d
    invoke-static {p2}, Ltt/xinjian/cn/GitWorkspace;->path(Lorg/json/JSONObject;)Ljava/lang/String;

    move-result-object p2

    invoke-static {p1, p2}, Ltt/xinjian/cn/GitWorkspace;->stage(Lorg/eclipse/jgit/api/Git;Ljava/lang/String;)V

    .line 771
    nop

    .line 842
    :goto_4
    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->status(Lorg/eclipse/jgit/api/Git;)Lorg/json/JSONObject;

    move-result-object p1

    return-object p1

    .line 765
    :cond_b
    :goto_5
    invoke-direct {p0, p1, p2, p3}, Ltt/xinjian/cn/GitWorkspace;->sync(Lorg/eclipse/jgit/api/Git;Lorg/json/JSONObject;Ltt/xinjian/cn/GitWorkspace$Job;)Lorg/json/JSONObject;

    move-result-object p1

    return-object p1

    nop

    :sswitch_data_0
    .sparse-switch
        -0x54ca46c0 -> :sswitch_d
        -0x50c0d6c9 -> :sswitch_c
        -0x4a7394d3 -> :sswitch_b
        -0x4a71f118 -> :sswitch_a
        -0x37b507ba -> :sswitch_9
        -0x1e639d80 -> :sswitch_8
        -0x108713fb -> :sswitch_7
        -0x8178f42 -> :sswitch_6
        0x178a1 -> :sswitch_5
        0x62fa438 -> :sswitch_4
        0x3e6405be -> :sswitch_3
        0x416881ec -> :sswitch_2
        0x5b9b4d46 -> :sswitch_1
        0x6978bddb -> :sswitch_0
    .end sparse-switch

    :pswitch_data_0
    .packed-switch 0x0
        :pswitch_d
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

    .line 394
    const/4 v0, 0x1

    invoke-virtual {p0, v0}, Lorg/eclipse/jgit/transport/Transport;->setCheckFetchedObjects(Z)V

    .line 395
    instance-of v0, p0, Lorg/eclipse/jgit/transport/TransportHttp;

    if-eqz v0, :cond_0

    .line 396
    invoke-virtual {p0}, Lorg/eclipse/jgit/transport/Transport;->getURI()Lorg/eclipse/jgit/transport/URIish;

    move-result-object v0

    invoke-virtual {v0}, Lorg/eclipse/jgit/transport/URIish;->getHost()Ljava/lang/String;

    move-result-object v0

    .line 397
    new-instance v1, Lorg/eclipse/jgit/transport/http/JDKHttpConnectionFactory;

    invoke-direct {v1}, Lorg/eclipse/jgit/transport/http/JDKHttpConnectionFactory;-><init>()V

    .line 398
    check-cast p0, Lorg/eclipse/jgit/transport/TransportHttp;

    new-instance v2, Ltt/xinjian/cn/GitWorkspace$2;

    invoke-direct {v2, v0, v1}, Ltt/xinjian/cn/GitWorkspace$2;-><init>(Ljava/lang/String;Lorg/eclipse/jgit/transport/http/JDKHttpConnectionFactory;)V

    invoke-virtual {p0, v2}, Lorg/eclipse/jgit/transport/TransportHttp;->setHttpConnectionFactory(Lorg/eclipse/jgit/transport/http/HttpConnectionFactory;)V

    .line 415
    return-void

    .line 395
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

    .line 450
    const-string v0, "path"

    invoke-virtual {p0, v0}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    .line 451
    invoke-static {p0}, Ltt/xinjian/cn/ProjectFiles;->validatePath(Ljava/lang/String;)V

    .line 452
    return-object p0
.end method

.method private static pushFailure(Lorg/eclipse/jgit/transport/RemoteRefUpdate;)Ljava/io/IOException;
    .locals 2

    .line 948
    sget-object v0, Ltt/xinjian/cn/GitWorkspace$4;->$SwitchMap$org$eclipse$jgit$transport$RemoteRefUpdate$Status:[I

    invoke-virtual {p0}, Lorg/eclipse/jgit/transport/RemoteRefUpdate;->getStatus()Lorg/eclipse/jgit/transport/RemoteRefUpdate$Status;

    move-result-object v1

    invoke-virtual {v1}, Lorg/eclipse/jgit/transport/RemoteRefUpdate$Status;->ordinal()I

    move-result v1

    aget v0, v0, v1

    packed-switch v0, :pswitch_data_0

    .line 952
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "\u8fdc\u7a0b\u62d2\u7edd\u63a8\u9001\uff0c\u8bf7\u6838\u5bf9\u5206\u652f\u4fdd\u62a4\u3001\u4ed3\u5e93\u5199\u6743\u9650\u6216\u7f51\u7edc\uff08"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {p0}, Lorg/eclipse/jgit/transport/RemoteRefUpdate;->getStatus()Lorg/eclipse/jgit/transport/RemoteRefUpdate$Status;

    move-result-object p0

    invoke-virtual {p0}, Lorg/eclipse/jgit/transport/RemoteRefUpdate$Status;->name()Ljava/lang/String;

    move-result-object p0

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string v0, "\uff09\u3002"

    invoke-virtual {p0, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    return-object p0

    .line 951
    :pswitch_0
    const-string p0, "\u76ee\u6807\u5206\u652f\u4e0d\u5b58\u5728\u3002\u8bf7\u68c0\u67e5\u6240\u9009\u5206\u652f\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    return-object p0

    .line 950
    :pswitch_1
    const-string p0, "\u63a8\u9001\u671f\u95f4\u8fdc\u7a0b\u5206\u652f\u5df2\u53d8\u5316\uff0c\u8bf7\u91cd\u65b0 Fetch\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    return-object p0

    .line 949
    :pswitch_2
    const-string p0, "\u8fdc\u7a0b\u5206\u652f\u5df2\u6709\u5176\u4ed6\u63d0\u4ea4\uff0c\u8bf7\u5148 Fetch \u5e76\u5904\u7406\u5206\u6b67\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    return-object p0

    :pswitch_data_0
    .packed-switch 0x1
        :pswitch_2
        :pswitch_1
        :pswitch_0
    .end packed-switch
.end method

.method private static pushRecord(Lorg/eclipse/jgit/lib/Repository;)Landroid/util/AtomicFile;
    .locals 3

    .line 962
    new-instance v0, Landroid/util/AtomicFile;

    new-instance v1, Ljava/io/File;

    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/Repository;->getWorkTree()Ljava/io/File;

    move-result-object p0

    invoke-virtual {p0}, Ljava/io/File;->getParentFile()Ljava/io/File;

    move-result-object p0

    const-string v2, "last-push.json"

    invoke-direct {v1, p0, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-direct {v0, v1}, Landroid/util/AtomicFile;-><init>(Ljava/io/File;)V

    return-object v0
.end method

.method private static readPush(Lorg/eclipse/jgit/lib/Repository;)Lorg/json/JSONObject;
    .locals 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 966
    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->pushRecord(Lorg/eclipse/jgit/lib/Repository;)Landroid/util/AtomicFile;

    move-result-object p0

    .line 967
    :try_start_0
    invoke-virtual {p0}, Landroid/util/AtomicFile;->openRead()Ljava/io/FileInputStream;

    move-result-object p0
    :try_end_0
    .catch Ljava/io/FileNotFoundException; {:try_start_0 .. :try_end_0} :catch_0

    .line 968
    :try_start_1
    new-instance v0, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v0}, Ljava/io/ByteArrayOutputStream;-><init>()V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_2

    .line 969
    const/16 v1, 0x400

    :try_start_2
    new-array v1, v1, [B

    .line 971
    :goto_0
    invoke-virtual {p0, v1}, Ljava/io/InputStream;->read([B)I

    move-result v2

    const/4 v3, -0x1

    if-eq v2, v3, :cond_1

    .line 972
    invoke-virtual {v0}, Ljava/io/ByteArrayOutputStream;->size()I

    move-result v3

    add-int/2addr v3, v2

    const/16 v4, 0x1000

    if-gt v3, v4, :cond_0

    .line 973
    const/4 v3, 0x0

    invoke-virtual {v0, v1, v3, v2}, Ljava/io/ByteArrayOutputStream;->write([BII)V

    goto :goto_0

    .line 972
    :cond_0
    const-string v1, "\u63a8\u9001\u8bb0\u5f55\u8fc7\u5927\u3002"

    invoke-static {v1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object v1

    throw v1

    .line 975
    :cond_1
    new-instance v1, Lorg/json/JSONObject;

    new-instance v2, Ljava/lang/String;

    invoke-virtual {v0}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object v3

    sget-object v4, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-direct {v2, v3, v4}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V

    invoke-direct {v1, v2}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    .line 976
    :try_start_3
    invoke-virtual {v0}, Ljava/io/ByteArrayOutputStream;->close()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_2

    if-eqz p0, :cond_2

    :try_start_4
    invoke-virtual {p0}, Ljava/io/InputStream;->close()V
    :try_end_4
    .catch Ljava/io/FileNotFoundException; {:try_start_4 .. :try_end_4} :catch_0

    .line 975
    :cond_2
    return-object v1

    .line 967
    :catchall_0
    move-exception v1

    :try_start_5
    invoke-virtual {v0}, Ljava/io/ByteArrayOutputStream;->close()V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_1

    goto :goto_1

    :catchall_1
    move-exception v0

    :try_start_6
    invoke-virtual {v1, v0}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_1
    throw v1
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_2

    :catchall_2
    move-exception v0

    if-eqz p0, :cond_3

    :try_start_7
    invoke-virtual {p0}, Ljava/io/InputStream;->close()V
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_3

    goto :goto_2

    :catchall_3
    move-exception p0

    :try_start_8
    invoke-virtual {v0, p0}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_3
    :goto_2
    throw v0
    :try_end_8
    .catch Ljava/io/FileNotFoundException; {:try_start_8 .. :try_end_8} :catch_0

    .line 976
    :catch_0
    move-exception p0

    .line 977
    const/4 p0, 0x0

    return-object p0
.end method

.method static remoteUrl(Ljava/lang/String;)Ljava/lang/String;
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 428
    new-instance v0, Ljava/net/URI;

    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    invoke-direct {v0, p0}, Ljava/net/URI;-><init>(Ljava/lang/String;)V

    .line 429
    invoke-virtual {v0}, Ljava/net/URI;->getHost()Ljava/lang/String;

    move-result-object p0

    .line 430
    invoke-virtual {v0}, Ljava/net/URI;->getRawPath()Ljava/lang/String;

    move-result-object v1

    .line 431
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

    .line 432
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

    .line 433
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

    .line 434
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

    .line 435
    const-string p0, "/[A-Za-z0-9_.~/-]{1,500}"

    invoke-virtual {v1, p0}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result p0

    if-eqz p0, :cond_1

    const-string p0, "//"

    invoke-virtual {v1, p0}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result p0

    if-nez p0, :cond_1

    .line 436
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

    .line 439
    invoke-virtual {v0}, Ljava/net/URI;->toASCIIString()Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 437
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

    .line 898
    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->path(Lorg/json/JSONObject;)Ljava/lang/String;

    move-result-object v0

    .line 899
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Git;->status()Lorg/eclipse/jgit/api/StatusCommand;

    move-result-object v1

    invoke-virtual {v1}, Lorg/eclipse/jgit/api/StatusCommand;->call()Lorg/eclipse/jgit/api/Status;

    move-result-object v1

    invoke-virtual {v1}, Lorg/eclipse/jgit/api/Status;->getConflicting()Ljava/util/Set;

    move-result-object v1

    invoke-interface {v1, v0}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_7

    .line 900
    const-string v1, "side"

    const-string v2, "manual"

    invoke-virtual {p1, v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 901
    invoke-virtual {v2, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_0

    .line 902
    invoke-static {p0, v0}, Ltt/xinjian/cn/GitWorkspace;->stage(Lorg/eclipse/jgit/api/Git;Ljava/lang/String;)V

    .line 903
    return-void

    .line 905
    :cond_0
    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->sensitive(Ljava/lang/String;)Z

    move-result v1

    if-nez v1, :cond_6

    .line 907
    const-string v1, "ours"

    invoke-virtual {v1, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    const/4 v2, 0x2

    if-eqz v1, :cond_1

    const/4 p1, 0x2

    goto :goto_0

    .line 908
    :cond_1
    const-string v1, "theirs"

    invoke-virtual {v1, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_5

    const/4 p1, 0x3

    .line 910
    :goto_0
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Git;->getRepository()Lorg/eclipse/jgit/lib/Repository;

    move-result-object v1

    invoke-virtual {v1}, Lorg/eclipse/jgit/lib/Repository;->readDirCache()Lorg/eclipse/jgit/dircache/DirCache;

    move-result-object v1

    .line 911
    const/4 v3, 0x0

    :goto_1
    invoke-virtual {v1}, Lorg/eclipse/jgit/dircache/DirCache;->getEntryCount()I

    move-result v4

    if-ge v3, v4, :cond_4

    .line 912
    invoke-virtual {v1, v3}, Lorg/eclipse/jgit/dircache/DirCache;->getEntry(I)Lorg/eclipse/jgit/dircache/DirCacheEntry;

    move-result-object v4

    .line 913
    invoke-virtual {v4}, Lorg/eclipse/jgit/dircache/DirCacheEntry;->getPathString()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v5, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5

    if-eqz v5, :cond_3

    invoke-virtual {v4}, Lorg/eclipse/jgit/dircache/DirCacheEntry;->getStage()I

    move-result v4

    if-ne v4, p1, :cond_3

    .line 914
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Git;->checkout()Lorg/eclipse/jgit/api/CheckoutCommand;

    move-result-object v1

    if-ne p1, v2, :cond_2

    sget-object p1, Lorg/eclipse/jgit/api/CheckoutCommand$Stage;->OURS:Lorg/eclipse/jgit/api/CheckoutCommand$Stage;

    goto :goto_2

    .line 915
    :cond_2
    sget-object p1, Lorg/eclipse/jgit/api/CheckoutCommand$Stage;->THEIRS:Lorg/eclipse/jgit/api/CheckoutCommand$Stage;

    .line 914
    :goto_2
    invoke-virtual {v1, p1}, Lorg/eclipse/jgit/api/CheckoutCommand;->setStage(Lorg/eclipse/jgit/api/CheckoutCommand$Stage;)Lorg/eclipse/jgit/api/CheckoutCommand;

    move-result-object p1

    .line 915
    invoke-virtual {p1, v0}, Lorg/eclipse/jgit/api/CheckoutCommand;->addPath(Ljava/lang/String;)Lorg/eclipse/jgit/api/CheckoutCommand;

    move-result-object p1

    invoke-virtual {p1}, Lorg/eclipse/jgit/api/CheckoutCommand;->call()Lorg/eclipse/jgit/lib/Ref;

    .line 916
    invoke-static {p0, v0}, Ltt/xinjian/cn/GitWorkspace;->stage(Lorg/eclipse/jgit/api/Git;Ljava/lang/String;)V

    .line 917
    return-void

    .line 911
    :cond_3
    add-int/lit8 v3, v3, 0x1

    goto :goto_1

    .line 920
    :cond_4
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Git;->rm()Lorg/eclipse/jgit/api/RmCommand;

    move-result-object p0

    invoke-virtual {p0, v0}, Lorg/eclipse/jgit/api/RmCommand;->addFilepattern(Ljava/lang/String;)Lorg/eclipse/jgit/api/RmCommand;

    move-result-object p0

    invoke-virtual {p0}, Lorg/eclipse/jgit/api/RmCommand;->call()Lorg/eclipse/jgit/dircache/DirCache;

    .line 921
    return-void

    .line 909
    :cond_5
    const-string p0, "\u672a\u77e5\u51b2\u7a81\u89e3\u51b3\u65b9\u5f0f\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0

    .line 905
    :cond_6
    const-string p0, "\u6b64\u6587\u4ef6\u53ef\u80fd\u542b\u6709\u5bc6\u94a5\uff0c\u8bf7\u5728\u786e\u8ba4\u5b89\u5168\u540e\u624b\u52a8\u5904\u7406\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0

    .line 899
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

    .line 218
    iget-object v0, p1, Ltt/xinjian/cn/GitWorkspace$Job;->files:Ljava/io/File;

    if-nez v0, :cond_0

    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace;->github:Ltt/xinjian/cn/GitHubAccess;

    iget-object p1, p1, Ltt/xinjian/cn/GitWorkspace$Job;->operation:Ljava/lang/String;

    invoke-virtual {v0, p1, p2}, Ltt/xinjian/cn/GitHubAccess;->dispatch(Ljava/lang/String;Lorg/json/JSONObject;)Ljava/lang/Object;

    move-result-object p1

    return-object p1

    .line 219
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

    .line 220
    :cond_1
    const-string v0, "bundle"

    iget-object v1, p1, Ltt/xinjian/cn/GitWorkspace$Job;->operation:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_3

    .line 221
    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace;->projects:Ltt/xinjian/cn/ProjectFiles;

    const-string v1, "token"

    invoke-virtual {p2, v1}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ltt/xinjian/cn/ProjectFiles;->takeBundle(Ljava/lang/String;)Ljava/io/File;

    move-result-object v0

    .line 223
    :try_start_0
    new-instance v1, Ljava/io/BufferedInputStream;

    new-instance v2, Ljava/io/FileInputStream;

    invoke-direct {v2, v0}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V

    invoke-direct {v1, v2}, Ljava/io/BufferedInputStream;-><init>(Ljava/io/InputStream;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    .line 224
    const/16 v2, 0x10

    :try_start_1
    new-array v3, v2, [B

    .line 225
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

    .line 228
    :try_start_2
    invoke-virtual {v1}, Ljava/io/BufferedInputStream;->close()V

    .line 229
    invoke-direct {p0, p1, p2, v0}, Ltt/xinjian/cn/GitWorkspace;->cloneProject(Ltt/xinjian/cn/GitWorkspace$Job;Lorg/json/JSONObject;Ljava/io/File;)Ljava/lang/Object;

    move-result-object p1
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    .line 230
    invoke-virtual {v0}, Ljava/io/File;->delete()Z

    .line 229
    return-object p1

    .line 226
    :cond_2
    :try_start_3
    const-string p1, "\u8bf7\u9009\u62e9\u6807\u51c6 Git Bundle \u6587\u4ef6\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    .line 223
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

    .line 230
    :catchall_2
    move-exception p1

    invoke-virtual {v0}, Ljava/io/File;->delete()Z

    throw p1

    .line 232
    :cond_3
    const-string v0, "search"

    iget-object v1, p1, Ltt/xinjian/cn/GitWorkspace$Job;->operation:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_4

    invoke-static {p1, p2}, Ltt/xinjian/cn/GitWorkspace;->search(Ltt/xinjian/cn/GitWorkspace$Job;Lorg/json/JSONObject;)Lorg/json/JSONObject;

    move-result-object p1

    return-object p1

    .line 233
    :cond_4
    new-instance v0, Ljava/io/File;

    iget-object v1, p1, Ltt/xinjian/cn/GitWorkspace$Job;->files:Ljava/io/File;

    const-string v2, ".git"

    invoke-direct {v0, v1, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 234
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

    .line 235
    :cond_5
    const-string p1, "Git \u5143\u6570\u636e\u76ee\u5f55\u65e0\u6548\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1

    .line 237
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

    .line 238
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

    .line 239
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

    .line 240
    :try_start_6
    new-instance v4, Lorg/eclipse/jgit/api/Git;

    invoke-direct {v4, v0}, Lorg/eclipse/jgit/api/Git;-><init>(Lorg/eclipse/jgit/lib/Repository;)V

    .line 241
    iget-object v5, p1, Ltt/xinjian/cn/GitWorkspace$Job;->operation:Ljava/lang/String;

    invoke-virtual {v5}, Ljava/lang/String;->hashCode()I

    move-result v6

    sparse-switch v6, :sswitch_data_0

    :cond_9
    goto :goto_2

    :sswitch_0
    const-string v1, "pushVerify"

    invoke-virtual {v5, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_9

    const/4 v2, 0x6

    goto :goto_3

    :sswitch_1
    const-string v1, "show"

    invoke-virtual {v5, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_9

    const/4 v2, 0x3

    goto :goto_3

    :sswitch_2
    const-string v1, "diff"

    invoke-virtual {v5, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_9

    const/4 v2, 0x2

    goto :goto_3

    :sswitch_3
    const-string v2, "log"

    invoke-virtual {v5, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_9

    const/4 v2, 0x1

    goto :goto_3

    :sswitch_4
    const-string v1, "branches"

    invoke-virtual {v5, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_9

    const/4 v2, 0x4

    goto :goto_3

    :sswitch_5
    const-string v1, "conflict"

    invoke-virtual {v5, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_9

    const/4 v2, 0x5

    goto :goto_3

    :sswitch_6
    invoke-virtual {v5, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_9

    goto :goto_3

    :goto_2
    const/4 v2, -0x1

    :goto_3
    packed-switch v2, :pswitch_data_0

    .line 249
    invoke-direct {p0, v4, p2, p1}, Ltt/xinjian/cn/GitWorkspace;->mutate(Lorg/eclipse/jgit/api/Git;Lorg/json/JSONObject;Ltt/xinjian/cn/GitWorkspace$Job;)Ljava/lang/Object;

    move-result-object p1

    goto :goto_4

    .line 248
    :pswitch_0
    invoke-direct {p0, v4, p1}, Ltt/xinjian/cn/GitWorkspace;->verifyPush(Lorg/eclipse/jgit/api/Git;Ltt/xinjian/cn/GitWorkspace$Job;)Lorg/json/JSONObject;

    move-result-object p1
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_3

    .line 251
    if-eqz v0, :cond_a

    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->close()V

    .line 248
    :cond_a
    return-object p1

    .line 247
    :pswitch_1
    :try_start_7
    invoke-static {p2}, Ltt/xinjian/cn/GitWorkspace;->path(Lorg/json/JSONObject;)Ljava/lang/String;

    move-result-object p1

    invoke-static {v0, p1}, Ltt/xinjian/cn/GitWorkspace;->conflict(Lorg/eclipse/jgit/lib/Repository;Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object p1
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_3

    .line 251
    if-eqz v0, :cond_b

    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->close()V

    .line 247
    :cond_b
    return-object p1

    .line 246
    :pswitch_2
    :try_start_8
    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->branches(Lorg/eclipse/jgit/lib/Repository;)Lorg/json/JSONArray;

    move-result-object p1
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_3

    .line 251
    if-eqz v0, :cond_c

    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->close()V

    .line 246
    :cond_c
    return-object p1

    .line 245
    :pswitch_3
    :try_start_9
    invoke-static {v0, p2}, Ltt/xinjian/cn/GitWorkspace;->show(Lorg/eclipse/jgit/lib/Repository;Lorg/json/JSONObject;)Lorg/json/JSONObject;

    move-result-object p1
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_3

    .line 251
    if-eqz v0, :cond_d

    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->close()V

    .line 245
    :cond_d
    return-object p1

    .line 244
    :pswitch_4
    :try_start_a
    invoke-static {v0, p2}, Ltt/xinjian/cn/GitWorkspace;->diff(Lorg/eclipse/jgit/lib/Repository;Lorg/json/JSONObject;)Lorg/json/JSONObject;

    move-result-object p1
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_3

    .line 251
    if-eqz v0, :cond_e

    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->close()V

    .line 244
    :cond_e
    return-object p1

    .line 243
    :pswitch_5
    :try_start_b
    invoke-static {v4, p2}, Ltt/xinjian/cn/GitWorkspace;->history(Lorg/eclipse/jgit/api/Git;Lorg/json/JSONObject;)Lorg/json/JSONArray;

    move-result-object p1
    :try_end_b
    .catchall {:try_start_b .. :try_end_b} :catchall_3

    .line 251
    if-eqz v0, :cond_f

    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->close()V

    .line 243
    :cond_f
    return-object p1

    .line 242
    :pswitch_6
    :try_start_c
    invoke-static {v4}, Ltt/xinjian/cn/GitWorkspace;->status(Lorg/eclipse/jgit/api/Git;)Lorg/json/JSONObject;

    move-result-object p1
    :try_end_c
    .catchall {:try_start_c .. :try_end_c} :catchall_3

    .line 251
    if-eqz v0, :cond_10

    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->close()V

    .line 242
    :cond_10
    return-object p1

    .line 251
    :goto_4
    if-eqz v0, :cond_11

    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->close()V

    .line 249
    :cond_11
    return-object p1

    .line 239
    :catchall_3
    move-exception p1

    if-eqz v0, :cond_12

    :try_start_d
    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->close()V
    :try_end_d
    .catchall {:try_start_d .. :try_end_d} :catchall_4

    goto :goto_5

    :catchall_4
    move-exception p2

    invoke-virtual {p1, p2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_12
    :goto_5
    throw p1

    :sswitch_data_0
    .sparse-switch
        -0x3532300e -> :sswitch_6
        -0x2292d42e -> :sswitch_5
        -0x183ae30 -> :sswitch_4
        0x1a344 -> :sswitch_3
        0x2f0c05 -> :sswitch_2
        0x35dafd -> :sswitch_1
        0x639ce833 -> :sswitch_0
    .end sparse-switch

    :pswitch_data_0
    .packed-switch 0x0
        :pswitch_6
        :pswitch_5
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

    .line 255
    move-object/from16 v1, p0

    move-object/from16 v0, p1

    const-string v2, "query"

    invoke-virtual {v0, v2}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    .line 256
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

    .line 257
    const-string v3, "folder"

    invoke-virtual {v0, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    .line 258
    invoke-virtual {v3}, Ljava/lang/String;->isEmpty()Z

    move-result v4

    if-nez v4, :cond_0

    invoke-static {v3}, Ltt/xinjian/cn/ProjectFiles;->validatePath(Ljava/lang/String;)V

    .line 259
    :cond_0
    iget-object v4, v1, Ltt/xinjian/cn/GitWorkspace$Job;->files:Ljava/io/File;

    new-instance v5, Ljava/io/File;

    invoke-direct {v5, v4, v3}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 260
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

    .line 263
    const-string v3, "caseSensitive"

    invoke-virtual {v0, v3}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result v3

    const/4 v6, 0x0

    if-eqz v3, :cond_1

    const/4 v3, 0x0

    goto :goto_0

    .line 264
    :cond_1
    const/16 v3, 0x42

    .line 265
    :goto_0
    invoke-static {v2}, Ljava/util/regex/Pattern;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    .line 266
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

    .line 267
    :cond_2
    invoke-static {v2, v3}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;I)Ljava/util/regex/Pattern;

    move-result-object v2

    .line 268
    const-string v3, "file"

    invoke-virtual {v0, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    sget-object v3, Ljava/util/Locale;->ROOT:Ljava/util/Locale;

    invoke-virtual {v0, v3}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object v3

    .line 269
    new-instance v7, Ljava/util/ArrayDeque;

    invoke-direct {v7}, Ljava/util/ArrayDeque;-><init>()V

    .line 270
    invoke-interface {v7, v5}, Ljava/util/Deque;->add(Ljava/lang/Object;)Z

    .line 271
    new-instance v5, Lorg/json/JSONArray;

    invoke-direct {v5}, Lorg/json/JSONArray;-><init>()V

    .line 272
    nop

    .line 273
    nop

    .line 274
    const-string v0, "\u641c\u7d22\u5de5\u7a0b\u6587\u4ef6"

    invoke-virtual {v1, v0, v6}, Ltt/xinjian/cn/GitWorkspace$Job;->beginTask(Ljava/lang/String;I)V

    const-wide/16 v8, 0x0

    const/4 v0, 0x0

    .line 275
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

    .line 276
    invoke-virtual/range {p0 .. p0}, Ltt/xinjian/cn/GitWorkspace$Job;->check()V

    .line 277
    invoke-interface {v7}, Ljava/util/Deque;->removeFirst()Ljava/lang/Object;

    move-result-object v13

    check-cast v13, Ljava/io/File;

    .line 278
    add-int/lit8 v14, v0, 0x1

    if-le v14, v11, :cond_4

    invoke-virtual {v13}, Ljava/io/File;->getCanonicalFile()Ljava/io/File;

    move-result-object v0

    invoke-virtual {v13}, Ljava/io/File;->getAbsoluteFile()Ljava/io/File;

    move-result-object v15

    invoke-virtual {v0, v15}, Ljava/io/File;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_3

    .line 279
    invoke-virtual {v13}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object v0

    const-string v15, "(?i)(\\.git|node_modules|dist|build|target|\\.gradle|\\.venv|__pycache__)"

    invoke-virtual {v0, v15}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_4

    move-object/from16 v17, v2

    goto/16 :goto_c

    .line 278
    :cond_3
    move-object/from16 v17, v2

    goto/16 :goto_c

    .line 280
    :cond_4
    invoke-virtual {v13}, Ljava/io/File;->isDirectory()Z

    move-result v0

    if-eqz v0, :cond_8

    .line 281
    invoke-virtual {v13}, Ljava/io/File;->listFiles()[Ljava/io/File;

    move-result-object v0

    .line 282
    if-eqz v0, :cond_7

    .line 283
    new-instance v11, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda5;

    invoke-direct {v11}, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda5;-><init>()V

    invoke-static {v11}, Ljava/util/Comparator;->comparing(Ljava/util/function/Function;)Ljava/util/Comparator;

    move-result-object v11

    invoke-static {v0, v11}, Ljava/util/Arrays;->sort([Ljava/lang/Object;Ljava/util/Comparator;)V

    .line 284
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

    .line 282
    :cond_7
    move-object/from16 v17, v2

    goto/16 :goto_c

    .line 288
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

    .line 289
    :cond_9
    invoke-virtual {v4}, Ljava/io/File;->toPath()Ljava/nio/file/Path;

    move-result-object v0

    invoke-virtual {v13}, Ljava/io/File;->toPath()Ljava/nio/file/Path;

    move-result-object v10

    invoke-interface {v0, v10}, Ljava/nio/file/Path;->relativize(Ljava/nio/file/Path;)Ljava/nio/file/Path;

    move-result-object v0

    invoke-interface {v0}, Ljava/nio/file/Path;->toString()Ljava/lang/String;

    move-result-object v0

    .line 290
    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->sensitive(Ljava/lang/String;)Z

    move-result v10

    if-eqz v10, :cond_a

    move-object/from16 v17, v2

    goto/16 :goto_c

    .line 291
    :cond_a
    :try_start_0
    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->validatePath(Ljava/lang/String;)V
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_2

    .line 292
    invoke-virtual {v13}, Ljava/io/File;->length()J

    move-result-wide v15

    add-long/2addr v8, v15

    .line 293
    invoke-virtual {v1, v11}, Ltt/xinjian/cn/GitWorkspace$Job;->update(I)V

    .line 294
    new-instance v10, Lorg/json/JSONArray;

    invoke-direct {v10}, Lorg/json/JSONArray;-><init>()V

    .line 295
    :try_start_1
    new-instance v15, Ljava/io/BufferedReader;

    new-instance v12, Ljava/io/InputStreamReader;

    new-instance v6, Ljava/io/FileInputStream;

    invoke-direct {v6, v13}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V

    sget-object v13, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    .line 296
    invoke-virtual {v13}, Ljava/nio/charset/Charset;->newDecoder()Ljava/nio/charset/CharsetDecoder;

    move-result-object v13

    invoke-direct {v12, v6, v13}, Ljava/io/InputStreamReader;-><init>(Ljava/io/InputStream;Ljava/nio/charset/CharsetDecoder;)V

    invoke-direct {v15, v12}, Ljava/io/BufferedReader;-><init>(Ljava/io/Reader;)V
    :try_end_1
    .catch Ljava/nio/charset/CharacterCodingException; {:try_start_1 .. :try_end_1} :catch_1

    .line 298
    nop

    .line 299
    const/4 v6, 0x0

    .line 300
    :goto_3
    :try_start_2
    invoke-virtual {v15}, Ljava/io/BufferedReader;->readLine()Ljava/lang/String;

    move-result-object v12

    if-eqz v12, :cond_e

    .line 301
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

    .line 295
    :catchall_0
    move-exception v0

    move-object v1, v0

    move-object/from16 v17, v2

    goto/16 :goto_9

    .line 302
    :cond_b
    :goto_4
    const/4 v13, 0x0

    :try_start_4
    invoke-virtual {v12, v13}, Ljava/lang/String;->indexOf(I)I

    move-result v17

    if-ltz v17, :cond_c

    move-object/from16 v17, v2

    goto :goto_6

    .line 303
    :cond_c
    invoke-virtual {v2, v12}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object v13

    .line 304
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

    .line 305
    invoke-virtual {v13}, Ljava/util/regex/Matcher;->start()I

    move-result v11

    add-int/lit8 v11, v11, -0x2c

    const/4 v1, 0x0

    invoke-static {v1, v11}, Ljava/lang/Math;->max(II)I

    move-result v11

    .line 306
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

    .line 307
    invoke-virtual {v12, v11}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v11

    const/16 v12, 0xc8

    invoke-static {v11, v12}, Ltt/xinjian/cn/GitWorkspace;->shortText(Ljava/lang/String;I)Ljava/lang/String;

    move-result-object v11

    invoke-virtual {v1, v2, v11}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    .line 306
    invoke-virtual {v10, v1}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;

    goto :goto_5

    .line 304
    :cond_d
    move-object/from16 v17, v2

    .line 309
    :goto_5
    move-object/from16 v1, p0

    move-object/from16 v2, v17

    const/4 v11, 0x1

    goto :goto_3

    .line 300
    :cond_e
    move-object/from16 v17, v2

    const/4 v11, 0x0

    .line 310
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

    .line 295
    :catchall_1
    move-exception v0

    goto :goto_8

    .line 311
    :cond_f
    :try_start_6
    invoke-virtual {v15}, Ljava/io/BufferedReader;->close()V
    :try_end_6
    .catch Ljava/nio/charset/CharacterCodingException; {:try_start_6 .. :try_end_6} :catch_0

    goto :goto_b

    :catch_0
    move-exception v0

    goto :goto_b

    .line 295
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

    .line 311
    :catch_1
    move-exception v0

    move-object/from16 v17, v2

    .line 312
    :goto_b
    move-object/from16 v1, p0

    move v0, v14

    move-object/from16 v2, v17

    const/4 v6, 0x0

    goto/16 :goto_1

    .line 291
    :catch_2
    move-exception v0

    move-object/from16 v17, v2

    goto :goto_c

    .line 288
    :cond_10
    move-object/from16 v17, v2

    .line 275
    :goto_c
    move-object/from16 v1, p0

    move v0, v14

    move-object/from16 v2, v17

    const/4 v6, 0x0

    goto/16 :goto_1

    .line 313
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

    .line 261
    :cond_12
    const-string v0, "\u641c\u7d22\u76ee\u5f55\u4e0d\u5b58\u5728\u3002"

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object v0

    throw v0

    .line 256
    :cond_13
    const-string v0, "\u8bf7\u8f93\u5165 1 \u5230 128 \u5b57\u7684\u641c\u7d22\u8bcd\u3002"

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object v0

    throw v0
.end method

.method private static sensitive(Ljava/lang/String;)Z
    .locals 0

    .line 479
    invoke-static {p0}, Ltt/xinjian/cn/ProjectFiles;->secretPath(Ljava/lang/String;)Z

    move-result p0

    return p0
.end method

.method private static setIdentity(Lorg/eclipse/jgit/lib/Repository;Lorg/json/JSONObject;)V
    .locals 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 626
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

    .line 627
    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v2

    if-eqz v2, :cond_0

    invoke-virtual {p1}, Ljava/lang/String;->isEmpty()Z

    move-result v2

    if-eqz v2, :cond_0

    return-void

    .line 628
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

    .line 629
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v2

    const/16 v3, 0xc8

    if-gt v2, v3, :cond_1

    const-string v2, "[^\\s<>@]+@[^\\s<>@]+"

    invoke-virtual {p1, v2}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v2

    if-eqz v2, :cond_1

    .line 630
    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object p0

    .line 631
    const-string v2, "name"

    const-string v3, "user"

    const/4 v4, 0x0

    invoke-virtual {p0, v3, v4, v2, v0}, Lorg/eclipse/jgit/lib/StoredConfig;->setString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 632
    invoke-virtual {p0, v3, v4, v1, p1}, Lorg/eclipse/jgit/lib/StoredConfig;->setString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 633
    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/StoredConfig;->save()V

    .line 634
    return-void

    .line 629
    :cond_1
    const-string p0, "\u8bf7\u586b\u5199\u6709\u6548\u7684\u63d0\u4ea4\u59d3\u540d\u548c\u90ae\u7bb1\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0
.end method

.method private static setRemote(Lorg/eclipse/jgit/lib/Repository;Ljava/lang/String;)V
    .locals 6
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 924
    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object p0

    .line 925
    const-string v0, "remote"

    const-string v1, "origin"

    const-string v2, "url"

    invoke-virtual {p0, v0, v1, v2}, Lorg/eclipse/jgit/lib/StoredConfig;->getString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {p1, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-nez v3, :cond_0

    .line 926
    const-string v3, "fetchedAt"

    const-string v4, "xinjian"

    const/4 v5, 0x0

    invoke-virtual {p0, v4, v5, v3}, Lorg/eclipse/jgit/lib/StoredConfig;->unset(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 927
    const-string v3, "fetchedRefs"

    invoke-virtual {p0, v4, v5, v3}, Lorg/eclipse/jgit/lib/StoredConfig;->unset(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 929
    :cond_0
    invoke-virtual {p0, v0, v1, v2, p1}, Lorg/eclipse/jgit/lib/StoredConfig;->setString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 930
    const-string p1, "fetch"

    const-string v2, "+refs/heads/*:refs/remotes/origin/*"

    invoke-virtual {p0, v0, v1, p1, v2}, Lorg/eclipse/jgit/lib/StoredConfig;->setString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 931
    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/StoredConfig;->save()V

    .line 932
    return-void
.end method

.method private static setUpstream(Lorg/eclipse/jgit/lib/Repository;Ljava/lang/String;Ljava/lang/String;)V
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 941
    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object p0

    .line 942
    const-string v0, "remote"

    const-string v1, "origin"

    const-string v2, "branch"

    invoke-virtual {p0, v2, p1, v0, v1}, Lorg/eclipse/jgit/lib/StoredConfig;->setString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 943
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "refs/heads/"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    const-string v0, "merge"

    invoke-virtual {p0, v2, p1, v0, p2}, Lorg/eclipse/jgit/lib/StoredConfig;->setString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 944
    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/StoredConfig;->save()V

    .line 945
    return-void
.end method

.method private static shortText(Ljava/lang/String;I)Ljava/lang/String;
    .locals 1

    .line 658
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v0

    invoke-static {p1, v0}, Ljava/lang/Math;->min(II)I

    move-result p1

    const/4 v0, 0x0

    invoke-virtual {p0, v0, p1}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private static show(Lorg/eclipse/jgit/lib/Repository;Lorg/json/JSONObject;)Lorg/json/JSONObject;
    .locals 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 733
    const-string v0, "commit"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->path(Lorg/json/JSONObject;)Ljava/lang/String;

    move-result-object v1

    .line 734
    new-instance v2, Lorg/eclipse/jgit/revwalk/RevWalk;

    invoke-direct {v2, p0}, Lorg/eclipse/jgit/revwalk/RevWalk;-><init>(Lorg/eclipse/jgit/lib/Repository;)V

    .line 735
    :try_start_0
    invoke-virtual {p1, v0}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    invoke-static {v2, p1}, Ltt/xinjian/cn/GitWorkspace;->commit(Lorg/eclipse/jgit/revwalk/RevWalk;Ljava/lang/String;)Lorg/eclipse/jgit/revwalk/RevCommit;

    move-result-object p1

    .line 736
    invoke-virtual {p1}, Lorg/eclipse/jgit/revwalk/RevCommit;->getTree()Lorg/eclipse/jgit/revwalk/RevTree;

    move-result-object v3

    invoke-static {p0, v1, v3}, Lorg/eclipse/jgit/treewalk/TreeWalk;->forPath(Lorg/eclipse/jgit/lib/Repository;Ljava/lang/String;Lorg/eclipse/jgit/revwalk/RevTree;)Lorg/eclipse/jgit/treewalk/TreeWalk;

    move-result-object v3
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    .line 737
    if-eqz v3, :cond_3

    const/4 v4, 0x0

    :try_start_1
    invoke-virtual {v3, v4}, Lorg/eclipse/jgit/treewalk/TreeWalk;->getFileMode(I)Lorg/eclipse/jgit/lib/FileMode;

    move-result-object v5

    sget-object v6, Lorg/eclipse/jgit/lib/FileMode;->REGULAR_FILE:Lorg/eclipse/jgit/lib/FileMode;

    if-eq v5, v6, :cond_0

    .line 738
    invoke-virtual {v3, v4}, Lorg/eclipse/jgit/treewalk/TreeWalk;->getFileMode(I)Lorg/eclipse/jgit/lib/FileMode;

    move-result-object v5

    sget-object v6, Lorg/eclipse/jgit/lib/FileMode;->EXECUTABLE_FILE:Lorg/eclipse/jgit/lib/FileMode;

    if-ne v5, v6, :cond_3

    .line 739
    :cond_0
    invoke-virtual {v3, v4}, Lorg/eclipse/jgit/treewalk/TreeWalk;->getObjectId(I)Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object v4

    const/4 v5, 0x3

    invoke-virtual {p0, v4, v5}, Lorg/eclipse/jgit/lib/Repository;->open(Lorg/eclipse/jgit/lib/AnyObjectId;I)Lorg/eclipse/jgit/lib/ObjectLoader;

    move-result-object p0

    const v4, 0x28000

    invoke-virtual {p0, v4}, Lorg/eclipse/jgit/lib/ObjectLoader;->getBytes(I)[B

    move-result-object p0

    .line 740
    invoke-static {p0}, Lorg/eclipse/jgit/diff/RawText;->isBinary([B)Z

    move-result v4

    if-nez v4, :cond_2

    .line 741
    new-instance v4, Lorg/json/JSONObject;

    invoke-direct {v4}, Lorg/json/JSONObject;-><init>()V

    const-string v5, "path"

    invoke-virtual {v4, v5, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    invoke-virtual {p1}, Lorg/eclipse/jgit/revwalk/RevCommit;->name()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v1, v0, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p1

    const-string v0, "text"

    sget-object v1, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    .line 742
    invoke-virtual {v1}, Ljava/nio/charset/Charset;->newDecoder()Ljava/nio/charset/CharsetDecoder;

    move-result-object v1

    invoke-static {p0}, Ljava/nio/ByteBuffer;->wrap([B)Ljava/nio/ByteBuffer;

    move-result-object p0

    invoke-virtual {v1, p0}, Ljava/nio/charset/CharsetDecoder;->decode(Ljava/nio/ByteBuffer;)Ljava/nio/CharBuffer;

    move-result-object p0

    invoke-virtual {p0}, Ljava/nio/CharBuffer;->toString()Ljava/lang/String;

    move-result-object p0

    .line 741
    invoke-virtual {p1, v0, p0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 743
    if-eqz v3, :cond_1

    :try_start_2
    invoke-virtual {v3}, Lorg/eclipse/jgit/treewalk/TreeWalk;->close()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    .line 744
    :cond_1
    invoke-virtual {v2}, Lorg/eclipse/jgit/revwalk/RevWalk;->close()V

    .line 741
    return-object p0

    .line 740
    :cond_2
    :try_start_3
    const-string p0, "\u4e8c\u8fdb\u5236\u5185\u5bb9\u65e0\u6cd5\u5728\u9762\u677f\u5185\u9884\u89c8\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0

    .line 738
    :cond_3
    const-string p0, "\u6b64\u7248\u672c\u6ca1\u6709\u8be5\u6587\u4ef6\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    .line 736
    :catchall_0
    move-exception p0

    if-eqz v3, :cond_4

    :try_start_4
    invoke-virtual {v3}, Lorg/eclipse/jgit/treewalk/TreeWalk;->close()V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_1

    goto :goto_0

    :catchall_1
    move-exception p1

    :try_start_5
    invoke-virtual {p0, p1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_4
    :goto_0
    throw p0
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_2

    .line 734
    :catchall_2
    move-exception p0

    :try_start_6
    invoke-virtual {v2}, Lorg/eclipse/jgit/revwalk/RevWalk;->close()V
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_3

    goto :goto_1

    :catchall_3
    move-exception p1

    invoke-virtual {p0, p1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_1
    throw p0
.end method

.method private static stage(Lorg/eclipse/jgit/api/Git;Ljava/lang/String;)V
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 846
    new-instance v0, Ljava/io/File;

    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Git;->getRepository()Lorg/eclipse/jgit/lib/Repository;

    move-result-object v1

    invoke-virtual {v1}, Lorg/eclipse/jgit/lib/Repository;->getWorkTree()Ljava/io/File;

    move-result-object v1

    invoke-direct {v0, v1, p1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 847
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

    .line 848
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

    .line 849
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

    .line 850
    return-void

    .line 848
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

    .line 590
    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/Repository;->getIndexFile()Ljava/io/File;

    move-result-object p0

    invoke-virtual {p0}, Ljava/io/File;->toPath()Ljava/nio/file/Path;

    move-result-object p0

    invoke-static {p0}, Ljava/nio/file/Files;->readAllBytes(Ljava/nio/file/Path;)[B

    move-result-object p0

    .line 591
    const-string v0, "SHA-256"

    invoke-static {v0}, Ljava/security/MessageDigest;->getInstance(Ljava/lang/String;)Ljava/security/MessageDigest;

    move-result-object v0

    invoke-virtual {v0, p0}, Ljava/security/MessageDigest;->digest([B)[B

    move-result-object p0

    .line 592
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

    .line 583
    new-instance v0, Ljava/util/TreeSet;

    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Status;->getAdded()Ljava/util/Set;

    move-result-object v1

    invoke-direct {v0, v1}, Ljava/util/TreeSet;-><init>(Ljava/util/Collection;)V

    .line 584
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Status;->getChanged()Ljava/util/Set;

    move-result-object v1

    invoke-interface {v0, v1}, Ljava/util/Set;->addAll(Ljava/util/Collection;)Z

    .line 585
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Status;->getRemoved()Ljava/util/Set;

    move-result-object p0

    invoke-interface {v0, p0}, Ljava/util/Set;->addAll(Ljava/util/Collection;)Z

    .line 586
    return-object v0
.end method

.method private static status(Lorg/eclipse/jgit/api/Git;)Lorg/json/JSONObject;
    .locals 17
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 596
    invoke-virtual/range {p0 .. p0}, Lorg/eclipse/jgit/api/Git;->getRepository()Lorg/eclipse/jgit/lib/Repository;

    move-result-object v0

    .line 597
    invoke-virtual/range {p0 .. p0}, Lorg/eclipse/jgit/api/Git;->status()Lorg/eclipse/jgit/api/StatusCommand;

    move-result-object v1

    invoke-virtual {v1}, Lorg/eclipse/jgit/api/StatusCommand;->call()Lorg/eclipse/jgit/api/Status;

    move-result-object v1

    .line 598
    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->getBranch()Ljava/lang/String;

    move-result-object v2

    .line 599
    invoke-static {v0, v2}, Lorg/eclipse/jgit/lib/BranchTrackingStatus;->of(Lorg/eclipse/jgit/lib/Repository;Ljava/lang/String;)Lorg/eclipse/jgit/lib/BranchTrackingStatus;

    move-result-object v3

    .line 600
    new-instance v4, Ljava/util/TreeSet;

    invoke-direct {v4}, Ljava/util/TreeSet;-><init>()V

    .line 601
    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->readDirCache()Lorg/eclipse/jgit/dircache/DirCache;

    move-result-object v5

    .line 602
    const/4 v6, 0x0

    const/4 v7, 0x0

    :goto_0
    invoke-virtual {v5}, Lorg/eclipse/jgit/dircache/DirCache;->getEntryCount()I

    move-result v8

    if-ge v7, v8, :cond_1

    .line 603
    invoke-virtual {v5, v7}, Lorg/eclipse/jgit/dircache/DirCache;->getEntry(I)Lorg/eclipse/jgit/dircache/DirCacheEntry;

    move-result-object v8

    invoke-virtual {v8}, Lorg/eclipse/jgit/dircache/DirCacheEntry;->getPathString()Ljava/lang/String;

    move-result-object v8

    .line 604
    invoke-static {v8}, Ltt/xinjian/cn/GitWorkspace;->sensitive(Ljava/lang/String;)Z

    move-result v9

    if-eqz v9, :cond_0

    invoke-interface {v4, v8}, Ljava/util/Set;->add(Ljava/lang/Object;)Z

    .line 602
    :cond_0
    add-int/lit8 v7, v7, 0x1

    goto :goto_0

    .line 606
    :cond_1
    new-instance v5, Lorg/json/JSONObject;

    invoke-direct {v5}, Lorg/json/JSONObject;-><init>()V

    const-string v7, "initialized"

    const/4 v8, 0x1

    invoke-virtual {v5, v7, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v5

    const-string v7, "branch"

    invoke-virtual {v5, v7, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v5

    const-string v8, "clean"

    invoke-virtual {v1}, Lorg/eclipse/jgit/api/Status;->isClean()Z

    move-result v9

    invoke-virtual {v5, v8, v9}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v5

    .line 607
    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->getRepositoryState()Lorg/eclipse/jgit/lib/RepositoryState;

    move-result-object v8

    invoke-virtual {v8}, Lorg/eclipse/jgit/lib/RepositoryState;->name()Ljava/lang/String;

    move-result-object v8

    const-string v9, "mode"

    invoke-virtual {v5, v9, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v5

    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object v8

    const-string v9, "origin"

    const-string v10, "url"

    const-string v11, "remote"

    invoke-virtual {v8, v11, v9, v10}, Lorg/eclipse/jgit/lib/StoredConfig;->getString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v8

    invoke-virtual {v5, v11, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v5

    .line 608
    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->readPush(Lorg/eclipse/jgit/lib/Repository;)Lorg/json/JSONObject;

    move-result-object v8

    const-string v9, "lastPush"

    invoke-virtual {v5, v9, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v5

    .line 609
    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->headName(Lorg/eclipse/jgit/lib/Repository;)Ljava/lang/String;

    move-result-object v8

    const-string v9, "head"

    invoke-virtual {v5, v9, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v5

    .line 610
    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object v8

    const-string v9, "xinjian"

    const/4 v10, 0x0

    const-string v11, "githubAuth"

    invoke-virtual {v8, v9, v10, v11, v6}, Lorg/eclipse/jgit/lib/StoredConfig;->getBoolean(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Z)Z

    move-result v8

    invoke-virtual {v5, v11, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v5

    .line 611
    const-string v8, ""

    if-nez v3, :cond_2

    move-object v11, v8

    goto :goto_1

    :cond_2
    invoke-virtual {v3}, Lorg/eclipse/jgit/lib/BranchTrackingStatus;->getRemoteTrackingBranch()Ljava/lang/String;

    move-result-object v11

    :goto_1
    const-string v12, "tracking"

    invoke-virtual {v5, v12, v11}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v5

    .line 612
    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object v11

    const-string v12, "merge"

    invoke-virtual {v11, v7, v2, v12}, Lorg/eclipse/jgit/lib/StoredConfig;->getString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    const-string v7, "upstream"

    invoke-virtual {v5, v7, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v2

    .line 613
    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object v11

    const-string v14, "fetchedAt"

    const-wide/16 v15, 0x0

    const-string v12, "xinjian"

    const/4 v13, 0x0

    invoke-virtual/range {v11 .. v16}, Lorg/eclipse/jgit/lib/StoredConfig;->getLong(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;J)J

    move-result-wide v11

    const-string v5, "fetchedAt"

    invoke-virtual {v2, v5, v11, v12}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object v2

    .line 614
    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object v5

    const-string v7, "fetchedRefs"

    invoke-virtual {v5, v9, v10, v7, v6}, Lorg/eclipse/jgit/lib/StoredConfig;->getInt(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;I)I

    move-result v5

    invoke-virtual {v2, v7, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v2

    .line 615
    if-nez v3, :cond_3

    const/4 v5, 0x0

    goto :goto_2

    :cond_3
    invoke-virtual {v3}, Lorg/eclipse/jgit/lib/BranchTrackingStatus;->getAheadCount()I

    move-result v5

    :goto_2
    const-string v7, "ahead"

    invoke-virtual {v2, v7, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v2

    .line 616
    if-nez v3, :cond_4

    goto :goto_3

    :cond_4
    invoke-virtual {v3}, Lorg/eclipse/jgit/lib/BranchTrackingStatus;->getBehindCount()I

    move-result v6

    :goto_3
    const-string v3, "behind"

    invoke-virtual {v2, v3, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v2

    .line 617
    invoke-virtual {v1}, Lorg/eclipse/jgit/api/Status;->getAdded()Ljava/util/Set;

    move-result-object v3

    invoke-static {v3}, Ltt/xinjian/cn/GitWorkspace;->array(Ljava/util/Collection;)Lorg/json/JSONArray;

    move-result-object v3

    const-string v5, "added"

    invoke-virtual {v2, v5, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v2

    invoke-virtual {v1}, Lorg/eclipse/jgit/api/Status;->getChanged()Ljava/util/Set;

    move-result-object v3

    invoke-static {v3}, Ltt/xinjian/cn/GitWorkspace;->array(Ljava/util/Collection;)Lorg/json/JSONArray;

    move-result-object v3

    const-string v5, "changed"

    invoke-virtual {v2, v5, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v2

    .line 618
    invoke-virtual {v1}, Lorg/eclipse/jgit/api/Status;->getRemoved()Ljava/util/Set;

    move-result-object v3

    invoke-static {v3}, Ltt/xinjian/cn/GitWorkspace;->array(Ljava/util/Collection;)Lorg/json/JSONArray;

    move-result-object v3

    const-string v5, "removed"

    invoke-virtual {v2, v5, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v2

    invoke-virtual {v1}, Lorg/eclipse/jgit/api/Status;->getModified()Ljava/util/Set;

    move-result-object v3

    invoke-static {v3}, Ltt/xinjian/cn/GitWorkspace;->array(Ljava/util/Collection;)Lorg/json/JSONArray;

    move-result-object v3

    const-string v5, "modified"

    invoke-virtual {v2, v5, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v2

    .line 619
    invoke-virtual {v1}, Lorg/eclipse/jgit/api/Status;->getMissing()Ljava/util/Set;

    move-result-object v3

    invoke-static {v3}, Ltt/xinjian/cn/GitWorkspace;->array(Ljava/util/Collection;)Lorg/json/JSONArray;

    move-result-object v3

    const-string v5, "missing"

    invoke-virtual {v2, v5, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v2

    invoke-virtual {v1}, Lorg/eclipse/jgit/api/Status;->getUntracked()Ljava/util/Set;

    move-result-object v3

    invoke-static {v3}, Ltt/xinjian/cn/GitWorkspace;->array(Ljava/util/Collection;)Lorg/json/JSONArray;

    move-result-object v3

    const-string v5, "untracked"

    invoke-virtual {v2, v5, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v2

    .line 620
    invoke-virtual {v1}, Lorg/eclipse/jgit/api/Status;->getIgnoredNotInIndex()Ljava/util/Set;

    move-result-object v3

    invoke-static {v3}, Ltt/xinjian/cn/GitWorkspace;->array(Ljava/util/Collection;)Lorg/json/JSONArray;

    move-result-object v3

    const-string v5, "ignored"

    invoke-virtual {v2, v5, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v2

    invoke-virtual {v1}, Lorg/eclipse/jgit/api/Status;->getConflicting()Ljava/util/Set;

    move-result-object v3

    invoke-static {v3}, Ltt/xinjian/cn/GitWorkspace;->array(Ljava/util/Collection;)Lorg/json/JSONArray;

    move-result-object v3

    const-string v5, "conflicts"

    invoke-virtual {v2, v5, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v2

    .line 621
    invoke-static {v4}, Ltt/xinjian/cn/GitWorkspace;->array(Ljava/util/Collection;)Lorg/json/JSONArray;

    move-result-object v3

    const-string v4, "sensitive"

    invoke-virtual {v2, v4, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v2

    .line 622
    invoke-static {v1}, Ltt/xinjian/cn/GitWorkspace;->staged(Lorg/eclipse/jgit/api/Status;)Ljava/util/Set;

    move-result-object v1

    invoke-interface {v1}, Ljava/util/Set;->isEmpty()Z

    move-result v1

    if-eqz v1, :cond_5

    goto :goto_4

    :cond_5
    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->stageSignature(Lorg/eclipse/jgit/lib/Repository;)Ljava/lang/String;

    move-result-object v8

    :goto_4
    const-string v0, "signature"

    invoke-virtual {v2, v0, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    .line 606
    return-object v0
.end method

.method private sync(Lorg/eclipse/jgit/api/Git;Lorg/json/JSONObject;Ltt/xinjian/cn/GitWorkspace$Job;)Lorg/json/JSONObject;
    .locals 22
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 1020
    move-object/from16 v0, p2

    move-object/from16 v1, p3

    invoke-virtual/range {p1 .. p1}, Lorg/eclipse/jgit/api/Git;->getRepository()Lorg/eclipse/jgit/lib/Repository;

    move-result-object v2

    .line 1021
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object v3

    const-string v4, "remote"

    const-string v5, "origin"

    const-string v6, "url"

    invoke-virtual {v3, v4, v5, v6}, Lorg/eclipse/jgit/lib/StoredConfig;->getString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    .line 1022
    if-eqz v3, :cond_1c

    .line 1023
    invoke-static {v3}, Ltt/xinjian/cn/GitWorkspace;->remoteUrl(Ljava/lang/String;)Ljava/lang/String;

    .line 1024
    new-instance v4, Ljava/net/URI;

    invoke-direct {v4, v3}, Ljava/net/URI;-><init>(Ljava/lang/String;)V

    invoke-virtual {v4}, Ljava/net/URI;->getHost()Ljava/lang/String;

    move-result-object v4

    const-string v7, "github.com"

    invoke-virtual {v7, v4}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result v4

    .line 1025
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object v7

    const-string v8, "xinjian"

    const/4 v9, 0x0

    const-string v10, "githubAuth"

    const/4 v11, 0x0

    invoke-virtual {v7, v8, v9, v10, v11}, Lorg/eclipse/jgit/lib/StoredConfig;->getBoolean(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Z)Z

    move-result v7

    .line 1026
    iget-object v12, v1, Ltt/xinjian/cn/GitWorkspace$Job;->operation:Ljava/lang/String;

    const-string v13, "push"

    invoke-virtual {v13, v12}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v12

    .line 1027
    if-nez v12, :cond_1

    if-nez v7, :cond_1

    const-string v7, "authenticated"

    invoke-virtual {v0, v7}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result v7

    if-eqz v7, :cond_0

    goto :goto_0

    :cond_0
    const/4 v7, 0x0

    goto :goto_1

    :cond_1
    :goto_0
    const/4 v7, 0x1

    .line 1028
    :goto_1
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object v12

    invoke-virtual {v12, v8, v9, v10}, Lorg/eclipse/jgit/lib/StoredConfig;->getString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v10

    if-nez v10, :cond_2

    const/4 v10, 0x1

    goto :goto_2

    :cond_2
    const/4 v10, 0x0

    .line 1029
    :goto_2
    if-eqz v4, :cond_5

    if-nez v7, :cond_4

    if-eqz v10, :cond_3

    goto :goto_3

    :cond_3
    move-object/from16 v4, p0

    goto :goto_4

    :cond_4
    :goto_3
    move-object/from16 v4, p0

    invoke-direct {v4, v3, v7}, Ltt/xinjian/cn/GitWorkspace;->credentials(Ljava/lang/String;Z)Lorg/eclipse/jgit/transport/CredentialsProvider;

    move-result-object v7

    goto :goto_5

    :cond_5
    move-object/from16 v4, p0

    :goto_4
    move-object v7, v9

    .line 1030
    :goto_5
    iget-object v10, v1, Ltt/xinjian/cn/GitWorkspace$Job;->operation:Ljava/lang/String;

    invoke-virtual {v13, v10}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v10

    const-string v12, ":"

    const-string v15, "target"

    const-string v9, "branch"

    const-string v13, "refs/heads/"

    if-eqz v10, :cond_12

    .line 1031
    invoke-static {v2}, Ltt/xinjian/cn/GitWorkspace;->localBranch(Lorg/eclipse/jgit/lib/Repository;)Ljava/lang/String;

    move-result-object v8

    .line 1032
    invoke-virtual {v0, v15, v8}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v10

    invoke-static {v10}, Ltt/xinjian/cn/GitWorkspace;->branch(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v10

    .line 1033
    invoke-static {v2}, Ltt/xinjian/cn/GitWorkspace;->headName(Lorg/eclipse/jgit/lib/Repository;)Ljava/lang/String;

    move-result-object v11

    .line 1034
    invoke-virtual {v0, v6}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v14

    invoke-virtual {v3, v14}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v14

    if-eqz v14, :cond_11

    invoke-virtual {v0, v9}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v14

    invoke-virtual {v8, v14}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v14

    if-eqz v14, :cond_11

    .line 1035
    invoke-virtual {v11}, Ljava/lang/String;->isEmpty()Z

    move-result v14

    if-nez v14, :cond_11

    const-string v14, "head"

    invoke-virtual {v0, v14, v11}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v14

    invoke-virtual {v11, v14}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v14

    if-eqz v14, :cond_11

    .line 1038
    invoke-static {v2}, Ltt/xinjian/cn/GitWorkspace;->readPush(Lorg/eclipse/jgit/lib/Repository;)Lorg/json/JSONObject;

    move-result-object v14

    .line 1039
    const-string v4, "pending"

    const-string v1, "attempt"

    move-object/from16 v16, v7

    const-string v7, "state"

    if-eqz v14, :cond_7

    move-object/from16 v17, v12

    invoke-virtual {v14, v7}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v12

    invoke-virtual {v4, v12}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v12

    if-nez v12, :cond_6

    .line 1040
    invoke-virtual {v14, v7}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v12

    move-object/from16 v18, v5

    const-string v5, "checked"

    invoke-virtual {v5, v12}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5

    if-eqz v5, :cond_8

    .line 1041
    invoke-virtual {v14, v1}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    const-string v12, "verifiedAttempt"

    invoke-virtual {v0, v12}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v12

    invoke-virtual {v5, v12}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5

    if-eqz v5, :cond_6

    goto :goto_6

    .line 1042
    :cond_6
    const-string v0, "\u8bf7\u5148\u6838\u5bf9\u4e0a\u6b21\u63a8\u9001\u7684\u8fdc\u7a0b\u63d0\u4ea4\uff0c\u518d\u786e\u8ba4\u662f\u5426\u91cd\u65b0\u63a8\u9001\u3002"

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object v0

    throw v0

    .line 1039
    :cond_7
    move-object/from16 v18, v5

    move-object/from16 v17, v12

    .line 1044
    :cond_8
    :goto_6
    invoke-virtual/range {p3 .. p3}, Ltt/xinjian/cn/GitWorkspace$Job;->check()V

    .line 1045
    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v5, v13}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    .line 1046
    new-instance v12, Lorg/json/JSONObject;

    invoke-direct {v12}, Lorg/json/JSONObject;-><init>()V

    invoke-static {}, Ljava/util/UUID;->randomUUID()Ljava/util/UUID;

    move-result-object v14

    invoke-virtual {v14}, Ljava/util/UUID;->toString()Ljava/lang/String;

    move-result-object v14

    invoke-virtual {v12, v1, v14}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    .line 1047
    invoke-virtual {v1, v7, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    invoke-virtual {v1, v6, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    invoke-virtual {v1, v9, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    invoke-virtual {v1, v15, v10}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    .line 1048
    const-string v3, "commit"

    invoke-virtual {v1, v3, v11}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const-string v3, "upstream"

    invoke-virtual {v0, v3}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result v4

    invoke-virtual {v1, v3, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v1

    .line 1049
    invoke-static {v2, v1}, Ltt/xinjian/cn/GitWorkspace;->writePush(Lorg/eclipse/jgit/lib/Repository;Lorg/json/JSONObject;)V

    .line 1050
    nop

    .line 1054
    nop

    .line 1051
    invoke-virtual/range {p1 .. p1}, Lorg/eclipse/jgit/api/Git;->push()Lorg/eclipse/jgit/api/PushCommand;

    move-result-object v4

    move-object/from16 v6, v18

    invoke-virtual {v4, v6}, Lorg/eclipse/jgit/api/PushCommand;->setRemote(Ljava/lang/String;)Lorg/eclipse/jgit/api/PushCommand;

    move-result-object v4

    const/4 v6, 0x1

    new-array v9, v6, [Lorg/eclipse/jgit/transport/RefSpec;

    new-instance v6, Lorg/eclipse/jgit/transport/RefSpec;

    new-instance v12, Ljava/lang/StringBuilder;

    invoke-direct {v12}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v12, v13}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v12

    invoke-virtual {v12, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v12

    move-object/from16 v14, v17

    invoke-virtual {v12, v14}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v12

    invoke-virtual {v12, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v12

    invoke-virtual {v12}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v12

    invoke-direct {v6, v12}, Lorg/eclipse/jgit/transport/RefSpec;-><init>(Ljava/lang/String;)V

    const/4 v12, 0x0

    aput-object v6, v9, v12

    invoke-virtual {v4, v9}, Lorg/eclipse/jgit/api/PushCommand;->setRefSpecs([Lorg/eclipse/jgit/transport/RefSpec;)Lorg/eclipse/jgit/api/PushCommand;

    move-result-object v4

    .line 1052
    invoke-virtual {v4, v12}, Lorg/eclipse/jgit/api/PushCommand;->setForce(Z)Lorg/eclipse/jgit/api/PushCommand;

    move-result-object v4

    .line 1053
    move-object/from16 v12, v16

    invoke-virtual {v4, v12}, Lorg/eclipse/jgit/api/PushCommand;->setCredentialsProvider(Lorg/eclipse/jgit/transport/CredentialsProvider;)Lorg/eclipse/jgit/api/GitCommand;

    move-result-object v4

    check-cast v4, Lorg/eclipse/jgit/api/PushCommand;

    .line 1054
    const/16 v6, 0x19

    invoke-virtual {v4, v6}, Lorg/eclipse/jgit/api/PushCommand;->setTimeout(I)Lorg/eclipse/jgit/api/GitCommand;

    move-result-object v4

    check-cast v4, Lorg/eclipse/jgit/api/PushCommand;

    move-object/from16 v6, p3

    invoke-virtual {v4, v6}, Lorg/eclipse/jgit/api/PushCommand;->setProgressMonitor(Lorg/eclipse/jgit/lib/ProgressMonitor;)Lorg/eclipse/jgit/api/PushCommand;

    move-result-object v4

    new-instance v6, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda0;

    invoke-direct {v6}, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda0;-><init>()V

    invoke-virtual {v4, v6}, Lorg/eclipse/jgit/api/PushCommand;->setTransportConfigCallback(Lorg/eclipse/jgit/api/TransportConfigCallback;)Lorg/eclipse/jgit/api/GitCommand;

    move-result-object v4

    check-cast v4, Lorg/eclipse/jgit/api/PushCommand;

    invoke-virtual {v4}, Lorg/eclipse/jgit/api/PushCommand;->call()Ljava/lang/Iterable;

    move-result-object v4

    invoke-interface {v4}, Ljava/lang/Iterable;->iterator()Ljava/util/Iterator;

    move-result-object v4

    const/4 v12, 0x0

    :goto_7
    invoke-interface {v4}, Ljava/util/Iterator;->hasNext()Z

    move-result v6

    if-eqz v6, :cond_e

    invoke-interface {v4}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v6

    check-cast v6, Lorg/eclipse/jgit/transport/PushResult;

    .line 1055
    invoke-virtual {v6}, Lorg/eclipse/jgit/transport/PushResult;->getRemoteUpdates()Ljava/util/Collection;

    move-result-object v6

    invoke-interface {v6}, Ljava/util/Collection;->iterator()Ljava/util/Iterator;

    move-result-object v6

    :goto_8
    invoke-interface {v6}, Ljava/util/Iterator;->hasNext()Z

    move-result v9

    if-eqz v9, :cond_d

    invoke-interface {v6}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v9

    check-cast v9, Lorg/eclipse/jgit/transport/RemoteRefUpdate;

    .line 1056
    invoke-virtual {v9}, Lorg/eclipse/jgit/transport/RemoteRefUpdate;->getStatus()Lorg/eclipse/jgit/transport/RemoteRefUpdate$Status;

    move-result-object v13

    sget-object v14, Lorg/eclipse/jgit/transport/RemoteRefUpdate$Status;->OK:Lorg/eclipse/jgit/transport/RemoteRefUpdate$Status;

    if-eq v13, v14, :cond_a

    invoke-virtual {v9}, Lorg/eclipse/jgit/transport/RemoteRefUpdate;->getStatus()Lorg/eclipse/jgit/transport/RemoteRefUpdate$Status;

    move-result-object v13

    sget-object v14, Lorg/eclipse/jgit/transport/RemoteRefUpdate$Status;->UP_TO_DATE:Lorg/eclipse/jgit/transport/RemoteRefUpdate$Status;

    if-ne v13, v14, :cond_9

    goto :goto_9

    .line 1057
    :cond_9
    invoke-static {v9}, Ltt/xinjian/cn/GitWorkspace;->pushFailure(Lorg/eclipse/jgit/transport/RemoteRefUpdate;)Ljava/io/IOException;

    move-result-object v0

    throw v0

    .line 1059
    :cond_a
    :goto_9
    if-nez v12, :cond_c

    invoke-virtual {v9}, Lorg/eclipse/jgit/transport/RemoteRefUpdate;->getRemoteName()Ljava/lang/String;

    move-result-object v12

    invoke-virtual {v5, v12}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v12

    if-eqz v12, :cond_b

    .line 1060
    invoke-virtual {v9}, Lorg/eclipse/jgit/transport/RemoteRefUpdate;->getNewObjectId()Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object v12

    if-eqz v12, :cond_b

    invoke-virtual {v9}, Lorg/eclipse/jgit/transport/RemoteRefUpdate;->getNewObjectId()Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object v9

    invoke-virtual {v9}, Lorg/eclipse/jgit/lib/ObjectId;->name()Ljava/lang/String;

    move-result-object v9

    invoke-virtual {v11, v9}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v9

    if-eqz v9, :cond_b

    goto :goto_a

    :cond_b
    const/4 v12, 0x0

    goto :goto_b

    :cond_c
    :goto_a
    const/4 v12, 0x1

    .line 1061
    :goto_b
    goto :goto_8

    .line 1062
    :cond_d
    goto :goto_7

    .line 1063
    :cond_e
    if-eqz v12, :cond_10

    .line 1064
    invoke-virtual {v0, v3}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_f

    invoke-static {v2, v8, v10}, Ltt/xinjian/cn/GitWorkspace;->setUpstream(Lorg/eclipse/jgit/lib/Repository;Ljava/lang/String;Ljava/lang/String;)V

    .line 1065
    :cond_f
    const-string v0, "confirmed"

    invoke-virtual {v1, v7, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    const-string v1, "remoteCommit"

    invoke-virtual {v0, v1, v11}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    invoke-static {v2, v0}, Ltt/xinjian/cn/GitWorkspace;->writePush(Lorg/eclipse/jgit/lib/Repository;Lorg/json/JSONObject;)V

    .line 1066
    invoke-static/range {p1 .. p1}, Ltt/xinjian/cn/GitWorkspace;->status(Lorg/eclipse/jgit/api/Git;)Lorg/json/JSONObject;

    move-result-object v0

    const-string v1, "pushedRef"

    invoke-virtual {v0, v1, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    const-string v1, "pushedCommit"

    invoke-virtual {v0, v1, v11}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    return-object v0

    .line 1063
    :cond_10
    const-string v0, "\u8fdc\u7a0b\u672a\u786e\u8ba4\u63a8\u9001\u7ed3\u679c\u3002\u8bf7\u6838\u5bf9\u8fdc\u7a0b\u5206\u652f\u3002"

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object v0

    throw v0

    .line 1036
    :cond_11
    const-string v0, "\u63a8\u9001\u76ee\u6807\u6216\u63d0\u4ea4\u5df2\u53d8\u5316\uff0c\u8bf7\u91cd\u65b0\u786e\u8ba4\u3002"

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object v0

    throw v0

    .line 1068
    :cond_12
    move-object v6, v5

    move-object v14, v12

    move-object v12, v7

    const-string v3, "pull"

    iget-object v4, v1, Ltt/xinjian/cn/GitWorkspace$Job;->operation:Ljava/lang/String;

    invoke-virtual {v3, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    .line 1069
    if-eqz v3, :cond_13

    invoke-static {v2}, Ltt/xinjian/cn/GitWorkspace;->localBranch(Lorg/eclipse/jgit/lib/Repository;)Ljava/lang/String;

    move-result-object v4

    goto :goto_c

    :cond_13
    const-string v4, ""

    .line 1070
    :goto_c
    if-eqz v3, :cond_14

    invoke-static/range {p1 .. p1}, Ltt/xinjian/cn/GitWorkspace;->clean(Lorg/eclipse/jgit/api/Git;)V

    .line 1071
    :cond_14
    invoke-virtual {v0, v15}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v5

    .line 1072
    invoke-virtual {v5}, Ljava/lang/String;->isEmpty()Z

    move-result v7

    if-nez v7, :cond_15

    invoke-static {v5}, Ltt/xinjian/cn/GitWorkspace;->branch(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    .line 1073
    :cond_15
    const-string v7, "merge"

    if-eqz v3, :cond_17

    invoke-virtual {v5}, Ljava/lang/String;->isEmpty()Z

    move-result v10

    if-eqz v10, :cond_17

    .line 1074
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object v5

    invoke-virtual {v5, v9, v4, v7}, Lorg/eclipse/jgit/lib/StoredConfig;->getString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    .line 1075
    if-eqz v5, :cond_16

    invoke-virtual {v5, v13}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v10

    if-eqz v10, :cond_16

    .line 1076
    invoke-virtual {v13}, Ljava/lang/String;->length()I

    move-result v10

    invoke-virtual {v5, v10}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v5

    invoke-static {v5}, Ltt/xinjian/cn/GitWorkspace;->branch(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    goto :goto_d

    :cond_16
    move-object v5, v4

    .line 1078
    :cond_17
    :goto_d
    invoke-virtual/range {p1 .. p1}, Lorg/eclipse/jgit/api/Git;->fetch()Lorg/eclipse/jgit/api/FetchCommand;

    move-result-object v10

    invoke-virtual {v10, v6}, Lorg/eclipse/jgit/api/FetchCommand;->setRemote(Ljava/lang/String;)Lorg/eclipse/jgit/api/FetchCommand;

    move-result-object v6

    const/16 v10, 0x19

    invoke-virtual {v6, v10}, Lorg/eclipse/jgit/api/FetchCommand;->setTimeout(I)Lorg/eclipse/jgit/api/GitCommand;

    move-result-object v6

    check-cast v6, Lorg/eclipse/jgit/api/FetchCommand;

    invoke-virtual {v6, v1}, Lorg/eclipse/jgit/api/FetchCommand;->setProgressMonitor(Lorg/eclipse/jgit/lib/ProgressMonitor;)Lorg/eclipse/jgit/api/FetchCommand;

    move-result-object v6

    .line 1079
    invoke-virtual {v6, v12}, Lorg/eclipse/jgit/api/FetchCommand;->setCredentialsProvider(Lorg/eclipse/jgit/transport/CredentialsProvider;)Lorg/eclipse/jgit/api/GitCommand;

    move-result-object v6

    check-cast v6, Lorg/eclipse/jgit/api/FetchCommand;

    new-instance v10, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda0;

    invoke-direct {v10}, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda0;-><init>()V

    .line 1080
    invoke-virtual {v6, v10}, Lorg/eclipse/jgit/api/FetchCommand;->setTransportConfigCallback(Lorg/eclipse/jgit/api/TransportConfigCallback;)Lorg/eclipse/jgit/api/GitCommand;

    move-result-object v6

    check-cast v6, Lorg/eclipse/jgit/api/FetchCommand;

    .line 1081
    invoke-virtual {v5}, Ljava/lang/String;->isEmpty()Z

    move-result v10

    if-nez v10, :cond_18

    const/4 v10, 0x1

    new-array v11, v10, [Lorg/eclipse/jgit/transport/RefSpec;

    new-instance v10, Lorg/eclipse/jgit/transport/RefSpec;

    new-instance v12, Ljava/lang/StringBuilder;

    invoke-direct {v12}, Ljava/lang/StringBuilder;-><init>()V

    const-string v15, "+refs/heads/"

    invoke-virtual {v12, v15}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v12

    invoke-virtual {v12, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v12

    invoke-virtual {v12, v14}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v12

    const-string v14, "refs/remotes/"

    invoke-virtual {v12, v14}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v12

    const-string v14, "origin/"

    invoke-virtual {v12, v14}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v12

    invoke-virtual {v12, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v12

    invoke-virtual {v12}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v12

    invoke-direct {v10, v12}, Lorg/eclipse/jgit/transport/RefSpec;-><init>(Ljava/lang/String;)V

    const/4 v12, 0x0

    aput-object v10, v11, v12

    invoke-virtual {v6, v11}, Lorg/eclipse/jgit/api/FetchCommand;->setRefSpecs([Lorg/eclipse/jgit/transport/RefSpec;)Lorg/eclipse/jgit/api/FetchCommand;

    .line 1082
    :cond_18
    invoke-virtual {v6}, Lorg/eclipse/jgit/api/FetchCommand;->call()Lorg/eclipse/jgit/transport/FetchResult;

    move-result-object v6

    .line 1083
    invoke-virtual/range {p3 .. p3}, Ltt/xinjian/cn/GitWorkspace$Job;->check()V

    .line 1084
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object v16

    const-string v19, "fetchedAt"

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v20

    const-string v17, "xinjian"

    const/16 v18, 0x0

    invoke-virtual/range {v16 .. v21}, Lorg/eclipse/jgit/lib/StoredConfig;->setLong(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;J)V

    .line 1085
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object v10

    invoke-virtual {v6}, Lorg/eclipse/jgit/transport/FetchResult;->getTrackingRefUpdates()Ljava/util/Collection;

    move-result-object v11

    invoke-interface {v11}, Ljava/util/Collection;->size()I

    move-result v11

    const-string v12, "fetchedRefs"

    const/4 v14, 0x0

    invoke-virtual {v10, v8, v14, v12, v11}, Lorg/eclipse/jgit/lib/StoredConfig;->setInt(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;I)V

    .line 1086
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object v8

    invoke-virtual {v8}, Lorg/eclipse/jgit/lib/StoredConfig;->save()V

    .line 1087
    if-nez v3, :cond_19

    invoke-static/range {p1 .. p1}, Ltt/xinjian/cn/GitWorkspace;->status(Lorg/eclipse/jgit/api/Git;)Lorg/json/JSONObject;

    move-result-object v0

    return-object v0

    .line 1088
    :cond_19
    invoke-virtual/range {p3 .. p3}, Ltt/xinjian/cn/GitWorkspace$Job;->seal()V

    .line 1089
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "refs/remotes/origin/"

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    .line 1090
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v3, v13}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v6, v3}, Lorg/eclipse/jgit/transport/FetchResult;->getAdvertisedRef(Ljava/lang/String;)Lorg/eclipse/jgit/lib/Ref;

    move-result-object v3

    if-eqz v3, :cond_1b

    invoke-virtual {v2, v1}, Lorg/eclipse/jgit/lib/Repository;->exactRef(Ljava/lang/String;)Lorg/eclipse/jgit/lib/Ref;

    move-result-object v3

    if-eqz v3, :cond_1b

    .line 1093
    const-string v3, "mergeDiverged"

    invoke-virtual {v0, v3}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result v0

    const/4 v3, 0x1

    xor-int/2addr v0, v3

    move-object/from16 v3, p1

    invoke-static {v3, v1, v0}, Ltt/xinjian/cn/GitWorkspace;->merge(Lorg/eclipse/jgit/api/Git;Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v0

    .line 1094
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object v1

    invoke-virtual {v1, v9, v4, v7}, Lorg/eclipse/jgit/lib/StoredConfig;->getString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    if-nez v1, :cond_1a

    const-string v1, "ALREADY_UP_TO_DATE"

    const-string v6, "FAST_FORWARD"

    filled-new-array {v1, v6}, [Ljava/lang/String;

    move-result-object v1

    .line 1095
    invoke-static {v1}, Ljava/util/Arrays;->asList([Ljava/lang/Object;)Ljava/util/List;

    move-result-object v1

    const-string v6, "mergeResult"

    invoke-virtual {v0, v6}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    invoke-interface {v1, v7}, Ljava/util/List;->contains(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_1a

    .line 1096
    invoke-static {v2, v4, v5}, Ltt/xinjian/cn/GitWorkspace;->setUpstream(Lorg/eclipse/jgit/lib/Repository;Ljava/lang/String;Ljava/lang/String;)V

    .line 1097
    invoke-static/range {p1 .. p1}, Ltt/xinjian/cn/GitWorkspace;->status(Lorg/eclipse/jgit/api/Git;)Lorg/json/JSONObject;

    move-result-object v1

    invoke-virtual {v0, v6}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v1, v6, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    return-object v0

    .line 1099
    :cond_1a
    return-object v0

    .line 1091
    :cond_1b
    const-string v0, "\u672a\u627e\u5230\u6240\u9009 origin \u5206\u652f\u3002"

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object v0

    throw v0

    .line 1022
    :cond_1c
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

    .line 672
    if-nez p1, :cond_0

    new-instance p0, Lorg/eclipse/jgit/treewalk/EmptyTreeIterator;

    invoke-direct {p0}, Lorg/eclipse/jgit/treewalk/EmptyTreeIterator;-><init>()V

    return-object p0

    .line 673
    :cond_0
    new-instance v0, Lorg/eclipse/jgit/treewalk/CanonicalTreeParser;

    invoke-direct {v0}, Lorg/eclipse/jgit/treewalk/CanonicalTreeParser;-><init>()V

    .line 674
    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/Repository;->newObjectReader()Lorg/eclipse/jgit/lib/ObjectReader;

    move-result-object p0

    :try_start_0
    invoke-virtual {v0, p0, p1}, Lorg/eclipse/jgit/treewalk/CanonicalTreeParser;->reset(Lorg/eclipse/jgit/lib/ObjectReader;Lorg/eclipse/jgit/lib/AnyObjectId;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-eqz p0, :cond_1

    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/ObjectReader;->close()V

    .line 675
    :cond_1
    return-object v0

    .line 674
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

    .line 456
    nop

    .line 457
    nop

    .line 458
    new-instance v0, Ljava/util/HashMap;

    invoke-direct {v0}, Ljava/util/HashMap;-><init>()V

    .line 459
    new-instance v1, Lorg/eclipse/jgit/treewalk/TreeWalk;

    invoke-direct {v1, p0}, Lorg/eclipse/jgit/treewalk/TreeWalk;-><init>(Lorg/eclipse/jgit/lib/Repository;)V

    .line 460
    :try_start_0
    invoke-virtual {v1, p1}, Lorg/eclipse/jgit/treewalk/TreeWalk;->addTree(Lorg/eclipse/jgit/lib/AnyObjectId;)I

    .line 461
    const/4 p1, 0x1

    invoke-virtual {v1, p1}, Lorg/eclipse/jgit/treewalk/TreeWalk;->setRecursive(Z)V

    const-wide/16 v2, 0x0

    const/4 v4, 0x0

    const/4 v5, 0x0

    .line 462
    :goto_0
    invoke-virtual {v1}, Lorg/eclipse/jgit/treewalk/TreeWalk;->next()Z

    move-result v6

    if-eqz v6, :cond_3

    .line 463
    invoke-virtual {v1}, Lorg/eclipse/jgit/treewalk/TreeWalk;->getPathString()Ljava/lang/String;

    move-result-object v6

    .line 464
    invoke-static {v6}, Ltt/xinjian/cn/ProjectFiles;->validatePath(Ljava/lang/String;)V

    .line 465
    invoke-virtual {v1, v4}, Lorg/eclipse/jgit/treewalk/TreeWalk;->getFileMode(I)Lorg/eclipse/jgit/lib/FileMode;

    move-result-object v7

    .line 466
    sget-object v8, Lorg/eclipse/jgit/lib/FileMode;->REGULAR_FILE:Lorg/eclipse/jgit/lib/FileMode;

    if-eq v7, v8, :cond_1

    sget-object v8, Lorg/eclipse/jgit/lib/FileMode;->EXECUTABLE_FILE:Lorg/eclipse/jgit/lib/FileMode;

    if-ne v7, v8, :cond_0

    goto :goto_1

    .line 467
    :cond_0
    const-string p0, "\u4ed3\u5e93\u5305\u542b\u7b26\u53f7\u94fe\u63a5\u6216\u5b50\u6a21\u5757\uff0c\u65e0\u6cd5\u68c0\u51fa\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0

    .line 469
    :cond_1
    :goto_1
    invoke-static {v0, v6}, Ltt/xinjian/cn/ProjectFiles;->rejectCaseConflict(Ljava/util/Map;Ljava/lang/String;)V

    .line 470
    invoke-virtual {v1, v4}, Lorg/eclipse/jgit/treewalk/TreeWalk;->getObjectId(I)Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object v6

    const/4 v7, 0x3

    invoke-virtual {p0, v6, v7}, Lorg/eclipse/jgit/lib/Repository;->open(Lorg/eclipse/jgit/lib/AnyObjectId;I)Lorg/eclipse/jgit/lib/ObjectLoader;

    move-result-object v6

    invoke-virtual {v6}, Lorg/eclipse/jgit/lib/ObjectLoader;->getSize()J

    move-result-wide v6

    .line 471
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

    .line 474
    goto :goto_0

    .line 472
    :cond_2
    const-string p0, "\u5de5\u4f5c\u533a\u9650 4096 \u9879\u300164 MiB\uff0c\u5355\u6587\u4ef6\u9650 8 MiB\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 475
    :cond_3
    invoke-virtual {v1}, Lorg/eclipse/jgit/treewalk/TreeWalk;->close()V

    .line 476
    return-void

    .line 459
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

.method private static verifyHistory(Lorg/eclipse/jgit/lib/Repository;Ljava/util/List;)V
    .locals 17
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lorg/eclipse/jgit/lib/Repository;",
            "Ljava/util/List<",
            "Lorg/eclipse/jgit/lib/Ref;",
            ">;)V"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 489
    move-object/from16 v0, p0

    .line 490
    nop

    .line 491
    new-instance v1, Ljava/util/HashSet;

    invoke-direct {v1}, Ljava/util/HashSet;-><init>()V

    new-instance v2, Ljava/util/HashSet;

    invoke-direct {v2}, Ljava/util/HashSet;-><init>()V

    .line 492
    new-instance v3, Lorg/eclipse/jgit/revwalk/RevWalk;

    invoke-direct {v3, v0}, Lorg/eclipse/jgit/revwalk/RevWalk;-><init>(Lorg/eclipse/jgit/lib/Repository;)V

    .line 493
    :try_start_0
    invoke-interface/range {p1 .. p1}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v4

    :goto_0
    invoke-interface {v4}, Ljava/util/Iterator;->hasNext()Z

    move-result v5

    if-eqz v5, :cond_1

    invoke-interface {v4}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v5

    check-cast v5, Lorg/eclipse/jgit/lib/Ref;

    .line 494
    invoke-interface {v5}, Lorg/eclipse/jgit/lib/Ref;->getName()Ljava/lang/String;

    move-result-object v6

    invoke-static {v6}, Lorg/eclipse/jgit/lib/Repository;->isValidRefName(Ljava/lang/String;)Z

    move-result v6

    if-eqz v6, :cond_0

    invoke-interface {v5}, Lorg/eclipse/jgit/lib/Ref;->isSymbolic()Z

    move-result v6

    if-nez v6, :cond_0

    invoke-interface {v5}, Lorg/eclipse/jgit/lib/Ref;->getObjectId()Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object v6

    if-eqz v6, :cond_0

    .line 497
    invoke-interface {v5}, Lorg/eclipse/jgit/lib/Ref;->getObjectId()Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object v5

    invoke-virtual {v3, v5}, Lorg/eclipse/jgit/revwalk/RevWalk;->parseCommit(Lorg/eclipse/jgit/lib/AnyObjectId;)Lorg/eclipse/jgit/revwalk/RevCommit;

    move-result-object v5

    .line 498
    invoke-virtual {v5}, Lorg/eclipse/jgit/revwalk/RevCommit;->getTree()Lorg/eclipse/jgit/revwalk/RevTree;

    move-result-object v6

    invoke-static {v0, v6}, Ltt/xinjian/cn/GitWorkspace;->validateTree(Lorg/eclipse/jgit/lib/Repository;Lorg/eclipse/jgit/lib/ObjectId;)V

    .line 499
    invoke-virtual {v3, v5}, Lorg/eclipse/jgit/revwalk/RevWalk;->markStart(Lorg/eclipse/jgit/revwalk/RevCommit;)V

    .line 500
    goto :goto_0

    .line 495
    :cond_0
    const-string v0, "Git \u5386\u53f2\u5305\u542b\u65e0\u6548\u5f15\u7528\u3002"

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object v0

    throw v0

    .line 501
    :cond_1
    invoke-virtual {v3}, Lorg/eclipse/jgit/revwalk/RevWalk;->iterator()Ljava/util/Iterator;

    move-result-object v4

    const-wide/16 v5, 0x0

    const/4 v7, 0x0

    const/4 v8, 0x0

    const/4 v9, 0x0

    :goto_1
    invoke-interface {v4}, Ljava/util/Iterator;->hasNext()Z

    move-result v10

    if-eqz v10, :cond_e

    invoke-interface {v4}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v10

    check-cast v10, Lorg/eclipse/jgit/revwalk/RevCommit;

    .line 502
    const/4 v11, 0x1

    add-int/2addr v8, v11

    const/16 v12, 0x1388

    if-gt v8, v12, :cond_d

    .line 503
    invoke-virtual {v10}, Lorg/eclipse/jgit/revwalk/RevCommit;->getTree()Lorg/eclipse/jgit/revwalk/RevTree;

    move-result-object v12

    invoke-virtual {v12}, Lorg/eclipse/jgit/revwalk/RevTree;->copy()Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object v12

    invoke-interface {v1, v12}, Ljava/util/Set;->add(Ljava/lang/Object;)Z

    move-result v12

    if-nez v12, :cond_2

    goto :goto_1

    .line 504
    :cond_2
    new-instance v12, Lorg/eclipse/jgit/treewalk/TreeWalk;

    invoke-direct {v12, v0}, Lorg/eclipse/jgit/treewalk/TreeWalk;-><init>(Lorg/eclipse/jgit/lib/Repository;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_4

    .line 505
    :try_start_1
    invoke-virtual {v10}, Lorg/eclipse/jgit/revwalk/RevCommit;->getTree()Lorg/eclipse/jgit/revwalk/RevTree;

    move-result-object v10

    invoke-virtual {v12, v10}, Lorg/eclipse/jgit/treewalk/TreeWalk;->addTree(Lorg/eclipse/jgit/lib/AnyObjectId;)I

    .line 506
    invoke-virtual {v12, v11}, Lorg/eclipse/jgit/treewalk/TreeWalk;->setRecursive(Z)V

    .line 507
    :goto_2
    invoke-virtual {v12}, Lorg/eclipse/jgit/treewalk/TreeWalk;->next()Z

    move-result v10

    if-eqz v10, :cond_c

    .line 508
    add-int/lit8 v9, v9, 0x1

    const v10, 0x249f0

    if-gt v9, v10, :cond_b

    .line 509
    invoke-virtual {v12}, Lorg/eclipse/jgit/treewalk/TreeWalk;->getPathString()Ljava/lang/String;

    move-result-object v10

    .line 510
    invoke-static {v10}, Ltt/xinjian/cn/ProjectFiles;->validatePath(Ljava/lang/String;)V

    .line 511
    invoke-static {v10}, Ltt/xinjian/cn/ProjectFiles;->privateArchivePath(Ljava/lang/String;)Z

    move-result v10

    if-nez v10, :cond_a

    .line 512
    invoke-virtual {v12, v7}, Lorg/eclipse/jgit/treewalk/TreeWalk;->getFileMode(I)Lorg/eclipse/jgit/lib/FileMode;

    move-result-object v10

    .line 513
    sget-object v11, Lorg/eclipse/jgit/lib/FileMode;->REGULAR_FILE:Lorg/eclipse/jgit/lib/FileMode;

    if-eq v10, v11, :cond_4

    sget-object v11, Lorg/eclipse/jgit/lib/FileMode;->EXECUTABLE_FILE:Lorg/eclipse/jgit/lib/FileMode;

    if-ne v10, v11, :cond_3

    goto :goto_3

    .line 514
    :cond_3
    const-string v0, "Git \u5386\u53f2\u542b\u94fe\u63a5\u6216\u5b50\u6a21\u5757\uff0c\u8bf7\u4f7f\u7528\u4ec5\u6e90\u7801\u5907\u4efd\u3002"

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object v0

    throw v0

    .line 516
    :cond_4
    :goto_3
    invoke-virtual {v12, v7}, Lorg/eclipse/jgit/treewalk/TreeWalk;->getObjectId(I)Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object v10

    .line 517
    invoke-interface {v2, v10}, Ljava/util/Set;->add(Ljava/lang/Object;)Z

    move-result v11

    if-nez v11, :cond_5

    goto :goto_2

    .line 518
    :cond_5
    const/4 v11, 0x3

    invoke-virtual {v0, v10, v11}, Lorg/eclipse/jgit/lib/Repository;->open(Lorg/eclipse/jgit/lib/AnyObjectId;I)Lorg/eclipse/jgit/lib/ObjectLoader;

    move-result-object v10

    .line 519
    invoke-virtual {v10}, Lorg/eclipse/jgit/lib/ObjectLoader;->getSize()J

    move-result-wide v13

    .line 520
    const-wide/32 v15, 0x800000

    cmp-long v11, v13, v15

    if-gtz v11, :cond_9

    add-long/2addr v5, v13

    const-wide/32 v13, 0x4000000

    cmp-long v11, v5, v13

    if-gtz v11, :cond_9

    .line 521
    invoke-virtual {v10}, Lorg/eclipse/jgit/lib/ObjectLoader;->openStream()Lorg/eclipse/jgit/lib/ObjectStream;

    move-result-object v10
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_2

    .line 522
    :try_start_2
    invoke-static {v10}, Ltt/xinjian/cn/ProjectFiles;->containsCredential(Ljava/io/InputStream;)Z

    move-result v11
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    if-nez v11, :cond_7

    .line 523
    if-eqz v10, :cond_6

    :try_start_3
    invoke-virtual {v10}, Ljava/io/InputStream;->close()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_2

    .line 524
    :cond_6
    goto :goto_2

    .line 522
    :cond_7
    :try_start_4
    const-string v0, "Git \u5386\u53f2\u5339\u914d\u5230\u51ed\u636e\u683c\u5f0f\uff0c\u8bf7\u4f7f\u7528\u4ec5\u6e90\u7801\u5907\u4efd\u3002"

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object v0

    throw v0
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_0

    .line 521
    :catchall_0
    move-exception v0

    move-object v1, v0

    if-eqz v10, :cond_8

    :try_start_5
    invoke-virtual {v10}, Ljava/io/InputStream;->close()V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_1

    goto :goto_4

    :catchall_1
    move-exception v0

    move-object v2, v0

    :try_start_6
    invoke-virtual {v1, v2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_8
    :goto_4
    throw v1

    .line 520
    :cond_9
    const-string v0, "Git \u5386\u53f2\u8d85\u51fa\u6821\u9a8c\u5bb9\u91cf\u3002"

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object v0

    throw v0

    .line 511
    :cond_a
    const-string v0, "Git \u5386\u53f2\u5305\u542b\u672c\u5730\u51ed\u636e\u6216\u7f13\u5b58\u8def\u5f84\uff0c\u8bf7\u4f7f\u7528\u4ec5\u6e90\u7801\u5907\u4efd\u3002"

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object v0

    throw v0

    .line 508
    :cond_b
    const-string v0, "Git \u5386\u53f2\u6587\u4ef6\u8fc7\u591a\uff0c\u8bf7\u4f7f\u7528\u4ec5\u6e90\u7801\u5907\u4efd\u3002"

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object v0

    throw v0
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_2

    .line 525
    :cond_c
    :try_start_7
    invoke-virtual {v12}, Lorg/eclipse/jgit/treewalk/TreeWalk;->close()V
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_4

    .line 526
    goto/16 :goto_1

    .line 504
    :catchall_2
    move-exception v0

    move-object v1, v0

    :try_start_8
    invoke-virtual {v12}, Lorg/eclipse/jgit/treewalk/TreeWalk;->close()V
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_3

    goto :goto_5

    :catchall_3
    move-exception v0

    move-object v2, v0

    :try_start_9
    invoke-virtual {v1, v2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_5
    throw v1

    .line 502
    :cond_d
    const-string v0, "Git \u5386\u53f2\u8d85\u8fc7 5000 \u4e2a\u63d0\u4ea4\u3002"

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object v0

    throw v0
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_4

    .line 527
    :cond_e
    invoke-virtual {v3}, Lorg/eclipse/jgit/revwalk/RevWalk;->close()V

    .line 528
    return-void

    .line 492
    :catchall_4
    move-exception v0

    move-object v1, v0

    :try_start_a
    invoke-virtual {v3}, Lorg/eclipse/jgit/revwalk/RevWalk;->close()V
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_5

    goto :goto_6

    :catchall_5
    move-exception v0

    move-object v2, v0

    invoke-virtual {v1, v2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_6
    throw v1
.end method

.method private verifyPush(Lorg/eclipse/jgit/api/Git;Ltt/xinjian/cn/GitWorkspace$Job;)Lorg/json/JSONObject;
    .locals 12
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 996
    invoke-virtual {p1}, Lorg/eclipse/jgit/api/Git;->getRepository()Lorg/eclipse/jgit/lib/Repository;

    move-result-object v0

    .line 997
    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->readPush(Lorg/eclipse/jgit/lib/Repository;)Lorg/json/JSONObject;

    move-result-object v1

    .line 998
    if-eqz v1, :cond_6

    const-string v2, "state"

    invoke-virtual {v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    const-string v4, "confirmed"

    invoke-virtual {v4, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_0

    goto/16 :goto_4

    .line 999
    :cond_0
    const-string v3, "url"

    invoke-virtual {v1, v3}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    invoke-static {v5}, Ltt/xinjian/cn/GitWorkspace;->remoteUrl(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    .line 1000
    const-string v6, "target"

    invoke-virtual {v1, v6}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v6

    invoke-static {v6}, Ltt/xinjian/cn/GitWorkspace;->branch(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v6

    .line 1001
    new-instance v7, Ljava/net/URI;

    invoke-direct {v7, v5}, Ljava/net/URI;-><init>(Ljava/lang/String;)V

    invoke-virtual {v7}, Ljava/net/URI;->getHost()Ljava/lang/String;

    move-result-object v7

    const-string v8, "github.com"

    invoke-virtual {v8, v7}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result v7

    .line 1002
    const-string v8, "\u6838\u5bf9\u8fdc\u7a0b\u5206\u652f"

    const/4 v9, 0x0

    invoke-virtual {p2, v8, v9}, Ltt/xinjian/cn/GitWorkspace$Job;->beginTask(Ljava/lang/String;I)V

    .line 1003
    invoke-virtual {p1}, Lorg/eclipse/jgit/api/Git;->lsRemote()Lorg/eclipse/jgit/api/LsRemoteCommand;

    move-result-object v8

    invoke-virtual {v8, v5}, Lorg/eclipse/jgit/api/LsRemoteCommand;->setRemote(Ljava/lang/String;)Lorg/eclipse/jgit/api/LsRemoteCommand;

    move-result-object v8

    const/4 v9, 0x1

    invoke-virtual {v8, v9}, Lorg/eclipse/jgit/api/LsRemoteCommand;->setHeads(Z)Lorg/eclipse/jgit/api/LsRemoteCommand;

    move-result-object v8

    const/16 v10, 0x19

    invoke-virtual {v8, v10}, Lorg/eclipse/jgit/api/LsRemoteCommand;->setTimeout(I)Lorg/eclipse/jgit/api/GitCommand;

    move-result-object v8

    check-cast v8, Lorg/eclipse/jgit/api/LsRemoteCommand;

    .line 1004
    if-eqz v7, :cond_1

    invoke-direct {p0, v5, v9}, Ltt/xinjian/cn/GitWorkspace;->credentials(Ljava/lang/String;Z)Lorg/eclipse/jgit/transport/CredentialsProvider;

    move-result-object v7

    goto :goto_0

    :cond_1
    const/4 v7, 0x0

    :goto_0
    invoke-virtual {v8, v7}, Lorg/eclipse/jgit/api/LsRemoteCommand;->setCredentialsProvider(Lorg/eclipse/jgit/transport/CredentialsProvider;)Lorg/eclipse/jgit/api/GitCommand;

    move-result-object v7

    check-cast v7, Lorg/eclipse/jgit/api/LsRemoteCommand;

    new-instance v8, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda0;

    invoke-direct {v8}, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda0;-><init>()V

    .line 1005
    invoke-virtual {v7, v8}, Lorg/eclipse/jgit/api/LsRemoteCommand;->setTransportConfigCallback(Lorg/eclipse/jgit/api/TransportConfigCallback;)Lorg/eclipse/jgit/api/GitCommand;

    move-result-object v7

    check-cast v7, Lorg/eclipse/jgit/api/LsRemoteCommand;

    invoke-virtual {v7}, Lorg/eclipse/jgit/api/LsRemoteCommand;->callAsMap()Ljava/util/Map;

    move-result-object v7

    .line 1006
    invoke-virtual {p2}, Ltt/xinjian/cn/GitWorkspace$Job;->check()V

    .line 1007
    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v8, "refs/heads/"

    invoke-virtual {p2, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-interface {v7, p2}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p2

    check-cast p2, Lorg/eclipse/jgit/lib/Ref;

    .line 1008
    if-eqz p2, :cond_3

    invoke-interface {p2}, Lorg/eclipse/jgit/lib/Ref;->getObjectId()Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object v7

    if-nez v7, :cond_2

    goto :goto_1

    :cond_2
    invoke-interface {p2}, Lorg/eclipse/jgit/lib/Ref;->getObjectId()Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object p2

    invoke-virtual {p2}, Lorg/eclipse/jgit/lib/ObjectId;->name()Ljava/lang/String;

    move-result-object p2

    goto :goto_2

    :cond_3
    :goto_1
    const-string p2, ""

    .line 1009
    :goto_2
    const-string v7, "commit"

    invoke-virtual {v1, v7}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    invoke-virtual {p2, v7}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v7

    .line 1010
    if-eqz v7, :cond_4

    const-string v9, "upstream"

    invoke-virtual {v1, v9}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result v9

    if-eqz v9, :cond_4

    .line 1011
    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object v9

    const-string v10, "remote"

    const-string v11, "origin"

    invoke-virtual {v9, v10, v11, v3}, Lorg/eclipse/jgit/lib/StoredConfig;->getString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v5, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_4

    .line 1012
    const-string v3, "branch"

    invoke-virtual {v1, v3}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    invoke-static {v3}, Ltt/xinjian/cn/GitWorkspace;->branch(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    .line 1013
    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v5, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v0, v5}, Lorg/eclipse/jgit/lib/Repository;->exactRef(Ljava/lang/String;)Lorg/eclipse/jgit/lib/Ref;

    move-result-object v5

    if-eqz v5, :cond_4

    invoke-static {v0, v3, v6}, Ltt/xinjian/cn/GitWorkspace;->setUpstream(Lorg/eclipse/jgit/lib/Repository;Ljava/lang/String;Ljava/lang/String;)V

    .line 1015
    :cond_4
    if-eqz v7, :cond_5

    goto :goto_3

    :cond_5
    const-string v4, "checked"

    :goto_3
    invoke-virtual {v1, v2, v4}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const-string v2, "remoteCommit"

    invoke-virtual {v1, v2, p2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p2

    invoke-static {v0, p2}, Ltt/xinjian/cn/GitWorkspace;->writePush(Lorg/eclipse/jgit/lib/Repository;Lorg/json/JSONObject;)V

    .line 1016
    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->status(Lorg/eclipse/jgit/api/Git;)Lorg/json/JSONObject;

    move-result-object p1

    return-object p1

    .line 998
    :cond_6
    :goto_4
    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->status(Lorg/eclipse/jgit/api/Git;)Lorg/json/JSONObject;

    move-result-object p1

    return-object p1
.end method

.method private static writePush(Lorg/eclipse/jgit/lib/Repository;Lorg/json/JSONObject;)V
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 982
    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->pushRecord(Lorg/eclipse/jgit/lib/Repository;)Landroid/util/AtomicFile;

    move-result-object p0

    .line 983
    invoke-virtual {p1}, Lorg/json/JSONObject;->toString()Ljava/lang/String;

    move-result-object p1

    sget-object v0, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {p1, v0}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p1

    .line 984
    invoke-virtual {p0}, Landroid/util/AtomicFile;->startWrite()Ljava/io/FileOutputStream;

    move-result-object v0

    .line 986
    :try_start_0
    invoke-virtual {v0, p1}, Ljava/io/FileOutputStream;->write([B)V

    .line 987
    invoke-virtual {p0, v0}, Landroid/util/AtomicFile;->finishWrite(Ljava/io/FileOutputStream;)V
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_0

    .line 991
    nop

    .line 992
    invoke-virtual {p0}, Landroid/util/AtomicFile;->readFully()[B

    move-result-object p0

    invoke-static {p1, p0}, Ljava/util/Arrays;->equals([B[B)Z

    move-result p0

    if-eqz p0, :cond_0

    .line 993
    return-void

    .line 992
    :cond_0
    const-string p0, "\u65e0\u6cd5\u786e\u8ba4\u63a8\u9001\u8bb0\u5f55\u5df2\u5199\u5165\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0

    .line 988
    :catch_0
    move-exception p1

    .line 989
    invoke-virtual {p0, v0}, Landroid/util/AtomicFile;->failWrite(Ljava/io/FileOutputStream;)V

    .line 990
    throw p1
.end method


# virtual methods
.method declared-synchronized busy(Ljava/lang/String;)Z
    .locals 2

    monitor-enter p0

    .line 141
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

    .line 141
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

    .line 194
    :try_start_0
    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace;->jobs:Ljava/util/Map;

    invoke-interface {v0, p1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ltt/xinjian/cn/GitWorkspace$Job;

    .line 195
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

    .line 193
    :catchall_0
    move-exception p1

    :try_start_1
    monitor-exit p0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw p1
.end method

.method cancelDeviceFlow(Ljava/lang/String;)Z
    .locals 1

    .line 145
    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace;->github:Ltt/xinjian/cn/GitHubAccess;

    invoke-virtual {v0, p1}, Ltt/xinjian/cn/GitHubAccess;->cancel(Ljava/lang/String;)Z

    move-result p1

    return p1
.end method

.method exportHistory(Ljava/io/File;Ljava/io/File;J)Ljava/lang/String;
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 531
    new-instance v0, Lorg/eclipse/jgit/storage/file/FileRepositoryBuilder;

    invoke-direct {v0}, Lorg/eclipse/jgit/storage/file/FileRepositoryBuilder;-><init>()V

    invoke-virtual {v0, p1}, Lorg/eclipse/jgit/storage/file/FileRepositoryBuilder;->setWorkTree(Ljava/io/File;)Lorg/eclipse/jgit/lib/BaseRepositoryBuilder;

    move-result-object v0

    check-cast v0, Lorg/eclipse/jgit/storage/file/FileRepositoryBuilder;

    new-instance v1, Ljava/io/File;

    const-string v2, ".git"

    invoke-direct {v1, p1, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v0, v1}, Lorg/eclipse/jgit/storage/file/FileRepositoryBuilder;->setGitDir(Ljava/io/File;)Lorg/eclipse/jgit/lib/BaseRepositoryBuilder;

    move-result-object p1

    check-cast p1, Lorg/eclipse/jgit/storage/file/FileRepositoryBuilder;

    .line 532
    const/4 v0, 0x1

    invoke-virtual {p1, v0}, Lorg/eclipse/jgit/storage/file/FileRepositoryBuilder;->setMustExist(Z)Lorg/eclipse/jgit/lib/BaseRepositoryBuilder;

    move-result-object p1

    check-cast p1, Lorg/eclipse/jgit/storage/file/FileRepositoryBuilder;

    invoke-virtual {p1}, Lorg/eclipse/jgit/storage/file/FileRepositoryBuilder;->build()Lorg/eclipse/jgit/lib/Repository;

    move-result-object p1

    .line 533
    :try_start_0
    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->localBranch(Lorg/eclipse/jgit/lib/Repository;)Ljava/lang/String;

    move-result-object v0

    .line 534
    const-string v1, "HEAD"

    invoke-virtual {p1, v1}, Lorg/eclipse/jgit/lib/Repository;->resolve(Ljava/lang/String;)Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object v1

    if-eqz v1, :cond_2

    invoke-virtual {p1}, Lorg/eclipse/jgit/lib/Repository;->getRepositoryState()Lorg/eclipse/jgit/lib/RepositoryState;

    move-result-object v1

    sget-object v2, Lorg/eclipse/jgit/lib/RepositoryState;->SAFE:Lorg/eclipse/jgit/lib/RepositoryState;

    if-ne v1, v2, :cond_2

    .line 537
    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->historyRefs(Lorg/eclipse/jgit/lib/Repository;)Ljava/util/List;

    move-result-object v1

    .line 538
    invoke-static {p1, v1}, Ltt/xinjian/cn/GitWorkspace;->verifyHistory(Lorg/eclipse/jgit/lib/Repository;Ljava/util/List;)V

    .line 539
    new-instance v2, Lorg/eclipse/jgit/transport/BundleWriter;

    invoke-direct {v2, p1}, Lorg/eclipse/jgit/transport/BundleWriter;-><init>(Lorg/eclipse/jgit/lib/Repository;)V

    .line 540
    invoke-interface {v1}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v1

    :goto_0
    invoke-interface {v1}, Ljava/util/Iterator;->hasNext()Z

    move-result v3

    if-eqz v3, :cond_0

    invoke-interface {v1}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Lorg/eclipse/jgit/lib/Ref;

    invoke-virtual {v2, v3}, Lorg/eclipse/jgit/transport/BundleWriter;->include(Lorg/eclipse/jgit/lib/Ref;)V

    goto :goto_0

    .line 541
    :cond_0
    new-instance v1, Ljava/io/FileOutputStream;

    invoke-direct {v1, p2}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_6

    .line 542
    :try_start_1
    new-instance p2, Ltt/xinjian/cn/GitWorkspace$3;

    invoke-direct {p2, p0, v1, p3, p4}, Ltt/xinjian/cn/GitWorkspace$3;-><init>(Ltt/xinjian/cn/GitWorkspace;Ljava/io/OutputStream;J)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_4

    .line 553
    :try_start_2
    new-instance p3, Ljava/io/BufferedOutputStream;

    invoke-direct {p3, p2}, Ljava/io/BufferedOutputStream;-><init>(Ljava/io/OutputStream;)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    .line 554
    :try_start_3
    sget-object p4, Lorg/eclipse/jgit/lib/NullProgressMonitor;->INSTANCE:Lorg/eclipse/jgit/lib/NullProgressMonitor;

    invoke-virtual {v2, p4, p3}, Lorg/eclipse/jgit/transport/BundleWriter;->writeBundle(Lorg/eclipse/jgit/lib/ProgressMonitor;Ljava/io/OutputStream;)V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    .line 555
    :try_start_4
    invoke-virtual {p3}, Ljava/io/BufferedOutputStream;->close()V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_2

    :try_start_5
    invoke-virtual {p2}, Ljava/io/OutputStream;->close()V
    :try_end_5
    .catchall {:try_start_5 .. :try_end_5} :catchall_4

    :try_start_6
    invoke-virtual {v1}, Ljava/io/FileOutputStream;->close()V
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_6

    .line 556
    nop

    .line 557
    if-eqz p1, :cond_1

    invoke-virtual {p1}, Lorg/eclipse/jgit/lib/Repository;->close()V

    .line 556
    :cond_1
    return-object v0

    .line 541
    :catchall_0
    move-exception p4

    :try_start_7
    invoke-virtual {p3}, Ljava/io/BufferedOutputStream;->close()V
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_1

    goto :goto_1

    :catchall_1
    move-exception p3

    :try_start_8
    invoke-virtual {p4, p3}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_1
    throw p4
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_2

    :catchall_2
    move-exception p3

    :try_start_9
    invoke-virtual {p2}, Ljava/io/OutputStream;->close()V
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_3

    goto :goto_2

    :catchall_3
    move-exception p2

    :try_start_a
    invoke-virtual {p3, p2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_2
    throw p3
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_4

    :catchall_4
    move-exception p2

    :try_start_b
    invoke-virtual {v1}, Ljava/io/FileOutputStream;->close()V
    :try_end_b
    .catchall {:try_start_b .. :try_end_b} :catchall_5

    goto :goto_3

    :catchall_5
    move-exception p3

    :try_start_c
    invoke-virtual {p2, p3}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_3
    throw p2

    .line 535
    :cond_2
    const-string p2, "\u9879\u76ee\u9700\u8981\u6709\u5df2\u63d0\u4ea4\u7684\u672c\u5730\u5206\u652f\u5e76\u5b8c\u6210\u6b63\u5728\u8fdb\u884c\u7684 Git \u64cd\u4f5c\u3002"

    invoke-static {p2}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p2

    throw p2
    :try_end_c
    .catchall {:try_start_c .. :try_end_c} :catchall_6

    .line 531
    :catchall_6
    move-exception p2

    if-eqz p1, :cond_3

    :try_start_d
    invoke-virtual {p1}, Lorg/eclipse/jgit/lib/Repository;->close()V
    :try_end_d
    .catchall {:try_start_d .. :try_end_d} :catchall_7

    goto :goto_4

    :catchall_7
    move-exception p1

    invoke-virtual {p2, p1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_3
    :goto_4
    throw p2
.end method

.method synthetic lambda$start$2$tt-xinjian-cn-GitWorkspace(Ljava/util/Map$Entry;)Z
    .locals 2

    .line 158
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

    .line 168
    const/4 v0, 0x1

    :try_start_0
    iget-object v1, p0, Ltt/xinjian/cn/GitWorkspace;->privateRoot:Ljava/io/File;

    invoke-static {v1}, Ltt/xinjian/cn/GitWorkspace;->configure(Ljava/io/File;)V

    .line 169
    invoke-virtual {p1}, Ltt/xinjian/cn/GitWorkspace$Job;->check()V

    .line 170
    invoke-direct {p0, p1, p2}, Ltt/xinjian/cn/GitWorkspace;->run(Ltt/xinjian/cn/GitWorkspace$Job;Lorg/json/JSONObject;)Ljava/lang/Object;

    move-result-object p2

    iput-object p2, p1, Ltt/xinjian/cn/GitWorkspace$Job;->result:Ljava/lang/Object;
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_1
    .catch Ljava/lang/LinkageError; {:try_start_0 .. :try_end_0} :catch_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 174
    if-eqz p3, :cond_0

    goto :goto_1

    :catchall_0
    move-exception p2

    goto :goto_2

    .line 171
    :catch_0
    move-exception p2

    goto :goto_0

    :catch_1
    move-exception p2

    .line 172
    :goto_0
    :try_start_1
    invoke-static {p1, p2}, Ltt/xinjian/cn/GitWorkspace;->message(Ltt/xinjian/cn/GitWorkspace$Job;Ljava/lang/Throwable;)Ljava/lang/String;

    move-result-object p2

    iput-object p2, p1, Ltt/xinjian/cn/GitWorkspace$Job;->error:Ljava/lang/String;
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 174
    if-eqz p3, :cond_0

    :goto_1
    invoke-virtual {p4}, Ljava/io/File;->getParentFile()Ljava/io/File;

    move-result-object p2

    invoke-static {p2}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    .line 175
    :cond_0
    iput-boolean v0, p1, Ltt/xinjian/cn/GitWorkspace$Job;->done:Z

    .line 176
    nop

    .line 177
    return-void

    .line 174
    :goto_2
    if-eqz p3, :cond_1

    invoke-virtual {p4}, Ljava/io/File;->getParentFile()Ljava/io/File;

    move-result-object p3

    invoke-static {p3}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    .line 175
    :cond_1
    iput-boolean v0, p1, Ltt/xinjian/cn/GitWorkspace$Job;->done:Z

    .line 176
    throw p2
.end method

.method declared-synchronized locksProject(Ljava/lang/String;)Z
    .locals 2

    monitor-enter p0

    .line 151
    :try_start_0
    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace;->jobs:Ljava/util/Map;

    invoke-interface {v0}, Ljava/util/Map;->values()Ljava/util/Collection;

    move-result-object v0

    invoke-interface {v0}, Ljava/util/Collection;->stream()Ljava/util/stream/Stream;

    move-result-object v0

    new-instance v1, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda8;

    invoke-direct {v1, p1}, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda8;-><init>(Ljava/lang/String;)V

    invoke-interface {v0, v1}, Ljava/util/stream/Stream;->anyMatch(Ljava/util/function/Predicate;)Z

    move-result p1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    monitor-exit p0

    return p1

    .line 151
    :catchall_0
    move-exception p1

    :try_start_1
    monitor-exit p0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw p1
.end method

.method openGithub(Ljava/lang/String;)Z
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 148
    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace;->github:Ltt/xinjian/cn/GitHubAccess;

    invoke-virtual {v0, p1}, Ltt/xinjian/cn/GitHubAccess;->open(Ljava/lang/String;)Z

    move-result p1

    return p1
.end method

.method declared-synchronized poll(Ljava/lang/String;)Lorg/json/JSONObject;
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    monitor-enter p0

    .line 182
    :try_start_0
    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace;->jobs:Ljava/util/Map;

    invoke-interface {v0, p1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ltt/xinjian/cn/GitWorkspace$Job;

    .line 183
    if-eqz v0, :cond_2

    .line 184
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

    .line 185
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

    .line 186
    iget-boolean v2, v0, Ltt/xinjian/cn/GitWorkspace$Job;->done:Z

    if-eqz v2, :cond_1

    .line 187
    const-string v2, "result"

    iget-object v3, v0, Ltt/xinjian/cn/GitWorkspace$Job;->result:Ljava/lang/Object;

    invoke-virtual {v1, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v2

    const-string v3, "error"

    iget-object v0, v0, Ltt/xinjian/cn/GitWorkspace$Job;->error:Ljava/lang/String;

    invoke-virtual {v2, v3, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 188
    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace;->jobs:Ljava/util/Map;

    invoke-interface {v0, p1}, Ljava/util/Map;->remove(Ljava/lang/Object;)Ljava/lang/Object;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 190
    :cond_1
    monitor-exit p0

    return-object v1

    .line 183
    :cond_2
    :try_start_1
    const-string p1, "Git \u4efb\u52a1\u5df2\u5931\u6548\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1

    .line 181
    :catchall_0
    move-exception p1

    monitor-exit p0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw p1
.end method

.method restoreHistory(Ljava/io/File;Ljava/io/File;Ljava/lang/String;)V
    .locals 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 561
    invoke-static {p3}, Ltt/xinjian/cn/GitWorkspace;->branch(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p3

    .line 562
    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace;->privateRoot:Ljava/io/File;

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->configure(Ljava/io/File;)V

    .line 563
    invoke-static {}, Lorg/eclipse/jgit/api/Git;->init()Lorg/eclipse/jgit/api/InitCommand;

    move-result-object v0

    invoke-virtual {v0, p1}, Lorg/eclipse/jgit/api/InitCommand;->setDirectory(Ljava/io/File;)Lorg/eclipse/jgit/api/InitCommand;

    move-result-object p1

    invoke-virtual {p1, p3}, Lorg/eclipse/jgit/api/InitCommand;->setInitialBranch(Ljava/lang/String;)Lorg/eclipse/jgit/api/InitCommand;

    move-result-object p1

    invoke-virtual {p1}, Lorg/eclipse/jgit/api/InitCommand;->call()Lorg/eclipse/jgit/api/Git;

    move-result-object p1

    .line 564
    :try_start_0
    invoke-virtual {p1}, Lorg/eclipse/jgit/api/Git;->getRepository()Lorg/eclipse/jgit/lib/Repository;

    move-result-object v0

    .line 565
    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->configureRepository(Lorg/eclipse/jgit/lib/Repository;)V

    .line 566
    invoke-virtual {p1}, Lorg/eclipse/jgit/api/Git;->fetch()Lorg/eclipse/jgit/api/FetchCommand;

    move-result-object v1

    invoke-virtual {p2}, Ljava/io/File;->toURI()Ljava/net/URI;

    move-result-object p2

    invoke-virtual {p2}, Ljava/net/URI;->toASCIIString()Ljava/lang/String;

    move-result-object p2

    invoke-virtual {v1, p2}, Lorg/eclipse/jgit/api/FetchCommand;->setRemote(Ljava/lang/String;)Lorg/eclipse/jgit/api/FetchCommand;

    move-result-object p2

    const/4 v1, 0x1

    invoke-virtual {p2, v1}, Lorg/eclipse/jgit/api/FetchCommand;->setCheckFetchedObjects(Z)Lorg/eclipse/jgit/api/FetchCommand;

    move-result-object p2

    const/4 v2, 0x2

    new-array v2, v2, [Lorg/eclipse/jgit/transport/RefSpec;

    new-instance v3, Lorg/eclipse/jgit/transport/RefSpec;

    const-string v4, "refs/heads/*:refs/heads/*"

    invoke-direct {v3, v4}, Lorg/eclipse/jgit/transport/RefSpec;-><init>(Ljava/lang/String;)V

    const/4 v4, 0x0

    aput-object v3, v2, v4

    new-instance v3, Lorg/eclipse/jgit/transport/RefSpec;

    const-string v4, "refs/tags/*:refs/tags/*"

    invoke-direct {v3, v4}, Lorg/eclipse/jgit/transport/RefSpec;-><init>(Ljava/lang/String;)V

    aput-object v3, v2, v1

    .line 567
    invoke-virtual {p2, v2}, Lorg/eclipse/jgit/api/FetchCommand;->setRefSpecs([Lorg/eclipse/jgit/transport/RefSpec;)Lorg/eclipse/jgit/api/FetchCommand;

    move-result-object p2

    new-instance v1, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda7;

    invoke-direct {v1}, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda7;-><init>()V

    .line 568
    invoke-virtual {p2, v1}, Lorg/eclipse/jgit/api/FetchCommand;->setTransportConfigCallback(Lorg/eclipse/jgit/api/TransportConfigCallback;)Lorg/eclipse/jgit/api/GitCommand;

    move-result-object p2

    check-cast p2, Lorg/eclipse/jgit/api/FetchCommand;

    .line 571
    invoke-virtual {p2}, Lorg/eclipse/jgit/api/FetchCommand;->call()Lorg/eclipse/jgit/transport/FetchResult;

    .line 572
    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "refs/heads/"

    invoke-virtual {p2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-virtual {v0, p2}, Lorg/eclipse/jgit/lib/Repository;->resolve(Ljava/lang/String;)Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object p2

    if-eqz p2, :cond_1

    .line 573
    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->historyRefs(Lorg/eclipse/jgit/lib/Repository;)Ljava/util/List;

    move-result-object p2

    invoke-static {v0, p2}, Ltt/xinjian/cn/GitWorkspace;->verifyHistory(Lorg/eclipse/jgit/lib/Repository;Ljava/util/List;)V

    .line 574
    invoke-virtual {p1}, Lorg/eclipse/jgit/api/Git;->reset()Lorg/eclipse/jgit/api/ResetCommand;

    move-result-object p2

    sget-object p3, Lorg/eclipse/jgit/api/ResetCommand$ResetType;->MIXED:Lorg/eclipse/jgit/api/ResetCommand$ResetType;

    invoke-virtual {p2, p3}, Lorg/eclipse/jgit/api/ResetCommand;->setMode(Lorg/eclipse/jgit/api/ResetCommand$ResetType;)Lorg/eclipse/jgit/api/ResetCommand;

    move-result-object p2

    const-string p3, "HEAD"

    invoke-virtual {p2, p3}, Lorg/eclipse/jgit/api/ResetCommand;->setRef(Ljava/lang/String;)Lorg/eclipse/jgit/api/ResetCommand;

    move-result-object p2

    invoke-virtual {p2}, Lorg/eclipse/jgit/api/ResetCommand;->call()Lorg/eclipse/jgit/lib/Ref;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 575
    if-eqz p1, :cond_0

    invoke-virtual {p1}, Lorg/eclipse/jgit/api/Git;->close()V

    .line 576
    :cond_0
    return-void

    .line 572
    :cond_1
    :try_start_1
    const-string p2, "\u5907\u4efd\u4e2d\u7684\u5f53\u524d\u5206\u652f\u4e0d\u5b58\u5728\u3002"

    invoke-static {p2}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p2

    throw p2
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 563
    :catchall_0
    move-exception p2

    if-eqz p1, :cond_2

    :try_start_2
    invoke-virtual {p1}, Lorg/eclipse/jgit/api/Git;->close()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_1

    goto :goto_0

    :catchall_1
    move-exception p1

    invoke-virtual {p2, p1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_2
    :goto_0
    throw p2
.end method

.method declared-synchronized start(Ljava/lang/String;Ljava/lang/String;Lorg/json/JSONObject;)Ljava/lang/String;
    .locals 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    monitor-enter p0

    .line 156
    :try_start_0
    invoke-static {}, Ltt/xinjian/cn/GitWorkspace;->available()Z

    move-result v0

    if-eqz v0, :cond_6

    .line 157
    invoke-virtual {p0, p2}, Ltt/xinjian/cn/GitWorkspace;->busy(Ljava/lang/String;)Z

    move-result v0

    if-nez v0, :cond_5

    .line 158
    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace;->jobs:Ljava/util/Map;

    invoke-interface {v0}, Ljava/util/Map;->entrySet()Ljava/util/Set;

    move-result-object v0

    new-instance v1, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda2;

    invoke-direct {v1, p0}, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda2;-><init>(Ltt/xinjian/cn/GitWorkspace;)V

    invoke-interface {v0, v1}, Ljava/util/Set;->removeIf(Ljava/util/function/Predicate;)Z

    .line 159
    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace;->jobs:Ljava/util/Map;

    invoke-interface {v0}, Ljava/util/Map;->size()I

    move-result v0

    const/16 v1, 0x20

    if-ge v0, v1, :cond_4

    .line 160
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

    .line 161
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

    .line 162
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

    .line 163
    :goto_3
    invoke-static {}, Ljava/util/UUID;->randomUUID()Ljava/util/UUID;

    move-result-object v0

    invoke-virtual {v0}, Ljava/util/UUID;->toString()Ljava/lang/String;

    move-result-object v0

    .line 164
    new-instance v3, Ltt/xinjian/cn/GitWorkspace$Job;

    invoke-direct {v3, p1, p2, v6}, Ltt/xinjian/cn/GitWorkspace$Job;-><init>(Ljava/lang/String;Ljava/lang/String;Ljava/io/File;)V

    .line 165
    iget-object p1, p0, Ltt/xinjian/cn/GitWorkspace;->jobs:Ljava/util/Map;

    invoke-interface {p1, v0, v3}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 166
    sget-object p1, Ltt/xinjian/cn/GitWorkspace;->WORK:Ljava/util/concurrent/ExecutorService;

    new-instance p2, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda3;

    move-object v1, p2

    move-object v2, p0

    move-object v4, p3

    invoke-direct/range {v1 .. v6}, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda3;-><init>(Ltt/xinjian/cn/GitWorkspace;Ltt/xinjian/cn/GitWorkspace$Job;Lorg/json/JSONObject;ZLjava/io/File;)V

    invoke-interface {p1, p2}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 178
    monitor-exit p0

    return-object v0

    .line 159
    :cond_4
    :try_start_1
    const-string p1, "Git \u961f\u5217\u5df2\u6ee1\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1

    .line 157
    :cond_5
    const-string p1, "\u5de5\u7a0b\u5df2\u6709 Git \u64cd\u4f5c\u6b63\u5728\u6267\u884c\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1

    .line 156
    :cond_6
    const-string p1, "\u5de5\u7a0b Git \u9700\u8981 Android 11 \u6216\u66f4\u65b0\u7248\u672c\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1

    .line 155
    :catchall_0
    move-exception p1

    monitor-exit p0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw p1
.end method
