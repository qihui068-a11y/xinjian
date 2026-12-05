# 信笺 GitHub 授权配置

公开仓库可以直接在工程管理中搜索或通过 HTTPS 地址克隆。私有仓库和需要身份的推送使用 GitHub App 的 Device Flow。

1. 负责人在 GitHub 创建 GitHub App，并在应用设置启用 Device Flow。
2. 将仓库 Contents 权限设为 Read-only 可供克隆。需要 Push 的安装可将 Contents 设为 Read and write。Metadata 保持 GitHub 要求的读取权限。
3. 将 GitHub App 安装到专用测试仓库或用户明确选择的仓库。可见仓库与写权限以安装范围及当前登录者的权限交集为准。
4. 在信笺打开「书架 → 工程管理 → GitHub → 登录 GitHub」。填入 GitHub App 的公开 Client ID，然后在系统浏览器输入一次性授权码。返回信笺后可查看剩余时间和授权进度。
5. 「我的仓库」按 GitHub App 的安装范围获取仓库。单独克隆私有仓库时勾选「使用 GitHub 登录授权」。Push 前核对目标仓库和分支，可选择设为上游。

0.9.10 默认填入 **XinJian Mobile IDE** 的公开 Client ID `Iv23liSYzzK2kpa9SZjW`。当前 GitHub App 仅允许负责人账号安装，安装的写权限限于两座专用测试仓库。其他用户浏览和克隆公开仓库可继续匿名操作，私有访问可使用自己有权安装的 GitHub App。 [应用安装设置](https://github.com/settings/apps/xinjian-mobile-ide/installations)

开发环境可直接输入公开 Client ID，应用会记住该 ID。正式构建可在暂存的 APK 工程中添加 `modified/assets/xj-github-client-id.txt`，文件只包含一行公开 Client ID，测试构建同样读取该资产。无预置配置的构建支持手动填入公开 App ID。

Device Flow 请求由 Android 的 HTTPS 连接完成。访问及刷新令牌以 Android Keystore 密钥加密，保存在应用私有区。客户端尝试 Device Flow 刷新时仅使用公开 Client ID 和刷新令牌。如果 GitHub 需要再次登录，按应用提示重新授权。退出登录清除本机授权和密钥。需要终止远端授权时，打开「管理远程授权」。

只有 GitHub 官方主机接收 GitHub 凭据。普通 HTTPS 仓库可匿名克隆。App 为只读时可读取安装范围内的仓库。Push 还需 App 的 Contents 写入权限、当前用户权限和目标分支规则均允许。私有克隆和写入验收应使用专门的 App 安装和测试仓库。公开的信笺仓库可用于只读验收。

[GitHub App Device Flow 官方文档](https://docs.github.com/en/apps/creating-github-apps/authenticating-with-a-github-app/generating-a-user-access-token-for-a-github-app) · [GitHub App 权限说明](https://docs.github.com/en/apps/creating-github-apps/registering-a-github-app/choosing-permissions-for-a-github-app)

[令牌续期](https://docs.github.com/en/apps/creating-github-apps/authenticating-with-a-github-app/refreshing-user-access-tokens) · [安装范围与仓库](https://docs.github.com/en/rest/apps/installations)
