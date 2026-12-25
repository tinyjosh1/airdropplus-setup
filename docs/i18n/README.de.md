<div align="center">

<img src="../cover.png" alt="Ein Skill für KI-Agenten, der das Senden von Fotos und Dateien vom iPhone an Windows einrichtet, ähnlich wie AirDrop." width="100%">

# airdropplus-setup

**Ein Skill für KI-Agenten, der das Senden von Fotos und Dateien vom iPhone an Windows einrichtet, ähnlich wie AirDrop.**

[English](../../README.md) | [简体中文](../../README.zh-CN.md) | [繁體中文](README.zh-TW.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Español](README.es.md) | [Français](README.fr.md) | Deutsch | [Русский](README.ru.md)

</div>

Bitte Claude Code oder Codex, „AirDropPlus einzurichten“. Der Agent installiert die PC-Seite und nennt dir die genauen Werte für dein iPhone. Danach sendest du Fotos über **Teilen → AirDrop Plus**, ohne am PC etwas zu bestätigen.

Die Übertragung übernimmt [AirDropPlus](https://github.com/yeyt97/AirDropPlus) von yeyt97. Dieses Repository enthält nur den Skill, der die App installiert, einrichtet und bei Problemen hilft.

| Über das Teilen-Menü des iPhones senden | Am PC empfangen |
|:---:|:---:|
| <img src="../../assets/send_file.png" alt="Über das Teilen-Menü des iPhones senden" height="380"> | <img src="../../assets/send_file_pc.png" alt="Am PC empfangen" height="300"> |

## So funktioniert es

<img src="../how-it-works.png" alt="So funktioniert es" width="100%">

Dateien gehen in deinem eigenen Netzwerk direkt vom iPhone zum PC, ohne Cloud, Konto oder Kabel.

## Was der Skill zusätzlich macht

- **Geprüfter Download.** Er installiert eine feste AirDropPlus-Version (v1.5.2), prüft ihren SHA-256-Wert und scannt sie mit Microsoft Defender, falls dies dein aktiver Virenschutz ist.
- **Ein besserer Schlüssel.** Er ersetzt den Standardwert `123456` durch einen zufälligen 8-stelligen Schlüssel und behält ihn bei einer Neuinstallation.
- **Keine Administratorrechte.** Alles wird nur für dein Benutzerkonto installiert.
- **Optionaler Neustart.** Schließt sich die App, öffnet eine geplante Aufgabe sie innerhalb von 5 Minuten wieder. Der Skill fragt vorher.
- **Geordnete Fehlersuche.** Hängt eine Übertragung, prüft der Agent die wahrscheinlichen Ursachen nacheinander.

## Voraussetzungen

- Windows 10 oder 11 mit Windows PowerShell 5.1 (bereits enthalten)
- Ein iPhone mit der App „Kurzbefehle“
- Beide Geräte im selben lokalen Netzwerk
- [Claude Code](https://claude.com/claude-code), Codex oder ein anderer Agent, der `SKILL.md` unterstützt. Du kannst [das Skript auch selbst ausführen](#manual)

## Skill installieren

Führe in PowerShell auf dem Windows-PC die Zeile für dein Werkzeug aus:

```powershell
# Claude Code
git clone https://github.com/tinyjosh1/airdropplus-setup "$HOME\.claude\skills\airdropplus-setup"

# Codex
git clone https://github.com/tinyjosh1/airdropplus-setup "$HOME\.codex\skills\airdropplus-setup"
```

Kein Git? Wähle **Code → Download ZIP**, entpacke die Datei, benenne den Ordner in `airdropplus-setup` um und verschiebe ihn in den passenden `skills`-Ordner.

Starte den Agenten neu und sage:

> Richte AirDropPlus ein, damit ich iPhone-Fotos an diesen PC senden kann.

## Schritt für Schritt

### 1. Am PC

Der Agent startet die Installation. Wenn Windows nach dem Netzwerkzugriff fragt, klicke auf **Zulassen** („允许“ im Bild).

<img src="../../assets/network.png" alt="Windows" width="380">

Du erhältst drei Werte für das iPhone: die **IP-Adresse** des PCs, den **Schlüssel** und den **Port**.

### 2. Kurzbefehl auf dem iPhone hinzufügen

Öffne den [Kurzbefehl AirDrop Plus](https://www.icloud.com/shortcuts/c499c9a3d9b04e189cce38d9560b3e2e) in Safari und füge ihn hinzu. Tippe in der App „Kurzbefehle“ auf **⋯** und bearbeite die beiden Blöcke **Wörterbuch** („词典“ im Bild):

| Erstes Wörterbuch | Zweites Wörterbuch |
|:---:|:---:|
| <img src="../../assets/shortcut_conf.png" alt="Erstes Wörterbuch" width="330"> | <img src="../../assets/shortcut_conf_2.png" alt="Zweites Wörterbuch" width="330"> |
| **host**: IP des PCs, z. B. `192.168.1.20`<br>**key**: dein Schlüssel<br>**port**: `53843` | Ersetze `MYHOME` durch deinen WLAN-Namen und trage daneben die IP des PCs ein.<br>Lösche die Zeile `XXX-EDU`. |

Aktiviere dann **Einstellungen → Apps → Kurzbefehle → Erweitert → Teilen großer Datenmengen erlauben**. Sonst schlägt das Senden mehrerer Fotos fehl.

### 3. Zum Teilen-Menü hinzufügen

Tippe in „Fotos“ auf „Teilen“, scrolle zu **Aktionen bearbeiten** und füge AirDrop Plus hinzu.

<img src="../../assets/edit_actions.png" alt="Zum Teilen-Menü hinzufügen" height="300"> <img src="../../assets/edit_actions_2.png" alt="Zum Teilen-Menü hinzufügen" height="300">

### 4. Ein Foto senden

Wähle beim ersten Mal **Immer erlauben**. Das Foto erscheint in `Pictures\iPhone` (Ordner „Bilder“).

## Das kannst du deinem Agenten sagen

- „Speichere iPhone-Dateien in `D:\Phone`.“
- „Mein iPhone hängt beim Senden. Finde heraus, warum.“
- „Schalte den automatischen Neustart von AirDropPlus ein.“
- „Deinstalliere AirDropPlus.“

<a id="manual"></a>

## Ohne Agent

Im Ordner des Skills:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\install.ps1 -KeepAlive
```

| Option | Standard | Wirkung |
|---|---|---|
| `-SavePath <path>` | `Pictures\iPhone` | Speicherort für empfangene Dateien |
| `-Key <digits>` | aktueller Schlüssel, sonst zufällig | 6–12 Ziffern, nicht mit 0 beginnend |
| `-Port <number>` | `53843` | Port, auf dem der PC lauscht |
| `-Language en\|zh\|ru` | Anzeigesprache von Windows | Sprache der App |
| `-KeepAlive` | aus | Öffnet die App wieder, wenn sie sich schließt. Zum Abschalten bei einer Neuinstallation weglassen |
| `-NoStartup` | aus | Nicht mit Windows starten |
| `-NoLaunch` | aus | Nur installieren, nicht starten |
| `-Latest` | aus | Neueste Version verwenden, **ohne** Prüfsummenkontrolle |

Du musst keine Konfigurationsdatei ausfüllen. Die Installation schreibt `config.ini`; die Datei bleibt auf deinem PC.

Alles außer den empfangenen Dateien entfernen:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\uninstall.ps1
```

## Sicherheit

- **Nur in einem vertrauenswürdigen Netzwerk verwenden**, etwa im WLAN zu Hause. Die Übertragung läuft über unverschlüsseltes HTTP. Andere im Netzwerk könnten Schlüssel und Dateien sehen.
- **Behandle den Schlüssel wie ein Passwort.** Die App kann auch Dateien vom PC an das iPhone senden. Wer in deinem Netzwerk den Schlüssel hat, kann daher Dateien lesen, die dein Windows-Konto öffnen darf.
- Der Schlüssel steht in der Ausgabe der Installation und damit auch im Chatverlauf des Agenten.
- Der Skill ändert nie die Firewall. Die Freigabe erteilst du selbst.

## Bekannte Einschränkungen

- Das iPhone findet den PC über die IP-Adresse. Ändert sie sich, passe den Kurzbefehl an oder reserviere im Router eine feste Adresse.
- Gast-, Firmen- und Campus-WLANs verhindern oft Verbindungen zwischen Geräten.
- Bei aktivem automatischem Neustart schließt „Beenden“ im Infobereich die App nur für höchstens 5 Minuten.
- Der automatische Neustart nutzt VBScript, das Microsoft aus einer künftigen Windows-Version entfernen will.
- Fotos können kleiner ankommen als die Originale. Die Ursache ist noch unbekannt. Vergleiche die Dateigrößen, bevor du etwas vom iPhone löschst.
- Der iOS-Kurzbefehl wird vom AirDropPlus-Autor bereitgestellt und kann sich ohne Ankündigung ändern.

## Quellen und Lizenz

[AirDropPlus](https://github.com/yeyt97/AirDropPlus), der iOS-Kurzbefehl und die Screenshots auf dieser Seite stammen von yeyt97 (MIT). ([THIRD_PARTY_NOTICES.md](../../THIRD_PARTY_NOTICES.md))

Dieser Skill steht unter der [MIT-Lizenz](../../LICENSE). Er steht in keiner Verbindung zu Apple, Microsoft oder dem AirDropPlus-Autor. AirDrop und iPhone sind Marken von Apple Inc.

*Diese Seite wurde mit KI übersetzt. Bei Abweichungen gilt die [englische Fassung](../../README.md).*
