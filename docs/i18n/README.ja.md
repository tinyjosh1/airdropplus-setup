<div align="center">

<img src="../cover.png" alt="iPhone から Windows へ、AirDrop のように写真やファイルを送る環境を AI が設定するスキルです。" width="100%">

# airdropplus-setup

**iPhone から Windows へ、AirDrop のように写真やファイルを送る環境を AI が設定するスキルです。**

[English](../../README.md) | [简体中文](../../README.zh-CN.md) | [繁體中文](README.zh-TW.md) | 日本語 | [한국어](README.ko.md) | [Español](README.es.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Русский](README.ru.md)

</div>

Claude Code や Codex に「AirDropPlus を設定して」と頼むと、PC 側をインストールし、iPhone に入力する値を教えてくれます。あとは **共有 → AirDrop Plus** で写真を送るだけ。PC 側で受信を承認する必要はありません。

転送を行うアプリは yeyt97 氏の [AirDropPlus](https://github.com/yeyt97/AirDropPlus) です。このリポジトリに含まれるのは、インストール、設定、トラブル対応を行うスキルだけです。

| iPhone の共有シートから送信 | PC に届きます |
|:---:|:---:|
| <img src="../../assets/send_file.png" alt="iPhone の共有シートから送信" height="380"> | <img src="../../assets/send_file_pc.png" alt="PC に届きます" height="300"> |

## 仕組み

<img src="../how-it-works.png" alt="仕組み" width="100%">

ファイルは自分のネットワーク内で iPhone から PC へ直接送られます。クラウド、アカウント、ケーブルは不要です。

## このスキルが行うこと

- **ダウンロードの検証**：AirDropPlus v1.5.2 に固定し、SHA-256 を確認します。Microsoft Defender が有効ならスキャンも行います。
- **より安全なキー**：初期値の `123456` をランダムな 8 桁に変更します。再インストールしてもキーは変わりません。
- **管理者権限は不要**：現在のユーザーだけにインストールします。
- **自動再起動（任意）**：アプリが終了しても 5 分以内に開き直します。追加する前に確認します。
- **順序立てた原因調査**：転送が止まったとき、考えられる原因を AI が順に確認します。

## 必要なもの

- Windows 10 または 11（標準搭載の Windows PowerShell 5.1 を使用）
- 「ショートカット」アプリが入った iPhone
- 両方が同じローカルネットワークにあること
- [Claude Code](https://claude.com/claude-code)、Codex、または `SKILL.md` に対応した AI エージェント。[手動での実行](#manual)も可能です

## スキルのインストール

Windows PC の PowerShell で、使うツールの行を実行します。

```powershell
# Claude Code
git clone https://github.com/tinyjosh1/airdropplus-setup "$HOME\.claude\skills\airdropplus-setup"

# Codex
git clone https://github.com/tinyjosh1/airdropplus-setup "$HOME\.codex\skills\airdropplus-setup"
```

Git がない場合は **Code → Download ZIP** でダウンロードして展開し、フォルダー名を `airdropplus-setup` に変えて上記の `skills` フォルダーに入れます。

エージェントを再起動して、こう頼みます。

> iPhone の写真をこの PC に送れるように、AirDropPlus を設定して。

## 設定手順

### 1. PC 側

エージェントがインストーラーを実行します。Windows がネットワークへのアクセスを確認したら **許可**（画像では「允许」）をクリックします。

<img src="../../assets/network.png" alt="Windows" width="380">

iPhone に入力する 3 つの値、PC の **IP アドレス**、**キー**、**ポート**が表示されます。

### 2. iPhone にショートカットを追加

Safari で [AirDrop Plus ショートカット](https://www.icloud.com/shortcuts/c499c9a3d9b04e189cce38d9560b3e2e)を開いて追加します。「ショートカット」アプリでカードの **⋯** をタップし、2 つの **辞書**（画像では「词典」）を編集します。

| 1 つ目の辞書 | 2 つ目の辞書 |
|:---:|:---:|
| <img src="../../assets/shortcut_conf.png" alt="1 つ目の辞書" width="330"> | <img src="../../assets/shortcut_conf_2.png" alt="2 つ目の辞書" width="330"> |
| **host**：PC の IP（例 `192.168.1.20`）<br>**key**：自分のキー<br>**port**：`53843` | `MYHOME` を自分の Wi-Fi 名に変え、右側に PC の IP を入力。<br>`XXX-EDU` の行は削除。 |

次に **設定 → アプリ → ショートカット → 詳細 → 大量のデータの共有を許可** をオンにします。オフのままだと、複数の写真をまとめて送れません。

### 3. 共有シートに追加

「写真」で共有をタップし、一番下の **アクションを編集** から AirDrop Plus を追加します。

<img src="../../assets/edit_actions.png" alt="共有シートに追加" height="300"> <img src="../../assets/edit_actions_2.png" alt="共有シートに追加" height="300">

### 4. 写真を送る

初回は **常に許可** を選びます。写真は `Pictures\iPhone`（ピクチャ）に保存されます。

## エージェントへの頼み方

- 「iPhone からのファイルを `D:\Phone` に保存して」
- 「iPhone が送信中のまま止まる。原因を調べて」
- 「AirDropPlus の自動再起動を有効にして」
- 「AirDropPlus をアンインストールして」

<a id="manual"></a>

## エージェントを使わない場合

スキルのフォルダーで実行します。

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\install.ps1 -KeepAlive
```

| オプション | 初期値 | 説明 |
|---|---|---|
| `-SavePath <path>` | `Pictures\iPhone` | 受信ファイルの保存先 |
| `-Key <digits>` | 現在のキー、なければランダム | 6～12 桁の数字。先頭に 0 は使えません |
| `-Port <number>` | `53843` | PC が待ち受けるポート |
| `-Language en\|zh\|ru` | Windows の表示言語 | アプリの言語 |
| `-KeepAlive` | オフ | アプリが終了したら開き直す。付けずに再インストールすると無効になります |
| `-NoStartup` | オフ | Windows と同時に起動しない |
| `-NoLaunch` | オフ | インストールのみで起動しない |
| `-Latest` | オフ | 最新版を使用。チェックサムは検証**しません** |

手動で編集する設定ファイルはありません。インストーラーが `config.ini` を作成し、PC 内にだけ保存します。

アンインストール（受信したファイルは残ります）：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\uninstall.ps1
```

## セキュリティ

- **自宅の Wi-Fi など、信頼できるネットワークだけで使ってください。** 通信は暗号化されていない HTTP なので、同じネットワークの人にキーやファイルを見られる可能性があります。
- **キーはパスワードと同じように扱ってください。** アプリは PC から iPhone への送信もできるため、同じネットワークでキーを知った人は、あなたの Windows アカウントで開けるファイルを読めます。
- キーはインストール結果に表示されるため、エージェントの会話履歴にも残ります。
- スキルがファイアウォールを変更することはありません。許可は自分で行います。

## 既知の制限

- iPhone は IP アドレスで PC を探します。変わった場合はショートカットを更新するか、ルーターで PC の IP を固定してください。
- ゲスト用、会社、学校の Wi-Fi では、機器同士の通信が遮断されることがよくあります。
- 自動再起動が有効だと、トレイから終了しても最長 5 分で再び開きます。
- 自動再起動は VBScript を使います。Microsoft は将来の Windows から削除する予定です。
- 届いた写真が元より小さいことがあります。原因は不明です。iPhone から削除する前にファイルサイズを比べてください。
- iOS ショートカットは AirDropPlus の作者が公開しており、予告なく変わる可能性があります。

## クレジットとライセンス

[AirDropPlus](https://github.com/yeyt97/AirDropPlus)、その iOS ショートカット、このページのスクリーンショットは yeyt97 氏によるものです（MIT）。 ([THIRD_PARTY_NOTICES.md](../../THIRD_PARTY_NOTICES.md))

このスキルは [MIT ライセンス](../../LICENSE)で公開しています。Apple、Microsoft、AirDropPlus の作者とは関係ありません。AirDrop と iPhone は Apple Inc. の商標です。

*このページは AI による翻訳です。内容が異なる場合は[英語版](../../README.md)を優先します。*
