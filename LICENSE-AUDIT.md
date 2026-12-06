# 信笺授权与第三方组件核查

核查基线为 `v0.9.0`（`8d2bf7d`），包括 Git 树、锁文件、运行时准备脚本和正式源码 ZIP。Git 历史显示多个贡献者，提交记录可以核对贡献来源。

自 `v0.9.1` 起仓库采用 **GNU General Public License v3.0 or later**，正文见 [`LICENSE`](LICENSE)，第三方组件声明见 [`NOTICE.md`](NOTICE.md)。采用许可证时已知的缺口记录在下方「采用 GPL-3.0 后仍待确认」，逐项查清后再更新本文件。

正式源码包内的许可证路径以下均相对于 `modified/assets/www/`。

| 组件 | 用途与版本依据 | 随附许可证 |
| --- | --- | --- |
| QuickJS、quickjs-emscripten | JS Worker。适配包 `0.32.0` 见 `runner/package-lock.json`，已捆绑引擎的独立版本待核查 | MIT，`QuickJS-LICENSE.txt` |
| Lottie / Bodymovin | 本地动效。随包 `lottie.min.js` 自报 `5.12.2` | MIT，`Lottie-LICENSE.txt` |
| Pyodide | Python WASM 运行时。`runner/prepare-python.py` 固定为 `0.29.3` | MPL-2.0，`python-runtime/LICENSE-Pyodide.txt` |
| LLVM / Clang | C++ 本地编译。`runner/prepare-cpp.py` 固定许可证标签 `llvmorg-21.1.4` | Apache-2.0 WITH LLVM-exception，`python-runtime/clang/LLVM-LICENSE.txt` |
| YoWASP Clang | Clang 的浏览器/WASI 打包，npm 版 `21.1.4-3` | Apache-2.0，`python-runtime/clang/YOWASP-LICENSE.txt` |
| XCC | 本地 C 编译。程序包按 SHA-256 固定，许可证取自 `659a1773f20499864a8c3fdc7cd25cb506092bc1`。程序包与源码提交的对应关系待核查 | MIT，`python-runtime/xcc/LICENSE` |
| Browser WASI Shim | WASI 适配，`runner/prepare-c.py` 固定为 `0.4.2` | 分发附 MIT 与 Apache-2.0 文本，`python-runtime/xcc/shim/LICENSE-MIT` 和 `LICENSE-APACHE` |
| Python 标准库与 wheel | 随包包括 NumPy `2.2.5`、Matplotlib `3.8.4`、Pillow `11.3.0` 和其他 wheel，版本见 `pyodide-lock.json` 和 wheel 文件名 | 各 wheel 的 `.dist-info` 声明和随附许可证各自适用。WASM、标准库和编译器 sysroot 的传递许可清单待核查 |
| esbuild、jsdom、Playwright | 构建或测试。esbuild `0.25.12`、jsdom `26.1.0` 见锁文件。Playwright 按本地测试环境安装 | 以各依赖安装包自带声明为准。正式 APK 不含这些开发工具 |

## 0.9.13 依赖核查

IDE 新诊断代码复用锁文件中的 Lezer Python 1.1.21、JavaScript 1.5.7、HTML 1.3.13、CSS 1.3.9、Java 1.2.2、C++ 1.1.6 和 CodeMirror lint 6.9.8（均为 MIT），以及已随包的 Pyodide 0.29.3。解析器按需加载，兼容已有 Chrome 110 构建目标。未添加 npm 依赖，许可证文本仍随 APK 和源码发布。离线可行性原型的 ECJ 4.12（EPL-2.0）及 Android D8 皆在开发环境使用。

## 0.9.11 依赖核查

沿用原有 CM6、JGit 版本和许可证。编辑历史访问使用既有 `@codemirror/commands`，离线预览提示使用 Android SDK。本版没有新引入第三方代码。

## 0.9.10 发布核查

本版无新增生产依赖，保留原有 JGit 和 CodeMirror 6 许可证声明及锁文件。scrcpy 5.0.1 来自官方发布，仅用于本机真机验收。APK 和源码附件均排除其程序、验收截图、签名材料和凭据。

## 采用 GPL-3.0 后仍待确认

- 准备首版运行版与旧 APK 的来源、再分发许可和相关权利人授权。向各原始贡献者核对希望纳入 GPL-3.0 的代码和范围。
- 核实应用头像、启动器图标、其他图片、SVG 及衍生素材的来源、修改权和再分发条件。应用名称、标志和头像的使用权需要单独确认。
- 本开发分支的启动器图标由用户提供的参考图衍生，前景源图记录在 `design/icons/launcher-foreground.png`。分发授权仍待确认。
- 对随包二进制核对对应源码、构建脚本和分发凭证。保留原始许可及版权信息。复查 LLVM exceptions、MPL-2.0 的 Secondary Licenses 条件及各传递依赖，再判断 GPL-3.0 兼容性与分发义务。
- 0.9.1 已随仓库提供 GNU GPL-3.0 原文（`LICENSE`）与项目、第三方声明（`NOTICE.md`）。上列各项查清后在本文件与 `NOTICE.md` 同步更新结论。

[GNU GPL v3 正文](https://www.gnu.org/licenses/gpl-3.0.html) · [GNU 许可证说明](https://www.gnu.org/licenses/license-list.html)

## 0.9.7 工程 Git

| 组件 | 固定构件 | 兼容性和分发 |
| --- | --- | --- |
| [Eclipse JGit](https://projects.eclipse.org/projects/technology.jgit/releases/7.8.1) | `org.eclipse.jgit:org.eclipse.jgit:7.8.1.202611041320-r` | EDL 1.0，保留上游许可和源码版权。校验并提取相同版本源码，构建 Android 兼容修改。 |
| [JavaEWAH](https://github.com/lemire/javaewah/tree/JavaEWAH-1.2.3) | `com.googlecode.javaewah:JavaEWAH:1.2.3` | Apache-2.0，随 APK 提供上游许可及版权名录。 |
| [SLF4J](https://github.com/qos-ch/slf4j/tree/v_2.0.18) | `org.slf4j:slf4j-api:2.0.18` | MIT，随 APK 提供上游许可。 |
| [Apache Commons Codec](https://commons.apache.org/proper/commons-codec/) | `commons-codec:commons-codec:1.22.1` | Apache-2.0，随 APK 提供上游许可与 NOTICE。 |

EDL 1.0 的三条款 BSD 条件和 MIT 许可可与 GPL-3.0 一同分发。Apache-2.0 组件在 GPLv3 分发中继续保留 Apache-2.0 许可及 NOTICE。当前 DEX 使用纯 Java 核心构件，无 SSH 依赖及 ABI 原生二进制。[GPL 兼容许可证列表](https://www.gnu.org/licenses/license-list.html)

Android 兼容改动集中在流 API、进程 ID 和字符串 API。另调整了浅克隆前后检查的调用条件，并利用 JGit 的 PackParser 限制对象尺寸。依赖二进制和作为修改输入的 JGit 源码使用 SHA-256 锁定。更新依赖时须复查上游安全公告、许可证、APK 体积，并复测实际设备。

2026-12-03 查询 OSV Maven 数据库，上表四个固定版本均未返回已登记的匹配公告。JGit 上游既往安全修复另见 Eclipse 发布说明。[OSV](https://osv.dev/) · [JGit 7.7.1 安全修复](https://projects.eclipse.org/projects/technology.jgit/releases/7.7.1)

## 0.9.8 编辑器

- CodeMirror View `6.44.2`、State `6.7.6`、Language `6.13.1`、Commands `6.11.2` 保持原锁定版本。新增显式依赖 Autocomplete `6.20.4`、Search `6.7.3`、Lint `6.9.8`。
- 官方语言模块包括 Python `6.2.1`、Java `6.0.2`、JavaScript `6.2.5`、C++ `6.0.3`、HTML `6.4.12`、CSS `6.3.1`、JSON `6.0.2`、XML `6.1.0`、Markdown `6.5.3`、SQL `6.10.0`。Lezer 等传递依赖的版本和完整性记录在锁文件，版权与 MIT 许可原文由构建脚本写入 `ide-engine/NOTICE.txt`。
- 2026-12-04 执行 `npm audit --omit=dev`，编辑器运行依赖无匹配公告。使用本地构建资源，针对着色、折叠与移动端输入复用 CodeMirror API。Acode 采用 Ace，未移植该应用源码。Git 工作区保留现有 JGit 和差异交互，未添加 Merge 依赖。

[CodeMirror 官方文档与更新日志](https://codemirror.net/docs/) · [Lezer](https://github.com/lezer-parser) · [Acode 源码与历史](https://github.com/Acode-Foundation/Acode)

## 0.9.9 远程协作

沿用原版本的 Eclipse JGit 7.8.1（EDL 1.0）及 Android 兼容适配。工程归档复用 JGit Bundle 和 Android ZIP，授权复用 Android Keystore、HTTPS 与 GitHub 官方接口。未移植 Acode、PuppyGit、libgit2、isomorphic-git 或 CodeMirror Merge 源码。本版无新增第三方依赖。
