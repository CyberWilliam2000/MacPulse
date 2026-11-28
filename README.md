# Mac 脉搏 · MacPulse

**保留常用软件，找出电脑正在忙什么。**

MacPulse is a local-first performance monitor for Apple Silicon Macs. Choose a flowing droplet that rises with load or a desktop orb with CPU, memory, temperature and disk readings. Expand it for process explanations, practical optimization steps and microphone and camera activity.

[下载应用 / Download](https://github.com/CyberWilliam2000/MacPulse/releases/latest) · [反馈问题](https://github.com/CyberWilliam2000/MacPulse/issues) · [MIT License](LICENSE)

## 下载与安装

- 支持 Apple Silicon（M 系列）Mac，macOS 14 或更高版本；部分麦克风状态接口需较新系统支持。
- 从 Releases 下载对应版本的 `MacPulse-*-AppleSilicon.zip`，解压后把 `MacPulse.app` 拖到「应用程序」，双击启动。
- 默认显示桌面小水滴。点击展开看板，拖动可移动。在看板右上角或菜单栏打开「设置」，可在「缩小后显示」里切换小水滴和流水小球。
- 本版本使用本地临时签名，**尚无 Developer ID 签名与 Apple 公证**。首次下载运行可能被 macOS 拦截。请核对下载来源和 SHA-256；公司受管设备请遵循 IT 政策。了解提示含义与处理方式，请阅读 [Apple 官方说明](https://support.apple.com/102445)。
- 脉搏每三天自动检查一次 GitHub 新版，重开应用也沿用上次检查时间。找到新版会在菜单栏显示「有更新」，看板也会出现下载入口。可从菜单栏选择「检查更新」手动查询。更新时先退出旧版，再替换应用包。本地记录保存在用户目录。

## 能做什么

- **桌面水滴和小球**：小水滴平稳时约半满，磁盘持续等待读写、剩余空间很少或出现明显系统压力时，水位升高。流水小球上 CPU、下内存、左温度、右磁盘。macOS 报告严重内存压力，或连续约 30 秒的交换读写达到 8 MiB/s 时，才显示「很努力」。两种样式隐藏时会暂停水波，并跟随系统「减少动态效果」设置。
- **应用列表**：浅绿色卡片显示真实图标、名称、CPU、进程数和内存。展开看板时，一道水痕从第一张应用卡片中央轻轻向下划过，沿途的水光向两侧散开，越往下越淡。动效跟随系统「减少动态效果」设置，滚动时卡片保持对齐。点「任务」看具体进程，点「建议」看可操作的调整，点「关闭」立即结束应用。每行也提供「正常退出」，点击图标可打开应用。采样刷新时保持已有行顺序，手动切换资源视角时重新排序。
- **任务解释**：按用途解释主程序、页面/界面、图形、音频、视频采集、存储等模块。点进程看最近约 24 秒的变化、处理建议和识别依据。
- **摄像头与麦克风**：每两秒被动读取设备状态。麦克风显示可识别的应用、进程、PID 与输入设备；在同一启动身份匹配时关联进程。iPhone 作为麦克风使用时会提示检查应用输入设置。
- **卡顿记录**：点「记录卡顿」，保存点击前最多五分钟的采样和占用较高的进程，并打开这条记录。
- **本机问诊**：根据本机采样与规则回答「谁占内存」「为什么发热」「先调整什么」，不调用远端模型。

## 数据与权限

更新检查访问 GitHub 的公开发布地址。性能采样和设备记录保存在本机。应用无账号、无遥测，无音视频录制。不自动更改输入设备、隐私权限或应用设置。打开应用、正常退出和关闭仅在用户点击时发起。点击「关闭」会向已校验的应用主进程发送结束请求。脉搏会核对应用路径、PID、启动身份和采样是否匹配。

- 连续性能样本留在内存；手动记录保存到 `~/Library/Application Support/MacPulse/incidents.json`。
- 设备使用记录保存到 `~/Library/Application Support/MacPulse/privacy-history.json`，保留最近 30 天、最多 500 条。
- 记录可能含应用名、进程名、PID、设备名及时间；分享反馈前请检查和脱敏。音视频内容、完整命令行、环境变量和聊天正文不写入记录。
- 不需要管理员权限。受限终端、沙盒或硬件差异可能导致部分状态不可读；界面会标出未知或不完整。

## 关闭与读数的边界

点击「关闭」会立即结束应用，未保存内容可能丢失。脉搏确认应用结束后才显示成功。下一轮采样会刷新实际占用。


- 高占用不直接等于卡顿原因。内存结合压力和正在发生的交换判断；磁盘吞吐高不直接等于磁盘等待。
- CPU 100% 约为占满一个逻辑核心；当前没有 GPU 使用率。
- 温度是可读取的最高 PMU tdie 内部探头值，并非机壳温度、核心热点或官方降频阈值。没有读数时显示 macOS 热压力。
- 进程类型只能解释模块用途；无法可靠对应具体文档、聊天或浏览器标签页。未知类型会标明未知或名称推测。
- 音视频服务存在不代表正在采集。摄像头目前只能显示设备状态，无法可靠识别调用应用；请结合 Mac 菜单栏隐私指示点核对。
- 设备历史从应用运行后开始，只记录首次/最后观测，不还原过去完整历史；短于两秒的使用可能遗漏。睡眠、退出或读取中断不会推断精确停止时间。

## 从源码构建

需要 Apple Silicon Mac 和 Xcode Command Line Tools：

```sh
bash test.sh
bash build.sh
open MacPulse.app
```

没有第三方运行时依赖；使用 Swift、SwiftUI、AppKit、C 和 macOS 系统框架。温度探头依赖可选的动态解析系统符号，系统更新后可能不可用，此时保留热压力读数。

```sh
./MacPulse.app/Contents/MacOS/MacPulse --probe
./MacPulse.app/Contents/MacOS/MacPulse --privacy-probe
./MacPulse.app/Contents/MacOS/MacPulse --tasks-probe Lark
./MacPulse.app/Contents/MacOS/MacPulse --dashboard
./MacPulse.app/Contents/MacOS/MacPulse --privacy
bash package.sh
```

打包结果写入 `dist/`。目前只在开发机验证过，尚未覆盖不同型号与所有系统版本；欢迎提交兼容性反馈。

## 参与和许可

欢迎提交 Issue 或 PR，见 [CONTRIBUTING.md](CONTRIBUTING.md)。安全问题见 [SECURITY.md](SECURITY.md)。

以 [MIT 协议](LICENSE) 开源，允许个人和公司修改、商用及再分发，并保留版权和许可声明。
