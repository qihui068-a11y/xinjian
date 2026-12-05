# 信笺工程 Git 开发进度

## 0.9.10 · 当前开发

- 独立分支 `codex/0.9.10-ide-completion`，基线为正式 `v0.9.9` / `8332b521f20263b6af9ed67ad6b16f2866c3c1a0`。继续使用 JGit 7.8.1 和现有原生 GitHub 授权层。
- 推送开始前将远端地址、分支及提交 SHA 原子记录在应用私有工程目录。中断后核对实际远端引用，结果不符需要确认才能继续推送。备份和 ZIP 保持排除该推送记录。
- GitHub 仓库面板增加下拉刷新、复制克隆地址、简介和授权倒计时。已创建专用公开、私有测试仓库并准备合成文件和分支；GitHub App 安装仅限两座测试仓库。真机授权、读写、非快进拒绝和重启核对已通过，远端 SHA 由 GitHub API 独立确认。
- 0.9.10 独立包初次构建成功。现有 Web 回归 82/82，GitHub 模拟回归通过。最终证据见 [0.9.10 验收](tests/reports/0.9.10-final.md)。

## 0.9.9 · 已发布

- 独立分支 codex/0.9.9-github-collaboration 从远端正式 v0.9.8 / 8240111 开始开发。
- 延续 JGit 7.8.1 和既有 Android 适配。对照 GitHub 官方 Device Flow、刷新令牌和安装范围仓库接口。对照 CodeMirror Merge 的展示接口、使用 Ace 的 Acode 以及使用 libgit2 的 PuppyGit。Git 合并继续交给 JGit，保留现有单栏三方内容视图。未引入 libgit2、isomorphic-git 或新增依赖。
- Device Flow 增加明确的取消、等待、减速、过期和失败状态。我的仓库按 GitHub App 的安装范围查询。指定分支 Fetch、Pull、Push 和上游设置进入联调。
- 并存包通过公开 GitHub 仓库读取与真实 Git 联调，并在信笺公开仓库通过指定分支浅克隆、Fetch 和 Pull。专用 GitHub App 的真实账号登录、私有克隆和写入待验。模拟 API 与使用本地裸仓库的写入结果见 [0.9.9 验收](tests/reports/0.9.9-github-collaboration.md)。
- 原生工程备份和带历史恢复通过。使用原签名从 0.9.8 覆盖 0.9.9，核对应用 UID、源文件和 Git 提交。

## 0.9.7 · 已发布记录

- 基线是 GitHub 标签 `v0.9.6`，提交 `f256f2f1b43a6888efe8b5c326bd89b33623e6b0`。使用本地分支 `codex/0.9.7-git-workspace`，独立副本 `.xj-pro-ide`。
- 优先验证 JGit 7.8.1。该版本的 Maven 发布包要求 Java 17。本机用 JDK 和 D8 转换，实际 Android 运行能力通过并存 APK 确定。[JGit 项目及发行记录](https://projects.eclipse.org/projects/technology.jgit)
- libgit2 有成熟的 Android 使用案例，PuppyGit 采用 Git24j。引入它需要另行维护各 ABI 的 NDK 构建、JNI 和 TLS 依赖。[PuppyGit 依赖清单](https://github.com/catpuppyapp/PuppyGit) · [libgit2](https://github.com/libgit2/libgit2)
- isomorphic-git 可在 WebView 运行，需要为它提供独立文件系统及 HTTP 适配，并在工程磁盘写入处隔离 Git 元数据。已有上游路径及符号链接安全公告，必须按具体版本审查。暂未引入。[isomorphic-git 安全公告](https://github.com/isomorphic-git/isomorphic-git/security/advisories)
- 差异和冲突优先用 Git 引擎。现阶段 CodeMirror 6 仍按 0.9.6 方式独立加载，轻量内核为默认。未引入 jsdiff、CodeMirror Merge 或其他编辑模块。
- GitHub 用户授权计划采用官方 Device Flow，使用负责人配置的公开 Client ID，令牌留在原生层。[GitHub App 用户授权](https://docs.github.com/en/apps/creating-github-apps/authenticating-with-a-github-app/generating-a-user-access-token-for-a-github-app)

## 最小验证与选型结果

- 选定 JGit 7.8.1.202611041320-r。MuMu Android 12 的首个包遇到 Java 11 流方法缺失。使用固定源码对这些调用作范围明确的 Android 兼容替换，D8 产物随 APK 作为第二个 DEX 装入。
- 同一探针包在 MuMu 实际通过初始化、状态、暂存、取消暂存、中文 Diff、提交和日志，联网后匿名完整克隆了公开 GitHub 仓库。
- 浅克隆在叠加对象图验证时遇到上游逻辑将检查结果固定为失败。已调整浅克隆前后两次检查的调用条件，保持收包的对象结构与连通性检查，待新探针复验。
- 正在接入正式工程工作区的源代码管理、全局搜索、GitHub REST 与授权 UI。GitHub App 的 Client ID 尚未提供，设备授权和写入测试远端仍待实测。

## 整体联调与交付

- 已接入源代码管理面板、后台任务、暂存和取消暂存、提交历史、统一 Diff、分支及冲突操作。IDE 新增 Git 标记、目录分批渲染、快速打开、多选打开及复制路径、可取消的内容搜索。FUO 可在确认路径与目的地后分析单文件差异。
- 工程管理增加 Git 初始化、Git Bundle 导入、HTTPS 克隆、收藏与筛选。GitHub 面板接入公开搜索、README、系统浏览器和原生 Device Flow。测试中实际通过公开仓库的完整与浅克隆，浅克隆工作区可 Fetch 及 Pull。
- MuMu Android 12 通过真实建库、暂存、取消暂存、中文 Diff、提交历史、分支切换、脏工作区拦截、读取冲突各阶段、解决及中止、敏感文件保护、工程搜索和过期写入拒绝。标准 Git 生成的 Bundle 在 Android 导入后，提交 SHA 与文件逐项相符。
- JDK 22 使用隔离的本地裸仓库验证 JGit Push、标准 Git 读取提交、Fetch、快进合并和拒绝非快进 Push。GitHub 写入、私有克隆、授权续期需要专用 App 与测试仓库，当前未实测。
- 已运行全量 Web 回归，82 项通过。已采集 MuMu 纯黑、纯白源代码管理截图。
- 最终 APK 单独验证了完整克隆，以及非法地址和取消克隆时不发布临时工程。JGit 第二 DEX 约 3.1 MB，完整测试 APK 约 49 MB。
- 交付包 `test-builds/0.9.7-git-workspace/xinjian-0.9.7-git-test.apk`，标识 `tt.xinjian.cn.gitworktest`，测试版本 `0.9.7-git.test / 46`。Git 功能最低开放 Android 11，当前实测设备为 Android 12 模拟器。其他 Android 版本和实体设备待验收。

### 目前边界

- 基础 Git 及 GitHub 功能依赖原生 Java 的 JGit。文件系统按项目隔离，工作区限 4096 项、64 MiB，单文件限 8 MiB，网传 pack 限 128 MiB，单个传输对象限 32 MiB。克隆拒绝检出符号链接和子模块。
- 代码差异使用统一视图。重命名当前按 Git 的删除和新增展示。全局搜索支持 UTF-8 文本及字面匹配选项。在线 FUO Diff 分析、极限仓库配额、各 Android 版本及平板布局尚待专项验收。
- 0.9.7 正式发布使用 `v0.9.7`，基于已验收的 Git 工作区提交。并存测试预发行 `0.9.7-git-test` 保留用于历史对照。[正式版](https://github.com/qihui068-a11y/xinjian/releases/tag/v0.9.7) · [测试预发行](https://github.com/qihui068-a11y/xinjian/releases/tag/0.9.7-git-test)

### 构建与复测

使用项目既有 JDK、Android SDK、R8 和 Apktool。修改 Java 桥接或兼容层时先运行 `python native/projects/build-git.py <android.jar> <r8.jar> <apktool.jar> --java-bin <JDK bin>`。随后使用 `tests/build-ide-test.py` 和原 0.9.6 APK 的离线运行资源构建并存包。

Android 专项入口为 `tests/run-android-git.cjs --install --probe --suite --shallow --screen`，需指定测试 APK 和 ADB。省略 `--shallow` 时使用完整克隆。本地裸仓库用 `tests/GitTransportTest.java` 和锁定的 JGit JAR 验证。Web 回归入口为 `node tests/regression.cjs`。

验收数据、测试结果和实际截图见 [0.9.7 Git 工程测试报告](tests/reports/0.9.7-git-workspace/test-results.md)。
