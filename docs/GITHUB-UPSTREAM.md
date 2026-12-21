# GitHub 上游连接记录

## 当前上游

- Repository: `https://github.com/gdSHAY/antigravity-proxy-launcher.git`
- Branch: `main`
- 已读取提交：`2e91fe4af33b40e42eb12eec076d91963779f20b`
- 最近复核：2026-12-22。`git fetch upstream --prune` 与 `git ls-remote upstream HEAD refs/heads/main` 一致；没有待合入的新提交。

## v82–v181 系列复核

本轮基线是 `v81.1.2`（`03a7dabcd1e826186cc6728e479a273329006ba0`）。[系列索引](SERIES.md) 记录每组的实际变动；发布说明里的 Regression 表示新增回归验证，不等于一项新功能。上游的固定端口 VBS、`install.ps1` 和 `uninstall.ps1` 保持不变。主线改动集中在进程参数、配置预览、发现与握手、诊断、快捷方式和发布验证。

全量测试曾发现历史字段 `allCandidatesRejected` 一度改成了全量语义。在 `v112.0.1` 恢复其“已尝试候选”语义，用 `allDiscoveredCandidatesRejected` 单独表达全量结论，未移动已有标签。

逐增量在 Windows PowerShell 5.1、PowerShell 7 上测试当前系列；批量推送前对累计场景复测。批量标签不等于每个标签各自有 Actions 运行。发布前请区分本地标签、远端附注对象、对应提交和正式 Release。`Get-RepositoryHealth.ps1` 只读取本地跟踪引用，不能替代 fetch 和远端核对。

## v81.1.0–v81.1.2 运行代码复核

`v32.0.1`–`v81.0.10` 的 50 个系列有 500 个独立提交、500 个与 origin 一致的附注标签及 500 份对应文档。`v32.0.0` 不存在于本地或远端，不能把计划中的基线当成实际发布。与 `v31.0.10` 比较，这一阶段在 `scripts/` 和 `tests/` 下只更新了 `Maintenance.Contracts.ps1` 与 `Test-Maintenance.ps1`，不是 500 次启动器功能变更。历史标签未改写。

新版本以 `v81.0.10` 为起点，直接修复启动参数、代理选择、诊断路由、快捷方式和发布清单。固定端口 VBS 及其安装、卸载脚本继续保留上游版本。`v81.1.0` 的 Windows PowerShell 5.1 在 GitHub Actions 上未通过 curl 路由检查，保留该标签但不作为正式版。`v81.1.1` 修复 UTF-8 BOM 输入后，两个 Windows 测试均通过；但旧的 checkout 在运行器上把附注标签替换为提交引用，导致标签检查失败，未作为正式版。`v81.1.2` 固定新版 checkout，分开核对标签对象及目标提交，详见 [发布说明](RELEASE-81.1.2.md)。

## 当前发布 fork

- Repository: `https://github.com/z1251175960-cyber/antigravity-proxy-launcher`
- 本地 `origin`：上述 fork；本地 `upstream`：原始仓库。

### 历史版本记录

- 已推送主分支：`main`，当前提交包含 `v0.2.1`–`v0.2.10`、`v0.3.0`–`v0.3.10`、`v0.4.0`–`v0.4.10`、`v0.5.0`–`v0.5.10`、`v0.6.0`–`v0.6.10`，以及修复 CI 注册表兼容性的 `v0.6.11`。
- `v0.2.10`、`v0.4.10`、`v0.6.10`、`v0.6.11` 和 `v0.7.10`、`v0.8.10` 均已创建正式 GitHub Release；`v0.6.11` 与 `v0.8.11` 分别用于修复对应系列的 CI 兼容性问题。

本轮 `v0.7.0`–`v0.7.10` 与 `v0.8.0`–`v0.8.10` 已完成，其中 `.1`–`.10` 共 20 个增量版本；之后 `v0.8.11` 修复了 Actions checkout 缺少可选 upstream ref 的兼容性问题。范围见 [`RELEASE-0.7-0.8-PLAN.md`](RELEASE-0.7-0.8-PLAN.md)，系列记录见 [`RELEASE-0.7.10.md`](RELEASE-0.7.10.md)、[`RELEASE-0.8.10.md`](RELEASE-0.8.10.md) 和 [`RELEASE-0.8.11.md`](RELEASE-0.8.11.md)。

2026-12-20 继续执行 `git fetch upstream --prune`，`upstream/main` 仍为
`2e91fe4`，未发现新的上游提交。随后完成 `v0.9.1`–`v0.9.10` 十个增量
版本；范围与验证要求见 [`RELEASE-0.9-1.0-PLAN.md`](RELEASE-0.9-1.0-PLAN.md)
和 [`RELEASE-0.9.10.md`](RELEASE-0.9.10.md)。

在 `v1.0.10` 收尾前再次执行 `git fetch upstream --prune`，上游仍为同一
提交，没有待合并差异。`v1.0.1`–`v1.0.10` 已完成并推送到个人 fork；最终
验证记录见 [`RELEASE-1.0.10.md`](RELEASE-1.0.10.md)。

`v1.0.10` 的 Actions run `50599710957`、`50599710858` 暴露了 checkout
缺少可选 `upstream/main` ref 的测试假设，未重写该 tag；`v1.0.11` 已按
可选 ref 语义修复并等待新的 Actions 验收。

`v1.0.11` 的 Actions run `50600392109`、`50600391944` 又暴露了
`powershell.exe -?` 帮助渲染的宿主差异，未重写该 tag；`v1.0.12` 改为
源码声明检查并继续保留实际双宿主执行。

完成 `v1.0.12` 后再次执行 `git fetch upstream --prune`，上游仍为
`2e91fe4`，没有新提交。下一轮范围与版本顺序见
[`RELEASE-1.1-1.2-PLAN.md`](RELEASE-1.1-1.2-PLAN.md)。

`v1.1.1`–`v1.1.10` 已完成并推送到个人 fork，系列记录见
[`RELEASE-1.1.10.md`](RELEASE-1.1.10.md)。

`v1.2.0` 已打开，下一组十个增量版本按
[`RELEASE-1.1-1.2-PLAN.md`](RELEASE-1.1-1.2-PLAN.md) 执行。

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
- v0.3/v0.4 系列新增了监听枚举与 `netstat.exe` 回退、结构化状态/启动 JSON、严格配置 schema、可配置验证超时和 Chromium bypass、JSON 参数列表、协议夹具、发布门禁、PowerShell 5.1/7 CI 矩阵及不覆盖旧文件的快捷方式备份。
- v0.5/v0.6 系列进一步覆盖了分片握手、稳定协议错误码、IPv6/netstat 和 quoted Clash 端口解析、代理所有者可执行文件证据、候选来源聚合、可配置探测目标、Windows `ProxyOverride` 到 `NO_PROXY` 的安全继承、受限文件读取和锁重试、结构化启动结果、`NO_PROXY` 规范化、快捷方式 `WhatIf`/元数据检查、紧凑状态摘要、离线 workflow 检查，以及清洁树/tag 发布门禁。

## 发布边界

原始上游仓库只有读取权限，因此没有直接修改 `gdSHAY` 的仓库；在用户明确授权后已创建并推送到当前用户的 fork。未修改原始仓库的 Issue/PR。

## 2026-12-20 上游复核、v0.6.10 发布与 v0.6.11 hotfix

再次执行 `git fetch upstream --prune` 后，上游仍停留在 `2e91fe4`，没有待合并的新提交。下游差异以运行代码和测试为准，未把上游的 CRLF 维护提交误判为功能更新。`v0.6.10` 收尾了本轮 20 个增量版本（`v0.5.1`–`v0.5.10` 与 `v0.6.1`–`v0.6.10`），随后 `v0.6.11` 修复了 CI 暴露的可选注册表属性兼容性问题；详细记录见 [`RELEASE-0.6.10.md`](RELEASE-0.6.10.md) 与 [`RELEASE-0.6.11.md`](RELEASE-0.6.11.md)。
