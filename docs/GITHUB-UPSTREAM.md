# GitHub 上游连接记录

## 当前上游

- Repository: `https://github.com/gdSHAY/antigravity-proxy-launcher.git`
- Branch: `main`
- 已读取提交：`2e91fe4af33b40e42eb12eec076d91963779f20b`
- 读取时间：2026-12-19
- 本地上游快照：`E:\codexpro\output\antigravity-github-connect-20261219\upstream`

## 已合入本地工作区的上游内容

- `SKILL.md`
- `README.en.md`
- `LICENSE`
- `scripts\Antigravity-Proxy.vbs`
- `scripts\diagnose.ps1`
- `scripts\install.ps1`
- `scripts\uninstall.ps1`

原有本机启动器仍保留，并在此基础上增加了：

- `scripts\ProxyLauncher.Common.ps1`：动态发现并验证本机代理监听，拒绝未识别进程占用的端口。
- `scripts\Start-AntigravityWithCurrentProxy.ps1`：默认 `-Proxy Auto`，每次启动重新读取当前代理；只向 Antigravity 子进程注入代理环境，不修改当前 PowerShell、用户环境变量或系统代理。
- 支持 `-ValidateOnly`、`-Arguments`、启动超时和显式本机代理 URL。
- `scripts\install-auto.ps1` 可创建独立的动态代理桌面入口；默认不覆盖原版快捷方式，`uninstall-auto.ps1` 只移除新增入口。

## 发布边界

本次只读取 GitHub 并更新本机工作区，没有向 GitHub 提交、推送、创建分支或修改远端 Issue/PR。后续若要发布，先审查本地差异并取得明确的提交/推送授权。
