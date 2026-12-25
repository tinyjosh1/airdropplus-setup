---
name: airdropplus-setup
description: Install, configure and troubleshoot AirDropPlus (yeyt97/AirDropPlus) on a Windows PC, so an iPhone can send photos and files to it from the share sheet, much like AirDrop. Use when the user wants to send iPhone photos or files to Windows, asks for "AirDrop for Windows", mentions AirDropPlus, or says transfers have stopped working. 中文触发：装 AirDropPlus、iPhone 传照片到电脑、像 AirDrop 一样传文件到 Windows、手机传电脑卡住或传不过去。
---

# AirDropPlus setup: iPhone to Windows

Once set up: select photos on the iPhone → Share → **AirDrop Plus** → they are saved on the PC, with nothing to accept there.

A small server on the PC (port 53843) receives files from an iOS Shortcut over the local network and checks a numeric key.

Reply in the user's language. Run the scripts on the Windows PC itself. On macOS or Linux, stop and say this only works on Windows.

`<skill>` below is the folder that contains this file.

## 1. Install on the PC

Ask one question first: **"Should Windows check every 5 minutes and reopen the app if it has closed?"** This adds a scheduled task, so it needs a yes. It is useful because the app can exit without any message, and the phone then just hangs. If yes, add `-KeepAlive`.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<skill>\scripts\install.ps1"
```

The script:
1. Downloads AirDropPlus v1.5.2 from its GitHub releases and checks its SHA-256.
2. Scans it with Microsoft Defender, if Defender is the active antivirus.
3. Copies it to `%LOCALAPPDATA%\Programs\AirDropPlus\app`. No admin rights needed.
4. Sets a random 8-digit key (a reinstall keeps the old one), the save folder `Pictures\iPhone` and the app language.
5. Adds a Startup shortcut, starts the app and checks that it answers.

Options: `-SavePath <folder>`, `-Key <6-12 digits>`, `-Port <n>`, `-Language en|zh|ru`, `-KeepAlive`, `-NoStartup`, `-NoLaunch`, `-Latest`. A reinstall without `-KeepAlive` removes the scheduled task. `-Latest` skips the checksum, so use it only if the user asks for a newer version.

### Read the JSON it prints

- `ok: false`: show the user `error` as it is. Do not work around it.
- `httpStatus` is not 200: check that `AirDropPlus` is running, then that the file at `config` has no BOM.
- `ips`: pick the adapter connected to the home router, usually `Ethernet` or `Wi-Fi` with a `192.168.x.x` address. If several fit, ask.
- Note `key`, `port` and that IP for the phone. Do not write the key to any other file.

## 2. Firewall: the user clicks

On first launch Windows asks whether to allow the app on the network. Ask the **user** to click **Allow** (`assets/network.png`). `networkProfiles` shows whether the network is Public or Private; that type must be allowed.

## 3. Set up the iPhone

Send the user these steps with the real values filled in:

1. Open this link in Safari and add the shortcut (made by the AirDropPlus author): https://www.icloud.com/shortcuts/c499c9a3d9b04e189cce38d9560b3e2e
2. In the Shortcuts app, tap **⋯** on the AirDrop Plus card to edit it.
3. First **Dictionary** (`assets/shortcut_conf.png`): set **host** to `<IP>`, **key** to `<key>`, **port** to `<port>`.
4. Second **Dictionary** (`assets/shortcut_conf_2.png`): replace `MYHOME` with the home Wi-Fi name, exactly as shown in Settings → Wi-Fi, and put `<IP>` on the right. Delete the `XXX-EDU` row.
5. Tap **Done**.
6. Settings → Apps → Shortcuts → Advanced → turn on **Allow Sharing Large Amounts of Data**. Without it, sending several photos fails.
7. Photos → Share → **Edit Actions** at the bottom → add AirDrop Plus (`assets/edit_actions.png`, `assets/edit_actions_2.png`).
8. On the first send, choose **Always Allow** when asked about connecting to the PC.

Use the IP for **host**, not the PC name. `name.local` often fails, especially if the name contains `-` or non-English characters.

## 4. Test

Ask the user to send one photo, then look for it:

```powershell
Get-ChildItem -LiteralPath "<savePath>" | Sort-Object LastWriteTime -Descending | Select-Object -First 5 Name, Length, LastWriteTime
```

## 5. If a transfer hangs or fails

Check in this order:

1. **Is the app running?** `Get-Process AirDropPlus`. If not, start it, and offer to turn on `-KeepAlive`. Check this before suspecting the file type.
2. **Same network?** Guest, office and campus Wi-Fi often block devices from reaching each other.
3. **Has the PC's IP changed?** This can happen after a router restart. Update both dictionaries in the shortcut. To stop it recurring, the user can reserve an IP for the PC in the router.
4. **Firewall.** The user checks Windows Security → Firewall & network protection → Allow an app through firewall. AirDropPlus must be ticked for the current network type.
5. **Key and port** in the shortcut must match `config.ini`.
6. **Version error?** The first two parts of the shortcut and app versions must match (1.5.x with 1.5.x).

## 6. Uninstall

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "<skill>\scripts\uninstall.ps1"
```

Removes the app, the Startup shortcut and the scheduled task. Received files stay. The user deletes the shortcut on the phone, and can remove the firewall entry in Windows Security.

## Do not

- Do not change the firewall, network type or other security settings by command. The user does that.
- Do not install `Bonjour64.msi` from the release zip. It is only needed for `name.local`, and this setup uses the IP.
- Do not continue if Defender reports a threat or the checksum does not match.
- Do not set this up on public or shared networks. Anyone there who has the key can also read files from the PC.
