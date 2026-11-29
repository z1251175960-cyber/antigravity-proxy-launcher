<div align="center">

<h1>Antigravity Proxy Launcher</h1>

<b>修复 Google Antigravity 登录报错「There was an unexpected issue setting up your account」</b><br>
一个 VBS 启动器：<b>只给 Antigravity 进程注入代理环境变量</b>，不改系统、不影响其它软件

**简体中文** | [English](./README.en.md)

<a href="../../stargazers"><img src="https://img.shields.io/github/stars/gdSHAY/antigravity-proxy-launcher?style=flat-square&label=Stars&color=06d6a0" alt="Stars"></a>
<a href="../../forks"><img src="https://img.shields.io/github/forks/gdSHAY/antigravity-proxy-launcher?style=flat-square&label=Forks&color=4cc9f0" alt="Forks"></a>
<a href="../../issues"><img src="https://img.shields.io/github/issues/gdSHAY/antigravity-proxy-launcher?style=flat-square&label=Issues" alt="Issues"></a>

<br>

<img src="https://img.shields.io/badge/平台-Windows-0078d4?style=flat-square&logo=windows&logoColor=white" alt="Windows">
<img src="https://img.shields.io/badge/适用-Google%20Antigravity-4285f4?style=flat-square&logo=google&logoColor=white" alt="Antigravity">
<img src="https://img.shields.io/badge/形态-Agent%20Skill-ff4d6d?style=flat-square" alt="Skill">
<img src="https://img.shields.io/badge/许可证-MIT-8b8b8b?style=flat-square" alt="License">

</div>

---

在国内用 **Google Antigravity（反重力）**，浏览器里明明已经登录成功，回到客户端却弹出这个错误、卡在登录页进不去：

<div align="center">
<img src="./docs/fail.png" width="880" alt="Antigravity 登录报错">
<br>
<sub><code>There was an unexpected issue setting up your account.</code><br>
<code>Post "https://oauth2.googleapis.com/token": dial tcp 74.125.195.95:443: connectex: A connection attempt failed ...</code></sub>
</div>

<br>

本项目用一个几十行的 **VBS 启动器** 解决它：启动 Antigravity 之前，先在**启动器自己的进程里**设置 `HTTP_PROXY` / `HTTPS_PROXY`，再拉起 `Antigravity.exe`。环境变量会被它和它的全部子进程继承，后端终于能走代理换取令牌。修好之后是这样：

<div align="center">
<img src="./docs/success.jpg" width="560" alt="身份认证成功">
<br>
<sub>浏览器显示「您已成功完成身份认证」，客户端随即进入主界面</sub>
</div>

> 💡 它同时是一个 **Agent Skill**（带 `SKILL.md`）：放进 Antigravity / Claude Code / Codex 的 skills 目录后，直接对 AI 说「反重力登录报 oauth2 connectex 错误」，它会按步骤帮你诊断并安装。

## 🔍 为什么会报这个错

挂了代理（Clash / v2rayN 等，**系统代理模式**）却仍然报错，原因在于 Antigravity 由两部分组成，而**它们读代理的方式不一样**：

| 组件 | 是什么 | 怎么找代理 | 结果 |
| --- | --- | --- | --- |
| `Antigravity.exe` | Electron 界面 + 打开浏览器登录页 | 读 **Windows 系统代理** | ✅ 浏览器登录页正常打开、Google 账号登录成功 |
| `resources\bin\language_server.exe` | **Go 语言写的后端**，负责拿授权码去换令牌、调模型 | 只读 **`HTTP_PROXY` / `HTTPS_PROXY` 环境变量**（Go `net/http` 的 `ProxyFromEnvironment`），**不读系统代理** | ❌ 直连 `oauth2.googleapis.com:443`，被墙，超时 |

报错文本本身就是证据：`Post "...": dial tcp <IP>:443: connectex: ...` 是 **Go 标准库**的错误格式，`connectex` 是 Windows 下 TCP 连接超时。也就是说：**登录这一步其实成功了，是后端换 token 时直连失败了。**

```mermaid
flowchart LR
    U["你双击图标"] --> V["wscript.exe<br>Antigravity-Proxy.vbs"]
    V -- "进程内设置<br>HTTP_PROXY / HTTPS_PROXY<br>NO_PROXY=localhost,127.0.0.1" --> A["Antigravity.exe<br>(Electron 界面)"]
    A -- "继承环境变量" --> L["language_server.exe<br>(Go 后端)"]
    L -- "走代理 127.0.0.1:7890" --> P["Clash / v2rayN"]
    P --> G["oauth2.googleapis.com<br>✅ 换取令牌成功"]
```

## ⚖️ 为什么用这个方案

| 方案 | 能不能解决 | 副作用 |
| --- | --- | --- |
| 只开系统代理 | ❌ Go 后端不读系统代理 | — |
| 在「系统环境变量」里永久设 `HTTPS_PROXY` | ✅ | ❌ **全局生效**：git / npm / pip / 所有程序都被强制走代理；代理一关全部断网 |
| 每次在命令行 `set HTTPS_PROXY=... && Antigravity.exe` | ✅ | ❌ 麻烦，还挂着一个黑窗口 |
| 代理软件开 TUN 模式 | ✅ | 接管整机流量，有人不想开 / 公司电脑不能开 |
| **本项目：VBS 启动器** | ✅ | **只影响 Antigravity 进程树**；双击即用，无黑窗口；不改任何系统设置，删掉即还原 |

为什么是 VBS 不是 BAT：`wscript.exe` 运行 VBS **没有控制台窗口**，体验和双击原版图标一样。

## 📥 安装

### 方式一：一键脚本（推荐）

```powershell
git clone https://github.com/gdSHAY/antigravity-proxy-launcher.git
cd antigravity-proxy-launcher\scripts

# 1. 先诊断（可选）：确认是不是「直连不通、代理通」
powershell -ExecutionPolicy Bypass -File .\diagnose.ps1 -Proxy http://127.0.0.1:7890

# 2. 安装：生成启动器 + 桌面快捷方式
powershell -ExecutionPolicy Bypass -File .\install.ps1 -Proxy http://127.0.0.1:7890
```

3. **彻底退出 Antigravity**（托盘图标 → 退出；或任务管理器结束所有 `Antigravity.exe`）
4. 双击桌面新的 **Antigravity** 图标启动，重新登录

> ⚠️ **第 3 步不能省。** Antigravity 是单实例程序：如果旧进程还在，新打开的窗口会直接交给旧进程，而旧进程没有代理变量，问题依旧。

`install.ps1` 做了这些事：

1. 自动找到 `Antigravity.exe`（默认 `%LOCALAPPDATA%\Programs\antigravity`）
2. 检测代理端口是否在监听，不通会提醒
3. 写入 `%APPDATA%\Antigravity\Antigravity-Proxy.vbs`（已存在则先备份为 `.bak`）
4. 在桌面创建 `Antigravity.lnk` → `wscript.exe "...\Antigravity-Proxy.vbs"`，图标沿用原版
5. 自动沿用开始菜单快捷方式里原有的启动参数（例如 `--remote-debugging-port=0`）

| 参数 | 默认值 | 说明 |
| --- | --- | --- |
| `-Proxy` | `http://127.0.0.1:7890` | 本地代理地址，改成你代理软件的 HTTP 端口 |
| `-AppDir` | 自动探测 | Antigravity 装在别处时手动指定 |
| `-ExtraArgs` | 沿用开始菜单参数 | 追加给 `Antigravity.exe` 的启动参数 |
| `-ReplaceStartMenu` | 关 | 同时把开始菜单的快捷方式也换成走启动器（自动备份） |
| `-NoShortcut` | 关 | 只生成 VBS，不建桌面快捷方式 |
| `-Target` | `%APPDATA%\Antigravity\Antigravity-Proxy.vbs` | VBS 的存放位置 |

**常见代理软件的默认端口**

| 软件 | HTTP 代理地址 |
| --- | --- |
| Clash for Windows / Clash Verge / FlClash / Mihomo | `http://127.0.0.1:7890` |
| v2rayN | `http://127.0.0.1:10809`（新版混合端口 `10808`） |
| Shadowsocks Windows | `http://127.0.0.1:1080` |

以代理软件界面里显示的端口为准。

### 方式二：手动

1. 下载 [`scripts/Antigravity-Proxy.vbs`](./scripts/Antigravity-Proxy.vbs)，用记事本打开，改顶部一行：
   ```vb
   Const PROXY = "http://127.0.0.1:7890"
   ```
2. 放到任意位置（例如 `D:\Tools\Antigravity-Proxy.vbs`），以后**双击它**启动 Antigravity
3. 想要好看的图标：右键 → 发送到桌面快捷方式 → 属性 → 更改图标 → 选 `Antigravity.exe`

### 方式三：作为 Agent Skill

把整个仓库放进你的 skills 目录（如 `~/.gemini/antigravity/skills/`、`~/.claude/skills/`、`~/.codex/skills/`），然后对 AI 说：

> 反重力登录报错 oauth2.googleapis.com connectex，帮我修一下

AI 会读取 [`SKILL.md`](./SKILL.md)，按「确认代理端口 → 诊断 → 安装 → 让你重启 → 验证」的流程执行。

## 🩺 诊断脚本

`diagnose.ps1` 复现报错里那一个请求（`POST https://oauth2.googleapis.com/token`），分别**直连**和**走代理**各试一次。它用的是 `curl.exe`——和 Go 后端一样**不读系统代理**，所以结果能真实反映后端的处境。

```
== POST https://oauth2.googleapis.com/token
  direct   FAIL timeout / connection refused (curl exit 28)
  proxy    OK   HTTP 400 (server reachable)

== Verdict
  Direct connection is blocked but the proxy works.
  -> This is exactly the case the launcher fixes.
```

| 结果 | 含义 |
| --- | --- |
| `direct FAIL` + `proxy OK` | 正是本项目要解决的情况，去安装 |
| `direct OK` | 网络能直连（例如已开 TUN 模式），登录报错另有原因 |
| `proxy FAIL` | 代理软件没开，或端口填错了 |

> 返回 `HTTP 400` 是正常的：脚本故意发了个无效请求，**服务器能回话**就说明网络通了。

## 🧩 启动器原理（核心就这几行）

```vb
Set sh  = CreateObject("WScript.Shell")
Set env = sh.Environment("PROCESS")        ' 只改「当前进程」的环境变量

env("HTTP_PROXY")  = PROXY
env("HTTPS_PROXY") = PROXY
env("NO_PROXY")    = "localhost,127.0.0.1,::1"   ' 本地通信保持直连

sh.Run """" & exe & """ " & args, 1, False ' 子进程继承上面的变量
```

- `Environment("PROCESS")` 的修改**只存在于这个 wscript 进程的内存里**，脚本一结束就消失，不会写注册表、不会影响系统和其他软件。
- `NO_PROXY` 很重要：Antigravity 的界面和 `language_server`、各种 sidecar / MCP 之间通过 `127.0.0.1` 通信，这部分必须绕开代理，否则会出现界面连不上后端。
- 大小写两套变量都设了（`HTTPS_PROXY` / `https_proxy`），兼容不同运行时。
- 传给 VBS 的命令行参数会原样转发给 `Antigravity.exe`。

## 🗂 项目结构

```
SKILL.md                       Agent Skill 入口（给 AI 读的执行步骤）
scripts/Antigravity-Proxy.vbs  启动器本体（纯 ASCII，可手动改顶部三个常量）
scripts/install.ps1            一键安装：探测路径、检测端口、生成 VBS、建快捷方式
scripts/diagnose.ps1           诊断：直连 vs 代理 访问 oauth2.googleapis.com
scripts/uninstall.ps1          卸载：删除启动器、恢复备份的快捷方式
docs/                          README 截图
```

## ❓ 常见问题

<details>
<summary><b>装完还是报同样的错</b></summary>

99% 是旧进程没退干净。打开任务管理器，确认**没有任何** `Antigravity.exe` 和 `language_server.exe`，再从新快捷方式启动。再跑一下 `diagnose.ps1`，确认 `proxy` 一行是 `OK`（代理端口填对了）。
</details>

<details>
<summary><b>从任务栏 / 开始菜单打开就不行，桌面图标可以</b></summary>

任务栏固定的图标、开始菜单图标指向的还是原版 `Antigravity.exe`。用 `install.ps1 -ReplaceStartMenu` 替换开始菜单；任务栏的图标请取消固定后，把**新桌面快捷方式**拖上去重新固定。
</details>

<details>
<summary><b>Antigravity 自动更新后失效了吗</b></summary>

不会。启动器只是在外面「套一层」，不修改安装目录里的任何文件，更新后照常可用。
</details>

<details>
<summary><b>代理软件换了端口 / 换了软件</b></summary>

重新运行 `install.ps1 -Proxy http://127.0.0.1:新端口`，或直接用记事本改 VBS 顶部的 `PROXY`。
</details>

<details>
<summary><b>代理关掉的时候用启动器打开会怎样</b></summary>

后端所有外网请求都会失败（代理端口不通）。不挂代理时用原版图标启动即可，这正是「不改全局环境变量」的好处——两种启动方式随时切换。
</details>

<details>
<summary><b>支持 SOCKS5 吗</b></summary>

`-Proxy socks5://127.0.0.1:7891` 可以写，Go 后端支持 `socks5` 协议的 `ALL_PROXY`/`HTTPS_PROXY`。但最稳的仍是 HTTP 端口，Clash 系的混合端口 `7890` 同时支持两种。
</details>

<details>
<summary><b>杀毒软件拦截 VBS</b></summary>

部分安全软件对 `.vbs` 比较敏感。脚本是明文、几十行，可以自行审阅后加入信任。<b>不要为了它关闭杀毒软件。</b>
</details>

## 🧹 卸载

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\uninstall.ps1
```

删除启动器、恢复安装时备份的快捷方式。因为从没改过系统设置，卸载后没有任何残留。

## 📄 免责声明

- 本项目与 Google 无关，Antigravity 是 Google 的产品。
- 本项目只做一件事：让 Antigravity 使用**你本机已经在运行的代理**。不提供任何代理服务或节点。
- 请遵守当地法律法规及 Google 服务条款。

## 📮 联系

| | |
| --- | --- |
| 问题反馈 | [Issues](../../issues) |
| 仓库 | <https://github.com/gdSHAY/antigravity-proxy-launcher> |

## ⭐ Star 历史

<a href="https://star-history.com/#gdSHAY/antigravity-proxy-launcher&Timeline">
  <img src="https://api.star-history.com/svg?repos=gdSHAY/antigravity-proxy-launcher&type=Timeline" alt="Star History" width="620">
</a>

## 📄 许可

[MIT](./LICENSE)

<div align="center">
<sub>本 README 采用「<a href="./README.en.md">简体中文</a> / English」双语，可用顶部链接切换。</sub>
</div>
