# Antigravity 反重力代理启动器（本机增强版）

版本见 [VERSION](VERSION) · [下载 Windows 便携包](https://github.com/z1251175960-cyber/antigravity-proxy-launcher/releases/latest) · [English](README.en.md)

本分支保留 [上游](https://github.com/gdSHAY/antigravity-proxy-launcher) 的固定端口 VBS 方案，并提供能自动发现当前本机代理的 PowerShell 启动器。只对新启动的进程树设置代理，不更改系统代理或永久环境变量。

普通用户可以下载 Release 中的 `*-windows.zip`，完整解压后按 [便携包说明](docs/WINDOWS.md) 操作。以下命令均在解压目录或仓库根目录运行。原版 VBS、测试和发布工具只包含在完整源码中。

## 不联网，先检查配置与启动计划

```powershell
.\scripts\Get-AntigravityProxyStatus.ps1 -ConfigOnly -ConfigPath .\launcher.example.json -AsJson
.\scripts\Start-AntigravityWithCurrentProxy.ps1 -PlanOnly -AsJson
```

第一条只检查示例文件；第二条按实际启动参数和本机配置生成预览，不找应用、不发代理请求。`-ValidateOnly` 不同，它会发起协议探测。配置报错看 `errorContext` 和 `hint`，选项冲突看 `warningDetails`。完整源码有 [JSON 编辑器结构定义](launcher.schema.json)，用编辑器的文件关联功能加载，不要把 `$schema` 填入配置。

替换配置前可以先比较两份文件；报告只列已知字段名，不显示值。用 `-NoConfig` 代替第一个文件可以与内置默认值比较。

```powershell
.\scripts\Get-AntigravityProxyStatus.ps1 -ConfigOnly -ConfigPath .\launcher.example.json -CompareConfigPath .\launcher.local.json -AsJson
```

自动化时可加 `-FailOn Invalid`、单文件 `-FailOn Warning` 或比较时 `-FailOn Change`。退出码 0 表示符合所选条件；2 表示输入无效，3 表示存在警告，4 表示设置有变化。

## 推荐启动方式：每次自动发现当前代理

先完全退出 Antigravity，再运行：

```powershell
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File `
  ".\scripts\Start-AntigravityWithCurrentProxy.ps1"
```

只检查代理，不启动软件：

```powershell
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File `
  ".\scripts\Start-AntigravityWithCurrentProxy.ps1" `
  -ValidateOnly
```

自动化场景可让启动器只输出 JSON。仅校验时不要求安装 Antigravity，除非明确配置了应用路径：

```powershell
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File `
  ".\scripts\Start-AntigravityWithCurrentProxy.ps1" `
  -ValidateOnly -AsJson
```

需要传入包含空格、引号或空字符串的参数时，在已经打开的 PowerShell 中直接调用脚本，避免再经 `powershell.exe -File` 解析 JSON 内部的引号：

```powershell
$argvJson = ConvertTo-Json -InputObject @('--user-data-dir','C:\Users\me\Antigravity Data') -Compress
& .\scripts\Start-AntigravityWithCurrentProxy.ps1 -ArgumentsJson $argvJson
```

`-ArgumentsJson` 必须是字符串数组。`[]` 表示清空配置文件中的启动参数，`[""]` 表示一个空字符串参数。不要同时显式指定 `-Arguments` 与 `-ArgumentsJson`。

配置文件也可使用 `"ArgumentList": ["--name", "two words", ""]`。此时请省略 `Arguments` 或将其留空，显式命令行参数优先。

如需桌面入口但不想覆盖原版入口，可先预览再创建动态代理快捷方式：

```powershell
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\scripts\install-auto.ps1 -WhatIf
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\scripts\install-auto.ps1
```

安装在非标准目录时给 `install-auto.ps1` 指定 `-AppPath`，快捷方式会保留这个绝对路径。未指定时，每次启动仍会重新读取配置。默认快捷方式使用 `-Proxy Auto`；指定 `-ConfigPath` 则按文件中的代理设置启动。

查看不启动软件的结构化状态（尚未安装 Antigravity 时可加 `-SkipAppCheck`）：

```powershell
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\scripts\Get-AntigravityProxyStatus.ps1 -AsJson
```

可选的 `scripts\diagnose.ps1 -AsJson` 会发送不含登录凭据的测试 POST。`direct` 强制直连；只有选定代理后才执行 `proxy`，即使父进程设置了 `NO_PROXY=*` 也不会绕过它。输出只包含端点来源（协议、主机及端口），不显示路径、查询、片段或响应正文。HTTP 400 等响应只有在 curl 正常退出时才表示网络可达。

在完整源码中生成清单（默认只输出 JSON，不写入仓库）：

```powershell
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\scripts\New-ReleaseManifest.ps1
```

默认快捷方式名为 `Antigravity (Auto Proxy).lnk`；删除该新增入口：

```powershell
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\scripts\uninstall-auto.ps1
```

脚本默认 `-Proxy Auto`，按以下顺序读取候选并验证：

1. 进程级 `HTTP_PROXY`、`HTTPS_PROXY`、`ALL_PROXY`；
2. 已启用的 Windows 代理设置；
3. Clash Verge 运行配置的顶层 `mixed-port`、`port`、`socks-port`；
4. 受支持代理进程的本机监听。`Get-NetTCPConnection` 不可用时回退到 `netstat.exe`。

默认仅接受 `mihomo`、`clash`、`xray`、`v2ray`、`sing-box`、`v2rayN` 等支持的进程拥有的回环监听。会核对地址、端口和进程，随后做 HTTP CONNECT、HTTPS 代理 TLS + CONNECT 或 SOCKS5 无认证协商；不同地址上的同一端口不能相互证明。`-AllowRemoteProxy` 只放宽**显式**端点的本机及归属限制，仍需验证协议。自动发现不会借此跳过进程检查。

地址必须有明确的端口（1–65535），例如 `127.0.0.1:7890`、`http://[::1]:7890` 或 `socks5://127.0.0.1:1080`。不接受含凭据、路径、查询或片段的代理地址。

配置文件只接受一个 JSON 对象。请用双引号，不使用注释、尾逗号或重复键；字段名称忽略大小写。

可选的 `launcher.local.json` 使用 `SchemaVersion: 1`，可复制 [示例](launcher.example.json) 后编辑。默认 `ProxyTimeoutMilliseconds` 为 1500，单个候选的 TCP、TLS、发送和分片读取共用这段时间。默认 `ChromiumBypassList` 为 `localhost;127.0.0.1;::1`。命令行参数优先；显式配置缺失或内容错误时不会悄悄回退到自动探测。可加 `-NoConfig` 忽略文件排错。

在状态 JSON 中，`proxyValidationMode` 区分 `listener_and_protocol` 和 `protocol_only`。后者没有本机监听属主证据。`-SkipAppCheck` 将检查范围改为 `proxy_only`；配置错误仍会导致 `healthy=false`。详见 [协议与发现说明](docs/PROTOCOL-DISCOVERY.md)。

### 选择范围和诊断

- `-DiscoverySource Environment|Windows|Clash|Listeners|All` 控制自动发现。`-DiscoveryMaxCandidates`（默认 256）限制候选数量；`-DiscoveryBudgetMilliseconds`（默认 0，即不限制）限制新检查的调度。它们和 `RequireOwnerPath` 都可以写入配置。
- `-NoProxySource All|Process|Windows|None` 选择子进程的绕过规则来源，默认合并进程与 Windows 设置。`None` 仍保留回环地址和 `AdditionalNoProxy`。这不改变 Chromium 自己的绕过列表。
- `.\scripts\diagnose.ps1 -ConfigPath .\launcher.local.json -Shareable` 使用指定配置，默认仅测试代理。无文件时默认 `Both`，包含直连；如不想直连，请明确加 `-Route Proxy`。分享前检查输出，完整 JSON 可能包含本机路径和端点。
- 快捷方式可以用 `-ShortcutName Team.lnk -ConfigPath .\launcher.local.json` 固定配置文件。`-Archive` 归档，`-IncludeBackupDetails` 查看备份槽位和 SHA-256，`-RestoreBackupIndex` 只在原名称空闲且能确认归属时重建启动命令。先加 `-WhatIf -AsJson` 预览，见 [便携包说明](docs/WINDOWS.md)。

## 上游固定 VBS 方案

上游脚本仍可使用：

```powershell
powershell.exe -ExecutionPolicy Bypass -File .\scripts\diagnose.ps1 -Proxy http://127.0.0.1:7890
powershell.exe -ExecutionPolicy Bypass -File .\scripts\install.ps1 -Proxy http://127.0.0.1:7890
```

它适合代理端口稳定的场景；`install.ps1` 会生成 `%APPDATA%\Antigravity\Antigravity-Proxy.vbs` 并创建桌面快捷方式。卸载：

```powershell
powershell.exe -ExecutionPolicy Bypass -File .\scripts\uninstall.ps1
```

## 设计边界

- 只给 Antigravity 进程树注入 `HTTP_PROXY`、`HTTPS_PROXY`、`ALL_PROXY` 及大小写兼容变量；不写用户/机器环境变量，不改 Clash，不改注册表。
- `NO_PROXY` 默认合并进程和 Windows 规则，并确保 `localhost`、`127.0.0.1`、`::1` 直连。
- 不强制关闭已经运行的 Antigravity；单实例程序必须先完全退出再启动。
- 当前启动器只负责代理传递和本机网络路径验证，不证明账号、OAuth、上游服务或模型可用性。

## 测试与发布

```powershell
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\tests\Test-Launcher.ps1
pwsh.exe -NoLogo -NoProfile -NonInteractive -File .\tests\Test-Launcher.ps1
pwsh.exe -NoLogo -NoProfile -NonInteractive -File .\scripts\Test-Release.ps1 -ExpectedVersion (Get-Content .\VERSION).Trim() -RunBothPowerShell
```

完整测试说明见 [`docs/TESTING.md`](docs/TESTING.md)，当前上游复核与 fork 边界见 [`docs/GITHUB-UPSTREAM.md`](docs/GITHUB-UPSTREAM.md)。

### 核对下载与历史记录

先用 `Get-FileHash -Algorithm SHA256` 对照发布页上可信的摘要。便携包为 `*-windows.zip`；需要清单逐文件验证时请使用同版本附加的 `*-source.zip`，不要用自动生成的 Source code 压缩包代替。在可信的同版完整源码中运行 `Test-LauncherPackage.ps1` 可核对 12 个运行文件；`Test-ReleaseManifest.ps1` 核对解压后的源码。两者都支持 `-ExpectedSha256`，分别传入 ZIP 和清单文件的摘要。

[系列索引](docs/SERIES.md) 从 `v82.0.1` 开始，每组含 10 个版本化增量。每个增量有回归场景；仅测试或文档的增量不是新的运行功能。可用 `.\scripts\Test-ScenarioIndex.ps1 -AsJson` 检查索引，再用 `.\tests\Test-Scenarios.ps1 -Series 158 -CaseNumber 1` 复现单个场景。
