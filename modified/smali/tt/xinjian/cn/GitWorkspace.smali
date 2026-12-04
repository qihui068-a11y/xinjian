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

    .line 52
    invoke-static {}, Ljava/util/concurrent/Executors;->newSingleThreadExecutor()Ljava/util/concurrent/ExecutorService;

    move-result-object v0

    sput-object v0, Ltt/xinjian/cn/GitWorkspace;->WORK:Ljava/util/concurrent/ExecutorService;

    return-void
.end method

.method constructor <init>(Ltt/xinjian/cn/ProjectFiles;Landroid/app/Activity;)V
    .locals 1

    .line 59
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 57
    new-instance v0, Ljava/util/LinkedHashMap;

    invoke-direct {v0}, Ljava/util/LinkedHashMap;-><init>()V

    iput-object v0, p0, Ltt/xinjian/cn/GitWorkspace;->jobs:Ljava/util/Map;

    .line 60
    iput-object p1, p0, Ltt/xinjian/cn/GitWorkspace;->projects:Ltt/xinjian/cn/ProjectFiles;

    .line 61
    invoke-virtual {p2}, Landroid/app/Activity;->getFilesDir()Ljava/io/File;

    move-result-object p1

    iput-object p1, p0, Ltt/xinjian/cn/GitWorkspace;->privateRoot:Ljava/io/File;

    .line 62
    new-instance p1, Ltt/xinjian/cn/GitHubAccess;

    invoke-direct {p1, p2}, Ltt/xinjian/cn/GitHubAccess;-><init>(Landroid/app/Activity;)V

    iput-object p1, p0, Ltt/xinjian/cn/GitWorkspace;->github:Ltt/xinjian/cn/GitHubAccess;

    .line 63
    return-void
.end method

.method static synthetic access$000(Ljava/lang/String;)Ljava/io/IOException;
    .locals 0

    .line 46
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

    .line 874
    const-string v0, "refs/heads/"

    invoke-virtual {p1, v0}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v0

    if-nez v0, :cond_0

    const-string v0, "refs/remotes/"

    invoke-virtual {p1, v0}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_1

    .line 875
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

    .line 874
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

    .line 577
    new-instance v0, Lorg/json/JSONArray;

    new-instance v1, Ljava/util/TreeSet;

    invoke-direct {v1, p0}, Ljava/util/TreeSet;-><init>(Ljava/util/Collection;)V

    invoke-direct {v0, v1}, Lorg/json/JSONArray;-><init>(Ljava/util/Collection;)V

    return-object v0
.end method

.method static available()Z
    .locals 2

    .line 65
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

    .line 441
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

    .line 444
    return-object p0

    .line 442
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

    .line 658
    new-instance v0, Lorg/json/JSONArray;

    invoke-direct {v0}, Lorg/json/JSONArray;-><init>()V

    .line 659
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

    .line 660
    invoke-interface {v2}, Lorg/eclipse/jgit/lib/Ref;->isSymbolic()Z

    move-result v4

    if-eqz v4, :cond_0

    goto :goto_0

    .line 661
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

    .line 662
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

    .line 661
    invoke-virtual {v0, v2}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;

    .line 663
    goto :goto_0

    .line 664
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

    .line 868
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

    .line 871
    return-void

    .line 869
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

    .line 339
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

    .line 340
    :goto_0
    invoke-static {}, Lorg/eclipse/jgit/api/Git;->cloneRepository()Lorg/eclipse/jgit/api/CloneCommand;

    move-result-object v2

    invoke-virtual {v2, v1}, Lorg/eclipse/jgit/api/CloneCommand;->setURI(Ljava/lang/String;)Lorg/eclipse/jgit/api/CloneCommand;

    move-result-object v2

    iget-object v3, p1, Ltt/xinjian/cn/GitWorkspace$Job;->files:Ljava/io/File;

    invoke-virtual {v2, v3}, Lorg/eclipse/jgit/api/CloneCommand;->setDirectory(Ljava/io/File;)Lorg/eclipse/jgit/api/CloneCommand;

    move-result-object v2

    .line 341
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

    .line 342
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

    .line 346
    const-string v5, "branch"

    invoke-virtual {p2, v5}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v6}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v6

    .line 347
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

    .line 348
    :cond_2
    if-nez p3, :cond_3

    const-string v6, "shallow"

    invoke-virtual {p2, v6}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result v6

    if-eqz v6, :cond_3

    invoke-virtual {v2, v3}, Lorg/eclipse/jgit/api/CloneCommand;->setDepth(I)Lorg/eclipse/jgit/api/CloneCommand;

    .line 349
    :cond_3
    if-nez p3, :cond_4

    const-string v6, "authenticated"

    invoke-virtual {p2, v6}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result v6

    if-eqz v6, :cond_4

    const/4 v4, 0x1

    .line 350
    :cond_4
    if-eqz v4, :cond_5

    invoke-direct {p0, v1, v3}, Ltt/xinjian/cn/GitWorkspace;->credentials(Ljava/lang/String;Z)Lorg/eclipse/jgit/transport/CredentialsProvider;

    move-result-object v1

    invoke-virtual {v2, v1}, Lorg/eclipse/jgit/api/CloneCommand;->setCredentialsProvider(Lorg/eclipse/jgit/transport/CredentialsProvider;)Lorg/eclipse/jgit/api/GitCommand;

    .line 351
    :cond_5
    invoke-virtual {v2}, Lorg/eclipse/jgit/api/CloneCommand;->call()Lorg/eclipse/jgit/api/Git;

    move-result-object v1

    .line 352
    :try_start_0
    invoke-virtual {v1}, Lorg/eclipse/jgit/api/Git;->getRepository()Lorg/eclipse/jgit/lib/Repository;

    move-result-object v2

    .line 353
    invoke-static {v2}, Ltt/xinjian/cn/GitWorkspace;->configureRepository(Lorg/eclipse/jgit/lib/Repository;)V

    .line 354
    if-nez p3, :cond_6

    .line 355
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object v6

    const-string v7, "xinjian"

    const-string v8, "githubAuth"

    const/4 v9, 0x0

    invoke-virtual {v6, v7, v9, v8, v4}, Lorg/eclipse/jgit/lib/StoredConfig;->setBoolean(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Z)V

    .line 356
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object v4

    invoke-virtual {v4}, Lorg/eclipse/jgit/lib/StoredConfig;->save()V

    .line 358
    :cond_6
    if-eqz p3, :cond_8

    .line 359
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object p3

    .line 360
    const-string v4, "origin"

    invoke-virtual {p3, v0, v4}, Lorg/eclipse/jgit/lib/StoredConfig;->unsetSection(Ljava/lang/String;Ljava/lang/String;)V

    .line 361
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

    .line 362
    invoke-virtual {p3, v5, v6, v0}, Lorg/eclipse/jgit/lib/StoredConfig;->unset(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 363
    const-string v7, "merge"

    invoke-virtual {p3, v5, v6, v7}, Lorg/eclipse/jgit/lib/StoredConfig;->unset(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 364
    goto :goto_2

    .line 365
    :cond_7
    invoke-virtual {p3}, Lorg/eclipse/jgit/lib/StoredConfig;->save()V

    .line 367
    :cond_8
    const-string p3, "HEAD^{tree}"

    invoke-virtual {v2, p3}, Lorg/eclipse/jgit/lib/Repository;->resolve(Ljava/lang/String;)Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object p3

    .line 368
    if-eqz p3, :cond_9

    .line 369
    invoke-static {v2, p3}, Ltt/xinjian/cn/GitWorkspace;->validateTree(Lorg/eclipse/jgit/lib/Repository;Lorg/eclipse/jgit/lib/ObjectId;)V

    .line 370
    invoke-virtual {p1}, Ltt/xinjian/cn/GitWorkspace$Job;->check()V

    .line 371
    new-instance v0, Lorg/eclipse/jgit/dircache/DirCacheCheckout;

    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/Repository;->lockDirCache()Lorg/eclipse/jgit/dircache/DirCache;

    move-result-object v4

    invoke-direct {v0, v2, v4, p3}, Lorg/eclipse/jgit/dircache/DirCacheCheckout;-><init>(Lorg/eclipse/jgit/lib/Repository;Lorg/eclipse/jgit/dircache/DirCache;Lorg/eclipse/jgit/lib/ObjectId;)V

    .line 372
    invoke-virtual {v0, v3}, Lorg/eclipse/jgit/dircache/DirCacheCheckout;->setFailOnConflict(Z)V

    .line 373
    invoke-virtual {v0}, Lorg/eclipse/jgit/dircache/DirCacheCheckout;->checkout()Z
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 375
    :cond_9
    if-eqz v1, :cond_a

    invoke-virtual {v1}, Lorg/eclipse/jgit/api/Git;->close()V

    .line 376
    :cond_a
    invoke-virtual {p1}, Ltt/xinjian/cn/GitWorkspace$Job;->seal()V

    .line 377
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

    .line 351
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

    .line 675
    invoke-static {p1}, Lorg/eclipse/jgit/lib/ObjectId;->isId(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_0

    .line 676
    invoke-static {p1}, Lorg/eclipse/jgit/lib/ObjectId;->fromString(Ljava/lang/String;)Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object p1

    invoke-virtual {p0, p1}, Lorg/eclipse/jgit/revwalk/RevWalk;->parseCommit(Lorg/eclipse/jgit/lib/AnyObjectId;)Lorg/eclipse/jgit/revwalk/RevCommit;

    move-result-object p0

    return-object p0

    .line 675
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

    .line 68
    :try_start_0
    sget-boolean v1, Ltt/xinjian/cn/GitWorkspace;->configured:Z
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-eqz v1, :cond_0

    monitor-exit v0

    return-void

    .line 69
    :cond_0
    :try_start_1
    new-instance v1, Ltt/xinjian/cn/GitWorkspace$1;

    invoke-static {}, Lorg/eclipse/jgit/util/SystemReader;->getInstance()Lorg/eclipse/jgit/util/SystemReader;

    move-result-object v2

    invoke-direct {v1, v2, p0}, Ltt/xinjian/cn/GitWorkspace$1;-><init>(Lorg/eclipse/jgit/util/SystemReader;Ljava/io/File;)V

    invoke-static {v1}, Lorg/eclipse/jgit/util/SystemReader;->setInstance(Lorg/eclipse/jgit/util/SystemReader;)V

    .line 83
    const/4 p0, 0x1

    sput-boolean p0, Ltt/xinjian/cn/GitWorkspace;->configured:Z
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 84
    monitor-exit v0

    return-void

    .line 67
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

    .line 381
    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object p0

    .line 382
    const-string v0, "hooksPath"

    const-string v1, "/dev/null"

    const-string v2, "core"

    const/4 v3, 0x0

    invoke-virtual {p0, v2, v3, v0, v1}, Lorg/eclipse/jgit/lib/StoredConfig;->setString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 383
    const-string v0, "symlinks"

    const/4 v1, 0x0

    invoke-virtual {p0, v2, v3, v0, v1}, Lorg/eclipse/jgit/lib/StoredConfig;->setBoolean(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Z)V

    .line 384
    const-string v0, "filemode"

    invoke-virtual {p0, v2, v3, v0, v1}, Lorg/eclipse/jgit/lib/StoredConfig;->setBoolean(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Z)V

    .line 385
    const-string v0, "gc"

    const-string v2, "auto"

    invoke-virtual {p0, v0, v3, v2, v1}, Lorg/eclipse/jgit/lib/StoredConfig;->setInt(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;I)V

    .line 386
    const-string v0, "followRedirects"

    const-string v1, "false"

    const-string v2, "http"

    invoke-virtual {p0, v2, v3, v0, v1}, Lorg/eclipse/jgit/lib/StoredConfig;->setString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 387
    const-string v0, "sslVerify"

    const/4 v1, 0x1

    invoke-virtual {p0, v2, v3, v0, v1}, Lorg/eclipse/jgit/lib/StoredConfig;->setBoolean(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Z)V

    .line 388
    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/StoredConfig;->save()V

    .line 389
    return-void
.end method

.method private static conflict(Lorg/eclipse/jgit/lib/Repository;Ljava/lang/String;)Lorg/json/JSONObject;
    .locals 8
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 744
    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/Repository;->readDirCache()Lorg/eclipse/jgit/dircache/DirCache;

    move-result-object v0

    .line 745
    new-instance v1, Lorg/json/JSONObject;

    invoke-direct {v1}, Lorg/json/JSONObject;-><init>()V

    .line 746
    const/4 v2, 0x0

    const/4 v3, 0x0

    :goto_0
    invoke-virtual {v0}, Lorg/eclipse/jgit/dircache/DirCache;->getEntryCount()I

    move-result v4

    if-ge v3, v4, :cond_3

    .line 747
    invoke-virtual {v0, v3}, Lorg/eclipse/jgit/dircache/DirCache;->getEntry(I)Lorg/eclipse/jgit/dircache/DirCacheEntry;

    move-result-object v4

    .line 748
    invoke-virtual {v4}, Lorg/eclipse/jgit/dircache/DirCacheEntry;->getPathString()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {p1, v5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5

    if-eqz v5, :cond_2

    invoke-virtual {v4}, Lorg/eclipse/jgit/dircache/DirCacheEntry;->getStage()I

    move-result v5

    if-nez v5, :cond_0

    goto :goto_1

    .line 749
    :cond_0
    invoke-virtual {v4}, Lorg/eclipse/jgit/dircache/DirCacheEntry;->getObjectId()Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object v5

    invoke-virtual {p0, v5}, Lorg/eclipse/jgit/lib/Repository;->open(Lorg/eclipse/jgit/lib/AnyObjectId;)Lorg/eclipse/jgit/lib/ObjectLoader;

    move-result-object v5

    const/high16 v6, 0x40000

    invoke-virtual {v5, v6}, Lorg/eclipse/jgit/lib/ObjectLoader;->getBytes(I)[B

    move-result-object v5

    .line 750
    new-instance v6, Ljava/lang/String;

    sget-object v7, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-direct {v6, v5, v7}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V

    .line 751
    invoke-virtual {v6, v2}, Ljava/lang/String;->indexOf(I)I

    move-result v5

    if-gez v5, :cond_1

    .line 752
    invoke-virtual {v4}, Lorg/eclipse/jgit/dircache/DirCacheEntry;->getStage()I

    move-result v4

    invoke-static {v4}, Ljava/lang/String;->valueOf(I)Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v1, v4, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    goto :goto_1

    .line 751
    :cond_1
    const-string p0, "\u4e8c\u8fdb\u5236\u51b2\u7a81\u53ef\u5728\u9009\u62e9\u89e3\u51b3\u65b9\u5f0f\u65f6\u5904\u7406\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0

    .line 746
    :cond_2
    :goto_1
    add-int/lit8 v3, v3, 0x1

    goto :goto_0

    .line 754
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

    .line 334
    invoke-virtual {p0}, Ljava/io/File;->createNewFile()Z

    move-result v0

    if-nez v0, :cond_0

    return-void

    .line 335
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

    .line 336
    return-void

    .line 335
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

    .line 416
    new-instance v0, Ljava/net/URI;

    invoke-direct {v0, p1}, Ljava/net/URI;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0}, Ljava/net/URI;->getHost()Ljava/lang/String;

    move-result-object p1

    const-string v0, "github.com"

    invoke-virtual {v0, p1}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result p1

    const/4 v0, 0x0

    if-nez p1, :cond_1

    .line 417
    if-nez p2, :cond_0

    .line 418
    return-object v0

    .line 417
    :cond_0
    const-string p1, "GitHub \u767b\u5f55\u53ea\u80fd\u7528\u4e8e github.com \u7684\u4ed3\u5e93\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1

    .line 420
    :cond_1
    iget-object p1, p0, Ltt/xinjian/cn/GitWorkspace;->github:Ltt/xinjian/cn/GitHubAccess;

    invoke-virtual {p1}, Ltt/xinjian/cn/GitHubAccess;->token()Ljava/lang/String;

    move-result-object p1

    .line 421
    if-eqz p2, :cond_3

    if-eqz p1, :cond_2

    goto :goto_0

    :cond_2
    const-string p1, "\u8bf7\u5148\u901a\u8fc7\u5de5\u7a0b\u7ba1\u7406\u4e2d\u7684 GitHub \u9762\u677f\u767b\u5f55\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1

    .line 422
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

    .line 680
    const-string v0, "path"

    const-string v1, "commit"

    const-string v2, "mode"

    const-string v3, "work"

    invoke-virtual {p1, v2, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    .line 681
    new-instance v4, Lorg/eclipse/jgit/revwalk/RevWalk;

    invoke-direct {v4, p0}, Lorg/eclipse/jgit/revwalk/RevWalk;-><init>(Lorg/eclipse/jgit/lib/Repository;)V

    .line 683
    :try_start_0
    new-instance v5, Lorg/json/JSONObject;

    invoke-direct {v5}, Lorg/json/JSONObject;-><init>()V

    .line 684
    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v6

    const/4 v7, 0x0

    if-eqz v6, :cond_3

    .line 685
    invoke-virtual {p1, v1}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-static {v4, v1}, Ltt/xinjian/cn/GitWorkspace;->commit(Lorg/eclipse/jgit/revwalk/RevWalk;Ljava/lang/String;)Lorg/eclipse/jgit/revwalk/RevCommit;

    move-result-object v1

    .line 686
    const-string v2, "base"

    invoke-virtual {p1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    .line 687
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

    .line 688
    :cond_1
    invoke-static {v4, v2}, Ltt/xinjian/cn/GitWorkspace;->commit(Lorg/eclipse/jgit/revwalk/RevWalk;Ljava/lang/String;)Lorg/eclipse/jgit/revwalk/RevCommit;

    move-result-object v2

    .line 689
    :goto_0
    if-nez v2, :cond_2

    goto :goto_1

    :cond_2
    invoke-virtual {v2}, Lorg/eclipse/jgit/revwalk/RevCommit;->getTree()Lorg/eclipse/jgit/revwalk/RevTree;

    move-result-object v6

    :goto_1
    invoke-static {p0, v6}, Ltt/xinjian/cn/GitWorkspace;->tree(Lorg/eclipse/jgit/lib/Repository;Lorg/eclipse/jgit/lib/ObjectId;)Lorg/eclipse/jgit/treewalk/AbstractTreeIterator;

    move-result-object v2

    .line 690
    invoke-virtual {v1}, Lorg/eclipse/jgit/revwalk/RevCommit;->getTree()Lorg/eclipse/jgit/revwalk/RevTree;

    move-result-object v3

    invoke-static {p0, v3}, Ltt/xinjian/cn/GitWorkspace;->tree(Lorg/eclipse/jgit/lib/Repository;Lorg/eclipse/jgit/lib/ObjectId;)Lorg/eclipse/jgit/treewalk/AbstractTreeIterator;

    move-result-object v3

    .line 691
    const-string v6, "message"

    invoke-virtual {v1}, Lorg/eclipse/jgit/revwalk/RevCommit;->getFullMessage()Ljava/lang/String;

    move-result-object v1

    const/16 v8, 0x1000

    invoke-static {v1, v8}, Ltt/xinjian/cn/GitWorkspace;->shortText(Ljava/lang/String;I)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v5, v6, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 692
    goto :goto_4

    :cond_3
    const-string v1, "index"

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    const-string v6, "HEAD^{tree}"

    if-eqz v1, :cond_4

    .line 693
    :try_start_1
    invoke-virtual {p0, v6}, Lorg/eclipse/jgit/lib/Repository;->resolve(Ljava/lang/String;)Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object v1

    invoke-static {p0, v1}, Ltt/xinjian/cn/GitWorkspace;->tree(Lorg/eclipse/jgit/lib/Repository;Lorg/eclipse/jgit/lib/ObjectId;)Lorg/eclipse/jgit/treewalk/AbstractTreeIterator;

    move-result-object v2

    .line 694
    new-instance v3, Lorg/eclipse/jgit/dircache/DirCacheIterator;

    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/Repository;->readDirCache()Lorg/eclipse/jgit/dircache/DirCache;

    move-result-object v1

    invoke-direct {v3, v1}, Lorg/eclipse/jgit/dircache/DirCacheIterator;-><init>(Lorg/eclipse/jgit/dircache/DirCache;)V

    goto :goto_4

    .line 695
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

    .line 699
    :cond_5
    const-string p0, "\u672a\u77e5\u5dee\u5f02\u6765\u6e90\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0

    .line 696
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

    .line 697
    :cond_7
    new-instance v1, Lorg/eclipse/jgit/dircache/DirCacheIterator;

    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/Repository;->readDirCache()Lorg/eclipse/jgit/dircache/DirCache;

    move-result-object v2

    invoke-direct {v1, v2}, Lorg/eclipse/jgit/dircache/DirCacheIterator;-><init>(Lorg/eclipse/jgit/dircache/DirCache;)V

    move-object v2, v1

    .line 698
    :goto_3
    new-instance v3, Lorg/eclipse/jgit/treewalk/FileTreeIterator;

    invoke-direct {v3, p0}, Lorg/eclipse/jgit/treewalk/FileTreeIterator;-><init>(Lorg/eclipse/jgit/lib/Repository;)V

    .line 701
    :goto_4
    new-instance v1, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v1}, Ljava/io/ByteArrayOutputStream;-><init>()V

    .line 702
    new-instance v6, Lorg/eclipse/jgit/diff/DiffFormatter;

    invoke-direct {v6, v1}, Lorg/eclipse/jgit/diff/DiffFormatter;-><init>(Ljava/io/OutputStream;)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    .line 703
    :try_start_3
    invoke-virtual {v6, p0}, Lorg/eclipse/jgit/diff/DiffFormatter;->setRepository(Lorg/eclipse/jgit/lib/Repository;)V

    .line 704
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

    .line 705
    const/high16 p0, 0x80000

    invoke-virtual {v6, p0}, Lorg/eclipse/jgit/diff/DiffFormatter;->setBinaryFileThreshold(I)V

    .line 706
    invoke-virtual {p1, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    .line 707
    invoke-virtual {p0}, Ljava/lang/String;->isEmpty()Z

    move-result p1

    if-nez p1, :cond_9

    .line 708
    invoke-static {p0}, Ltt/xinjian/cn/ProjectFiles;->validatePath(Ljava/lang/String;)V

    .line 709
    invoke-static {p0}, Lorg/eclipse/jgit/treewalk/filter/PathFilter;->create(Ljava/lang/String;)Lorg/eclipse/jgit/treewalk/filter/PathFilter;

    move-result-object p1

    invoke-virtual {v6, p1}, Lorg/eclipse/jgit/diff/DiffFormatter;->setPathFilter(Lorg/eclipse/jgit/treewalk/filter/TreeFilter;)V

    .line 711
    :cond_9
    invoke-virtual {v6, v2, v3}, Lorg/eclipse/jgit/diff/DiffFormatter;->scan(Lorg/eclipse/jgit/treewalk/AbstractTreeIterator;Lorg/eclipse/jgit/treewalk/AbstractTreeIterator;)Ljava/util/List;

    move-result-object p1

    .line 712
    new-instance v2, Lorg/json/JSONArray;

    invoke-direct {v2}, Lorg/json/JSONArray;-><init>()V

    .line 713
    invoke-interface {p1}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v3

    :goto_6
    invoke-interface {v3}, Ljava/util/Iterator;->hasNext()Z

    move-result v8

    if-eqz v8, :cond_b

    invoke-interface {v3}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v8

    check-cast v8, Lorg/eclipse/jgit/diff/DiffEntry;

    .line 714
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

    .line 715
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

    .line 716
    goto :goto_6

    .line 717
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

    .line 718
    invoke-virtual {v1}, Ljava/io/ByteArrayOutputStream;->size()I

    move-result v3

    if-le v3, v0, :cond_c

    goto :goto_9

    .line 719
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

    .line 720
    :cond_d
    goto :goto_8

    .line 721
    :cond_e
    :goto_9
    const-string p0, "files"

    invoke-virtual {v5, p0, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p0

    const-string p1, "patch"

    const-string v2, "UTF-8"

    .line 722
    invoke-virtual {v1, v2}, Ljava/io/ByteArrayOutputStream;->toString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    invoke-static {v2, v0}, Ltt/xinjian/cn/GitWorkspace;->shortText(Ljava/lang/String;I)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {p0, p1, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p0

    const-string p1, "truncated"

    .line 723
    invoke-virtual {v1}, Ljava/io/ByteArrayOutputStream;->size()I

    move-result v1

    if-le v1, v0, :cond_f

    const/4 v7, 0x1

    :cond_f
    invoke-virtual {p0, p1, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object p0
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    .line 724
    :try_start_4
    invoke-virtual {v6}, Lorg/eclipse/jgit/diff/DiffFormatter;->close()V
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_2

    .line 725
    invoke-virtual {v4}, Lorg/eclipse/jgit/revwalk/RevWalk;->close()V

    .line 721
    return-object p0

    .line 702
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

    .line 681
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

    .line 197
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

    .line 633
    new-instance v0, Lorg/json/JSONArray;

    invoke-direct {v0}, Lorg/json/JSONArray;-><init>()V

    .line 634
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Git;->getRepository()Lorg/eclipse/jgit/lib/Repository;

    move-result-object p0

    .line 635
    const-string v1, "HEAD"

    invoke-virtual {p0, v1}, Lorg/eclipse/jgit/lib/Repository;->resolve(Ljava/lang/String;)Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object v2

    if-nez v2, :cond_0

    return-object v0

    .line 636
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

    .line 637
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

    .line 638
    new-instance v3, Lorg/eclipse/jgit/revwalk/RevWalk;

    invoke-direct {v3, p0}, Lorg/eclipse/jgit/revwalk/RevWalk;-><init>(Lorg/eclipse/jgit/lib/Repository;)V

    .line 639
    :try_start_0
    invoke-virtual {p0, v1}, Lorg/eclipse/jgit/lib/Repository;->resolve(Ljava/lang/String;)Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object p0

    invoke-virtual {v3, p0}, Lorg/eclipse/jgit/revwalk/RevWalk;->parseCommit(Lorg/eclipse/jgit/lib/AnyObjectId;)Lorg/eclipse/jgit/revwalk/RevCommit;

    move-result-object p0

    invoke-virtual {v3, p0}, Lorg/eclipse/jgit/revwalk/RevWalk;->markStart(Lorg/eclipse/jgit/revwalk/RevCommit;)V

    .line 640
    invoke-virtual {v3}, Lorg/eclipse/jgit/revwalk/RevWalk;->iterator()Ljava/util/Iterator;

    move-result-object p0

    :goto_0
    invoke-interface {p0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-eqz v1, :cond_3

    invoke-interface {p0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Lorg/eclipse/jgit/revwalk/RevCommit;

    .line 641
    add-int/lit8 v4, v2, -0x1

    if-lez v2, :cond_1

    goto :goto_1

    .line 642
    :cond_1
    invoke-virtual {v1}, Lorg/eclipse/jgit/revwalk/RevCommit;->getAuthorIdent()Lorg/eclipse/jgit/lib/PersonIdent;

    move-result-object v2

    .line 643
    new-instance v5, Lorg/json/JSONObject;

    invoke-direct {v5}, Lorg/json/JSONObject;-><init>()V

    const-string v6, "id"

    invoke-virtual {v1}, Lorg/eclipse/jgit/revwalk/RevCommit;->getName()Ljava/lang/String;

    move-result-object v7

    invoke-virtual {v5, v6, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v5

    const-string v6, "subject"

    .line 644
    invoke-virtual {v1}, Lorg/eclipse/jgit/revwalk/RevCommit;->getShortMessage()Ljava/lang/String;

    move-result-object v1

    const/16 v7, 0xf0

    invoke-static {v1, v7}, Ltt/xinjian/cn/GitWorkspace;->shortText(Ljava/lang/String;I)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v5, v6, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const-string v5, "author"

    .line 645
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/PersonIdent;->getName()Ljava/lang/String;

    move-result-object v6

    const/16 v7, 0x78

    invoke-static {v6, v7}, Ltt/xinjian/cn/GitWorkspace;->shortText(Ljava/lang/String;I)Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v1, v5, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    const-string v5, "date"

    .line 646
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/PersonIdent;->getWhenAsInstant()Ljava/time/Instant;

    move-result-object v2

    invoke-virtual {v2}, Ljava/time/Instant;->toEpochMilli()J

    move-result-wide v6

    invoke-virtual {v1, v5, v6, v7}, Lorg/json/JSONObject;->put(Ljava/lang/String;J)Lorg/json/JSONObject;

    move-result-object v1

    .line 643
    invoke-virtual {v0, v1}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;

    .line 647
    invoke-virtual {v0}, Lorg/json/JSONArray;->length()I

    move-result v1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-ne v1, p1, :cond_2

    goto :goto_2

    .line 648
    :cond_2
    nop

    .line 640
    :goto_1
    move v2, v4

    goto :goto_0

    .line 649
    :cond_3
    :goto_2
    invoke-virtual {v3}, Lorg/eclipse/jgit/revwalk/RevWalk;->close()V

    .line 650
    return-object v0

    .line 638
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

    .line 481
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

    .line 482
    invoke-interface {v0}, Ljava/util/List;->isEmpty()Z

    move-result p0

    if-nez p0, :cond_0

    invoke-interface {v0}, Ljava/util/List;->size()I

    move-result p0

    const/16 v1, 0x60

    if-gt p0, v1, :cond_0

    .line 483
    return-object v0

    .line 482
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

    .line 315
    invoke-virtual {p2}, Ljava/io/File;->exists()Z

    move-result p2

    if-nez p2, :cond_4

    .line 316
    const-string p2, "branch"

    const-string v0, "main"

    invoke-virtual {p1, p2, v0}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-static {p2}, Ltt/xinjian/cn/GitWorkspace;->branch(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    .line 317
    invoke-virtual {p0}, Ltt/xinjian/cn/GitWorkspace$Job;->seal()V

    .line 318
    invoke-static {}, Lorg/eclipse/jgit/api/Git;->init()Lorg/eclipse/jgit/api/InitCommand;

    move-result-object v0

    iget-object v1, p0, Ltt/xinjian/cn/GitWorkspace$Job;->files:Ljava/io/File;

    invoke-virtual {v0, v1}, Lorg/eclipse/jgit/api/InitCommand;->setDirectory(Ljava/io/File;)Lorg/eclipse/jgit/api/InitCommand;

    move-result-object v0

    invoke-virtual {v0, p2}, Lorg/eclipse/jgit/api/InitCommand;->setInitialBranch(Ljava/lang/String;)Lorg/eclipse/jgit/api/InitCommand;

    move-result-object p2

    invoke-virtual {p2}, Lorg/eclipse/jgit/api/InitCommand;->call()Lorg/eclipse/jgit/api/Git;

    move-result-object p2

    .line 319
    :try_start_0
    invoke-virtual {p2}, Lorg/eclipse/jgit/api/Git;->getRepository()Lorg/eclipse/jgit/lib/Repository;

    move-result-object v0

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->configureRepository(Lorg/eclipse/jgit/lib/Repository;)V

    .line 320
    invoke-virtual {p2}, Lorg/eclipse/jgit/api/Git;->getRepository()Lorg/eclipse/jgit/lib/Repository;

    move-result-object v0

    invoke-static {v0, p1}, Ltt/xinjian/cn/GitWorkspace;->setIdentity(Lorg/eclipse/jgit/lib/Repository;Lorg/json/JSONObject;)V

    .line 321
    const-string v0, "readme"

    invoke-virtual {p1, v0}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_0

    .line 322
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

    .line 324
    :cond_0
    const-string v0, "ignore"

    invoke-virtual {p1, v0}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_1

    .line 325
    new-instance p1, Ljava/io/File;

    iget-object p0, p0, Ltt/xinjian/cn/GitWorkspace$Job;->files:Ljava/io/File;

    const-string v0, ".gitignore"

    invoke-direct {p1, p0, v0}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    const-string p0, ".DS_Store\n.env\n.env.*\n!.env.example\n*.jks\n*.keystore\n*.p12\n*.pfx\n*.pem\n*.key\nnode_modules/\n__pycache__/\n.venv/\n*.pyc\n*.class\n.gradle/\nbuild/\ndist/\n"

    invoke-static {p1, p0}, Ltt/xinjian/cn/GitWorkspace;->createText(Ljava/io/File;Ljava/lang/String;)V

    .line 329
    :cond_1
    invoke-static {p2}, Ltt/xinjian/cn/GitWorkspace;->status(Lorg/eclipse/jgit/api/Git;)Lorg/json/JSONObject;

    move-result-object p0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 330
    if-eqz p2, :cond_2

    invoke-virtual {p2}, Lorg/eclipse/jgit/api/Git;->close()V

    .line 329
    :cond_2
    return-object p0

    .line 318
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

    .line 315
    :cond_4
    const-string p0, "\u5de5\u7a0b\u5df2\u5305\u542b Git \u4ed3\u5e93\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0
.end method

.method private static isMerging(Lorg/eclipse/jgit/lib/Repository;)Z
    .locals 2

    .line 890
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

    .line 140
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

    .line 343
    instance-of v0, p0, Lorg/eclipse/jgit/transport/TransportBundle;

    if-eqz v0, :cond_0

    .line 344
    const/4 v0, 0x1

    invoke-virtual {p0, v0}, Lorg/eclipse/jgit/transport/Transport;->setCheckFetchedObjects(Z)V

    .line 345
    return-void

    .line 343
    :cond_0
    new-instance p0, Ljava/lang/IllegalArgumentException;

    const-string v0, "Git Bundle \u683c\u5f0f\u65e0\u6548\u3002"

    invoke-direct {p0, v0}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method static synthetic lambda$locksProject$1(Ljava/lang/String;Ltt/xinjian/cn/GitWorkspace$Job;)Z
    .locals 6

    .line 150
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

    .line 151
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

    .line 150
    :goto_0
    return p0
.end method

.method static synthetic lambda$restoreHistory$5(Lorg/eclipse/jgit/transport/Transport;)V
    .locals 1

    .line 567
    instance-of v0, p0, Lorg/eclipse/jgit/transport/TransportBundle;

    if-eqz v0, :cond_0

    .line 568
    const/4 v0, 0x1

    invoke-virtual {p0, v0}, Lorg/eclipse/jgit/transport/Transport;->setCheckFetchedObjects(Z)V

    .line 569
    return-void

    .line 567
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

    .line 931
    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/Repository;->getBranch()Ljava/lang/String;

    move-result-object v0

    .line 932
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

    .line 933
    return-object v0

    .line 932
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

    .line 849
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Git;->getRepository()Lorg/eclipse/jgit/lib/Repository;

    move-result-object v0

    .line 850
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Git;->status()Lorg/eclipse/jgit/api/StatusCommand;

    move-result-object v1

    invoke-virtual {v1}, Lorg/eclipse/jgit/api/StatusCommand;->call()Lorg/eclipse/jgit/api/Status;

    move-result-object v1

    .line 851
    invoke-static {v1}, Ltt/xinjian/cn/GitWorkspace;->staged(Lorg/eclipse/jgit/api/Status;)Ljava/util/Set;

    move-result-object v2

    .line 852
    invoke-virtual {v1}, Lorg/eclipse/jgit/api/Status;->getConflicting()Ljava/util/Set;

    move-result-object v3

    invoke-interface {v3}, Ljava/util/Set;->isEmpty()Z

    move-result v3

    if-eqz v3, :cond_9

    .line 853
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

    .line 854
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

    .line 855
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

    .line 856
    :cond_6
    const-string v1, "message"

    invoke-virtual {p1, v1}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v1

    .line 857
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

    .line 858
    invoke-static {v0, p1}, Ltt/xinjian/cn/GitWorkspace;->setIdentity(Lorg/eclipse/jgit/lib/Repository;Lorg/json/JSONObject;)V

    .line 859
    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object p1

    .line 860
    const-string v0, "name"

    const-string v2, "user"

    const/4 v3, 0x0

    invoke-virtual {p1, v2, v3, v0}, Lorg/eclipse/jgit/lib/StoredConfig;->getString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    const-string v4, "email"

    invoke-virtual {p1, v2, v3, v4}, Lorg/eclipse/jgit/lib/StoredConfig;->getString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 861
    if-eqz v0, :cond_7

    if-eqz p1, :cond_7

    .line 862
    new-instance v2, Lorg/eclipse/jgit/lib/PersonIdent;

    invoke-direct {v2, v0, p1}, Lorg/eclipse/jgit/lib/PersonIdent;-><init>(Ljava/lang/String;Ljava/lang/String;)V

    .line 863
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

    .line 864
    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->status(Lorg/eclipse/jgit/api/Git;)Lorg/json/JSONObject;

    move-result-object p0

    const-string v0, "commit"

    invoke-virtual {p1}, Lorg/eclipse/jgit/revwalk/RevCommit;->getName()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p0, v0, p1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p0

    return-object p0

    .line 861
    :cond_7
    const-string p0, "\u8bf7\u5148\u914d\u7f6e\u63d0\u4ea4\u59d3\u540d\u548c\u90ae\u7bb1\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0

    .line 857
    :cond_8
    const-string p0, "\u8bf7\u8f93\u5165 1 \u5230 4000 \u5b57\u7684\u63d0\u4ea4\u8bf4\u660e\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0

    .line 852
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

    .line 879
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Git;->getRepository()Lorg/eclipse/jgit/lib/Repository;

    move-result-object v0

    .line 880
    invoke-static {v0, p1}, Ltt/xinjian/cn/GitWorkspace;->allowedRef(Lorg/eclipse/jgit/lib/Repository;Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_1

    .line 881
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

    .line 882
    invoke-static {v0, v1}, Ltt/xinjian/cn/GitWorkspace;->validateTree(Lorg/eclipse/jgit/lib/Repository;Lorg/eclipse/jgit/lib/ObjectId;)V

    .line 883
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Git;->merge()Lorg/eclipse/jgit/api/MergeCommand;

    move-result-object v1

    invoke-virtual {v0, p1}, Lorg/eclipse/jgit/lib/Repository;->exactRef(Ljava/lang/String;)Lorg/eclipse/jgit/lib/Ref;

    move-result-object p1

    invoke-virtual {v1, p1}, Lorg/eclipse/jgit/api/MergeCommand;->include(Lorg/eclipse/jgit/lib/Ref;)Lorg/eclipse/jgit/api/MergeCommand;

    move-result-object p1

    .line 884
    if-eqz p2, :cond_0

    sget-object p2, Lorg/eclipse/jgit/api/MergeCommand$FastForwardMode;->FF_ONLY:Lorg/eclipse/jgit/api/MergeCommand$FastForwardMode;

    goto :goto_0

    :cond_0
    sget-object p2, Lorg/eclipse/jgit/api/MergeCommand$FastForwardMode;->FF:Lorg/eclipse/jgit/api/MergeCommand$FastForwardMode;

    :goto_0
    invoke-virtual {p1, p2}, Lorg/eclipse/jgit/api/MergeCommand;->setFastForward(Lorg/eclipse/jgit/api/MergeCommand$FastForwardMode;)Lorg/eclipse/jgit/api/MergeCommand;

    move-result-object p1

    .line 885
    const/4 p2, 0x0

    invoke-virtual {p1, p2}, Lorg/eclipse/jgit/api/MergeCommand;->setCommit(Z)Lorg/eclipse/jgit/api/MergeCommand;

    move-result-object p1

    invoke-virtual {p1}, Lorg/eclipse/jgit/api/MergeCommand;->call()Lorg/eclipse/jgit/api/MergeResult;

    move-result-object p1

    .line 886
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

    .line 880
    :cond_1
    const-string p0, "\u76ee\u6807\u5206\u652f\u4e0d\u5b58\u5728\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0
.end method

.method private static message(Ltt/xinjian/cn/GitWorkspace$Job;Ljava/lang/Throwable;)Ljava/lang/String;
    .locals 1

    .line 200
    iget-boolean v0, p0, Ltt/xinjian/cn/GitWorkspace$Job;->oversized:Z

    if-eqz v0, :cond_0

    const-string p0, "Git \u5bf9\u8c61\u8d85\u8fc7 128 MiB \u9650\u5236\u3002"

    return-object p0

    .line 201
    :cond_0
    iget-boolean v0, p0, Ltt/xinjian/cn/GitWorkspace$Job;->cancelled:Z

    if-eqz v0, :cond_1

    const-string p0, "\u64cd\u4f5c\u5df2\u53d6\u6d88\u3002"

    return-object p0

    .line 202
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

    .line 203
    :cond_2
    iget-object p0, p0, Ltt/xinjian/cn/GitWorkspace$Job;->files:Ljava/io/File;

    if-nez p0, :cond_3

    instance-of p0, p1, Ljava/io/IOException;

    if-nez p0, :cond_3

    const-string p0, "\u65e0\u6cd5\u8bfb\u53d6 GitHub \u54cd\u5e94\uff0c\u8bf7\u7a0d\u540e\u91cd\u8bd5\u3002"

    return-object p0

    .line 204
    :cond_3
    invoke-virtual {p1}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object p0

    .line 205
    if-nez p0, :cond_4

    const-string p0, "Git \u64cd\u4f5c\u5931\u8d25\u3002"

    return-object p0

    .line 206
    :cond_4
    invoke-virtual {p1}, Ljava/lang/Throwable;->getCause()Ljava/lang/Throwable;

    move-result-object p1

    .line 207
    instance-of v0, p1, Ljava/net/UnknownHostException;

    if-eqz v0, :cond_5

    const-string p0, "\u65e0\u6cd5\u89e3\u6790\u8fdc\u7a0b\u4e3b\u673a\uff0c\u8bf7\u68c0\u67e5\u7f51\u7edc\u3002"

    return-object p0

    .line 208
    :cond_5
    instance-of v0, p1, Ljavax/net/ssl/SSLException;

    if-eqz v0, :cond_6

    const-string p0, "\u65e0\u6cd5\u9a8c\u8bc1\u8fdc\u7a0b HTTPS \u8fde\u63a5\u3002"

    return-object p0

    .line 209
    :cond_6
    instance-of p1, p1, Ljava/net/SocketTimeoutException;

    if-eqz p1, :cond_7

    const-string p0, "\u8fdc\u7a0b Git \u8fde\u63a5\u8d85\u65f6\u3002"

    return-object p0

    .line 210
    :cond_7
    const-string p1, "(?i)https?://[^\\s]+"

    const-string v0, "[\u8fdc\u7a0b\u5730\u5740]"

    invoke-virtual {p0, p1, v0}, Ljava/lang/String;->replaceAll(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    .line 211
    const-string p1, "\\b(?:github_pat_[\\w]{20,}|gh[pousr]_[A-Za-z0-9]{24,})"

    const-string v0, "[\u51ed\u636e]"

    invoke-virtual {p0, p1, v0}, Ljava/lang/String;->replaceAll(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    .line 212
    const-string p1, "[\\r\\n\\p{Cntrl}]"

    const-string v0, " "

    invoke-virtual {p0, p1, v0}, Ljava/lang/String;->replaceAll(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    .line 213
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

    .line 758
    invoke-virtual {p1}, Lorg/eclipse/jgit/api/Git;->getRepository()Lorg/eclipse/jgit/lib/Repository;

    move-result-object v0

    .line 760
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

    .line 763
    :cond_0
    invoke-virtual {p3}, Ltt/xinjian/cn/GitWorkspace$Job;->seal()V

    .line 764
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

    .line 836
    const-string p1, "\u672a\u77e5 Git \u64cd\u4f5c\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1

    .line 832
    :pswitch_0
    const-string p3, "confirmed"

    invoke-virtual {p2, p3}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result p2

    if-eqz p2, :cond_2

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->isMerging(Lorg/eclipse/jgit/lib/Repository;)Z

    move-result p2

    if-eqz p2, :cond_2

    .line 834
    invoke-virtual {p1}, Lorg/eclipse/jgit/api/Git;->reset()Lorg/eclipse/jgit/api/ResetCommand;

    move-result-object p2

    sget-object p3, Lorg/eclipse/jgit/api/ResetCommand$ResetType;->HARD:Lorg/eclipse/jgit/api/ResetCommand$ResetType;

    invoke-virtual {p2, p3}, Lorg/eclipse/jgit/api/ResetCommand;->setMode(Lorg/eclipse/jgit/api/ResetCommand$ResetType;)Lorg/eclipse/jgit/api/ResetCommand;

    move-result-object p2

    invoke-virtual {p2, v6}, Lorg/eclipse/jgit/api/ResetCommand;->setRef(Ljava/lang/String;)Lorg/eclipse/jgit/api/ResetCommand;

    move-result-object p2

    invoke-virtual {p2}, Lorg/eclipse/jgit/api/ResetCommand;->call()Lorg/eclipse/jgit/lib/Ref;

    .line 835
    goto/16 :goto_4

    .line 832
    :cond_2
    const-string p1, "\u8bf7\u786e\u8ba4\u4e2d\u6b62\u5f53\u524d\u5408\u5e76\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1

    .line 829
    :pswitch_1
    invoke-static {p1, p2}, Ltt/xinjian/cn/GitWorkspace;->resolveConflict(Lorg/eclipse/jgit/api/Git;Lorg/json/JSONObject;)V

    .line 830
    goto/16 :goto_4

    .line 821
    :pswitch_2
    invoke-virtual {p2, v5}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-static {p2}, Ltt/xinjian/cn/GitWorkspace;->branch(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    .line 822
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

    .line 823
    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object p3

    const-string v2, "origin"

    invoke-virtual {p3, v3, v2, v1}, Lorg/eclipse/jgit/lib/StoredConfig;->getString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p3

    if-eqz p3, :cond_3

    .line 826
    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->localBranch(Lorg/eclipse/jgit/lib/Repository;)Ljava/lang/String;

    move-result-object p3

    invoke-static {v0, p3, p2}, Ltt/xinjian/cn/GitWorkspace;->setUpstream(Lorg/eclipse/jgit/lib/Repository;Ljava/lang/String;Ljava/lang/String;)V

    .line 827
    goto/16 :goto_4

    .line 824
    :cond_3
    const-string p1, "\u8bf7\u5148 Fetch \u5bf9\u5e94\u7684 origin \u5206\u652f\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1

    .line 816
    :pswitch_3
    invoke-virtual {p2, v1}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p3

    invoke-static {p3}, Ltt/xinjian/cn/GitWorkspace;->remoteUrl(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p3

    invoke-static {v0, p3}, Ltt/xinjian/cn/GitWorkspace;->setRemote(Lorg/eclipse/jgit/lib/Repository;Ljava/lang/String;)V

    .line 817
    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object p3

    const-string v1, "authenticated"

    invoke-virtual {p2, v1}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result p2

    const-string v1, "xinjian"

    const/4 v2, 0x0

    const-string v3, "githubAuth"

    invoke-virtual {p3, v1, v2, v3, p2}, Lorg/eclipse/jgit/lib/StoredConfig;->setBoolean(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Z)V

    .line 818
    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object p2

    invoke-virtual {p2}, Lorg/eclipse/jgit/lib/StoredConfig;->save()V

    .line 819
    goto/16 :goto_4

    .line 813
    :pswitch_4
    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->clean(Lorg/eclipse/jgit/api/Git;)V

    .line 814
    const-string p3, "ref"

    invoke-virtual {p2, p3}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-static {p1, p2, v4}, Ltt/xinjian/cn/GitWorkspace;->merge(Lorg/eclipse/jgit/api/Git;Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object p1

    return-object p1

    .line 805
    :pswitch_5
    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->clean(Lorg/eclipse/jgit/api/Git;)V

    .line 806
    invoke-virtual {p2, v7}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-static {p2}, Ltt/xinjian/cn/GitWorkspace;->branch(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    .line 807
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

    .line 808
    if-eqz p3, :cond_4

    .line 809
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

    .line 810
    invoke-virtual {p1}, Lorg/eclipse/jgit/api/Git;->checkout()Lorg/eclipse/jgit/api/CheckoutCommand;

    move-result-object p3

    invoke-virtual {p3, p2}, Lorg/eclipse/jgit/api/CheckoutCommand;->setName(Ljava/lang/String;)Lorg/eclipse/jgit/api/CheckoutCommand;

    move-result-object p2

    invoke-virtual {p2}, Lorg/eclipse/jgit/api/CheckoutCommand;->call()Lorg/eclipse/jgit/lib/Ref;

    .line 811
    goto/16 :goto_4

    .line 808
    :cond_4
    const-string p1, "\u672c\u5730\u5206\u652f\u4e0d\u5b58\u5728\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1

    .line 802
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

    .line 803
    goto/16 :goto_4

    .line 799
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

    .line 800
    goto/16 :goto_4

    .line 792
    :pswitch_8
    invoke-virtual {p2, v7}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p3

    invoke-static {p3}, Ltt/xinjian/cn/GitWorkspace;->branch(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p3

    .line 793
    const-string v1, "start"

    invoke-virtual {p2, v1}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    .line 794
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

    .line 795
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

    .line 796
    :cond_7
    invoke-virtual {p1}, Lorg/eclipse/jgit/api/Git;->branchCreate()Lorg/eclipse/jgit/api/CreateBranchCommand;

    move-result-object v0

    invoke-virtual {v0, p3}, Lorg/eclipse/jgit/api/CreateBranchCommand;->setName(Ljava/lang/String;)Lorg/eclipse/jgit/api/CreateBranchCommand;

    move-result-object p3

    invoke-virtual {p3, p2}, Lorg/eclipse/jgit/api/CreateBranchCommand;->setStartPoint(Ljava/lang/String;)Lorg/eclipse/jgit/api/CreateBranchCommand;

    move-result-object p2

    invoke-virtual {p2}, Lorg/eclipse/jgit/api/CreateBranchCommand;->call()Lorg/eclipse/jgit/lib/Ref;

    .line 797
    goto/16 :goto_4

    .line 790
    :pswitch_9
    invoke-static {p1, p2}, Ltt/xinjian/cn/GitWorkspace;->makeCommit(Lorg/eclipse/jgit/api/Git;Lorg/json/JSONObject;)Lorg/json/JSONObject;

    move-result-object p1

    return-object p1

    .line 787
    :pswitch_a
    invoke-static {v0, p2}, Ltt/xinjian/cn/GitWorkspace;->setIdentity(Lorg/eclipse/jgit/lib/Repository;Lorg/json/JSONObject;)V

    .line 788
    goto/16 :goto_4

    .line 781
    :pswitch_b
    invoke-static {p2}, Ltt/xinjian/cn/GitWorkspace;->path(Lorg/json/JSONObject;)Ljava/lang/String;

    move-result-object p2

    .line 782
    invoke-virtual {p1}, Lorg/eclipse/jgit/api/Git;->status()Lorg/eclipse/jgit/api/StatusCommand;

    move-result-object p3

    invoke-virtual {p3}, Lorg/eclipse/jgit/api/StatusCommand;->call()Lorg/eclipse/jgit/api/Status;

    move-result-object p3

    invoke-virtual {p3}, Lorg/eclipse/jgit/api/Status;->getConflicting()Ljava/util/Set;

    move-result-object p3

    invoke-interface {p3, p2}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result p3

    if-nez p3, :cond_9

    .line 783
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

    .line 784
    :cond_8
    invoke-virtual {p1}, Lorg/eclipse/jgit/api/Git;->reset()Lorg/eclipse/jgit/api/ResetCommand;

    move-result-object p3

    invoke-virtual {p3, v6}, Lorg/eclipse/jgit/api/ResetCommand;->setRef(Ljava/lang/String;)Lorg/eclipse/jgit/api/ResetCommand;

    move-result-object p3

    invoke-virtual {p3, p2}, Lorg/eclipse/jgit/api/ResetCommand;->addPath(Ljava/lang/String;)Lorg/eclipse/jgit/api/ResetCommand;

    move-result-object p2

    invoke-virtual {p2}, Lorg/eclipse/jgit/api/ResetCommand;->call()Lorg/eclipse/jgit/lib/Ref;

    .line 785
    goto :goto_4

    .line 782
    :cond_9
    const-string p1, "\u8bf7\u5148\u89e3\u51b3\u8be5\u6587\u4ef6\u7684\u5408\u5e76\u51b2\u7a81\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1

    .line 769
    :pswitch_c
    invoke-virtual {p1}, Lorg/eclipse/jgit/api/Git;->status()Lorg/eclipse/jgit/api/StatusCommand;

    move-result-object p2

    invoke-virtual {p2}, Lorg/eclipse/jgit/api/StatusCommand;->call()Lorg/eclipse/jgit/api/Status;

    move-result-object p2

    .line 770
    new-instance p3, Ljava/util/TreeSet;

    invoke-virtual {p2}, Lorg/eclipse/jgit/api/Status;->getModified()Ljava/util/Set;

    move-result-object v0

    invoke-direct {p3, v0}, Ljava/util/TreeSet;-><init>(Ljava/util/Collection;)V

    .line 771
    invoke-virtual {p2}, Lorg/eclipse/jgit/api/Status;->getMissing()Ljava/util/Set;

    move-result-object v0

    invoke-interface {p3, v0}, Ljava/util/Set;->addAll(Ljava/util/Collection;)Z

    .line 772
    invoke-virtual {p2}, Lorg/eclipse/jgit/api/Status;->getUntracked()Ljava/util/Set;

    move-result-object p2

    invoke-interface {p3, p2}, Ljava/util/Set;->addAll(Ljava/util/Collection;)Z

    .line 773
    new-instance p2, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda4;

    invoke-direct {p2}, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda4;-><init>()V

    invoke-interface {p3, p2}, Ljava/util/Set;->removeIf(Ljava/util/function/Predicate;)Z

    .line 774
    invoke-interface {p3}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object p2

    :goto_3
    invoke-interface {p2}, Ljava/util/Iterator;->hasNext()Z

    move-result p3

    if-eqz p3, :cond_a

    invoke-interface {p2}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object p3

    check-cast p3, Ljava/lang/String;

    .line 775
    invoke-static {p3}, Ltt/xinjian/cn/ProjectFiles;->validatePath(Ljava/lang/String;)V

    .line 776
    invoke-static {p1, p3}, Ltt/xinjian/cn/GitWorkspace;->stage(Lorg/eclipse/jgit/api/Git;Ljava/lang/String;)V

    .line 777
    goto :goto_3

    .line 778
    :cond_a
    goto :goto_4

    .line 766
    :pswitch_d
    invoke-static {p2}, Ltt/xinjian/cn/GitWorkspace;->path(Lorg/json/JSONObject;)Ljava/lang/String;

    move-result-object p2

    invoke-static {p1, p2}, Ltt/xinjian/cn/GitWorkspace;->stage(Lorg/eclipse/jgit/api/Git;Ljava/lang/String;)V

    .line 767
    nop

    .line 838
    :goto_4
    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->status(Lorg/eclipse/jgit/api/Git;)Lorg/json/JSONObject;

    move-result-object p1

    return-object p1

    .line 761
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

    .line 392
    const/4 v0, 0x1

    invoke-virtual {p0, v0}, Lorg/eclipse/jgit/transport/Transport;->setCheckFetchedObjects(Z)V

    .line 393
    instance-of v0, p0, Lorg/eclipse/jgit/transport/TransportHttp;

    if-eqz v0, :cond_0

    .line 394
    invoke-virtual {p0}, Lorg/eclipse/jgit/transport/Transport;->getURI()Lorg/eclipse/jgit/transport/URIish;

    move-result-object v0

    invoke-virtual {v0}, Lorg/eclipse/jgit/transport/URIish;->getHost()Ljava/lang/String;

    move-result-object v0

    .line 395
    new-instance v1, Lorg/eclipse/jgit/transport/http/JDKHttpConnectionFactory;

    invoke-direct {v1}, Lorg/eclipse/jgit/transport/http/JDKHttpConnectionFactory;-><init>()V

    .line 396
    check-cast p0, Lorg/eclipse/jgit/transport/TransportHttp;

    new-instance v2, Ltt/xinjian/cn/GitWorkspace$2;

    invoke-direct {v2, v0, v1}, Ltt/xinjian/cn/GitWorkspace$2;-><init>(Ljava/lang/String;Lorg/eclipse/jgit/transport/http/JDKHttpConnectionFactory;)V

    invoke-virtual {p0, v2}, Lorg/eclipse/jgit/transport/TransportHttp;->setHttpConnectionFactory(Lorg/eclipse/jgit/transport/http/HttpConnectionFactory;)V

    .line 413
    return-void

    .line 393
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

    .line 448
    const-string v0, "path"

    invoke-virtual {p0, v0}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    .line 449
    invoke-static {p0}, Ltt/xinjian/cn/ProjectFiles;->validatePath(Ljava/lang/String;)V

    .line 450
    return-object p0
.end method

.method private static pushFailure(Lorg/eclipse/jgit/transport/RemoteRefUpdate;)Ljava/io/IOException;
    .locals 2

    .line 944
    sget-object v0, Ltt/xinjian/cn/GitWorkspace$4;->$SwitchMap$org$eclipse$jgit$transport$RemoteRefUpdate$Status:[I

    invoke-virtual {p0}, Lorg/eclipse/jgit/transport/RemoteRefUpdate;->getStatus()Lorg/eclipse/jgit/transport/RemoteRefUpdate$Status;

    move-result-object v1

    invoke-virtual {v1}, Lorg/eclipse/jgit/transport/RemoteRefUpdate$Status;->ordinal()I

    move-result v1

    aget v0, v0, v1

    packed-switch v0, :pswitch_data_0

    .line 948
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

    .line 947
    :pswitch_0
    const-string p0, "\u76ee\u6807\u5206\u652f\u4e0d\u5b58\u5728\u3002\u8bf7\u68c0\u67e5\u6240\u9009\u5206\u652f\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    return-object p0

    .line 946
    :pswitch_1
    const-string p0, "\u63a8\u9001\u671f\u95f4\u8fdc\u7a0b\u5206\u652f\u5df2\u53d8\u5316\uff0c\u8bf7\u91cd\u65b0 Fetch\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    return-object p0

    .line 945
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

.method static remoteUrl(Ljava/lang/String;)Ljava/lang/String;
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 426
    new-instance v0, Ljava/net/URI;

    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    invoke-direct {v0, p0}, Ljava/net/URI;-><init>(Ljava/lang/String;)V

    .line 427
    invoke-virtual {v0}, Ljava/net/URI;->getHost()Ljava/lang/String;

    move-result-object p0

    .line 428
    invoke-virtual {v0}, Ljava/net/URI;->getRawPath()Ljava/lang/String;

    move-result-object v1

    .line 429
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

    .line 430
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

    .line 431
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

    .line 432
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

    .line 433
    const-string p0, "/[A-Za-z0-9_.~/-]{1,500}"

    invoke-virtual {v1, p0}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result p0

    if-eqz p0, :cond_1

    const-string p0, "//"

    invoke-virtual {v1, p0}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result p0

    if-nez p0, :cond_1

    .line 434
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

    .line 437
    invoke-virtual {v0}, Ljava/net/URI;->toASCIIString()Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 435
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

    .line 894
    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->path(Lorg/json/JSONObject;)Ljava/lang/String;

    move-result-object v0

    .line 895
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Git;->status()Lorg/eclipse/jgit/api/StatusCommand;

    move-result-object v1

    invoke-virtual {v1}, Lorg/eclipse/jgit/api/StatusCommand;->call()Lorg/eclipse/jgit/api/Status;

    move-result-object v1

    invoke-virtual {v1}, Lorg/eclipse/jgit/api/Status;->getConflicting()Ljava/util/Set;

    move-result-object v1

    invoke-interface {v1, v0}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_7

    .line 896
    const-string v1, "side"

    const-string v2, "manual"

    invoke-virtual {p1, v1, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    .line 897
    invoke-virtual {v2, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_0

    .line 898
    invoke-static {p0, v0}, Ltt/xinjian/cn/GitWorkspace;->stage(Lorg/eclipse/jgit/api/Git;Ljava/lang/String;)V

    .line 899
    return-void

    .line 901
    :cond_0
    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->sensitive(Ljava/lang/String;)Z

    move-result v1

    if-nez v1, :cond_6

    .line 903
    const-string v1, "ours"

    invoke-virtual {v1, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    const/4 v2, 0x2

    if-eqz v1, :cond_1

    const/4 p1, 0x2

    goto :goto_0

    .line 904
    :cond_1
    const-string v1, "theirs"

    invoke-virtual {v1, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_5

    const/4 p1, 0x3

    .line 906
    :goto_0
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Git;->getRepository()Lorg/eclipse/jgit/lib/Repository;

    move-result-object v1

    invoke-virtual {v1}, Lorg/eclipse/jgit/lib/Repository;->readDirCache()Lorg/eclipse/jgit/dircache/DirCache;

    move-result-object v1

    .line 907
    const/4 v3, 0x0

    :goto_1
    invoke-virtual {v1}, Lorg/eclipse/jgit/dircache/DirCache;->getEntryCount()I

    move-result v4

    if-ge v3, v4, :cond_4

    .line 908
    invoke-virtual {v1, v3}, Lorg/eclipse/jgit/dircache/DirCache;->getEntry(I)Lorg/eclipse/jgit/dircache/DirCacheEntry;

    move-result-object v4

    .line 909
    invoke-virtual {v4}, Lorg/eclipse/jgit/dircache/DirCacheEntry;->getPathString()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v5, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5

    if-eqz v5, :cond_3

    invoke-virtual {v4}, Lorg/eclipse/jgit/dircache/DirCacheEntry;->getStage()I

    move-result v4

    if-ne v4, p1, :cond_3

    .line 910
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Git;->checkout()Lorg/eclipse/jgit/api/CheckoutCommand;

    move-result-object v1

    if-ne p1, v2, :cond_2

    sget-object p1, Lorg/eclipse/jgit/api/CheckoutCommand$Stage;->OURS:Lorg/eclipse/jgit/api/CheckoutCommand$Stage;

    goto :goto_2

    .line 911
    :cond_2
    sget-object p1, Lorg/eclipse/jgit/api/CheckoutCommand$Stage;->THEIRS:Lorg/eclipse/jgit/api/CheckoutCommand$Stage;

    .line 910
    :goto_2
    invoke-virtual {v1, p1}, Lorg/eclipse/jgit/api/CheckoutCommand;->setStage(Lorg/eclipse/jgit/api/CheckoutCommand$Stage;)Lorg/eclipse/jgit/api/CheckoutCommand;

    move-result-object p1

    .line 911
    invoke-virtual {p1, v0}, Lorg/eclipse/jgit/api/CheckoutCommand;->addPath(Ljava/lang/String;)Lorg/eclipse/jgit/api/CheckoutCommand;

    move-result-object p1

    invoke-virtual {p1}, Lorg/eclipse/jgit/api/CheckoutCommand;->call()Lorg/eclipse/jgit/lib/Ref;

    .line 912
    invoke-static {p0, v0}, Ltt/xinjian/cn/GitWorkspace;->stage(Lorg/eclipse/jgit/api/Git;Ljava/lang/String;)V

    .line 913
    return-void

    .line 907
    :cond_3
    add-int/lit8 v3, v3, 0x1

    goto :goto_1

    .line 916
    :cond_4
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Git;->rm()Lorg/eclipse/jgit/api/RmCommand;

    move-result-object p0

    invoke-virtual {p0, v0}, Lorg/eclipse/jgit/api/RmCommand;->addFilepattern(Ljava/lang/String;)Lorg/eclipse/jgit/api/RmCommand;

    move-result-object p0

    invoke-virtual {p0}, Lorg/eclipse/jgit/api/RmCommand;->call()Lorg/eclipse/jgit/dircache/DirCache;

    .line 917
    return-void

    .line 905
    :cond_5
    const-string p0, "\u672a\u77e5\u51b2\u7a81\u89e3\u51b3\u65b9\u5f0f\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0

    .line 901
    :cond_6
    const-string p0, "\u6b64\u6587\u4ef6\u53ef\u80fd\u542b\u6709\u5bc6\u94a5\uff0c\u8bf7\u5728\u786e\u8ba4\u5b89\u5168\u540e\u624b\u52a8\u5904\u7406\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0

    .line 895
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

    .line 217
    iget-object v0, p1, Ltt/xinjian/cn/GitWorkspace$Job;->files:Ljava/io/File;

    if-nez v0, :cond_0

    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace;->github:Ltt/xinjian/cn/GitHubAccess;

    iget-object p1, p1, Ltt/xinjian/cn/GitWorkspace$Job;->operation:Ljava/lang/String;

    invoke-virtual {v0, p1, p2}, Ltt/xinjian/cn/GitHubAccess;->dispatch(Ljava/lang/String;Lorg/json/JSONObject;)Ljava/lang/Object;

    move-result-object p1

    return-object p1

    .line 218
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

    .line 219
    :cond_1
    const-string v0, "bundle"

    iget-object v1, p1, Ltt/xinjian/cn/GitWorkspace$Job;->operation:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_3

    .line 220
    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace;->projects:Ltt/xinjian/cn/ProjectFiles;

    const-string v1, "token"

    invoke-virtual {p2, v1}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ltt/xinjian/cn/ProjectFiles;->takeBundle(Ljava/lang/String;)Ljava/io/File;

    move-result-object v0

    .line 222
    :try_start_0
    new-instance v1, Ljava/io/BufferedInputStream;

    new-instance v2, Ljava/io/FileInputStream;

    invoke-direct {v2, v0}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V

    invoke-direct {v1, v2}, Ljava/io/BufferedInputStream;-><init>(Ljava/io/InputStream;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    .line 223
    const/16 v2, 0x10

    :try_start_1
    new-array v3, v2, [B

    .line 224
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

    .line 227
    :try_start_2
    invoke-virtual {v1}, Ljava/io/BufferedInputStream;->close()V

    .line 228
    invoke-direct {p0, p1, p2, v0}, Ltt/xinjian/cn/GitWorkspace;->cloneProject(Ltt/xinjian/cn/GitWorkspace$Job;Lorg/json/JSONObject;Ljava/io/File;)Ljava/lang/Object;

    move-result-object p1
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    .line 229
    invoke-virtual {v0}, Ljava/io/File;->delete()Z

    .line 228
    return-object p1

    .line 225
    :cond_2
    :try_start_3
    const-string p1, "\u8bf7\u9009\u62e9\u6807\u51c6 Git Bundle \u6587\u4ef6\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    .line 222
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

    .line 229
    :catchall_2
    move-exception p1

    invoke-virtual {v0}, Ljava/io/File;->delete()Z

    throw p1

    .line 231
    :cond_3
    const-string v0, "search"

    iget-object v1, p1, Ltt/xinjian/cn/GitWorkspace$Job;->operation:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_4

    invoke-static {p1, p2}, Ltt/xinjian/cn/GitWorkspace;->search(Ltt/xinjian/cn/GitWorkspace$Job;Lorg/json/JSONObject;)Lorg/json/JSONObject;

    move-result-object p1

    return-object p1

    .line 232
    :cond_4
    new-instance v0, Ljava/io/File;

    iget-object v1, p1, Ltt/xinjian/cn/GitWorkspace$Job;->files:Ljava/io/File;

    const-string v2, ".git"

    invoke-direct {v0, v1, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 233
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

    .line 234
    :cond_5
    const-string p1, "Git \u5143\u6570\u636e\u76ee\u5f55\u65e0\u6548\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1

    .line 236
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

    .line 237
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

    .line 238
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

    .line 239
    :try_start_6
    new-instance v4, Lorg/eclipse/jgit/api/Git;

    invoke-direct {v4, v0}, Lorg/eclipse/jgit/api/Git;-><init>(Lorg/eclipse/jgit/lib/Repository;)V

    .line 240
    iget-object v5, p1, Ltt/xinjian/cn/GitWorkspace$Job;->operation:Ljava/lang/String;

    invoke-virtual {v5}, Ljava/lang/String;->hashCode()I

    move-result v6

    sparse-switch v6, :sswitch_data_0

    :cond_9
    goto :goto_2

    :sswitch_0
    const-string v1, "show"

    invoke-virtual {v5, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_9

    const/4 v2, 0x3

    goto :goto_3

    :sswitch_1
    const-string v1, "diff"

    invoke-virtual {v5, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_9

    const/4 v2, 0x2

    goto :goto_3

    :sswitch_2
    const-string v2, "log"

    invoke-virtual {v5, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_9

    const/4 v2, 0x1

    goto :goto_3

    :sswitch_3
    const-string v1, "branches"

    invoke-virtual {v5, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_9

    const/4 v2, 0x4

    goto :goto_3

    :sswitch_4
    const-string v1, "conflict"

    invoke-virtual {v5, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_9

    const/4 v2, 0x5

    goto :goto_3

    :sswitch_5
    invoke-virtual {v5, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_9

    goto :goto_3

    :goto_2
    const/4 v2, -0x1

    :goto_3
    packed-switch v2, :pswitch_data_0

    .line 247
    invoke-direct {p0, v4, p2, p1}, Ltt/xinjian/cn/GitWorkspace;->mutate(Lorg/eclipse/jgit/api/Git;Lorg/json/JSONObject;Ltt/xinjian/cn/GitWorkspace$Job;)Ljava/lang/Object;

    move-result-object p1

    goto :goto_4

    .line 246
    :pswitch_0
    invoke-static {p2}, Ltt/xinjian/cn/GitWorkspace;->path(Lorg/json/JSONObject;)Ljava/lang/String;

    move-result-object p1

    invoke-static {v0, p1}, Ltt/xinjian/cn/GitWorkspace;->conflict(Lorg/eclipse/jgit/lib/Repository;Ljava/lang/String;)Lorg/json/JSONObject;

    move-result-object p1
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_3

    .line 249
    if-eqz v0, :cond_a

    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->close()V

    .line 246
    :cond_a
    return-object p1

    .line 245
    :pswitch_1
    :try_start_7
    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->branches(Lorg/eclipse/jgit/lib/Repository;)Lorg/json/JSONArray;

    move-result-object p1
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_3

    .line 249
    if-eqz v0, :cond_b

    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->close()V

    .line 245
    :cond_b
    return-object p1

    .line 244
    :pswitch_2
    :try_start_8
    invoke-static {v0, p2}, Ltt/xinjian/cn/GitWorkspace;->show(Lorg/eclipse/jgit/lib/Repository;Lorg/json/JSONObject;)Lorg/json/JSONObject;

    move-result-object p1
    :try_end_8
    .catchall {:try_start_8 .. :try_end_8} :catchall_3

    .line 249
    if-eqz v0, :cond_c

    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->close()V

    .line 244
    :cond_c
    return-object p1

    .line 243
    :pswitch_3
    :try_start_9
    invoke-static {v0, p2}, Ltt/xinjian/cn/GitWorkspace;->diff(Lorg/eclipse/jgit/lib/Repository;Lorg/json/JSONObject;)Lorg/json/JSONObject;

    move-result-object p1
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_3

    .line 249
    if-eqz v0, :cond_d

    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->close()V

    .line 243
    :cond_d
    return-object p1

    .line 242
    :pswitch_4
    :try_start_a
    invoke-static {v4, p2}, Ltt/xinjian/cn/GitWorkspace;->history(Lorg/eclipse/jgit/api/Git;Lorg/json/JSONObject;)Lorg/json/JSONArray;

    move-result-object p1
    :try_end_a
    .catchall {:try_start_a .. :try_end_a} :catchall_3

    .line 249
    if-eqz v0, :cond_e

    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->close()V

    .line 242
    :cond_e
    return-object p1

    .line 241
    :pswitch_5
    :try_start_b
    invoke-static {v4}, Ltt/xinjian/cn/GitWorkspace;->status(Lorg/eclipse/jgit/api/Git;)Lorg/json/JSONObject;

    move-result-object p1
    :try_end_b
    .catchall {:try_start_b .. :try_end_b} :catchall_3

    .line 249
    if-eqz v0, :cond_f

    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->close()V

    .line 241
    :cond_f
    return-object p1

    .line 249
    :goto_4
    if-eqz v0, :cond_10

    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->close()V

    .line 247
    :cond_10
    return-object p1

    .line 238
    :catchall_3
    move-exception p1

    if-eqz v0, :cond_11

    :try_start_c
    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->close()V
    :try_end_c
    .catchall {:try_start_c .. :try_end_c} :catchall_4

    goto :goto_5

    :catchall_4
    move-exception p2

    invoke-virtual {p1, p2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_11
    :goto_5
    throw p1

    :sswitch_data_0
    .sparse-switch
        -0x3532300e -> :sswitch_5
        -0x2292d42e -> :sswitch_4
        -0x183ae30 -> :sswitch_3
        0x1a344 -> :sswitch_2
        0x2f0c05 -> :sswitch_1
        0x35dafd -> :sswitch_0
    .end sparse-switch

    :pswitch_data_0
    .packed-switch 0x0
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

    .line 253
    move-object/from16 v1, p0

    move-object/from16 v0, p1

    const-string v2, "query"

    invoke-virtual {v0, v2}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    .line 254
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

    .line 255
    const-string v3, "folder"

    invoke-virtual {v0, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    .line 256
    invoke-virtual {v3}, Ljava/lang/String;->isEmpty()Z

    move-result v4

    if-nez v4, :cond_0

    invoke-static {v3}, Ltt/xinjian/cn/ProjectFiles;->validatePath(Ljava/lang/String;)V

    .line 257
    :cond_0
    iget-object v4, v1, Ltt/xinjian/cn/GitWorkspace$Job;->files:Ljava/io/File;

    new-instance v5, Ljava/io/File;

    invoke-direct {v5, v4, v3}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 258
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

    .line 261
    const-string v3, "caseSensitive"

    invoke-virtual {v0, v3}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result v3

    const/4 v6, 0x0

    if-eqz v3, :cond_1

    const/4 v3, 0x0

    goto :goto_0

    .line 262
    :cond_1
    const/16 v3, 0x42

    .line 263
    :goto_0
    invoke-static {v2}, Ljava/util/regex/Pattern;->quote(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    .line 264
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

    .line 265
    :cond_2
    invoke-static {v2, v3}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;I)Ljava/util/regex/Pattern;

    move-result-object v2

    .line 266
    const-string v3, "file"

    invoke-virtual {v0, v3}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    sget-object v3, Ljava/util/Locale;->ROOT:Ljava/util/Locale;

    invoke-virtual {v0, v3}, Ljava/lang/String;->toLowerCase(Ljava/util/Locale;)Ljava/lang/String;

    move-result-object v3

    .line 267
    new-instance v7, Ljava/util/ArrayDeque;

    invoke-direct {v7}, Ljava/util/ArrayDeque;-><init>()V

    .line 268
    invoke-interface {v7, v5}, Ljava/util/Deque;->add(Ljava/lang/Object;)Z

    .line 269
    new-instance v5, Lorg/json/JSONArray;

    invoke-direct {v5}, Lorg/json/JSONArray;-><init>()V

    .line 270
    nop

    .line 271
    nop

    .line 272
    const-string v0, "\u641c\u7d22\u5de5\u7a0b\u6587\u4ef6"

    invoke-virtual {v1, v0, v6}, Ltt/xinjian/cn/GitWorkspace$Job;->beginTask(Ljava/lang/String;I)V

    const-wide/16 v8, 0x0

    const/4 v0, 0x0

    .line 273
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

    .line 274
    invoke-virtual/range {p0 .. p0}, Ltt/xinjian/cn/GitWorkspace$Job;->check()V

    .line 275
    invoke-interface {v7}, Ljava/util/Deque;->removeFirst()Ljava/lang/Object;

    move-result-object v13

    check-cast v13, Ljava/io/File;

    .line 276
    add-int/lit8 v14, v0, 0x1

    if-le v14, v11, :cond_4

    invoke-virtual {v13}, Ljava/io/File;->getCanonicalFile()Ljava/io/File;

    move-result-object v0

    invoke-virtual {v13}, Ljava/io/File;->getAbsoluteFile()Ljava/io/File;

    move-result-object v15

    invoke-virtual {v0, v15}, Ljava/io/File;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_3

    .line 277
    invoke-virtual {v13}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object v0

    const-string v15, "(?i)(\\.git|node_modules|dist|build|target|\\.gradle|\\.venv|__pycache__)"

    invoke-virtual {v0, v15}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_4

    move-object/from16 v17, v2

    goto/16 :goto_c

    .line 276
    :cond_3
    move-object/from16 v17, v2

    goto/16 :goto_c

    .line 278
    :cond_4
    invoke-virtual {v13}, Ljava/io/File;->isDirectory()Z

    move-result v0

    if-eqz v0, :cond_8

    .line 279
    invoke-virtual {v13}, Ljava/io/File;->listFiles()[Ljava/io/File;

    move-result-object v0

    .line 280
    if-eqz v0, :cond_7

    .line 281
    new-instance v11, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda5;

    invoke-direct {v11}, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda5;-><init>()V

    invoke-static {v11}, Ljava/util/Comparator;->comparing(Ljava/util/function/Function;)Ljava/util/Comparator;

    move-result-object v11

    invoke-static {v0, v11}, Ljava/util/Arrays;->sort([Ljava/lang/Object;Ljava/util/Comparator;)V

    .line 282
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

    .line 280
    :cond_7
    move-object/from16 v17, v2

    goto/16 :goto_c

    .line 286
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

    .line 287
    :cond_9
    invoke-virtual {v4}, Ljava/io/File;->toPath()Ljava/nio/file/Path;

    move-result-object v0

    invoke-virtual {v13}, Ljava/io/File;->toPath()Ljava/nio/file/Path;

    move-result-object v10

    invoke-interface {v0, v10}, Ljava/nio/file/Path;->relativize(Ljava/nio/file/Path;)Ljava/nio/file/Path;

    move-result-object v0

    invoke-interface {v0}, Ljava/nio/file/Path;->toString()Ljava/lang/String;

    move-result-object v0

    .line 288
    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->sensitive(Ljava/lang/String;)Z

    move-result v10

    if-eqz v10, :cond_a

    move-object/from16 v17, v2

    goto/16 :goto_c

    .line 289
    :cond_a
    :try_start_0
    invoke-static {v0}, Ltt/xinjian/cn/ProjectFiles;->validatePath(Ljava/lang/String;)V
    :try_end_0
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_0} :catch_2

    .line 290
    invoke-virtual {v13}, Ljava/io/File;->length()J

    move-result-wide v15

    add-long/2addr v8, v15

    .line 291
    invoke-virtual {v1, v11}, Ltt/xinjian/cn/GitWorkspace$Job;->update(I)V

    .line 292
    new-instance v10, Lorg/json/JSONArray;

    invoke-direct {v10}, Lorg/json/JSONArray;-><init>()V

    .line 293
    :try_start_1
    new-instance v15, Ljava/io/BufferedReader;

    new-instance v12, Ljava/io/InputStreamReader;

    new-instance v6, Ljava/io/FileInputStream;

    invoke-direct {v6, v13}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V

    sget-object v13, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    .line 294
    invoke-virtual {v13}, Ljava/nio/charset/Charset;->newDecoder()Ljava/nio/charset/CharsetDecoder;

    move-result-object v13

    invoke-direct {v12, v6, v13}, Ljava/io/InputStreamReader;-><init>(Ljava/io/InputStream;Ljava/nio/charset/CharsetDecoder;)V

    invoke-direct {v15, v12}, Ljava/io/BufferedReader;-><init>(Ljava/io/Reader;)V
    :try_end_1
    .catch Ljava/nio/charset/CharacterCodingException; {:try_start_1 .. :try_end_1} :catch_1

    .line 296
    nop

    .line 297
    const/4 v6, 0x0

    .line 298
    :goto_3
    :try_start_2
    invoke-virtual {v15}, Ljava/io/BufferedReader;->readLine()Ljava/lang/String;

    move-result-object v12

    if-eqz v12, :cond_e

    .line 299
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

    .line 293
    :catchall_0
    move-exception v0

    move-object v1, v0

    move-object/from16 v17, v2

    goto/16 :goto_9

    .line 300
    :cond_b
    :goto_4
    const/4 v13, 0x0

    :try_start_4
    invoke-virtual {v12, v13}, Ljava/lang/String;->indexOf(I)I

    move-result v17

    if-ltz v17, :cond_c

    move-object/from16 v17, v2

    goto :goto_6

    .line 301
    :cond_c
    invoke-virtual {v2, v12}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object v13

    .line 302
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

    .line 303
    invoke-virtual {v13}, Ljava/util/regex/Matcher;->start()I

    move-result v11

    add-int/lit8 v11, v11, -0x2c

    const/4 v1, 0x0

    invoke-static {v1, v11}, Ljava/lang/Math;->max(II)I

    move-result v11

    .line 304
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

    .line 305
    invoke-virtual {v12, v11}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v11

    const/16 v12, 0xc8

    invoke-static {v11, v12}, Ltt/xinjian/cn/GitWorkspace;->shortText(Ljava/lang/String;I)Ljava/lang/String;

    move-result-object v11

    invoke-virtual {v1, v2, v11}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v1

    .line 304
    invoke-virtual {v10, v1}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;

    goto :goto_5

    .line 302
    :cond_d
    move-object/from16 v17, v2

    .line 307
    :goto_5
    move-object/from16 v1, p0

    move-object/from16 v2, v17

    const/4 v11, 0x1

    goto :goto_3

    .line 298
    :cond_e
    move-object/from16 v17, v2

    const/4 v11, 0x0

    .line 308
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

    .line 293
    :catchall_1
    move-exception v0

    goto :goto_8

    .line 309
    :cond_f
    :try_start_6
    invoke-virtual {v15}, Ljava/io/BufferedReader;->close()V
    :try_end_6
    .catch Ljava/nio/charset/CharacterCodingException; {:try_start_6 .. :try_end_6} :catch_0

    goto :goto_b

    :catch_0
    move-exception v0

    goto :goto_b

    .line 293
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

    .line 309
    :catch_1
    move-exception v0

    move-object/from16 v17, v2

    .line 310
    :goto_b
    move-object/from16 v1, p0

    move v0, v14

    move-object/from16 v2, v17

    const/4 v6, 0x0

    goto/16 :goto_1

    .line 289
    :catch_2
    move-exception v0

    move-object/from16 v17, v2

    goto :goto_c

    .line 286
    :cond_10
    move-object/from16 v17, v2

    .line 273
    :goto_c
    move-object/from16 v1, p0

    move v0, v14

    move-object/from16 v2, v17

    const/4 v6, 0x0

    goto/16 :goto_1

    .line 311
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

    .line 259
    :cond_12
    const-string v0, "\u641c\u7d22\u76ee\u5f55\u4e0d\u5b58\u5728\u3002"

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object v0

    throw v0

    .line 254
    :cond_13
    const-string v0, "\u8bf7\u8f93\u5165 1 \u5230 128 \u5b57\u7684\u641c\u7d22\u8bcd\u3002"

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object v0

    throw v0
.end method

.method private static sensitive(Ljava/lang/String;)Z
    .locals 0

    .line 477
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

    .line 622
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

    .line 623
    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v2

    if-eqz v2, :cond_0

    invoke-virtual {p1}, Ljava/lang/String;->isEmpty()Z

    move-result v2

    if-eqz v2, :cond_0

    return-void

    .line 624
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

    .line 625
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v2

    const/16 v3, 0xc8

    if-gt v2, v3, :cond_1

    const-string v2, "[^\\s<>@]+@[^\\s<>@]+"

    invoke-virtual {p1, v2}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v2

    if-eqz v2, :cond_1

    .line 626
    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object p0

    .line 627
    const-string v2, "name"

    const-string v3, "user"

    const/4 v4, 0x0

    invoke-virtual {p0, v3, v4, v2, v0}, Lorg/eclipse/jgit/lib/StoredConfig;->setString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 628
    invoke-virtual {p0, v3, v4, v1, p1}, Lorg/eclipse/jgit/lib/StoredConfig;->setString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 629
    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/StoredConfig;->save()V

    .line 630
    return-void

    .line 625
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

    .line 920
    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object p0

    .line 921
    const-string v0, "remote"

    const-string v1, "origin"

    const-string v2, "url"

    invoke-virtual {p0, v0, v1, v2}, Lorg/eclipse/jgit/lib/StoredConfig;->getString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {p1, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-nez v3, :cond_0

    .line 922
    const-string v3, "fetchedAt"

    const-string v4, "xinjian"

    const/4 v5, 0x0

    invoke-virtual {p0, v4, v5, v3}, Lorg/eclipse/jgit/lib/StoredConfig;->unset(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 923
    const-string v3, "fetchedRefs"

    invoke-virtual {p0, v4, v5, v3}, Lorg/eclipse/jgit/lib/StoredConfig;->unset(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 925
    :cond_0
    invoke-virtual {p0, v0, v1, v2, p1}, Lorg/eclipse/jgit/lib/StoredConfig;->setString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 926
    const-string p1, "fetch"

    const-string v2, "+refs/heads/*:refs/remotes/origin/*"

    invoke-virtual {p0, v0, v1, p1, v2}, Lorg/eclipse/jgit/lib/StoredConfig;->setString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 927
    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/StoredConfig;->save()V

    .line 928
    return-void
.end method

.method private static setUpstream(Lorg/eclipse/jgit/lib/Repository;Ljava/lang/String;Ljava/lang/String;)V
    .locals 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 937
    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object p0

    .line 938
    const-string v0, "remote"

    const-string v1, "origin"

    const-string v2, "branch"

    invoke-virtual {p0, v2, p1, v0, v1}, Lorg/eclipse/jgit/lib/StoredConfig;->setString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 939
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

    .line 940
    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/StoredConfig;->save()V

    .line 941
    return-void
.end method

.method private static shortText(Ljava/lang/String;I)Ljava/lang/String;
    .locals 1

    .line 654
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

    .line 729
    const-string v0, "commit"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->path(Lorg/json/JSONObject;)Ljava/lang/String;

    move-result-object v1

    .line 730
    new-instance v2, Lorg/eclipse/jgit/revwalk/RevWalk;

    invoke-direct {v2, p0}, Lorg/eclipse/jgit/revwalk/RevWalk;-><init>(Lorg/eclipse/jgit/lib/Repository;)V

    .line 731
    :try_start_0
    invoke-virtual {p1, v0}, Lorg/json/JSONObject;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    invoke-static {v2, p1}, Ltt/xinjian/cn/GitWorkspace;->commit(Lorg/eclipse/jgit/revwalk/RevWalk;Ljava/lang/String;)Lorg/eclipse/jgit/revwalk/RevCommit;

    move-result-object p1

    .line 732
    invoke-virtual {p1}, Lorg/eclipse/jgit/revwalk/RevCommit;->getTree()Lorg/eclipse/jgit/revwalk/RevTree;

    move-result-object v3

    invoke-static {p0, v1, v3}, Lorg/eclipse/jgit/treewalk/TreeWalk;->forPath(Lorg/eclipse/jgit/lib/Repository;Ljava/lang/String;Lorg/eclipse/jgit/revwalk/RevTree;)Lorg/eclipse/jgit/treewalk/TreeWalk;

    move-result-object v3
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_2

    .line 733
    if-eqz v3, :cond_3

    const/4 v4, 0x0

    :try_start_1
    invoke-virtual {v3, v4}, Lorg/eclipse/jgit/treewalk/TreeWalk;->getFileMode(I)Lorg/eclipse/jgit/lib/FileMode;

    move-result-object v5

    sget-object v6, Lorg/eclipse/jgit/lib/FileMode;->REGULAR_FILE:Lorg/eclipse/jgit/lib/FileMode;

    if-eq v5, v6, :cond_0

    .line 734
    invoke-virtual {v3, v4}, Lorg/eclipse/jgit/treewalk/TreeWalk;->getFileMode(I)Lorg/eclipse/jgit/lib/FileMode;

    move-result-object v5

    sget-object v6, Lorg/eclipse/jgit/lib/FileMode;->EXECUTABLE_FILE:Lorg/eclipse/jgit/lib/FileMode;

    if-ne v5, v6, :cond_3

    .line 735
    :cond_0
    invoke-virtual {v3, v4}, Lorg/eclipse/jgit/treewalk/TreeWalk;->getObjectId(I)Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object v4

    const/4 v5, 0x3

    invoke-virtual {p0, v4, v5}, Lorg/eclipse/jgit/lib/Repository;->open(Lorg/eclipse/jgit/lib/AnyObjectId;I)Lorg/eclipse/jgit/lib/ObjectLoader;

    move-result-object p0

    const v4, 0x28000

    invoke-virtual {p0, v4}, Lorg/eclipse/jgit/lib/ObjectLoader;->getBytes(I)[B

    move-result-object p0

    .line 736
    invoke-static {p0}, Lorg/eclipse/jgit/diff/RawText;->isBinary([B)Z

    move-result v4

    if-nez v4, :cond_2

    .line 737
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

    .line 738
    invoke-virtual {v1}, Ljava/nio/charset/Charset;->newDecoder()Ljava/nio/charset/CharsetDecoder;

    move-result-object v1

    invoke-static {p0}, Ljava/nio/ByteBuffer;->wrap([B)Ljava/nio/ByteBuffer;

    move-result-object p0

    invoke-virtual {v1, p0}, Ljava/nio/charset/CharsetDecoder;->decode(Ljava/nio/ByteBuffer;)Ljava/nio/CharBuffer;

    move-result-object p0

    invoke-virtual {p0}, Ljava/nio/CharBuffer;->toString()Ljava/lang/String;

    move-result-object p0

    .line 737
    invoke-virtual {p1, v0, p0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object p0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 739
    if-eqz v3, :cond_1

    :try_start_2
    invoke-virtual {v3}, Lorg/eclipse/jgit/treewalk/TreeWalk;->close()V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    .line 740
    :cond_1
    invoke-virtual {v2}, Lorg/eclipse/jgit/revwalk/RevWalk;->close()V

    .line 737
    return-object p0

    .line 736
    :cond_2
    :try_start_3
    const-string p0, "\u4e8c\u8fdb\u5236\u5185\u5bb9\u65e0\u6cd5\u5728\u9762\u677f\u5185\u9884\u89c8\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0

    .line 734
    :cond_3
    const-string p0, "\u6b64\u7248\u672c\u6ca1\u6709\u8be5\u6587\u4ef6\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    .line 732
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

    .line 730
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

    .line 842
    new-instance v0, Ljava/io/File;

    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Git;->getRepository()Lorg/eclipse/jgit/lib/Repository;

    move-result-object v1

    invoke-virtual {v1}, Lorg/eclipse/jgit/lib/Repository;->getWorkTree()Ljava/io/File;

    move-result-object v1

    invoke-direct {v0, v1, p1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    .line 843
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

    .line 844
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

    .line 845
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

    .line 846
    return-void

    .line 844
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

    .line 588
    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/Repository;->getIndexFile()Ljava/io/File;

    move-result-object p0

    invoke-virtual {p0}, Ljava/io/File;->toPath()Ljava/nio/file/Path;

    move-result-object p0

    invoke-static {p0}, Ljava/nio/file/Files;->readAllBytes(Ljava/nio/file/Path;)[B

    move-result-object p0

    .line 589
    const-string v0, "SHA-256"

    invoke-static {v0}, Ljava/security/MessageDigest;->getInstance(Ljava/lang/String;)Ljava/security/MessageDigest;

    move-result-object v0

    invoke-virtual {v0, p0}, Ljava/security/MessageDigest;->digest([B)[B

    move-result-object p0

    .line 590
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

    .line 581
    new-instance v0, Ljava/util/TreeSet;

    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Status;->getAdded()Ljava/util/Set;

    move-result-object v1

    invoke-direct {v0, v1}, Ljava/util/TreeSet;-><init>(Ljava/util/Collection;)V

    .line 582
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Status;->getChanged()Ljava/util/Set;

    move-result-object v1

    invoke-interface {v0, v1}, Ljava/util/Set;->addAll(Ljava/util/Collection;)Z

    .line 583
    invoke-virtual {p0}, Lorg/eclipse/jgit/api/Status;->getRemoved()Ljava/util/Set;

    move-result-object p0

    invoke-interface {v0, p0}, Ljava/util/Set;->addAll(Ljava/util/Collection;)Z

    .line 584
    return-object v0
.end method

.method private static status(Lorg/eclipse/jgit/api/Git;)Lorg/json/JSONObject;
    .locals 17
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 594
    invoke-virtual/range {p0 .. p0}, Lorg/eclipse/jgit/api/Git;->getRepository()Lorg/eclipse/jgit/lib/Repository;

    move-result-object v0

    .line 595
    invoke-virtual/range {p0 .. p0}, Lorg/eclipse/jgit/api/Git;->status()Lorg/eclipse/jgit/api/StatusCommand;

    move-result-object v1

    invoke-virtual {v1}, Lorg/eclipse/jgit/api/StatusCommand;->call()Lorg/eclipse/jgit/api/Status;

    move-result-object v1

    .line 596
    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->getBranch()Ljava/lang/String;

    move-result-object v2

    .line 597
    invoke-static {v0, v2}, Lorg/eclipse/jgit/lib/BranchTrackingStatus;->of(Lorg/eclipse/jgit/lib/Repository;Ljava/lang/String;)Lorg/eclipse/jgit/lib/BranchTrackingStatus;

    move-result-object v3

    .line 598
    new-instance v4, Ljava/util/TreeSet;

    invoke-direct {v4}, Ljava/util/TreeSet;-><init>()V

    .line 599
    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->readDirCache()Lorg/eclipse/jgit/dircache/DirCache;

    move-result-object v5

    .line 600
    const/4 v6, 0x0

    const/4 v7, 0x0

    :goto_0
    invoke-virtual {v5}, Lorg/eclipse/jgit/dircache/DirCache;->getEntryCount()I

    move-result v8

    if-ge v7, v8, :cond_1

    .line 601
    invoke-virtual {v5, v7}, Lorg/eclipse/jgit/dircache/DirCache;->getEntry(I)Lorg/eclipse/jgit/dircache/DirCacheEntry;

    move-result-object v8

    invoke-virtual {v8}, Lorg/eclipse/jgit/dircache/DirCacheEntry;->getPathString()Ljava/lang/String;

    move-result-object v8

    .line 602
    invoke-static {v8}, Ltt/xinjian/cn/GitWorkspace;->sensitive(Ljava/lang/String;)Z

    move-result v9

    if-eqz v9, :cond_0

    invoke-interface {v4, v8}, Ljava/util/Set;->add(Ljava/lang/Object;)Z

    .line 600
    :cond_0
    add-int/lit8 v7, v7, 0x1

    goto :goto_0

    .line 604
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

    .line 605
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

    .line 606
    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object v8

    const-string v9, "xinjian"

    const/4 v10, 0x0

    const-string v11, "githubAuth"

    invoke-virtual {v8, v9, v10, v11, v6}, Lorg/eclipse/jgit/lib/StoredConfig;->getBoolean(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Z)Z

    move-result v8

    invoke-virtual {v5, v11, v8}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v5

    .line 607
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

    .line 608
    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object v11

    const-string v12, "merge"

    invoke-virtual {v11, v7, v2, v12}, Lorg/eclipse/jgit/lib/StoredConfig;->getString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    const-string v7, "upstream"

    invoke-virtual {v5, v7, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v2

    .line 609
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

    .line 610
    invoke-virtual {v0}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object v5

    const-string v7, "fetchedRefs"

    invoke-virtual {v5, v9, v10, v7, v6}, Lorg/eclipse/jgit/lib/StoredConfig;->getInt(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;I)I

    move-result v5

    invoke-virtual {v2, v7, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v2

    .line 611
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

    .line 612
    if-nez v3, :cond_4

    goto :goto_3

    :cond_4
    invoke-virtual {v3}, Lorg/eclipse/jgit/lib/BranchTrackingStatus;->getBehindCount()I

    move-result v6

    :goto_3
    const-string v3, "behind"

    invoke-virtual {v2, v3, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;I)Lorg/json/JSONObject;

    move-result-object v2

    .line 613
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

    .line 614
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

    .line 615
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

    .line 616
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

    .line 617
    invoke-static {v4}, Ltt/xinjian/cn/GitWorkspace;->array(Ljava/util/Collection;)Lorg/json/JSONArray;

    move-result-object v3

    const-string v4, "sensitive"

    invoke-virtual {v2, v4, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v2

    .line 618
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

    .line 604
    return-object v0
.end method

.method private sync(Lorg/eclipse/jgit/api/Git;Lorg/json/JSONObject;Ltt/xinjian/cn/GitWorkspace$Job;)Lorg/json/JSONObject;
    .locals 22
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 953
    move-object/from16 v0, p2

    move-object/from16 v1, p3

    invoke-virtual/range {p1 .. p1}, Lorg/eclipse/jgit/api/Git;->getRepository()Lorg/eclipse/jgit/lib/Repository;

    move-result-object v2

    .line 954
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object v3

    const-string v4, "remote"

    const-string v5, "origin"

    const-string v6, "url"

    invoke-virtual {v3, v4, v5, v6}, Lorg/eclipse/jgit/lib/StoredConfig;->getString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    .line 955
    if-eqz v3, :cond_17

    .line 956
    invoke-static {v3}, Ltt/xinjian/cn/GitWorkspace;->remoteUrl(Ljava/lang/String;)Ljava/lang/String;

    .line 957
    new-instance v4, Ljava/net/URI;

    invoke-direct {v4, v3}, Ljava/net/URI;-><init>(Ljava/lang/String;)V

    invoke-virtual {v4}, Ljava/net/URI;->getHost()Ljava/lang/String;

    move-result-object v4

    const-string v7, "github.com"

    invoke-virtual {v7, v4}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result v4

    .line 958
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object v7

    const-string v8, "xinjian"

    const/4 v9, 0x0

    const-string v10, "githubAuth"

    const/4 v11, 0x0

    invoke-virtual {v7, v8, v9, v10, v11}, Lorg/eclipse/jgit/lib/StoredConfig;->getBoolean(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Z)Z

    move-result v7

    .line 959
    iget-object v12, v1, Ltt/xinjian/cn/GitWorkspace$Job;->operation:Ljava/lang/String;

    const-string v13, "push"

    invoke-virtual {v13, v12}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v12

    .line 960
    const/4 v14, 0x1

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

    .line 961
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

    .line 962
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

    .line 963
    :goto_5
    iget-object v10, v1, Ltt/xinjian/cn/GitWorkspace$Job;->operation:Ljava/lang/String;

    invoke-virtual {v13, v10}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v10

    const-string v13, ":"

    const-string v15, "target"

    const-string v9, "branch"

    const-string v12, "refs/heads/"

    if-eqz v10, :cond_d

    .line 964
    invoke-static {v2}, Ltt/xinjian/cn/GitWorkspace;->localBranch(Lorg/eclipse/jgit/lib/Repository;)Ljava/lang/String;

    move-result-object v8

    .line 965
    invoke-virtual {v0, v15, v8}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v10

    invoke-static {v10}, Ltt/xinjian/cn/GitWorkspace;->branch(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v10

    .line 966
    invoke-virtual {v0, v6}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v3, v6}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_c

    invoke-virtual {v0, v9}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v8, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_c

    .line 967
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/Repository;->getFullBranch()Ljava/lang/String;

    move-result-object v3

    new-instance v6, Ljava/lang/StringBuilder;

    invoke-direct {v6}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v6, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v3, v6}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_c

    const-string v3, "HEAD"

    invoke-virtual {v2, v3}, Lorg/eclipse/jgit/lib/Repository;->resolve(Ljava/lang/String;)Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object v6

    if-eqz v6, :cond_c

    .line 970
    invoke-virtual/range {p3 .. p3}, Ltt/xinjian/cn/GitWorkspace$Job;->check()V

    .line 971
    new-instance v6, Ljava/lang/StringBuilder;

    invoke-direct {v6}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v6, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    .line 972
    nop

    .line 976
    nop

    .line 973
    invoke-virtual/range {p1 .. p1}, Lorg/eclipse/jgit/api/Git;->push()Lorg/eclipse/jgit/api/PushCommand;

    move-result-object v9

    invoke-virtual {v9, v5}, Lorg/eclipse/jgit/api/PushCommand;->setRemote(Ljava/lang/String;)Lorg/eclipse/jgit/api/PushCommand;

    move-result-object v5

    new-array v9, v14, [Lorg/eclipse/jgit/transport/RefSpec;

    new-instance v15, Lorg/eclipse/jgit/transport/RefSpec;

    new-instance v14, Ljava/lang/StringBuilder;

    invoke-direct {v14}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v14, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v12

    invoke-virtual {v12, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v12

    invoke-virtual {v12, v13}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v12

    invoke-virtual {v12, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v12

    invoke-virtual {v12}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v12

    invoke-direct {v15, v12}, Lorg/eclipse/jgit/transport/RefSpec;-><init>(Ljava/lang/String;)V

    aput-object v15, v9, v11

    invoke-virtual {v5, v9}, Lorg/eclipse/jgit/api/PushCommand;->setRefSpecs([Lorg/eclipse/jgit/transport/RefSpec;)Lorg/eclipse/jgit/api/PushCommand;

    move-result-object v5

    .line 974
    invoke-virtual {v5, v11}, Lorg/eclipse/jgit/api/PushCommand;->setForce(Z)Lorg/eclipse/jgit/api/PushCommand;

    move-result-object v5

    .line 975
    invoke-virtual {v5, v7}, Lorg/eclipse/jgit/api/PushCommand;->setCredentialsProvider(Lorg/eclipse/jgit/transport/CredentialsProvider;)Lorg/eclipse/jgit/api/GitCommand;

    move-result-object v5

    check-cast v5, Lorg/eclipse/jgit/api/PushCommand;

    .line 976
    const/16 v7, 0x19

    invoke-virtual {v5, v7}, Lorg/eclipse/jgit/api/PushCommand;->setTimeout(I)Lorg/eclipse/jgit/api/GitCommand;

    move-result-object v5

    check-cast v5, Lorg/eclipse/jgit/api/PushCommand;

    invoke-virtual {v5, v1}, Lorg/eclipse/jgit/api/PushCommand;->setProgressMonitor(Lorg/eclipse/jgit/lib/ProgressMonitor;)Lorg/eclipse/jgit/api/PushCommand;

    move-result-object v1

    new-instance v5, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda0;

    invoke-direct {v5}, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda0;-><init>()V

    invoke-virtual {v1, v5}, Lorg/eclipse/jgit/api/PushCommand;->setTransportConfigCallback(Lorg/eclipse/jgit/api/TransportConfigCallback;)Lorg/eclipse/jgit/api/GitCommand;

    move-result-object v1

    check-cast v1, Lorg/eclipse/jgit/api/PushCommand;

    invoke-virtual {v1}, Lorg/eclipse/jgit/api/PushCommand;->call()Ljava/lang/Iterable;

    move-result-object v1

    invoke-interface {v1}, Ljava/lang/Iterable;->iterator()Ljava/util/Iterator;

    move-result-object v1

    :goto_6
    invoke-interface {v1}, Ljava/util/Iterator;->hasNext()Z

    move-result v5

    if-eqz v5, :cond_9

    invoke-interface {v1}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v5

    check-cast v5, Lorg/eclipse/jgit/transport/PushResult;

    .line 977
    invoke-virtual {v5}, Lorg/eclipse/jgit/transport/PushResult;->getRemoteUpdates()Ljava/util/Collection;

    move-result-object v5

    invoke-interface {v5}, Ljava/util/Collection;->iterator()Ljava/util/Iterator;

    move-result-object v5

    :goto_7
    invoke-interface {v5}, Ljava/util/Iterator;->hasNext()Z

    move-result v7

    if-eqz v7, :cond_8

    invoke-interface {v5}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v7

    check-cast v7, Lorg/eclipse/jgit/transport/RemoteRefUpdate;

    .line 978
    invoke-virtual {v7}, Lorg/eclipse/jgit/transport/RemoteRefUpdate;->getStatus()Lorg/eclipse/jgit/transport/RemoteRefUpdate$Status;

    move-result-object v9

    sget-object v11, Lorg/eclipse/jgit/transport/RemoteRefUpdate$Status;->OK:Lorg/eclipse/jgit/transport/RemoteRefUpdate$Status;

    if-eq v9, v11, :cond_7

    invoke-virtual {v7}, Lorg/eclipse/jgit/transport/RemoteRefUpdate;->getStatus()Lorg/eclipse/jgit/transport/RemoteRefUpdate$Status;

    move-result-object v9

    sget-object v11, Lorg/eclipse/jgit/transport/RemoteRefUpdate$Status;->UP_TO_DATE:Lorg/eclipse/jgit/transport/RemoteRefUpdate$Status;

    if-ne v9, v11, :cond_6

    goto :goto_8

    .line 979
    :cond_6
    invoke-static {v7}, Ltt/xinjian/cn/GitWorkspace;->pushFailure(Lorg/eclipse/jgit/transport/RemoteRefUpdate;)Ljava/io/IOException;

    move-result-object v0

    throw v0

    .line 981
    :cond_7
    :goto_8
    nop

    .line 982
    const/4 v11, 0x1

    goto :goto_7

    .line 983
    :cond_8
    goto :goto_6

    .line 984
    :cond_9
    if-eqz v11, :cond_b

    .line 985
    const-string v1, "upstream"

    invoke-virtual {v0, v1}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_a

    invoke-static {v2, v8, v10}, Ltt/xinjian/cn/GitWorkspace;->setUpstream(Lorg/eclipse/jgit/lib/Repository;Ljava/lang/String;Ljava/lang/String;)V

    .line 986
    :cond_a
    invoke-static/range {p1 .. p1}, Ltt/xinjian/cn/GitWorkspace;->status(Lorg/eclipse/jgit/api/Git;)Lorg/json/JSONObject;

    move-result-object v0

    const-string v1, "pushedRef"

    invoke-virtual {v0, v1, v6}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    invoke-virtual {v2, v3}, Lorg/eclipse/jgit/lib/Repository;->resolve(Ljava/lang/String;)Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object v1

    invoke-virtual {v1}, Lorg/eclipse/jgit/lib/ObjectId;->name()Ljava/lang/String;

    move-result-object v1

    const-string v2, "pushedCommit"

    invoke-virtual {v0, v2, v1}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    return-object v0

    .line 984
    :cond_b
    const-string v0, "\u8fdc\u7a0b\u672a\u786e\u8ba4\u63a8\u9001\u7ed3\u679c\u3002\u8bf7 Fetch \u540e\u6838\u5bf9\u8fdc\u7a0b\u5206\u652f\u3002"

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object v0

    throw v0

    .line 968
    :cond_c
    const-string v0, "\u63a8\u9001\u76ee\u6807\u6709\u53d8\u5316\u6216\u5f53\u524d\u5206\u652f\u8fd8\u6ca1\u6709\u63d0\u4ea4\uff0c\u8bf7\u91cd\u65b0\u786e\u8ba4\u3002"

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object v0

    throw v0

    .line 988
    :cond_d
    const-string v3, "pull"

    iget-object v6, v1, Ltt/xinjian/cn/GitWorkspace$Job;->operation:Ljava/lang/String;

    invoke-virtual {v3, v6}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    .line 989
    if-eqz v3, :cond_e

    invoke-static {v2}, Ltt/xinjian/cn/GitWorkspace;->localBranch(Lorg/eclipse/jgit/lib/Repository;)Ljava/lang/String;

    move-result-object v6

    goto :goto_9

    :cond_e
    const-string v6, ""

    .line 990
    :goto_9
    if-eqz v3, :cond_f

    invoke-static/range {p1 .. p1}, Ltt/xinjian/cn/GitWorkspace;->clean(Lorg/eclipse/jgit/api/Git;)V

    .line 991
    :cond_f
    invoke-virtual {v0, v15}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v10

    invoke-virtual {v10}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v10

    .line 992
    invoke-virtual {v10}, Ljava/lang/String;->isEmpty()Z

    move-result v14

    if-nez v14, :cond_10

    invoke-static {v10}, Ltt/xinjian/cn/GitWorkspace;->branch(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v10

    .line 993
    :cond_10
    const-string v14, "merge"

    if-eqz v3, :cond_12

    invoke-virtual {v10}, Ljava/lang/String;->isEmpty()Z

    move-result v15

    if-eqz v15, :cond_12

    .line 994
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object v10

    invoke-virtual {v10, v9, v6, v14}, Lorg/eclipse/jgit/lib/StoredConfig;->getString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v10

    .line 995
    if-eqz v10, :cond_11

    invoke-virtual {v10, v12}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v15

    if-eqz v15, :cond_11

    .line 996
    invoke-virtual {v12}, Ljava/lang/String;->length()I

    move-result v15

    invoke-virtual {v10, v15}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v10

    invoke-static {v10}, Ltt/xinjian/cn/GitWorkspace;->branch(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v10

    goto :goto_a

    :cond_11
    move-object v10, v6

    .line 998
    :cond_12
    :goto_a
    invoke-virtual/range {p1 .. p1}, Lorg/eclipse/jgit/api/Git;->fetch()Lorg/eclipse/jgit/api/FetchCommand;

    move-result-object v15

    invoke-virtual {v15, v5}, Lorg/eclipse/jgit/api/FetchCommand;->setRemote(Ljava/lang/String;)Lorg/eclipse/jgit/api/FetchCommand;

    move-result-object v5

    const/16 v15, 0x19

    invoke-virtual {v5, v15}, Lorg/eclipse/jgit/api/FetchCommand;->setTimeout(I)Lorg/eclipse/jgit/api/GitCommand;

    move-result-object v5

    check-cast v5, Lorg/eclipse/jgit/api/FetchCommand;

    invoke-virtual {v5, v1}, Lorg/eclipse/jgit/api/FetchCommand;->setProgressMonitor(Lorg/eclipse/jgit/lib/ProgressMonitor;)Lorg/eclipse/jgit/api/FetchCommand;

    move-result-object v5

    .line 999
    invoke-virtual {v5, v7}, Lorg/eclipse/jgit/api/FetchCommand;->setCredentialsProvider(Lorg/eclipse/jgit/transport/CredentialsProvider;)Lorg/eclipse/jgit/api/GitCommand;

    move-result-object v5

    check-cast v5, Lorg/eclipse/jgit/api/FetchCommand;

    new-instance v7, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda0;

    invoke-direct {v7}, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda0;-><init>()V

    .line 1000
    invoke-virtual {v5, v7}, Lorg/eclipse/jgit/api/FetchCommand;->setTransportConfigCallback(Lorg/eclipse/jgit/api/TransportConfigCallback;)Lorg/eclipse/jgit/api/GitCommand;

    move-result-object v5

    check-cast v5, Lorg/eclipse/jgit/api/FetchCommand;

    .line 1001
    invoke-virtual {v10}, Ljava/lang/String;->isEmpty()Z

    move-result v7

    if-nez v7, :cond_13

    const/4 v7, 0x1

    new-array v15, v7, [Lorg/eclipse/jgit/transport/RefSpec;

    new-instance v7, Lorg/eclipse/jgit/transport/RefSpec;

    new-instance v11, Ljava/lang/StringBuilder;

    invoke-direct {v11}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "+refs/heads/"

    invoke-virtual {v11, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v13}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v11, "refs/remotes/"

    invoke-virtual {v1, v11}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v11, "origin/"

    invoke-virtual {v1, v11}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v7, v1}, Lorg/eclipse/jgit/transport/RefSpec;-><init>(Ljava/lang/String;)V

    const/4 v1, 0x0

    aput-object v7, v15, v1

    invoke-virtual {v5, v15}, Lorg/eclipse/jgit/api/FetchCommand;->setRefSpecs([Lorg/eclipse/jgit/transport/RefSpec;)Lorg/eclipse/jgit/api/FetchCommand;

    .line 1002
    :cond_13
    invoke-virtual {v5}, Lorg/eclipse/jgit/api/FetchCommand;->call()Lorg/eclipse/jgit/transport/FetchResult;

    move-result-object v1

    .line 1003
    invoke-virtual/range {p3 .. p3}, Ltt/xinjian/cn/GitWorkspace$Job;->check()V

    .line 1004
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object v16

    const-string v19, "fetchedAt"

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v20

    const-string v17, "xinjian"

    const/16 v18, 0x0

    invoke-virtual/range {v16 .. v21}, Lorg/eclipse/jgit/lib/StoredConfig;->setLong(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;J)V

    .line 1005
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object v5

    invoke-virtual {v1}, Lorg/eclipse/jgit/transport/FetchResult;->getTrackingRefUpdates()Ljava/util/Collection;

    move-result-object v7

    invoke-interface {v7}, Ljava/util/Collection;->size()I

    move-result v7

    const-string v11, "fetchedRefs"

    const/4 v13, 0x0

    invoke-virtual {v5, v8, v13, v11, v7}, Lorg/eclipse/jgit/lib/StoredConfig;->setInt(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;I)V

    .line 1006
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object v5

    invoke-virtual {v5}, Lorg/eclipse/jgit/lib/StoredConfig;->save()V

    .line 1007
    if-nez v3, :cond_14

    invoke-static/range {p1 .. p1}, Ltt/xinjian/cn/GitWorkspace;->status(Lorg/eclipse/jgit/api/Git;)Lorg/json/JSONObject;

    move-result-object v0

    return-object v0

    .line 1008
    :cond_14
    invoke-virtual/range {p3 .. p3}, Ltt/xinjian/cn/GitWorkspace$Job;->seal()V

    .line 1009
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, "refs/remotes/origin/"

    invoke-virtual {v3, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    .line 1010
    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v5, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v1, v5}, Lorg/eclipse/jgit/transport/FetchResult;->getAdvertisedRef(Ljava/lang/String;)Lorg/eclipse/jgit/lib/Ref;

    move-result-object v1

    if-eqz v1, :cond_16

    invoke-virtual {v2, v3}, Lorg/eclipse/jgit/lib/Repository;->exactRef(Ljava/lang/String;)Lorg/eclipse/jgit/lib/Ref;

    move-result-object v1

    if-eqz v1, :cond_16

    .line 1013
    const-string v1, "mergeDiverged"

    invoke-virtual {v0, v1}, Lorg/json/JSONObject;->optBoolean(Ljava/lang/String;)Z

    move-result v0

    const/4 v1, 0x1

    xor-int/2addr v0, v1

    move-object/from16 v1, p1

    invoke-static {v1, v3, v0}, Ltt/xinjian/cn/GitWorkspace;->merge(Lorg/eclipse/jgit/api/Git;Ljava/lang/String;Z)Lorg/json/JSONObject;

    move-result-object v0

    .line 1014
    invoke-virtual {v2}, Lorg/eclipse/jgit/lib/Repository;->getConfig()Lorg/eclipse/jgit/lib/StoredConfig;

    move-result-object v3

    invoke-virtual {v3, v9, v6, v14}, Lorg/eclipse/jgit/lib/StoredConfig;->getString(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v3

    if-nez v3, :cond_15

    const-string v3, "ALREADY_UP_TO_DATE"

    const-string v5, "FAST_FORWARD"

    filled-new-array {v3, v5}, [Ljava/lang/String;

    move-result-object v3

    .line 1015
    invoke-static {v3}, Ljava/util/Arrays;->asList([Ljava/lang/Object;)Ljava/util/List;

    move-result-object v3

    const-string v5, "mergeResult"

    invoke-virtual {v0, v5}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v7

    invoke-interface {v3, v7}, Ljava/util/List;->contains(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_15

    .line 1016
    invoke-static {v2, v6, v10}, Ltt/xinjian/cn/GitWorkspace;->setUpstream(Lorg/eclipse/jgit/lib/Repository;Ljava/lang/String;Ljava/lang/String;)V

    .line 1017
    invoke-static/range {p1 .. p1}, Ltt/xinjian/cn/GitWorkspace;->status(Lorg/eclipse/jgit/api/Git;)Lorg/json/JSONObject;

    move-result-object v1

    invoke-virtual {v0, v5}, Lorg/json/JSONObject;->optString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v1, v5, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v0

    return-object v0

    .line 1019
    :cond_15
    return-object v0

    .line 1011
    :cond_16
    const-string v0, "\u672a\u627e\u5230\u6240\u9009 origin \u5206\u652f\u3002"

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object v0

    throw v0

    .line 955
    :cond_17
    move-object/from16 v4, p0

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

    .line 668
    if-nez p1, :cond_0

    new-instance p0, Lorg/eclipse/jgit/treewalk/EmptyTreeIterator;

    invoke-direct {p0}, Lorg/eclipse/jgit/treewalk/EmptyTreeIterator;-><init>()V

    return-object p0

    .line 669
    :cond_0
    new-instance v0, Lorg/eclipse/jgit/treewalk/CanonicalTreeParser;

    invoke-direct {v0}, Lorg/eclipse/jgit/treewalk/CanonicalTreeParser;-><init>()V

    .line 670
    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/Repository;->newObjectReader()Lorg/eclipse/jgit/lib/ObjectReader;

    move-result-object p0

    :try_start_0
    invoke-virtual {v0, p0, p1}, Lorg/eclipse/jgit/treewalk/CanonicalTreeParser;->reset(Lorg/eclipse/jgit/lib/ObjectReader;Lorg/eclipse/jgit/lib/AnyObjectId;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    if-eqz p0, :cond_1

    invoke-virtual {p0}, Lorg/eclipse/jgit/lib/ObjectReader;->close()V

    .line 671
    :cond_1
    return-object v0

    .line 670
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

    .line 454
    nop

    .line 455
    nop

    .line 456
    new-instance v0, Ljava/util/HashMap;

    invoke-direct {v0}, Ljava/util/HashMap;-><init>()V

    .line 457
    new-instance v1, Lorg/eclipse/jgit/treewalk/TreeWalk;

    invoke-direct {v1, p0}, Lorg/eclipse/jgit/treewalk/TreeWalk;-><init>(Lorg/eclipse/jgit/lib/Repository;)V

    .line 458
    :try_start_0
    invoke-virtual {v1, p1}, Lorg/eclipse/jgit/treewalk/TreeWalk;->addTree(Lorg/eclipse/jgit/lib/AnyObjectId;)I

    .line 459
    const/4 p1, 0x1

    invoke-virtual {v1, p1}, Lorg/eclipse/jgit/treewalk/TreeWalk;->setRecursive(Z)V

    const-wide/16 v2, 0x0

    const/4 v4, 0x0

    const/4 v5, 0x0

    .line 460
    :goto_0
    invoke-virtual {v1}, Lorg/eclipse/jgit/treewalk/TreeWalk;->next()Z

    move-result v6

    if-eqz v6, :cond_3

    .line 461
    invoke-virtual {v1}, Lorg/eclipse/jgit/treewalk/TreeWalk;->getPathString()Ljava/lang/String;

    move-result-object v6

    .line 462
    invoke-static {v6}, Ltt/xinjian/cn/ProjectFiles;->validatePath(Ljava/lang/String;)V

    .line 463
    invoke-virtual {v1, v4}, Lorg/eclipse/jgit/treewalk/TreeWalk;->getFileMode(I)Lorg/eclipse/jgit/lib/FileMode;

    move-result-object v7

    .line 464
    sget-object v8, Lorg/eclipse/jgit/lib/FileMode;->REGULAR_FILE:Lorg/eclipse/jgit/lib/FileMode;

    if-eq v7, v8, :cond_1

    sget-object v8, Lorg/eclipse/jgit/lib/FileMode;->EXECUTABLE_FILE:Lorg/eclipse/jgit/lib/FileMode;

    if-ne v7, v8, :cond_0

    goto :goto_1

    .line 465
    :cond_0
    const-string p0, "\u4ed3\u5e93\u5305\u542b\u7b26\u53f7\u94fe\u63a5\u6216\u5b50\u6a21\u5757\uff0c\u65e0\u6cd5\u68c0\u51fa\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0

    .line 467
    :cond_1
    :goto_1
    invoke-static {v0, v6}, Ltt/xinjian/cn/ProjectFiles;->rejectCaseConflict(Ljava/util/Map;Ljava/lang/String;)V

    .line 468
    invoke-virtual {v1, v4}, Lorg/eclipse/jgit/treewalk/TreeWalk;->getObjectId(I)Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object v6

    const/4 v7, 0x3

    invoke-virtual {p0, v6, v7}, Lorg/eclipse/jgit/lib/Repository;->open(Lorg/eclipse/jgit/lib/AnyObjectId;I)Lorg/eclipse/jgit/lib/ObjectLoader;

    move-result-object v6

    invoke-virtual {v6}, Lorg/eclipse/jgit/lib/ObjectLoader;->getSize()J

    move-result-wide v6

    .line 469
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

    .line 472
    goto :goto_0

    .line 470
    :cond_2
    const-string p0, "\u5de5\u4f5c\u533a\u9650 4096 \u9879\u300164 MiB\uff0c\u5355\u6587\u4ef6\u9650 8 MiB\u3002"

    invoke-static {p0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p0

    throw p0
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 473
    :cond_3
    invoke-virtual {v1}, Lorg/eclipse/jgit/treewalk/TreeWalk;->close()V

    .line 474
    return-void

    .line 457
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

    .line 487
    move-object/from16 v0, p0

    .line 488
    nop

    .line 489
    new-instance v1, Ljava/util/HashSet;

    invoke-direct {v1}, Ljava/util/HashSet;-><init>()V

    new-instance v2, Ljava/util/HashSet;

    invoke-direct {v2}, Ljava/util/HashSet;-><init>()V

    .line 490
    new-instance v3, Lorg/eclipse/jgit/revwalk/RevWalk;

    invoke-direct {v3, v0}, Lorg/eclipse/jgit/revwalk/RevWalk;-><init>(Lorg/eclipse/jgit/lib/Repository;)V

    .line 491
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

    .line 492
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

    .line 495
    invoke-interface {v5}, Lorg/eclipse/jgit/lib/Ref;->getObjectId()Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object v5

    invoke-virtual {v3, v5}, Lorg/eclipse/jgit/revwalk/RevWalk;->parseCommit(Lorg/eclipse/jgit/lib/AnyObjectId;)Lorg/eclipse/jgit/revwalk/RevCommit;

    move-result-object v5

    .line 496
    invoke-virtual {v5}, Lorg/eclipse/jgit/revwalk/RevCommit;->getTree()Lorg/eclipse/jgit/revwalk/RevTree;

    move-result-object v6

    invoke-static {v0, v6}, Ltt/xinjian/cn/GitWorkspace;->validateTree(Lorg/eclipse/jgit/lib/Repository;Lorg/eclipse/jgit/lib/ObjectId;)V

    .line 497
    invoke-virtual {v3, v5}, Lorg/eclipse/jgit/revwalk/RevWalk;->markStart(Lorg/eclipse/jgit/revwalk/RevCommit;)V

    .line 498
    goto :goto_0

    .line 493
    :cond_0
    const-string v0, "Git \u5386\u53f2\u5305\u542b\u65e0\u6548\u5f15\u7528\u3002"

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object v0

    throw v0

    .line 499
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

    .line 500
    const/4 v11, 0x1

    add-int/2addr v8, v11

    const/16 v12, 0x1388

    if-gt v8, v12, :cond_d

    .line 501
    invoke-virtual {v10}, Lorg/eclipse/jgit/revwalk/RevCommit;->getTree()Lorg/eclipse/jgit/revwalk/RevTree;

    move-result-object v12

    invoke-virtual {v12}, Lorg/eclipse/jgit/revwalk/RevTree;->copy()Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object v12

    invoke-interface {v1, v12}, Ljava/util/Set;->add(Ljava/lang/Object;)Z

    move-result v12

    if-nez v12, :cond_2

    goto :goto_1

    .line 502
    :cond_2
    new-instance v12, Lorg/eclipse/jgit/treewalk/TreeWalk;

    invoke-direct {v12, v0}, Lorg/eclipse/jgit/treewalk/TreeWalk;-><init>(Lorg/eclipse/jgit/lib/Repository;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_4

    .line 503
    :try_start_1
    invoke-virtual {v10}, Lorg/eclipse/jgit/revwalk/RevCommit;->getTree()Lorg/eclipse/jgit/revwalk/RevTree;

    move-result-object v10

    invoke-virtual {v12, v10}, Lorg/eclipse/jgit/treewalk/TreeWalk;->addTree(Lorg/eclipse/jgit/lib/AnyObjectId;)I

    .line 504
    invoke-virtual {v12, v11}, Lorg/eclipse/jgit/treewalk/TreeWalk;->setRecursive(Z)V

    .line 505
    :goto_2
    invoke-virtual {v12}, Lorg/eclipse/jgit/treewalk/TreeWalk;->next()Z

    move-result v10

    if-eqz v10, :cond_c

    .line 506
    add-int/lit8 v9, v9, 0x1

    const v10, 0x249f0

    if-gt v9, v10, :cond_b

    .line 507
    invoke-virtual {v12}, Lorg/eclipse/jgit/treewalk/TreeWalk;->getPathString()Ljava/lang/String;

    move-result-object v10

    .line 508
    invoke-static {v10}, Ltt/xinjian/cn/ProjectFiles;->validatePath(Ljava/lang/String;)V

    .line 509
    invoke-static {v10}, Ltt/xinjian/cn/ProjectFiles;->privateArchivePath(Ljava/lang/String;)Z

    move-result v10

    if-nez v10, :cond_a

    .line 510
    invoke-virtual {v12, v7}, Lorg/eclipse/jgit/treewalk/TreeWalk;->getFileMode(I)Lorg/eclipse/jgit/lib/FileMode;

    move-result-object v10

    .line 511
    sget-object v11, Lorg/eclipse/jgit/lib/FileMode;->REGULAR_FILE:Lorg/eclipse/jgit/lib/FileMode;

    if-eq v10, v11, :cond_4

    sget-object v11, Lorg/eclipse/jgit/lib/FileMode;->EXECUTABLE_FILE:Lorg/eclipse/jgit/lib/FileMode;

    if-ne v10, v11, :cond_3

    goto :goto_3

    .line 512
    :cond_3
    const-string v0, "Git \u5386\u53f2\u542b\u94fe\u63a5\u6216\u5b50\u6a21\u5757\uff0c\u8bf7\u4f7f\u7528\u4ec5\u6e90\u7801\u5907\u4efd\u3002"

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object v0

    throw v0

    .line 514
    :cond_4
    :goto_3
    invoke-virtual {v12, v7}, Lorg/eclipse/jgit/treewalk/TreeWalk;->getObjectId(I)Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object v10

    .line 515
    invoke-interface {v2, v10}, Ljava/util/Set;->add(Ljava/lang/Object;)Z

    move-result v11

    if-nez v11, :cond_5

    goto :goto_2

    .line 516
    :cond_5
    const/4 v11, 0x3

    invoke-virtual {v0, v10, v11}, Lorg/eclipse/jgit/lib/Repository;->open(Lorg/eclipse/jgit/lib/AnyObjectId;I)Lorg/eclipse/jgit/lib/ObjectLoader;

    move-result-object v10

    .line 517
    invoke-virtual {v10}, Lorg/eclipse/jgit/lib/ObjectLoader;->getSize()J

    move-result-wide v13

    .line 518
    const-wide/32 v15, 0x800000

    cmp-long v11, v13, v15

    if-gtz v11, :cond_9

    add-long/2addr v5, v13

    const-wide/32 v13, 0x4000000

    cmp-long v11, v5, v13

    if-gtz v11, :cond_9

    .line 519
    invoke-virtual {v10}, Lorg/eclipse/jgit/lib/ObjectLoader;->openStream()Lorg/eclipse/jgit/lib/ObjectStream;

    move-result-object v10
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_2

    .line 520
    :try_start_2
    invoke-static {v10}, Ltt/xinjian/cn/ProjectFiles;->containsCredential(Ljava/io/InputStream;)Z

    move-result v11
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_0

    if-nez v11, :cond_7

    .line 521
    if-eqz v10, :cond_6

    :try_start_3
    invoke-virtual {v10}, Ljava/io/InputStream;->close()V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_2

    .line 522
    :cond_6
    goto :goto_2

    .line 520
    :cond_7
    :try_start_4
    const-string v0, "Git \u5386\u53f2\u5339\u914d\u5230\u51ed\u636e\u683c\u5f0f\uff0c\u8bf7\u4f7f\u7528\u4ec5\u6e90\u7801\u5907\u4efd\u3002"

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object v0

    throw v0
    :try_end_4
    .catchall {:try_start_4 .. :try_end_4} :catchall_0

    .line 519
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

    .line 518
    :cond_9
    const-string v0, "Git \u5386\u53f2\u8d85\u51fa\u6821\u9a8c\u5bb9\u91cf\u3002"

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object v0

    throw v0

    .line 509
    :cond_a
    const-string v0, "Git \u5386\u53f2\u5305\u542b\u672c\u5730\u51ed\u636e\u6216\u7f13\u5b58\u8def\u5f84\uff0c\u8bf7\u4f7f\u7528\u4ec5\u6e90\u7801\u5907\u4efd\u3002"

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object v0

    throw v0

    .line 506
    :cond_b
    const-string v0, "Git \u5386\u53f2\u6587\u4ef6\u8fc7\u591a\uff0c\u8bf7\u4f7f\u7528\u4ec5\u6e90\u7801\u5907\u4efd\u3002"

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object v0

    throw v0
    :try_end_6
    .catchall {:try_start_6 .. :try_end_6} :catchall_2

    .line 523
    :cond_c
    :try_start_7
    invoke-virtual {v12}, Lorg/eclipse/jgit/treewalk/TreeWalk;->close()V
    :try_end_7
    .catchall {:try_start_7 .. :try_end_7} :catchall_4

    .line 524
    goto/16 :goto_1

    .line 502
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

    .line 500
    :cond_d
    const-string v0, "Git \u5386\u53f2\u8d85\u8fc7 5000 \u4e2a\u63d0\u4ea4\u3002"

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object v0

    throw v0
    :try_end_9
    .catchall {:try_start_9 .. :try_end_9} :catchall_4

    .line 525
    :cond_e
    invoke-virtual {v3}, Lorg/eclipse/jgit/revwalk/RevWalk;->close()V

    .line 526
    return-void

    .line 490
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


# virtual methods
.method declared-synchronized busy(Ljava/lang/String;)Z
    .locals 2

    monitor-enter p0

    .line 140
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

    .line 140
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

    .line 193
    :try_start_0
    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace;->jobs:Ljava/util/Map;

    invoke-interface {v0, p1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ltt/xinjian/cn/GitWorkspace$Job;

    .line 194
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

    .line 192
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

    .line 144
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

    .line 529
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

    .line 530
    const/4 v0, 0x1

    invoke-virtual {p1, v0}, Lorg/eclipse/jgit/storage/file/FileRepositoryBuilder;->setMustExist(Z)Lorg/eclipse/jgit/lib/BaseRepositoryBuilder;

    move-result-object p1

    check-cast p1, Lorg/eclipse/jgit/storage/file/FileRepositoryBuilder;

    invoke-virtual {p1}, Lorg/eclipse/jgit/storage/file/FileRepositoryBuilder;->build()Lorg/eclipse/jgit/lib/Repository;

    move-result-object p1

    .line 531
    :try_start_0
    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->localBranch(Lorg/eclipse/jgit/lib/Repository;)Ljava/lang/String;

    move-result-object v0

    .line 532
    const-string v1, "HEAD"

    invoke-virtual {p1, v1}, Lorg/eclipse/jgit/lib/Repository;->resolve(Ljava/lang/String;)Lorg/eclipse/jgit/lib/ObjectId;

    move-result-object v1

    if-eqz v1, :cond_2

    invoke-virtual {p1}, Lorg/eclipse/jgit/lib/Repository;->getRepositoryState()Lorg/eclipse/jgit/lib/RepositoryState;

    move-result-object v1

    sget-object v2, Lorg/eclipse/jgit/lib/RepositoryState;->SAFE:Lorg/eclipse/jgit/lib/RepositoryState;

    if-ne v1, v2, :cond_2

    .line 535
    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->historyRefs(Lorg/eclipse/jgit/lib/Repository;)Ljava/util/List;

    move-result-object v1

    .line 536
    invoke-static {p1, v1}, Ltt/xinjian/cn/GitWorkspace;->verifyHistory(Lorg/eclipse/jgit/lib/Repository;Ljava/util/List;)V

    .line 537
    new-instance v2, Lorg/eclipse/jgit/transport/BundleWriter;

    invoke-direct {v2, p1}, Lorg/eclipse/jgit/transport/BundleWriter;-><init>(Lorg/eclipse/jgit/lib/Repository;)V

    .line 538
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

    .line 539
    :cond_0
    new-instance v1, Ljava/io/FileOutputStream;

    invoke-direct {v1, p2}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_6

    .line 540
    :try_start_1
    new-instance p2, Ltt/xinjian/cn/GitWorkspace$3;

    invoke-direct {p2, p0, v1, p3, p4}, Ltt/xinjian/cn/GitWorkspace$3;-><init>(Ltt/xinjian/cn/GitWorkspace;Ljava/io/OutputStream;J)V
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_4

    .line 551
    :try_start_2
    new-instance p3, Ljava/io/BufferedOutputStream;

    invoke-direct {p3, p2}, Ljava/io/BufferedOutputStream;-><init>(Ljava/io/OutputStream;)V
    :try_end_2
    .catchall {:try_start_2 .. :try_end_2} :catchall_2

    .line 552
    :try_start_3
    sget-object p4, Lorg/eclipse/jgit/lib/NullProgressMonitor;->INSTANCE:Lorg/eclipse/jgit/lib/NullProgressMonitor;

    invoke-virtual {v2, p4, p3}, Lorg/eclipse/jgit/transport/BundleWriter;->writeBundle(Lorg/eclipse/jgit/lib/ProgressMonitor;Ljava/io/OutputStream;)V
    :try_end_3
    .catchall {:try_start_3 .. :try_end_3} :catchall_0

    .line 553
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

    .line 554
    nop

    .line 555
    if-eqz p1, :cond_1

    invoke-virtual {p1}, Lorg/eclipse/jgit/lib/Repository;->close()V

    .line 554
    :cond_1
    return-object v0

    .line 539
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

    .line 533
    :cond_2
    const-string p2, "\u9879\u76ee\u9700\u8981\u6709\u5df2\u63d0\u4ea4\u7684\u672c\u5730\u5206\u652f\u5e76\u5b8c\u6210\u6b63\u5728\u8fdb\u884c\u7684 Git \u64cd\u4f5c\u3002"

    invoke-static {p2}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p2

    throw p2
    :try_end_c
    .catchall {:try_start_c .. :try_end_c} :catchall_6

    .line 529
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

    .line 157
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

    .line 167
    const/4 v0, 0x1

    :try_start_0
    iget-object v1, p0, Ltt/xinjian/cn/GitWorkspace;->privateRoot:Ljava/io/File;

    invoke-static {v1}, Ltt/xinjian/cn/GitWorkspace;->configure(Ljava/io/File;)V

    .line 168
    invoke-virtual {p1}, Ltt/xinjian/cn/GitWorkspace$Job;->check()V

    .line 169
    invoke-direct {p0, p1, p2}, Ltt/xinjian/cn/GitWorkspace;->run(Ltt/xinjian/cn/GitWorkspace$Job;Lorg/json/JSONObject;)Ljava/lang/Object;

    move-result-object p2

    iput-object p2, p1, Ltt/xinjian/cn/GitWorkspace$Job;->result:Ljava/lang/Object;
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_1
    .catch Ljava/lang/LinkageError; {:try_start_0 .. :try_end_0} :catch_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 173
    if-eqz p3, :cond_0

    goto :goto_1

    :catchall_0
    move-exception p2

    goto :goto_2

    .line 170
    :catch_0
    move-exception p2

    goto :goto_0

    :catch_1
    move-exception p2

    .line 171
    :goto_0
    :try_start_1
    invoke-static {p1, p2}, Ltt/xinjian/cn/GitWorkspace;->message(Ltt/xinjian/cn/GitWorkspace$Job;Ljava/lang/Throwable;)Ljava/lang/String;

    move-result-object p2

    iput-object p2, p1, Ltt/xinjian/cn/GitWorkspace$Job;->error:Ljava/lang/String;
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 173
    if-eqz p3, :cond_0

    :goto_1
    invoke-virtual {p4}, Ljava/io/File;->getParentFile()Ljava/io/File;

    move-result-object p2

    invoke-static {p2}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    .line 174
    :cond_0
    iput-boolean v0, p1, Ltt/xinjian/cn/GitWorkspace$Job;->done:Z

    .line 175
    nop

    .line 176
    return-void

    .line 173
    :goto_2
    if-eqz p3, :cond_1

    invoke-virtual {p4}, Ljava/io/File;->getParentFile()Ljava/io/File;

    move-result-object p3

    invoke-static {p3}, Ltt/xinjian/cn/ProjectFiles;->erase(Ljava/io/File;)V

    .line 174
    :cond_1
    iput-boolean v0, p1, Ltt/xinjian/cn/GitWorkspace$Job;->done:Z

    .line 175
    throw p2
.end method

.method declared-synchronized locksProject(Ljava/lang/String;)Z
    .locals 2

    monitor-enter p0

    .line 150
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

    .line 150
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

    .line 147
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

    .line 181
    :try_start_0
    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace;->jobs:Ljava/util/Map;

    invoke-interface {v0, p1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ltt/xinjian/cn/GitWorkspace$Job;

    .line 182
    if-eqz v0, :cond_2

    .line 183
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

    .line 184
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

    .line 185
    iget-boolean v2, v0, Ltt/xinjian/cn/GitWorkspace$Job;->done:Z

    if-eqz v2, :cond_1

    .line 186
    const-string v2, "result"

    iget-object v3, v0, Ltt/xinjian/cn/GitWorkspace$Job;->result:Ljava/lang/Object;

    invoke-virtual {v1, v2, v3}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    move-result-object v2

    const-string v3, "error"

    iget-object v0, v0, Ltt/xinjian/cn/GitWorkspace$Job;->error:Ljava/lang/String;

    invoke-virtual {v2, v3, v0}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    .line 187
    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace;->jobs:Ljava/util/Map;

    invoke-interface {v0, p1}, Ljava/util/Map;->remove(Ljava/lang/Object;)Ljava/lang/Object;
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 189
    :cond_1
    monitor-exit p0

    return-object v1

    .line 182
    :cond_2
    :try_start_1
    const-string p1, "Git \u4efb\u52a1\u5df2\u5931\u6548\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1

    .line 180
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

    .line 559
    invoke-static {p3}, Ltt/xinjian/cn/GitWorkspace;->branch(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p3

    .line 560
    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace;->privateRoot:Ljava/io/File;

    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->configure(Ljava/io/File;)V

    .line 561
    invoke-static {}, Lorg/eclipse/jgit/api/Git;->init()Lorg/eclipse/jgit/api/InitCommand;

    move-result-object v0

    invoke-virtual {v0, p1}, Lorg/eclipse/jgit/api/InitCommand;->setDirectory(Ljava/io/File;)Lorg/eclipse/jgit/api/InitCommand;

    move-result-object p1

    invoke-virtual {p1, p3}, Lorg/eclipse/jgit/api/InitCommand;->setInitialBranch(Ljava/lang/String;)Lorg/eclipse/jgit/api/InitCommand;

    move-result-object p1

    invoke-virtual {p1}, Lorg/eclipse/jgit/api/InitCommand;->call()Lorg/eclipse/jgit/api/Git;

    move-result-object p1

    .line 562
    :try_start_0
    invoke-virtual {p1}, Lorg/eclipse/jgit/api/Git;->getRepository()Lorg/eclipse/jgit/lib/Repository;

    move-result-object v0

    .line 563
    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->configureRepository(Lorg/eclipse/jgit/lib/Repository;)V

    .line 564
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

    .line 565
    invoke-virtual {p2, v2}, Lorg/eclipse/jgit/api/FetchCommand;->setRefSpecs([Lorg/eclipse/jgit/transport/RefSpec;)Lorg/eclipse/jgit/api/FetchCommand;

    move-result-object p2

    new-instance v1, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda7;

    invoke-direct {v1}, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda7;-><init>()V

    .line 566
    invoke-virtual {p2, v1}, Lorg/eclipse/jgit/api/FetchCommand;->setTransportConfigCallback(Lorg/eclipse/jgit/api/TransportConfigCallback;)Lorg/eclipse/jgit/api/GitCommand;

    move-result-object p2

    check-cast p2, Lorg/eclipse/jgit/api/FetchCommand;

    .line 569
    invoke-virtual {p2}, Lorg/eclipse/jgit/api/FetchCommand;->call()Lorg/eclipse/jgit/transport/FetchResult;

    .line 570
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

    .line 571
    invoke-static {v0}, Ltt/xinjian/cn/GitWorkspace;->historyRefs(Lorg/eclipse/jgit/lib/Repository;)Ljava/util/List;

    move-result-object p2

    invoke-static {v0, p2}, Ltt/xinjian/cn/GitWorkspace;->verifyHistory(Lorg/eclipse/jgit/lib/Repository;Ljava/util/List;)V

    .line 572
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

    .line 573
    if-eqz p1, :cond_0

    invoke-virtual {p1}, Lorg/eclipse/jgit/api/Git;->close()V

    .line 574
    :cond_0
    return-void

    .line 570
    :cond_1
    :try_start_1
    const-string p2, "\u5907\u4efd\u4e2d\u7684\u5f53\u524d\u5206\u652f\u4e0d\u5b58\u5728\u3002"

    invoke-static {p2}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p2

    throw p2
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    .line 561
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

    .line 155
    :try_start_0
    invoke-static {}, Ltt/xinjian/cn/GitWorkspace;->available()Z

    move-result v0

    if-eqz v0, :cond_6

    .line 156
    invoke-virtual {p0, p2}, Ltt/xinjian/cn/GitWorkspace;->busy(Ljava/lang/String;)Z

    move-result v0

    if-nez v0, :cond_5

    .line 157
    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace;->jobs:Ljava/util/Map;

    invoke-interface {v0}, Ljava/util/Map;->entrySet()Ljava/util/Set;

    move-result-object v0

    new-instance v1, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda2;

    invoke-direct {v1, p0}, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda2;-><init>(Ltt/xinjian/cn/GitWorkspace;)V

    invoke-interface {v0, v1}, Ljava/util/Set;->removeIf(Ljava/util/function/Predicate;)Z

    .line 158
    iget-object v0, p0, Ltt/xinjian/cn/GitWorkspace;->jobs:Ljava/util/Map;

    invoke-interface {v0}, Ljava/util/Map;->size()I

    move-result v0

    const/16 v1, 0x20

    if-ge v0, v1, :cond_4

    .line 159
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

    .line 160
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

    .line 161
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

    .line 162
    :goto_3
    invoke-static {}, Ljava/util/UUID;->randomUUID()Ljava/util/UUID;

    move-result-object v0

    invoke-virtual {v0}, Ljava/util/UUID;->toString()Ljava/lang/String;

    move-result-object v0

    .line 163
    new-instance v3, Ltt/xinjian/cn/GitWorkspace$Job;

    invoke-direct {v3, p1, p2, v6}, Ltt/xinjian/cn/GitWorkspace$Job;-><init>(Ljava/lang/String;Ljava/lang/String;Ljava/io/File;)V

    .line 164
    iget-object p1, p0, Ltt/xinjian/cn/GitWorkspace;->jobs:Ljava/util/Map;

    invoke-interface {p1, v0, v3}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 165
    sget-object p1, Ltt/xinjian/cn/GitWorkspace;->WORK:Ljava/util/concurrent/ExecutorService;

    new-instance p2, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda3;

    move-object v1, p2

    move-object v2, p0

    move-object v4, p3

    invoke-direct/range {v1 .. v6}, Ltt/xinjian/cn/GitWorkspace$$ExternalSyntheticLambda3;-><init>(Ltt/xinjian/cn/GitWorkspace;Ltt/xinjian/cn/GitWorkspace$Job;Lorg/json/JSONObject;ZLjava/io/File;)V

    invoke-interface {p1, p2}, Ljava/util/concurrent/ExecutorService;->execute(Ljava/lang/Runnable;)V
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 177
    monitor-exit p0

    return-object v0

    .line 158
    :cond_4
    :try_start_1
    const-string p1, "Git \u961f\u5217\u5df2\u6ee1\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1

    .line 156
    :cond_5
    const-string p1, "\u5de5\u7a0b\u5df2\u6709 Git \u64cd\u4f5c\u6b63\u5728\u6267\u884c\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1

    .line 155
    :cond_6
    const-string p1, "\u5de5\u7a0b Git \u9700\u8981 Android 11 \u6216\u66f4\u65b0\u7248\u672c\u3002"

    invoke-static {p1}, Ltt/xinjian/cn/GitWorkspace;->failure(Ljava/lang/String;)Ljava/io/IOException;

    move-result-object p1

    throw p1

    .line 154
    :catchall_0
    move-exception p1

    monitor-exit p0
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_0

    throw p1
.end method
