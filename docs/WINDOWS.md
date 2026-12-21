# Antigravity 代理启动器 · Windows 便携包

将 ZIP **完整解压到固定目录**，在该目录打开 PowerShell。支持 Windows PowerShell 5.1 和 PowerShell 7。程序不会写入系统代理，也不会强制关闭 Antigravity。

## 1. 先检查，不启动应用

```powershell
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\scripts\Get-AntigravityProxyStatus.ps1 -NoConfig -SkipAppCheck -AsJson
```

只检查代理时，`healthy: true` 表示发现的本机代理通过协议探测，不表示登录成功。若 `proxyErrorCode` 为 `proxy_not_found`，请确认本机代理程序正在运行。也可以手动指定端口（将示例中的 `7890` 替换成实际端口）：

```powershell
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\scripts\Start-AntigravityWithCurrentProxy.ps1 -Proxy http://127.0.0.1:7890 -ValidateOnly -AsJson
```

## 2. 启动

完全退出所有 Antigravity 窗口及后台实例，再执行：

```powershell
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\scripts\Start-AntigravityWithCurrentProxy.ps1
```

找不到应用时，追加 `-AppPath "D:\Apps\Antigravity\Antigravity.exe"`，并换成实际的绝对路径。要保存配置，请将 `launcher.example.json` 复制为 `launcher.local.json` 后编辑。不要在配置里存放密码或令牌。代理地址需要显式端口，默认仅允许受支持进程拥有的本机回环监听。

## 3. 可选桌面入口

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\install-auto.ps1 -WhatIf
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\install-auto.ps1
```

快捷方式每次启动都自动发现代理。移动或更换解压目录前，用原目录中的脚本移除旧入口：

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\uninstall-auto.ps1
```

## 4. 可选网络诊断

`scripts\diagnose.ps1 -AsJson` 使用 Windows 自带的 curl 向默认 Google OAuth 端点发送不含账号凭据的测试 POST，分别尝试直连和已验证的代理。HTTP 400 等响应只代表网络可达，不能证明账号、OAuth 或模型可用。

[源代码与版本记录](https://github.com/z1251175960-cyber/antigravity-proxy-launcher)

## Offline profile inspection

```powershell
.\scripts\Get-AntigravityProxyStatus.ps1 -ConfigOnly -ConfigPath .\launcher.example.json -AsJson
```

This checks only the specified settings and the file's own remote permission. It does not contact a proxy or check the executable. Look at `valid`, not the shell exit code. Use `-NoConfig` instead of `-ConfigPath` to see the defaults. The report omits paths, hostnames and argument text.

The `arguments` object counts input switches and predicts automatic injection. `warningCodes` is advisory: repeated or conflicting Chromium switches, unused permission and a bypass setting superseded by argv are reported without changing the file or rejecting explicit choices. Review these warnings before launching; file validation cannot determine the app's final routing.

## Extra bypass rules

Add `"AdditionalNoProxy": "docs.example.test,assets.example.test"` to a local profile to extend the child process's `NO_PROXY`. The default is empty. The launcher keeps loopback, parent and Windows entries; it never persists the result. Avoid `*` unless all destinations should bypass proxy-aware tools. Chromium has its own `ChromiumBypassList`. Support for wildcards and CIDR depends on the child program.

Use `-AdditionalNoProxy 'one.example.test;two.example.test'` on the start or status command to replace the file contribution for one invocation. Inside PowerShell, `-AdditionalNoProxy ''` clears that contribution. `noProxySummary` on runtime status reports counts and a literal wildcard indicator, not the domain list.

## Controlling discovery

Select `-DiscoverySource Environment`, `Windows`, `Clash` or `Listeners` to limit where automatic selection looks for candidates. The default `All` follows this order. This does not disable owner checks, change explicit `-Proxy` validation, or affect where Windows bypass rules are read.

`-DiscoveryMaxCandidates 12` caps automatic selection and reporting (default 256, range 1–1024). `-DiscoveryBudgetMilliseconds 3000` limits new checks using one stopwatch shared with the optional report. Use 0 to disable it, or 100–120000 ms. If less than 100 ms remains, no new validation starts. It is a scheduling limit, not cancellation of Windows API calls. Explicit proxy validation does not spend this budget. Compare `selectionAttempts`, `candidateLimitReached` and `discoveryBudgetExhausted` with the report's `unattemptedCount` and `budgetExhausted`.

Use `-RequireOwnerPath` to reject a listener if its process path cannot be read or its executable name does not match. This does not verify a digital signature. For an explicit proxy, do not combine this with `-AllowRemoteProxy`, which requests protocol-only validation.

For `-IncludeDiscoveryReport`, `allCandidatesRejected` refers only to attempts. Use `allDiscoveredCandidatesRejected` and `inventoryComplete` before drawing conclusions about the whole inventory. `stopReason` distinguishes a source error, count cap, time budget or completion.

## Interpreting protocol evidence

Status `proxyProbe.scope` distinguishes TCP setup, proxy TLS, an HTTP CONNECT response, and a SOCKS5 greeting. Only a successful HTTP CONNECT verifies the proxy's acknowledgement of that tunnel request. A SOCKS greeting checks no-auth method selection only. Neither proves OAuth, account, model or app availability. Inspect `appErrorCode` separately from `configErrorCode` and `proxyErrorCode`.

## Route-specific diagnostics

```powershell
.\scripts\diagnose.ps1 -Route Proxy -AsJson
.\scripts\diagnose.ps1 -Route Direct -AsJson
```

`Proxy` never sends the diagnostic request directly, including on discovery failure. `Direct` does not resolve a proxy. The default `Both` compares the routes. Inspect `routeVerdict`, then each row's `attempted`, `state` and `code`. HTTP 4xx or 5xx still shows that a server responded, not that sign-in works.

For a concise report use `.\scripts\diagnose.ps1 -Shareable -Route Proxy -Method Head -UseEndpointAsProbe`. This requests only the proxied route, omits process inventory and does not include addresses or free-text errors. `Head` avoids POST data but endpoint behavior can differ from POST. `-UseEndpointAsProbe` uses the endpoint authority in the preflight CONNECT, rather than the default probe target; it cannot be combined with `-ProxyProbeTarget`. A SOCKS preflight only negotiates a method. Use `-SkipProcessCheck` to omit CIM queries in a full report.

JSON validation errors for the endpoint or timeouts return `resultType: error` and a nonzero process exit. For valid inputs, inspect the actual route states even when the script exits successfully.

## Inspect or archive a shortcut

All three shortcut tools accept `-ShortcutDirectory` for an existing folder (default: Desktop) and `-ShortcutName` for the leaf filename. Preview the change before saving. Use the same arguments and launcher folder when inspecting or removing it.

```powershell
.\scripts\install-auto.ps1 -WhatIf -AsJson
.\scripts\Get-ShortcutMetadata.ps1 -AsJson
.\scripts\uninstall-auto.ps1 -Archive -WhatIf -AsJson
```

Remove `-WhatIf` to perform the indicated action. `-ReplaceExisting` keeps a backup of the prior file. `-Archive` moves an owned link to a free `.bak` or numbered `.bak.N` slot. If you want to restore it, verify the backup and rename it back to its original `.lnk` filename only when that name is free.

For help with the launcher, share `.\scripts\Get-AntigravityProxyStatus.ps1 -Shareable -SkipAppCheck` instead of full JSON. Add `-IncludeDiscoveryReport` to include aggregate coverage, not individual attempts. Check the output before posting it.
