<div align="center">

<img src="docs/cover.png" alt="iPhone 照片直接传到 Windows 电脑" width="100%">

# airdropplus-setup

**让 AI 帮你装好「iPhone 传照片到 Windows」，用起来像 AirDrop。**

[English](README.md) | 简体中文 | [繁體中文](docs/i18n/README.zh-TW.md) | [日本語](docs/i18n/README.ja.md) | [한국어](docs/i18n/README.ko.md) | [Español](docs/i18n/README.es.md) | [Français](docs/i18n/README.fr.md) | [Deutsch](docs/i18n/README.de.md) | [Русский](docs/i18n/README.ru.md)

</div>

跟 Claude Code 或 Codex 说"帮我装 AirDropPlus"，它会装好电脑端，再告诉你手机上每一格填什么。以后传照片只要 **分享 → AirDrop Plus**，电脑上不用点接受。

真正负责传输的是 yeyt97 开发的 [AirDropPlus](https://github.com/yeyt97/AirDropPlus)。本仓库只是负责安装、配置和排查的 skill。

| 在 iPhone 分享菜单里点一下 | 电脑马上收到 |
|:---:|:---:|
| <img src="assets/send_file.png" alt="iPhone 分享菜单里的 AirDrop Plus" height="380"> | <img src="assets/send_file_pc.png" alt="Windows 收到照片的通知" height="300"> |

## 原理

<img src="docs/how-it-works.png" alt="iOS 快捷指令通过 Wi-Fi 把文件发给电脑上的 AirDropPlus，存进 Pictures\iPhone" width="100%">

文件在你自己的网络里从手机直接到电脑，不经过云端，不用注册账号，也不用插线。

## 这个 skill 多做了什么

- **下载有校验**：固定安装 AirDropPlus v1.5.2，核对 SHA-256；如果你用的是 Microsoft Defender，还会先扫描。
- **换掉弱密码**：默认 key 是 `123456`，会换成随机 8 位数字。重装时沿用原来的 key，手机不用重设。
- **不需要管理员权限**：只装在当前用户下。
- **可选的自动重开**：程序自己退出后，5 分钟内重新打开。会先问你要不要。
- **按顺序排查**：传输卡住时，AI 会从最可能的原因开始逐项检查。

## 需要什么

- Windows 10 或 11（自带的 Windows PowerShell 5.1 就够）
- 装有「快捷指令」App 的 iPhone
- 手机和电脑在同一个局域网
- [Claude Code](https://claude.com/claude-code)、Codex，或其他支持 `SKILL.md` 的 AI 工具。也可以[自己运行脚本](#不用-ai-也能装)

## 安装 skill

在 Windows 电脑的 PowerShell 里运行：

```powershell
# Claude Code
git clone https://github.com/tinyjosh1/airdropplus-setup "$HOME\.claude\skills\airdropplus-setup"

# Codex
git clone https://github.com/tinyjosh1/airdropplus-setup "$HOME\.codex\skills\airdropplus-setup"
```

没装 Git：点 **Code → Download ZIP**，解压后把文件夹改名为 `airdropplus-setup`，放进上面的 `skills` 文件夹。

重启 AI 工具，然后说：

> 帮我装 AirDropPlus，我要把 iPhone 照片传到这台电脑。

## 图文步骤

### 1. 电脑端

AI 会运行安装脚本。Windows 弹出网络提示时，点**允许**。

<img src="assets/network.png" alt="Windows 防火墙提示" width="380">

装好后你会拿到三个值：电脑的 **IP 地址**、**key** 和**端口**。

### 2. 在 iPhone 上添加快捷指令

用 Safari 打开 [AirDrop Plus 快捷指令](https://www.icloud.com/shortcuts/c499c9a3d9b04e189cce38d9560b3e2e)并添加。在「快捷指令」App 里点卡片上的 **⋯**，修改两个「词典」：

| 第一个词典 | 第二个词典 |
|:---:|:---:|
| <img src="assets/shortcut_conf.png" alt="填 host、key、port 的词典" width="330"> | <img src="assets/shortcut_conf_2.png" alt="填 Wi-Fi 名和电脑 IP 的词典" width="330"> |
| **host**：电脑 IP，例如 `192.168.1.20`<br>**key**：你的 key<br>**port**：`53843` | 把 `MYHOME` 改成你家 Wi-Fi 的名字，右边填电脑 IP。<br>`XXX-EDU` 那行删掉。 |

再打开 **设置 → App → 快捷指令 → 高级 → 允许共享大量数据**。不开的话，一次发多张会失败。

### 3. 加进分享菜单

在相册点「分享」，拉到最下面点**编辑操作**，把 AirDrop Plus 加进去。

<img src="assets/edit_actions.png" alt="编辑操作按钮" height="300"> <img src="assets/edit_actions_2.png" alt="AirDrop Plus 已加入个人收藏" height="300">

### 4. 发一张试试

第一次发送时选**始终允许**。照片会出现在 `图片\iPhone`。

## 可以这样跟 AI 说

- "iPhone 传来的文件改存到 `D:\Phone`。"
- "手机一直卡在发送，帮我查原因。"
- "打开 AirDropPlus 的自动重开。"
- "卸载 AirDropPlus。"

## 不用 AI 也能装

在 skill 文件夹里运行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\install.ps1 -KeepAlive
```

| 选项 | 默认值 | 作用 |
|---|---|---|
| `-SavePath <文件夹>` | `图片\iPhone` | 收到的文件存哪里 |
| `-Key <数字>` | 沿用现有 key，没有就随机 | 6–12 位数字，不能以 0 开头 |
| `-Port <端口>` | `53843` | 电脑监听的端口 |
| `-Language en\|zh\|ru` | 跟随 Windows 显示语言 | 程序界面语言 |
| `-KeepAlive` | 关 | 程序退出后自动重开。重装时不加就会关掉 |
| `-NoStartup` | 关 | 不随 Windows 启动 |
| `-NoLaunch` | 关 | 只安装，不启动 |
| `-Latest` | 关 | 装上游最新版，**不做**校验 |

没有需要手填的配置文件。安装脚本会写好程序的 `config.ini`，它只留在你的电脑上。

卸载（收到的文件会保留）：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\uninstall.ps1
```

## 安全

- **只在信得过的网络里用**，例如家里的 Wi-Fi。传输用的是没有加密的 HTTP，同一网络里的人可能看到 key 和文件。
- **key 要当密码保管。** 程序也能把电脑的文件传给手机，所以同一网络里拿到 key 的人，能读取你的 Windows 账户可以打开的文件。
- 安装结果里会显示 key，所以 AI 的聊天记录里也会有。
- skill 不会改防火墙，由你自己点允许。

## 已知限制

- 手机靠 IP 找电脑。路由器给电脑换了 IP 后，要改快捷指令，或在路由器里给电脑固定 IP。
- 访客、公司和校园 Wi-Fi 常常不让设备互相访问。
- 打开自动重开后，在托盘点「退出」最多只能关 5 分钟。
- 自动重开用到 VBScript，微软计划在以后的 Windows 里移除它。
- 收到的照片可能比原图小。我们遇到过，还没查清原因。删手机里的照片之前，先核对文件大小。
- iOS 快捷指令由 AirDropPlus 作者托管，内容可能会变。

## 致谢和许可证

[AirDropPlus](https://github.com/yeyt97/AirDropPlus)、它的 iOS 快捷指令和本页的截图都来自 yeyt97（MIT），见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。

本 skill 用 [MIT 许可证](LICENSE)发布，与 Apple、Microsoft 和 AirDropPlus 作者没有关联。AirDrop 和 iPhone 是 Apple Inc. 的商标。
