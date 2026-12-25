<div align="center">

<img src="../cover.png" alt="讓 AI 幫你設定好 iPhone 到 Windows 的照片與檔案傳輸，用起來就像 AirDrop。" width="100%">

# airdropplus-setup

**讓 AI 幫你設定好 iPhone 到 Windows 的照片與檔案傳輸，用起來就像 AirDrop。**

[English](../../README.md) | [简体中文](../../README.zh-CN.md) | 繁體中文 | [日本語](README.ja.md) | [한국어](README.ko.md) | [Español](README.es.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Русский](README.ru.md)

</div>

跟 Claude Code 或 Codex 說「幫我裝 AirDropPlus」，它會裝好電腦端，再告訴你 iPhone 上每一格要填什麼。之後傳照片只要 **分享 → AirDrop Plus**，電腦上不必按接受。

負責傳輸的程式是 yeyt97 開發的 [AirDropPlus](https://github.com/yeyt97/AirDropPlus)。本儲存庫只包含負責安裝、設定和排查問題的 skill。

| 在 iPhone 分享選單點一下 | 電腦就會收到 |
|:---:|:---:|
| <img src="../../assets/send_file.png" alt="在 iPhone 分享選單點一下" height="380"> | <img src="../../assets/send_file_pc.png" alt="電腦就會收到" height="300"> |

## 運作方式

<img src="../how-it-works.png" alt="運作方式" width="100%">

檔案在你自己的網路裡從手機直接傳到電腦，不經過雲端，不需要帳號，也不用接線。

## 這個 skill 多做了什麼

- **下載有驗證**：固定安裝 AirDropPlus v1.5.2，核對 SHA-256；如果你使用 Microsoft Defender，還會先掃描。
- **更安全的 key**：把預設的 `123456` 換成隨機 8 位數字，重新安裝時沿用。
- **不需要系統管理員權限**：只安裝在目前使用者底下。
- **可選的自動重開**：程式關閉後 5 分鐘內重新開啟。加入前會先問你。
- **依序排查**：傳輸卡住時，AI 會逐項檢查可能的原因。

## 需求

- Windows 10 或 11（使用內建的 Windows PowerShell 5.1）
- 裝有「捷徑」App 的 iPhone
- 兩台裝置在同一個區域網路
- [Claude Code](https://claude.com/claude-code)、Codex，或其他支援 `SKILL.md` 的 AI 工具。也可以[自己執行指令碼](#manual)

## 安裝 skill

在 Windows 電腦的 PowerShell 執行你需要的那一行：

```powershell
# Claude Code
git clone https://github.com/tinyjosh1/airdropplus-setup "$HOME\.claude\skills\airdropplus-setup"

# Codex
git clone https://github.com/tinyjosh1/airdropplus-setup "$HOME\.codex\skills\airdropplus-setup"
```

沒有 Git：選 **Code → Download ZIP**，解壓縮後把資料夾改名為 `airdropplus-setup`，放進上面的 `skills` 資料夾。

重新啟動 AI 工具，然後說：

> 幫我裝 AirDropPlus，我要把 iPhone 照片傳到這台電腦。

## 圖文步驟

### 1. 電腦端

AI 會執行安裝程式。Windows 詢問網路存取時，按**允許**。

<img src="../../assets/network.png" alt="Windows" width="380">

你會拿到三個值：電腦的 **IP 位址**、**key** 和**連接埠**。

### 2. 在 iPhone 加入捷徑

用 Safari 開啟 [AirDrop Plus 捷徑](https://www.icloud.com/shortcuts/c499c9a3d9b04e189cce38d9560b3e2e)並加入。在「捷徑」App 點卡片上的 **⋯**，修改兩個「辭典」（截圖中的「词典」）：

| 第一個辭典 | 第二個辭典 |
|:---:|:---:|
| <img src="../../assets/shortcut_conf.png" alt="第一個辭典" width="330"> | <img src="../../assets/shortcut_conf_2.png" alt="第二個辭典" width="330"> |
| **host**：電腦 IP，例如 `192.168.1.20`<br>**key**：你的 key<br>**port**：`53843` | 把 `MYHOME` 改成你的 Wi-Fi 名稱，右邊填電腦 IP。<br>刪除 `XXX-EDU` 那一列。 |

接著開啟 **設定 → App → 捷徑 → 進階 → 允許共享大量資料**。不開啟的話，一次傳多張照片會失敗。

### 3. 加入分享選單

在「照片」點分享，捲到最下面的**編輯動作**，加入 AirDrop Plus。

<img src="../../assets/edit_actions.png" alt="加入分享選單" height="300"> <img src="../../assets/edit_actions_2.png" alt="加入分享選單" height="300">

### 4. 傳一張照片

第一次傳送時選**永遠允許**。照片會出現在 `Pictures\iPhone`（圖片資料夾）。

## 可以這樣跟 AI 說

- 「把 iPhone 傳來的檔案改存到 `D:\Phone`。」
- 「手機一直卡在傳送，幫我查原因。」
- 「開啟 AirDropPlus 的自動重開。」
- 「解除安裝 AirDropPlus。」

<a id="manual"></a>

## 不使用 AI 安裝

在 skill 資料夾執行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\install.ps1 -KeepAlive
```

| 選項 | 預設值 | 作用 |
|---|---|---|
| `-SavePath <path>` | `Pictures\iPhone` | 檔案儲存位置 |
| `-Key <digits>` | 沿用目前的 key，沒有就隨機 | 6–12 位數字，不能以 0 開頭 |
| `-Port <number>` | `53843` | 電腦監聽的連接埠 |
| `-Language en\|zh\|ru` | Windows 顯示語言 | 程式介面語言 |
| `-KeepAlive` | 關 | 程式關閉後自動重開。重新安裝時不加就會關閉此功能 |
| `-NoStartup` | 關 | 不隨 Windows 啟動 |
| `-NoLaunch` | 關 | 只安裝，不啟動 |
| `-Latest` | 關 | 安裝上游最新版，**不做**驗證 |

沒有需要手動填寫的設定檔。安裝程式會寫好 `config.ini`，它只留在你的電腦上。

解除安裝（收到的檔案會保留）：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\uninstall.ps1
```

## 安全

- **只在信任的網路使用**，例如家裡的 Wi-Fi。傳輸使用未加密的 HTTP，同一網路的人可能看到 key 和檔案。
- **把 key 當成密碼。** 程式也能把電腦的檔案傳給手機，所以同一網路裡拿到 key 的人，可以讀取你的 Windows 帳號能開啟的檔案。
- 安裝結果會顯示 key，所以 AI 的對話記錄裡也會有。
- skill 不會更改防火牆，由你自己允許。

## 已知限制

- iPhone 靠 IP 找到電腦。IP 改變時，要更新捷徑，或在路由器為電腦保留固定 IP。
- 訪客、公司和校園 Wi-Fi 常會阻擋裝置互連。
- 開啟自動重開後，從系統匣選「結束」最多只會關閉 5 分鐘。
- 自動重開使用 VBScript，微軟計畫在未來的 Windows 移除它。
- 收到的照片可能比原檔小，原因尚未查明。刪除手機照片前請先比較檔案大小。
- iOS 捷徑由 AirDropPlus 作者託管，內容可能變更。

## 致謝與授權

[AirDropPlus](https://github.com/yeyt97/AirDropPlus)、它的 iOS 捷徑和本頁截圖都來自 yeyt97（MIT）。 ([THIRD_PARTY_NOTICES.md](../../THIRD_PARTY_NOTICES.md))

本 skill 以 [MIT 授權](../../LICENSE)發布，與 Apple、Microsoft 及 AirDropPlus 作者無關。AirDrop 和 iPhone 是 Apple Inc. 的商標。

*本頁由 AI 翻譯。如有出入，以[英文版](../../README.md)為準。*
