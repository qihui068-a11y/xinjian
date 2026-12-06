# 信笺

> 在手机上写代码、随时运行，顺手聊两句。**0.9.13** · Android 5.0+ · 约 49 MB

[功能](#功能) · [快速开始](#快速开始) · [运行支持](#运行支持) · [鸽屋](#鸽屋局域网聊天) · [FUO 与 AI](#fuo-与-ai) · [权限与隐私](#权限与隐私) · [构建](#构建源码) · [常见问题](#常见问题)

信笺是一个**单文件代码编辑器 + 运行器**，同时带一套可信局域网聊天和可接入大模型的本地 AI 助手。它把编辑器、运行环境、聊天和 AI 都装进一个离线可用的 Android 应用里：不需要联网也能写代码、看效果、做笔记；需要编译运行时再按需连网。

- 一个书架管住所有作稿：codelab 用到的每个文件都在一个地方
- 打开即着色，按一下就跑，结果、输出、报错都在下方结果区
- 本地能跑的尽量本地跑（Python、C/C++ 离线运行），跑不了再接在线编译服务
- 鸽屋让你和同一 WiFi 下的另一台手机互发文字和图片，不经过任何服务器
- FUO 是一个本地聊天伙伴，填上自己的 API 就能接上大模型

---

## 功能

| 你想要的 | 信笺怎么做 |
|---|---|
| 随手写点东西 | 新建文件，14 种格式、三种编码可选 |
| 写代码时有颜色和提示 | 实时语法着色、HTML 补全、Python / JSON / XML 语法检查、离线补全 |
| 跑一下看看结果 | 点运行，结果区显示输出、编译诊断和报错，可复制、可放大 |
| 和旁边的人发消息 | 鸽屋：同一局域网发现设备，发文字和图片，有送达回执 |
| 找个 AI 聊聊代码 | FUO 接入 OpenAI 兼容接口，可自选供应商与模型 |
| 改到一半切到别的文件 | 多标签，随时切换 |
| 想留下操作痕迹 | 日志：完整 / 仅错误 / 关闭三种记录方式，崩溃时下次启动提示 |

---

## 快速开始

1. 到仓库的 **Releases** 页面下载 `xinjian-run-0.9.9.apk`
2. 在手机上允许安装来自浏览器的应用，安装并打开
3. 底栏进入「书架」→ 新建文件，选格式，就可以开始写

需要先安装 Android System WebView（多数手机已内置并保持更新）。

### 更新

应用启动时会检查 Releases，也可以在小家 → 设置 → 应用更新里手动检查。下载后会校验文件摘要、应用 ID、版本和签名，再由 Android 确认安装。

0.9.5 至 0.9.12 可在应用内检查 0.9.13 更新。从 0.9.4 或更早版本升级时，请从 GitHub Releases 下载新版 APK 并覆盖安装。仓库已改名，旧版内置更新可能拒绝新网址。请保留原应用以保留本地数据。

---

## 运行支持

### 离线运行

| 语言 | 说明 |
|---|---|
| JavaScript（JS / MJS / CJS） | 单文件 QuickJS 运行，支持 `console` 与 Promise，约 3 秒限时，可随时停止 |
| Python | Pyodide 运行，随包带 numpy、matplotlib、Pillow，支持输入交互与图片输出 |
| C / C++ | 实验性 WASI 运行时，`scanf` / `std::cin` 逐行输入 |

### 在线运行

Python、Java、C、C++、C# 可以交给 [Wandbox](https://wandbox.org/) 编译运行：填好标准输入后点「发送并运行」，代码和输入才会离开手机。结果里会带编译诊断和运行错误。

Java、C#、C++ 还支持「在线交互」：填一个自行部署、带 TLS 证书的 Piston WebSocket 地址，就能逐行交互。

### 预览与检查

- HTML、CSS、Markdown、TXT 本地预览（不外加载资源、不执行页面脚本）
- JSON、JSONC、XML 本地语法检查
- BF / BFH 走 C 兼容模式，可作为学习玩具的入口

---

## 编辑器

- 实时着色，覆盖 Python、HTML、CSS、Java、JSON/JSONC、JavaScript、XML
- 符号栏随文件类型切换：引号和括号自动包住选区，或者把光标放进括号中间
- 输入前缀会弹出补全列表，外接键盘也能用方向键选
- 键盘弹出时符号栏贴在键盘上沿，不会挡住正在写的代码
- 双指缩放代码与行号；拖动运行面板顶部横条调高度
- 「格式化」在本地整理缩进和换行
- 撤销 / 重做

---

## 书架阅读

书架点击 TXT 或 EPUB 进入阅读器。UTF-8 TXT 可通过阅读器菜单打开原有文本编辑器。导入 Android 书架的书籍会保留原始字节，可从阅读器、书架多选或备份页导出。书籍大小上限为 64 MiB。

- TXT 支持 UTF-8、UTF-8 BOM、UTF-16 LE/BE。遇到无法识别的编码，可在阅读设置里选编码，包括 GBK/GB18030。长篇会分段显示，目录识别常见中英文标题。没有标题的书也可以连续分段阅读。
- EPUB 支持按章阅读、元数据、EPUB 3 目录及 EPUB 2 NCX。缺少目录时可用章节顺序进入正文。支持包内 JPEG、PNG、GIF 和 WebP，限制单项大小、像素数和每章的图片用量。正文保留常用段落、列表、标题和安全的书内链接。
- 阅读器忽略 EPUB 自带脚本、样式、外部资源及 SVG，暂不支持加密内容和固定布局。损坏或超出限制的书籍会显示原因。EPUB 压缩包读取由 Android 原生层提供。
- 可用滚动或分页。分页支持按钮、两侧点按、横向跟手滑动和可选的音量键，轻点中央可收起或恢复工具栏。仿真翻页、平滑滑动和无动画可选，遵循系统的减少动态效果设置。
- 在阅读设置中调整字体和本地字体、字号、字间距、行距、段间距、页边距、阅读亮度和主题，也可开启自动滚动。退出阅读器会恢复之前的窗口亮度。
- 从阅读菜单发起全书搜索，点击结果可定位正文，再用上一处或下一处浏览。长按选中文字可复制、划线、添加笔记或摘录。阅读记录按书保存，菜单还可查看今日和累计阅读时长。
- 阅读器保留旧版进度和书签。新版按正文位置记录进度，排版改变时会尝试恢复到同一段文字。应用退至后台后暂停阅读计时。导出时仍使用原始书籍文件。
- 阅读器默认沉浸显示。点正文中央切换悬浮工具栏时，正文、分页和进度保持原位。底部提供章节进度拖动，以及独立的目录、字号和阅读设置面板。排版设置变更后按正文锚点恢复。

## 书架工程管理

从书架的「工程管理」新建工程或导入 ZIP。进入工程后可在 IDE 内操作目录树、打开多个文件、设置入口和运行。普通书架文件仍使用轻量编辑界面。工程按相对路径区分同名文件，工作区恢复上次的标签、编辑位置和本地草稿。

工程独立存储。既有单文件、最近阅读与书签仍按原格式读取；工程备份和迁移使用「导出 ZIP」。ZIP 支持最多 4096 项，压缩包最大 32 MiB，解压内容最大 64 MiB。导出保留原始文件字节、空目录及入口设置。工程内的 UTF-8 文本可编辑，二进制文件可随工程原样导出。

### 专业 IDE（0.9.5）

工程默认使用轻量内核，编辑器设置可启用本地 CodeMirror 6 实验内核。内核切换保留文本、选区与滚动位置，各内核分别维护撤销记录。CM6 提供 JavaScript 语法解析，其他语言可编辑纯文本。

| 工程类型 | 运行方式 |
| --- | --- |
| Python | 本地入口、模块导入、相对文件、实时标准输入与生成文件 |
| Web | 本地 HTML/CSS/JS 和静态资源；独立 WebView，关闭网络访问 |
| JavaScript | 本地 QuickJS 相对 ES 模块，使用模块语法 |
| C / C++ | 本地编译并链接多个源文件，支持工程内头文件 |
| Java | 在线 Wandbox 多源文件请求，发送前确认源文件清单 |
| C# | 继续使用单文件运行能力 |

工程 FUO 先显示将发送给已配置模型的文件范围，返回的修改可逐文件预览及应用，并可撤销一次批量修改。测试状态和待验收项见 [IDE 开发进度](IDE-DEVELOPMENT-PROGRESS.md)。

#### Web 工程预览诊断

可通过 ADB 开启预览诊断。重新运行工程后，日志会显示本次快照资源数、相对路径、HTTP 状态、脚本响应类型、字节数和 WebView 控制台错误。应用默认关闭这组诊断。

```sh
adb shell setprop log.tag.XinJianPreview DEBUG
adb logcat -s XinJianPreview:D '*:S'
```

完成后运行 `adb shell setprop log.tag.XinJianPreview INFO` 关闭详细诊断。

### 0.9.13 专业 IDE 诊断

编辑 Python、JavaScript、HTML、CSS、Java 和 C++ 时，IDE 会离线检查基础语法，并在「问题」面板中显示可跳转的诊断。Python 可使用随包 CPython 返回确切错误。C 的诊断来自实际编译。Java 在线运行前检查公共顶级类型与文件名，远程容器故障会提示手动重试。轻量编辑器默认启用，CM6 仍可选。详见 [0.9.13 验收](tests/reports/0.9.13-ide-diagnostics.md)。

### 0.9.12 专业 IDE 布局

软键盘打开时，快捷符号栏贴合键盘上沿并支持横向滑动。用终端右侧箭头展开或收起，收起后代码区占用释放的空间。轻量编辑器在改变终端高度时同步刷新缩进参考线。详见 [0.9.12 验收](tests/reports/0.9.12-ide-layout.md)。

### 0.9.11 专业 IDE 体验

Web 工程预览按 HTML 所在目录解析相对路径。遇到缺失的外部脚本时，预览显示请求路径，并在工程内存在唯一同名文件时提示其位置。专业 IDE 的活动标签显示文件的相对路径。

软键盘打开时，专业 IDE 隐藏状态栏和终端拖动手柄。终端仍可用右侧箭头展开或收起。运行配置使用独立的滚动表单，撤销按钮支持长按查看撤销和重做。详见 [0.9.11 验收](tests/reports/0.9.11-ide-experience.md)。

### 0.9.10 移动端 IDE 与工程保护

工程操作支持启用本机源码自动备份。开关按工程保存，离开工程时触发，单工程一天最多检查一次。工程列表显示工作区路径和未保存草稿。外接键盘可用 Ctrl+P 打开工程文件。

推送中断后可在源代码管理中核对目标远端 SHA。GitHub 仓库详情可复制克隆地址。实体手机与应用内更新结果见 [0.9.10 验收报告](tests/reports/0.9.10-final.md)。

### 0.9.9 远程协作与工程管理

在「书架 → 工程管理 → GitHub」可搜索公开仓库，并查看 GitHub App 安装范围内的仓库。Device Flow 需要一个启用该功能的 GitHub App。配置和安装权限见 [GitHub 授权配置](GITHUB-AUTH.md)。源代码管理支持指定 Fetch、Pull、Push 的远程分支并设置上游。

工程操作中可以建立本机备份或导出 ZIP。恢复会校验备份并创建新工程。包含 Git 历史的选项保存提交、本地分支和标签，以及当前工作区源码。远程配置和暂存状态可在恢复后重新设置。

### 0.9.8 专业编辑器

专业 IDE 默认使用轻量编辑器。「工程编辑器设置」可选择离线的 CodeMirror 6 实验内核。CM6 支持自动识别和手动切换 Python、Java、JavaScript、TypeScript、C/C++、HTML、CSS、JSON、XML、Markdown、SQL，以及纯文本。可在工程操作中打开当前文件结构、折叠和查找替换，查找支持正则、全词、区分大小写与匹配数量。

已保存源码可显示由 JGit 计算的行级变更，工作区差异可以跳回源码。运行问题在有可定位的真实诊断时可显示在 CM6 编辑区。MuMu 上的 Fcitx 拼音候选上屏后，实验内核仍可能吞掉第一次退格。选用实验内核后可以随时切回轻量编辑器。

### 0.9.7 工程 Git

在「书架 → 工程管理」可以创建 Git 工程、克隆 HTTPS 仓库或导入标准 Git Bundle。进入工程后，在工具栏的更多菜单打开「源代码管理」，查看差异、暂存、提交、历史及分支。Git 操作按工程运行，工作树修改和未保存草稿分别显示。

工程 Git 入口开放给 Android 11 及以上。GitHub 私有仓库和需要授权的推送需配置 GitHub App。

普通 ZIP 导出排除 `.git`。要从电脑导入已有仓库，可用标准 Git 创建包含引用的 Bundle，再选择「导入已有 Git 工程」。授权、测试和构建细节见 [GitHub 授权配置](GITHUB-AUTH.md) 与 [Git 开发进度](GIT-DEVELOPMENT-PROGRESS.md)。

## 官方 QQ 群与应用联动

小家 → 官方QQ群可查看原始二维码、复制群号 `1104441634`、将二维码存到相册或打开 QQ 搜索群号。

小家 → 合作者可查看合作应用和联系作者。「下载」打开系统浏览器中的官网，「打开应用」使用登记包名的 Android 启动入口。

合作应用资料集中在 `modified/assets/www/partners.json`。图标和经确认可用的截图放在同级 `partners/` 下。接入新应用时在 Android 清单的 `queries` 声明对应包名，无需重写页面。

其他 Android 应用可以打开信笺主页。集成方式见 [DEEP_LINKS.md](DEEP_LINKS.md)。

阅读回归入口为 `python tests/run-reader.py`（浏览器模拟原生桥接）及 `tests/BookFilesTest.java`（JVM 检查 ZIP 和导入规则）。安装独立测试包并启用该包的 `dev.flag` 后，可用 `node tests/run-android-093.cjs` 通过 ADB 验证主页协议、音量键、窗口亮度、编辑器保存和 QQ 群操作。构建原生组件时使用 `native/lan/build.py --component reader` 或 `--component interactions`。

整改测试可用 `node tests/run-android-rectification.cjs` 在 Android 并存包上验证。该脚本用 Python 生成 TXT、EPUB 与 ZIP，逐页检查字形位置，并通过系统文件选择器验证 ZIP 导出。通过 `XJ_SCREENSHOTS` 指定截图目录。原生工程组件使用 `native/lan/build.py --component projects` 构建。

合作者页面测试使用 `python tests/run-partners.py`。Android 并存包上的浏览器、剪贴板和启动入口测试使用 `node tests/run-android-partners.cjs`。

阅读器悬浮工具栏、录屏和六张设备截图使用 `node tests/run-android-reader-overlay.cjs` 验证。设置 `XJ_SCREENSHOTS` 可生成截图和录屏，测试书籍由本地脚本生成。

## 鸽屋（局域网聊天）

鸽屋是**同一个局域网内**两台手机之间的聊天，消息不经过任何服务器。

- 开启后自动发现同一网络里的设备；也可以从列表里加好友
- 支持文字与图片；图片发送前会压缩到 1 MB 以内
- 消息显示「发送中 / 已送达」，失败可以重发
- 可以给每个会话单独设置背景图，图片来自相册并经过系统裁剪
- 可以清空聊天记录（同时清空 AI 上下文），或只删除会话保留好友

### 使用边界

鸽屋是明文传输、没有身份校验的局域网工具，**只建议在可信网络里使用**（家里的 WiFi、自己开的热点）。咖啡厅、学校、共享办公等公共 WiFi 上，同网段的人可以冒充他人、也能抓包看到内容。做公共网络必须先补上身份与完整性（公钥交换 + 每帧 HMAC），这是后续版本的方向。

---

## FUO 与 AI

FUO 是应用里的本地会话。默认它只会打招呼；在会话右上角 →「AI 模型配置」里填上你的接口信息，它就会用大模型回复。

- **协议**：OpenAI 兼容的 `/v1/chat/completions`
- **供应商预设**：OpenAI、Gemini、Anthropic、DeepSeek、通义千问、文心一言、星火、ChatGLM、Kimi、豆包、MiniMax、Mistral、OpenRouter 等，以及 LM Studio / Ollama / llama.cpp 这类本地推理
- **密钥只保存在你的手机上**，请求由应用直接发往你填写的端点
- 可以为模型开启「支持识图」，让图片直接交给模型处理
- 支持多套配置切换，配置页可以测试连接

---

## 权限与隐私

信笺只在你点了操作时才向外部发数据：

| 场景 | 会不会联网 | 发到哪里 |
|---|---|---|
| 编辑、预览、离线运行 | 不会 | — |
| 在线运行 / 在线交互 | 会 | Wandbox 或你填写的 Piston 服务 |
| FUO 对话 | 会 | 你填写的 AI 端点 |
| 鸽屋 | 局域网内部 | 同网络内的设备 |
| 检查更新 | 会 | GitHub Releases |

申请的系统权限：

| 权限 | 用途 |
|---|---|
| 相机 | 拍照发给好友、会话背景图 |
| 照片与视频 / 存储 | 从相册导入 |
| 位置 | 定位（精度分大致 / 精确） |
| 安装未知应用 | 应用内更新 |
| 网络 | 在线运行、AI、更新、鸽屋 |

权限都可以在应用里逐项查看和申请，也可以随时到系统设置里撤销。

---

## 数据与备份

文件、聊天记录、AI 配置都保存在应用私有目录和本地存储里，**卸载会一并删除**。想保留的话，在小家 → 备份里导出全部文件，或把聊天记录导出成文本。

---

## 日志与反馈

如果应用出现问题，可以在设置 → 日志里查看错误记录，把日志发给开发者。

日志有三种记录方式：完整记录（会记录页面切换与点击，可能影响低端机速度）、仅记录错误（默认）、完全不记录。原生崩溃后，下次启动会弹出崩溃日志预览。

反馈问题时，附上日志和复现步骤会更快定位。

---

## 构建（源码）

仓库是一个 Apktool 工程：`modified/` 是打包主体，`native/` 是原生 Java 源码，`runner/` 是离线运行引擎，`tests/` 是回归测试。

需要的工具：JDK 17、Android SDK build-tools 34、Apktool 2.12.1、R8 8.8.34、Node.js。

```powershell
# 回编译
java -jar apktool.jar b modified -o out-unsigned.apk

# 对齐 + 签名
zipalign -p -f 4 out-unsigned.apk out-aligned.apk
apksigner sign --ks <你的密钥> --out 信笺.apk out-aligned.apk
```

修改 `native/` 下的 Java 后需要重新生成 smali：

```powershell
python native\lan\build.py <android.jar> <r8.jar> <apktool.jar> --component <lan|keyboard|python|update|logs|ai|crop|reader>
```

测试：

```powershell
npm ci --prefix tests
node tests\regression.cjs          # jsdom 回归
python tests\run-design.py         # 界面与主题（需要 Playwright + Chromium）
```

源码 ZIP 自带离线运行资源，解压即可按上面的步骤构建。回归用例在 `tests/`。

---

## 常见问题

**运行按钮没有反应？**
旧版 Android System WebView 无法加载运行引擎，请在应用商店更新系统 WebView。

**联网运行失败？**
在线运行依赖 Wandbox 的可用性；网络受限时可以改用本地运行（Python、C/C++）。

**鸽屋搜不到对方？**
确认两台设备连的是同一个 WiFi（部分路由器的「AP 隔离」会挡住设备间通信），并都开启了局域网聊天。

**换了手机，原来的文件怎么办？**
先在旧设备上导出备份，再在新设备上导入。

**我可以自己编译吗？**
可以，仓库里包含了完整的工程与构建脚本。

---

## 致谢

感谢 [QuickJS](https://bellard.org/quickjs/)、[Pyodide](https://pyodide.org/)、[Wandbox](https://wandbox.org/)、[YOWASP](https://yowasp.org/) 与 [Lottie](https://airbnb.io/lottie/) 等开源项目，以及所有提出问题和建议的朋友。

赞助与联系方式见应用内「小家 → 赞助」。

---

## 许可证

信笺以 **GNU General Public License v3.0 or later** 发布，全文见 [LICENSE](LICENSE)。

随包的第三方组件各自保留原许可证（QuickJS / quickjs-emscripten、Lottie、Pyodide（MPL-2.0）、LLVM/Clang（Apache-2.0 WITH LLVM-exception）、YoWASP Clang、XCC、Browser WASI Shim 以及各 wheel）。逐项核对见 [NOTICE.md](NOTICE.md) 与 [LICENSE-AUDIT.md](LICENSE-AUDIT.md)。

图标、应用名称与头像等美术素材的再分发条件仍在核对，见 LICENSE-AUDIT.md 的待确认清单。
