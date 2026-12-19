# Antigravity 反重力代理启动器（本机增强版）

本目录已读取并保留 GitHub 上游 `gdSHAY/antigravity-proxy-launcher` 的 VBS 启动器、安装、诊断、卸载和 Agent Skill 文件；本机增强版另外解决了代理端口动态变化的问题。

## 推荐启动方式：每次自动发现当前代理

先完全退出 Antigravity，再运行：

```powershell
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File `
  "E:\codexpro\projects\antigravity_proxy_launcher\scripts\Start-AntigravityWithCurrentProxy.ps1"
```

只检查代理，不启动软件：

```powershell
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File `
  "E:\codexpro\projects\antigravity_proxy_launcher\scripts\Start-AntigravityWithCurrentProxy.ps1" `
  -ValidateOnly
```

如需桌面入口但不想覆盖原版入口，可先预览再创建动态代理快捷方式：

```powershell
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\scripts\install-auto.ps1 -WhatIf
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\scripts\install-auto.ps1
```

查看不启动软件的结构化状态：

```powershell
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\scripts\Get-AntigravityProxyStatus.ps1 -AsJson
```

诊断脚本也支持 `-AsJson`；诊断输出默认只报告用户/机器代理变量是否存在，不显示变量值、Cookie、OAuth 或代理凭据。

生成当前源码清单（默认只输出 JSON，不写入仓库）：

```powershell
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\scripts\New-ReleaseManifest.ps1
```

默认快捷方式名为 `Antigravity (Auto Proxy).lnk`；删除该新增入口：

```powershell
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File .\scripts\uninstall-auto.ps1
```

脚本默认 `-Proxy Auto`，按以下顺序读取候选并验证：

- Windows 当前代理提示；
- Clash Verge 的运行配置中的 `mixed-port`、`port`、`socks-port`；
- 本机 TCP 监听、代理进程归属和 TCP 连接是否同时成立。

只有 `verge-mihomo`、`mihomo`、`clash`、`xray`、`v2ray`、`sing-box`、`v2rayN` 等代理进程占用的本机监听才会被采用。默认拒绝远端代理和带凭据的代理 URL。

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
- `NO_PROXY` 保留当前进程已有值，并确保 `localhost`、`127.0.0.1`、`::1` 直连。
- 不强制关闭已经运行的 Antigravity；单实例程序必须先完全退出再启动。
- 当前启动器只负责代理传递和本机网络路径验证，不证明账号、OAuth、上游服务或模型可用性。

上游连接记录和已读取提交见 [`docs/GITHUB-UPSTREAM.md`](docs/GITHUB-UPSTREAM.md)。
