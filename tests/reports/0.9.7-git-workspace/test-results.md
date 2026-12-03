# 信笺 0.9.7 Git 工程测试报告

## 安装包

- 版本 `0.9.7-git.test / 46`，应用 ID `tt.xinjian.cn.gitworktest`。Git 入口最低开放 Android 11。
- APK 49,004,312 字节，SHA-256 `b31fb38a9fabf2583fac48197b0d3b08877bb51426bba785308e98c1a39747e1`。开发签名 v2/v3 验证通过，使用独立应用数据目录。
- 源码基于 `v0.9.6 / f256f2f1b43a6888efe8b5c326bd89b33623e6b0`，开发分支为 `codex/0.9.7-git-workspace`。

## 通过

| 环境 | 验证结果 |
| --- | --- |
| MuMu Android 12 / WebView 110 | Git 初始化、未跟踪状态、暂存、取消暂存、UTF-8 差异、提交、历史。 |
| MuMu Android 12 / WebView 110 | 创建及切换分支、脏文件保护、合并冲突的祖先及两个版本、接受传入版本、完成合并提交、安全删除分支以及中止合并。 |
| MuMu Android 12 / WebView 110 | 敏感文件暂存拒绝、过期写入保护、工程文本搜索、隐藏及拒绝读取 `.git`。 |
| MuMu Android 12 / WebView 110 | 导入标准 Git 生成的 Bundle，提交 SHA 与源文件一致。 |
| MuMu Android 12 / WebView 110 | 匿名完整及浅克隆公开仓库，Fetch、Pull、GitHub 搜索和 README。非法协议、取消克隆均未发布临时工程。 |
| JDK 22 与标准 Git | 使用本机临时裸仓库测试 JGit Push、标准 Git 读取提交、Fetch、带入新提交的快进合并以及非快进推送拒绝。 |
| Node.js / jsdom | 原有 Web 回归 82 项通过。 |
| MuMu 实际界面 | 纯白和纯黑的源代码管理面板，含暂存、未暂存和未跟踪三类真实状态。 |

## 上传前核对

使用当前源码重新构建后，测试 APK 的 146 个非签名条目逐字节一致。复核了工作区文件、APK 及随附的测试报告，未发现待上传的密钥或令牌。APK 使用与正式版独立的包名及开发签名。

## 待验收和限制

- GitHub Device Flow、私有克隆、在线 Push 和授权续期缺少已配置的测试 GitHub App 和测试仓库。本地裸仓库已验证 Push，公开仓库已验证只读网络操作。
- 实体设备、Android 11 和更新版本矩阵、平板布局、FUO 实际联网差异分析与工程上限压力待验收。
- 重命名当前以删除和新增显示。全局搜索支持 UTF-8 字面匹配，差异为统一视图。

[Android 测试记录](android-git-results.json) · [本地远端测试](local-transport-test.log) · [Web 回归](web-regression.log) · [纯白截图](git-workspace-light.png) · [纯黑截图](git-workspace-dark.png)
