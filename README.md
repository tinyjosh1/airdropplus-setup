<div align="center">

<img src="docs/cover.png" alt="Share photos from iPhone to a Windows PC" width="100%">

# airdropplus-setup

**An agent skill that sets up AirDrop-style photo and file transfer from iPhone to Windows.**

English | [简体中文](README.zh-CN.md) | [繁體中文](docs/i18n/README.zh-TW.md) | [日本語](docs/i18n/README.ja.md) | [한국어](docs/i18n/README.ko.md) | [Español](docs/i18n/README.es.md) | [Français](docs/i18n/README.fr.md) | [Deutsch](docs/i18n/README.de.md) | [Русский](docs/i18n/README.ru.md)

</div>

Ask Claude Code or Codex to "set up AirDropPlus". It installs the PC side, then gives you the exact values to type into your iPhone. After that, sending a photo is **Share → AirDrop Plus**, and there is nothing to accept on the PC.

The transfer app is [AirDropPlus](https://github.com/yeyt97/AirDropPlus) by yeyt97. This repository contains only the skill that installs, configures and troubleshoots it.

| Send from the iPhone share sheet | It arrives on the PC |
|:---:|:---:|
| <img src="assets/send_file.png" alt="AirDrop Plus in the iPhone share sheet" height="380"> | <img src="assets/send_file_pc.png" alt="Windows notification showing the received photo" height="300"> |

## How it works

<img src="docs/how-it-works.png" alt="The iOS Shortcut sends files over your Wi-Fi to AirDropPlus on the PC, which saves them in Pictures\iPhone" width="100%">

Files go straight from the phone to the PC over your own network. No cloud, account or cable is involved.

## What the skill adds

- **Checked download.** It installs a fixed AirDropPlus release (v1.5.2), verifies its SHA-256 and scans it with Microsoft Defender if that is your active antivirus.
- **A better key.** It replaces the default `123456` with a random 8-digit key, and keeps that key when you reinstall.
- **No admin rights.** Everything is installed for your user only.
- **Optional watchdog.** If the app closes, a scheduled task reopens it within 5 minutes. The skill asks before adding it.
- **Troubleshooting order.** When a transfer hangs, your agent checks the likely causes one by one.

## Requirements

- Windows 10 or 11 with Windows PowerShell 5.1 (already included)
- An iPhone with the Shortcuts app
- Both devices on the same local network
- [Claude Code](https://claude.com/claude-code), Codex, or another agent that supports `SKILL.md`. You can also [run the script yourself](#without-an-agent).

## Install the skill

In PowerShell on the Windows PC:

```powershell
# Claude Code
git clone https://github.com/tinyjosh1/airdropplus-setup "$HOME\.claude\skills\airdropplus-setup"

# Codex
git clone https://github.com/tinyjosh1/airdropplus-setup "$HOME\.codex\skills\airdropplus-setup"
```

No Git? Choose **Code → Download ZIP**, unzip it, rename the folder to `airdropplus-setup` and move it into that `skills` folder.

Restart your agent, then say:

> Set up AirDropPlus so I can send iPhone photos to this PC.

## Set up, step by step

### 1. On the PC

The agent runs the installer. When Windows asks about network access, click **Allow** (允许 in this screenshot).

<img src="assets/network.png" alt="Windows firewall prompt for airdropplus.exe" width="380">

You get three values for the phone: the PC's **IP address**, the **key** and the **port**.

### 2. Add the shortcut on the iPhone

Open the [AirDrop Plus shortcut](https://www.icloud.com/shortcuts/c499c9a3d9b04e189cce38d9560b3e2e) in Safari and add it. In the Shortcuts app, tap **⋯** on its card and edit the two **Dictionary** (词典) blocks:

| First dictionary | Second dictionary |
|:---:|:---:|
| <img src="assets/shortcut_conf.png" alt="Dictionary with host, key and port" width="330"> | <img src="assets/shortcut_conf_2.png" alt="Dictionary with Wi-Fi names and PC addresses" width="330"> |
| **host**: the PC's IP, such as `192.168.1.20`<br>**key**: your key<br>**port**: `53843` | Replace `MYHOME` with your Wi-Fi name and put the PC's IP beside it.<br>Delete the `XXX-EDU` row. |

Then turn on **Settings → Apps → Shortcuts → Advanced → Allow Sharing Large Amounts of Data**. Sending several photos fails without it.

### 3. Add it to the share sheet

In Photos, tap Share, scroll down to **Edit Actions**, and add AirDrop Plus.

<img src="assets/edit_actions.png" alt="Edit Actions button" height="300"> <img src="assets/edit_actions_2.png" alt="AirDrop Plus under Favorites" height="300">

### 4. Send a photo

Choose **Always Allow** the first time. The photo appears in `Pictures\iPhone`.

## Things to ask your agent

- "Save iPhone files to `D:\Phone` instead."
- "My iPhone is stuck on sending. Find out why."
- "Turn on the watchdog for AirDropPlus."
- "Uninstall AirDropPlus."

## Without an agent

From the skill folder:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\install.ps1 -KeepAlive
```

| Option | Default | What it does |
|---|---|---|
| `-SavePath <folder>` | `Pictures\iPhone` | Where received files are saved |
| `-Key <digits>` | current key, or a random one | 6–12 digits, not starting with 0 |
| `-Port <number>` | `53843` | Port the PC listens on |
| `-Language en\|zh\|ru` | Windows display language | App language |
| `-KeepAlive` | off | Reopen the app if it closes. Leave it out on a reinstall to turn this off |
| `-NoStartup` | off | Do not start with Windows |
| `-NoLaunch` | off | Install without starting |
| `-Latest` | off | Use the newest upstream release, **without** checksum verification |

There is no config file to fill in. The installer writes the app's `config.ini`, which stays on your PC.

To remove it all except your received files:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\uninstall.ps1
```

## Security

- **Use it only on a network you trust**, such as home Wi-Fi. Traffic is plain HTTP, so others on the network may be able to see the key and files.
- **Treat the key like a password.** The app can also send files from the PC to the phone, so someone on your network with the key can read files your Windows account can open.
- The key appears in the installer's output, so your agent's chat history will contain it.
- The skill never changes your firewall. You approve that yourself.

## Known limitations

- The iPhone finds the PC by IP address. If your router gives the PC a new one, update the shortcut or reserve an address in the router.
- Guest, office and campus Wi-Fi often stop devices from reaching each other.
- With the watchdog on, choosing Exit in the tray only closes the app for up to 5 minutes.
- The watchdog uses VBScript, which Microsoft plans to remove from a future version of Windows.
- Photos may arrive smaller than the originals. We have seen this and have not found the cause, so compare file sizes before deleting anything from your phone.
- The iOS shortcut is hosted by the AirDropPlus author and could change without notice.

## Credits and license

[AirDropPlus](https://github.com/yeyt97/AirDropPlus), its iOS shortcut and the screenshots on this page are by yeyt97 (MIT). See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

This skill is released under the [MIT License](LICENSE). It is not affiliated with Apple, Microsoft or the AirDropPlus author. AirDrop and iPhone are trademarks of Apple Inc.
