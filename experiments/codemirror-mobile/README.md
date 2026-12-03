# CodeMirror 6 Android 输入实验

实验版为 `0.9.5-cm6.2`，版本代码 44，以正式 0.9.4 对应源码 `4dc57c7` 为基线。独立 APK 使用 `tt.xinjian.cn.cm6lab`，可与正式版并存。同页的原生 textarea 用于输入对照。旧实验 APK 及实测报告保存在上一轮的 `test-builds/cm6-mobile/`。

正文内长按使用 Android 的选词、控制柄与菜单。长按左侧行号可选中整行，正文范围和 CodeMirror 的撤销记录共用同一编辑器。Android 上超过 40 万 UTF-16 单元的区段应分段复制或剪切，系统纯文本剪贴板受 Binder 传输大小限制。

## 构建与验证

首次构建且本地缺少依赖时，执行 `npm.cmd ci --cache .npm-cache --ignore-scripts --no-audit --no-fund`。

```powershell
npm.cmd run build
python -X utf8 package-lab.py
node android.cjs install
node run-native-selection.cjs
$env:XJ_IME_CASES = 'mixed,removal,history,alternate,switchFile,background,focusTransfer'
node run-ime.cjs cm6
node run-memory.cjs
```

构建使用本机既有 apktool、Android build-tools、0.9.4 测试包和开发签名。已有依赖时可直接执行构建。产物写到工作区 `test-builds/cm6-mobile-0.9.5-cm6.2/`。设备默认是 MuMu，ADB 默认端口 5049。可设置 `XJ_ADB`、`XJ_ADB_PORT` 和 `XJ_ANDROID_SERIAL` 选择其他已连接设备。用 `XJ_CM6_OUTPUT` 指定单独的结果目录，并用 `XJ_CM6_APK` 选择安装包。

Android 中文脚本的软键盘坐标对应 1080 × 1920 的 Fcitx5 Android 0.1.3。复现时选择拼音，并在「拼音 → 预编辑模式」选择「拼音串」。内存脚本默认需要设备真实离线。可显式使用 `XJ_ALLOW_CDP_OFFLINE=1` 在 WebView 中模拟断网，报告会区分两种模式。

设置 `XJ_LONG_EDIT=1` 后运行内存脚本可连续测量三轮。每轮打开 5 万行样本，在 Android WebView 内反复插入和删除字符 10 分钟，再测量多文件、关闭和销毁阶段。文件 `android-memory-long.json` 每完成一轮更新一次。

开始中文试验前，检查软键盘空格键仍标为拼音。Fcitx 选中后仍可切到英文，英文预测同样能产生组合事件，事件日志无法单独确认拼音模式。两种输入控件都应先用「你好」确认候选栏和输入坐标。

上一轮在此环境中记录到拼音预编辑退格后字母残留。新一轮仍记录三个捕获层级的 `compositionend`，包括 `isTrusted=false`。原生菜单测试在 MuMu Android 12 中文系统中读取浮动窗口的实际边界，使用本地样本验证剪贴板行为。结果、未验收项及内存对比见 [Android 实测报告](TEST_RESULTS.md)。

## 日志与文件状态

输入事件诊断默认关闭，开关只保留当前页面内最近 512 条记录，关闭会立即清空。记录序号、相对时间、目标类型、监听层级、可信标记、选区偏移、输入数据长度、文档长度和事务类型。两种编辑控件共用记录方式。报告中的测试内容是合成样本。

两个同名样本文件使用独立的 CodeMirror 状态，包含各自光标、滚动位置和撤销历史。组合输入未结束时，切换文件和工具栏编辑命令会等待用户明确结束输入。实验文件状态只保存在内存。实验页中的原生输入对照用于诊断浏览器事件，双引擎的正式文件读写和设置入口属于后续集成。
