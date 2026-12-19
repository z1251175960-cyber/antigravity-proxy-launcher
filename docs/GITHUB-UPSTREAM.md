# GitHub 上游连接记录

## 当前上游

- Repository: `https://github.com/gdSHAY/antigravity-proxy-launcher.git`
- Branch: `main`
- 已读取提交：`2e91fe4af33b40e42eb12eec076d91963779f20b`
- 读取时间：2026-12-19
- 本地上游快照：`E:\codexpro\output\antigravity-github-connect-20261219\upstream`

## 当前发布 fork

- Repository: `https://github.com/z1251175960-cyber/antigravity-proxy-launcher`
- 本地 `origin`：上述 fork；本地 `upstream`：原始仓库。
- 已推送主分支：`main`，当前提交包含十个小版本系列 `v0.2.1`–`v0.2.10`。
- 已创建正式 GitHub Release：`v0.2.10`。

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

原始上游仓库只有读取权限，因此没有直接修改 `gdSHAY` 的仓库；在用户明确授权后已创建并推送到当前用户的 fork。未修改原始仓库的 Issue/PR。
