# Antigravity 代理启动器 · Windows 便携包

完整解压 `*-windows.zip` 到一个固定文件夹，在这个文件夹打开 **Windows PowerShell 5.1 或 PowerShell 7**。下列命令都从这里运行。不需要 Git、管理员权限或安装模块。不要把脚本单独移出 `scripts`。

启动器只为新启动的进程树设置代理，不改系统代理、用户环境变量或 VPN，不会强制关闭现有 Antigravity。先用不联网的两条命令确认配置，再按需要检查代理或启动程序。

## 1. 离线核对，不启动程序

```powershell
.\scripts\Get-AntigravityProxyStatus.ps1 -ConfigOnly -ConfigPath .\launcher.example.json -AsJson
.\scripts\Start-AntigravityWithCurrentProxy.ps1 -PlanOnly -AsJson
```

第一条检查示例配置。看 `valid`、`errorContext` 和 `warningDetails`。第二条预览实际设置和开关，不查询监听、不查找程序、不发送请求。`commandUnits` 为 null 表示还缺实际安装路径或代理地址，`commandUnitsLowerBound` 只是长度下限。两条都不代表代理可以连接。

如需保存设置，将 `launcher.example.json` **另存为** `launcher.local.json`，不要覆盖已有配置。示例：

```json
{
  "SchemaVersion": 1,
  "Proxy": "Auto",
  "DiscoverySource": "All",
  "DiscoveryMaxCandidates": 12,
  "DiscoveryBudgetMilliseconds": 3000,
  "NoProxySource": "All",
  "AdditionalNoProxy": "docs.example.test",
  "ArgumentList": ["--new-window"]
}
```

- 配置是单个 JSON 对象。用双引号，不写注释、尾逗号、重复键或密码。Windows 路径的反斜杠写成 `\\`。
- 需要准确保留空格、引号或空参数时用字符串数组 `ArgumentList`，同时删除 `Arguments` 或留空。临时传参时在打开的 PowerShell 中直接用 `-ArgumentsJson '["two words",""]'`。它和 `-Arguments` 不能同时使用。
- 命令行参数优先。`-NoConfig` 跳过本机配置；`-ConfigPath` 明确指定的文件必须存在且有效。`-ConfigOnly` 只检查文件，不接受运行时代理开关。

对比两份配置时只显示变更字段名，不输出值。以下命令需先保存本机配置：

```powershell
.\scripts\Get-AntigravityProxyStatus.ps1 -ConfigOnly -ConfigPath .\launcher.example.json -CompareConfigPath .\launcher.local.json -AsJson
```

`sameSettings` 比较加载后的设置。仅把默认值明确写入文件时，字段可能出现在 `onlySuppliedInComparison`，但不算值变化。自动化时加 `-FailOn Invalid`、单文件 `-FailOn Warning` 或比较时 `-FailOn Change`：通过为 0，输入无效为 2，触发警告为 3，设置变化为 4。不加时请读取报告。

## 2. 检查代理，再启动

```powershell
.\scripts\Get-AntigravityProxyStatus.ps1 -NoConfig -SkipAppCheck -Shareable
.\scripts\Start-AntigravityWithCurrentProxy.ps1 -ValidateOnly -AsJson
```

第一条使用内置默认值，第二条使用实际配置。都可能发送协议探测，不启动应用。手动指定时，把示例中的 `7890` 换成实际端口：

```powershell
.\scripts\Start-AntigravityWithCurrentProxy.ps1 -Proxy http://127.0.0.1:7890 -ValidateOnly -AsJson
```

确认后，先完全退出 Antigravity（包括后台实例），再执行：

```powershell
.\scripts\Start-AntigravityWithCurrentProxy.ps1
```

找不到程序时追加 `-AppPath "D:\Apps\Antigravity\Antigravity.exe"`，换成自己的绝对路径。`-SkipWindowCheck` 只观察新进程是否存活，不保证窗口就绪。

### 候选与验证

`DiscoverySource` 默认 `All`，依次检查进程变量 `Environment`、已启用的 `Windows` 设置、`Clash` 顶层端口和受支持进程的 `Listeners`。也可用同名命令行开关选择一个来源。自动模式只接受回环监听。`RequireOwnerPath` 额外要求可读且匹配的进程路径，不是数字签名验证。

`ProxyTimeoutMilliseconds` 默认 1500，单个候选的 TCP、TLS、写入和分片读取共用预算。`DiscoveryMaxCandidates` 默认 256（1–1024），限制自动选择和报告中的候选数。`DiscoveryBudgetMilliseconds` 为 0 时不限制总调度时间，或设 100–120000；剩余不足 100 毫秒不再开始新检查。这不是强行中断 Windows API。显式端点不消耗自动选择预算。

代理地址必须有端口，支持 `http`、`https`、`socks5`、`socks5h`。不接受账号密码、查询参数或非根路径。`-AllowRemoteProxy` 对显式代理只验证协议，没有本机属主证据；不能与显式代理的 `-RequireOwnerPath` 同用。HTTP CONNECT 成功只说明代理对该隧道请求返回完整 2xx，SOCKS5 仅检查无认证方法协商。

### 绕过规则

`NoProxySource` 仅影响子进程的 `NO_PROXY`，与候选来源、Chromium 的 `ChromiumBypassList` 相互独立。默认 `All` 继承进程和 Windows 规则；`Process` 或 `Windows` 只继承其中一类；`None` 不继承这两类。始终保留 `localhost`、`127.0.0.1`、`::1` 与 `AdditionalNoProxy`。显式 `-AdditionalNoProxy ''` 清空文件追加项。避免单独的 `*`，它可能让客户端绕过全部代理。合并结果超过 32,766 个 UTF-16 单元会拒绝启动，不会静默截断。

## 3. 可选快捷方式

先预览，确认后去掉 `-WhatIf` 执行。默认入口固定使用 `-Proxy Auto`。不同配置请用不同名称；显式指定 `-ConfigPath` 的入口会在下次启动时重新读取该文件，包括它的 Proxy 设置。

```powershell
.\scripts\install-auto.ps1 -WhatIf -AsJson
.\scripts\install-auto.ps1 -ConfigPath .\launcher.example.json -ShortcutName Team.lnk -WhatIf -AsJson
.\scripts\Get-ShortcutMetadata.ps1 -ShortcutName Team.lnk -IncludeBackupDetails -AsJson
.\scripts\uninstall-auto.ps1 -ShortcutName Team.lnk -Archive -WhatIf -AsJson
```

三条工具都接受 `-ShortcutDirectory` 指向已有目录（默认桌面）。检查、归档和恢复时要用相同的启动器目录、快捷方式名称及目录。`-ReplaceExisting` 保留原始备份。卸载时加 `-Archive` 会保留文件；不加会移除确认归属的快捷方式。

要恢复已归档的启动器命令，先检查 `backupDetails`。`.bak` 是槽位 0，`.bak.N` 是槽位 N。确认来源可信后，替换下方槽位及摘要，再预览：

```powershell
.\scripts\install-auto.ps1 -ShortcutName Team.lnk -RestoreBackupIndex 0 -ExpectedBackupSha256 $expectedHash -WhatIf -AsJson
```

预览只检查路径和摘要，实际恢复还要核对归属，且目标名称必须空闲。恢复会重建启动命令，保留归档，不恢复自定义热键或图标。不会执行备份。原来属于其他应用的快捷方式不能用这个命令恢复。

## 4. 故障定位

- `proxy_not_found`：确认本机代理程序已运行，再用 `-IncludeDiscoveryReport -Shareable` 查看尝试数和覆盖范围。完整报告中的 `allCandidatesRejected` 只指已经尝试的候选；全量结论看 `inventoryComplete` 与 `allDiscoveredCandidatesRejected`。
- 配置错误：先 `-ConfigOnly`，再 `-NoConfig -PlanOnly` 区分文件和命令行问题。
- 需要实际 HTTPS 诊断时，可以只走代理。下列命令会联系目标站点，不是离线测试：

```powershell
.\scripts\diagnose.ps1 -Route Proxy -Method Head -UseEndpointAsProbe -Shareable
.\scripts\diagnose.ps1 -ConfigPath .\launcher.example.json -Shareable
```

诊断默认不读取本机配置，`-ConfigPath` 必须显式传入。指定文件时默认仅走代理；不指定时默认 `Both`，会同时测试直连和代理。`Direct` 仅直连，不能和配置文件同用。默认向 Google OAuth 端点发送不含账号凭据的测试 POST，`Head` 的响应可能不同。HTTP 4xx/5xx 只说明收到服务端响应。代理检查和诊断都**不能证明账号、OAuth 或模型可用**。求助时优先用 `-Shareable`，发布前检查内容；完整 JSON 可能含路径、主机、端口或 PID。

## English quick start

Extract the entire Windows ZIP. Run the two offline checks in section 1 before the network probes in section 2. `-PlanOnly` never starts the app; `-ValidateOnly` performs a real proxy check. Fully quit Antigravity before launching. A configured shortcut uses the chosen JSON file; a plain auto shortcut forces Auto. Diagnostics with a profile default to the proxy route only. Without a profile the default is Both, including a direct request. See the [English guide](https://github.com/z1251175960-cyber/antigravity-proxy-launcher/blob/main/README.en.md) and [source repository](https://github.com/z1251175960-cyber/antigravity-proxy-launcher).
