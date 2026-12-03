# 信笺 0.9.7 GitHub 授权配置

公开仓库可以直接在工程管理中搜索或通过 HTTPS 地址克隆。私有仓库和需要身份的推送使用 GitHub App 的 Device Flow。

1. 负责人在 GitHub 创建 GitHub App，并在应用设置启用 Device Flow。
2. 将仓库 Contents 权限设为 Read-only 可供克隆。需要 Push 的安装可将 Contents 设为 Read and write。Metadata 保持 GitHub 要求的读取权限。
3. 将 GitHub App 安装到专用测试仓库或用户明确选择的仓库。可见仓库与写权限以安装范围及当前登录者的权限交集为准。
4. 在信笺打开「书架 → 工程管理 → GitHub → 登录 GitHub」。填入 GitHub App 的公开 Client ID，然后在系统浏览器输入一次性授权码。开发包没有预置 Client ID。
5. 如需私有克隆，在克隆面板勾选「使用 GitHub 登录授权」。Push 前核对显示的远程仓库和分支。首次 Push 会设定上游分支。

Client Secret、App 私钥和个人访问令牌无需填写。Device Flow 请求由 Android 的 HTTPS 连接完成，授权令牌以 Android Keystore 管理的密钥加密后储存在应用私有区。退出登录会删除本机授权缓存与加密密钥。需要终止远端授权时，在信笺的 GitHub 面板打开「管理远程授权」。

只有 GitHub 官方主机接收 GitHub 凭据。普通 HTTPS 仓库可匿名克隆，其他服务的凭据管理暂未接入。账号、私有仓库和写入测试需使用负责人配置的测试 App 和测试仓库验证。

[GitHub App Device Flow 官方文档](https://docs.github.com/en/apps/creating-github-apps/authenticating-with-a-github-app/generating-a-user-access-token-for-a-github-app) · [GitHub App 权限说明](https://docs.github.com/en/apps/creating-github-apps/registering-a-github-app/choosing-permissions-for-a-github-app)
