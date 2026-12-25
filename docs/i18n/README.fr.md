<div align="center">

<img src="../cover.png" alt="Un skill pour agent IA qui configure l’envoi de photos et de fichiers de l’iPhone vers Windows, à la manière d’AirDrop." width="100%">

# airdropplus-setup

**Un skill pour agent IA qui configure l’envoi de photos et de fichiers de l’iPhone vers Windows, à la manière d’AirDrop.**

[English](../../README.md) | [简体中文](../../README.zh-CN.md) | [繁體中文](README.zh-TW.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Español](README.es.md) | Français | [Deutsch](README.de.md) | [Русский](README.ru.md)

</div>

Demandez à Claude Code ou Codex de « configurer AirDropPlus ». Il installe la partie PC, puis vous donne les valeurs exactes à saisir sur l’iPhone. Ensuite, pour envoyer une photo, il suffit de faire **Partager → AirDrop Plus**, sans rien accepter sur le PC.

L’application de transfert est [AirDropPlus](https://github.com/yeyt97/AirDropPlus), de yeyt97. Ce dépôt contient uniquement le skill qui l’installe, la configure et aide à la dépanner.

| Envoi depuis le menu Partager de l’iPhone | Réception sur le PC |
|:---:|:---:|
| <img src="../../assets/send_file.png" alt="Envoi depuis le menu Partager de l’iPhone" height="380"> | <img src="../../assets/send_file_pc.png" alt="Réception sur le PC" height="300"> |

## Fonctionnement

<img src="../how-it-works.png" alt="Fonctionnement" width="100%">

Les fichiers passent directement de l’iPhone au PC sur votre propre réseau, sans cloud, compte ni câble.

## Ce qu’apporte le skill

- **Téléchargement vérifié.** Il installe une version fixe d’AirDropPlus (v1.5.2), vérifie son SHA-256 et l’analyse avec Microsoft Defender si c’est votre antivirus actif.
- **Une meilleure clé.** Il remplace la clé par défaut `123456` par une clé aléatoire à 8 chiffres, conservée lors d’une réinstallation.
- **Aucun droit administrateur.** Tout est installé pour votre seul compte.
- **Relance automatique facultative.** Si l’application se ferme, une tâche planifiée la rouvre en 5 minutes au plus. Le skill demande votre accord avant de l’ajouter.
- **Dépannage ordonné.** Si un envoi se bloque, l’agent vérifie les causes probables une par une.

## Prérequis

- Windows 10 ou 11 avec Windows PowerShell 5.1 (déjà inclus)
- Un iPhone avec l’app Raccourcis
- Les deux appareils sur le même réseau local
- [Claude Code](https://claude.com/claude-code), Codex ou un autre agent compatible avec `SKILL.md`. Vous pouvez aussi [lancer le script vous-même](#manual)

## Installer le skill

Dans PowerShell, sur le PC Windows, exécutez la ligne correspondant à votre outil :

```powershell
# Claude Code
git clone https://github.com/tinyjosh1/airdropplus-setup "$HOME\.claude\skills\airdropplus-setup"

# Codex
git clone https://github.com/tinyjosh1/airdropplus-setup "$HOME\.codex\skills\airdropplus-setup"
```

Pas de Git ? Choisissez **Code → Download ZIP**, décompressez, renommez le dossier en `airdropplus-setup` et placez-le dans le dossier `skills` correspondant.

Redémarrez l’agent, puis dites :

> Configure AirDropPlus pour que je puisse envoyer les photos de mon iPhone vers ce PC.

## Configuration pas à pas

### 1. Sur le PC

L’agent lance l’installation. Quand Windows demande l’accès au réseau, cliquez sur **Autoriser** (« 允许 » sur l’image).

<img src="../../assets/network.png" alt="Windows" width="380">

Vous obtenez trois valeurs pour l’iPhone : l’**adresse IP** du PC, la **clé** et le **port**.

### 2. Ajouter le raccourci sur l’iPhone

Ouvrez le [raccourci AirDrop Plus](https://www.icloud.com/shortcuts/c499c9a3d9b04e189cce38d9560b3e2e) dans Safari et ajoutez-le. Dans l’app Raccourcis, touchez **⋯** sur sa carte et modifiez les deux blocs **Dictionnaire** (« 词典 » sur l’image) :

| Premier dictionnaire | Second dictionnaire |
|:---:|:---:|
| <img src="../../assets/shortcut_conf.png" alt="Premier dictionnaire" width="330"> | <img src="../../assets/shortcut_conf_2.png" alt="Second dictionnaire" width="330"> |
| **host** : l’IP du PC, par exemple `192.168.1.20`<br>**key** : votre clé<br>**port** : `53843` | Remplacez `MYHOME` par le nom de votre Wi-Fi et indiquez l’IP du PC à côté.<br>Supprimez la ligne `XXX-EDU`. |

Activez ensuite **Réglages → Apps → Raccourcis → Avancé → Autoriser le partage de grandes quantités de données**. Sinon, l’envoi de plusieurs photos échoue.

### 3. L’ajouter au menu Partager

Dans Photos, touchez Partager, descendez jusqu’à **Modifier les actions** et ajoutez AirDrop Plus.

<img src="../../assets/edit_actions.png" alt="L’ajouter au menu Partager" height="300"> <img src="../../assets/edit_actions_2.png" alt="L’ajouter au menu Partager" height="300">

### 4. Envoyer une photo

La première fois, choisissez **Toujours autoriser**. La photo apparaît dans `Pictures\iPhone` (dossier Images).

## Que demander à l’agent

- « Enregistre les fichiers de l’iPhone dans `D:\Phone`. »
- « Mon iPhone reste bloqué sur l’envoi. Trouve pourquoi. »
- « Active la relance automatique d’AirDropPlus. »
- « Désinstalle AirDropPlus. »

<a id="manual"></a>

## Sans agent

Depuis le dossier du skill :

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\install.ps1 -KeepAlive
```

| Option | Par défaut | Effet |
|---|---|---|
| `-SavePath <path>` | `Pictures\iPhone` | Dossier où enregistrer les fichiers reçus |
| `-Key <digits>` | clé actuelle, sinon aléatoire | 6 à 12 chiffres, sans 0 au début |
| `-Port <number>` | `53843` | Port d’écoute du PC |
| `-Language en\|zh\|ru` | langue d’affichage de Windows | Langue de l’application |
| `-KeepAlive` | désactivé | Rouvre l’application si elle se ferme. À omettre lors d’une réinstallation pour désactiver |
| `-NoStartup` | désactivé | Ne pas démarrer avec Windows |
| `-NoLaunch` | désactivé | Installer sans démarrer |
| `-Latest` | désactivé | Utilise la dernière version, **sans** vérifier la somme de contrôle |

Il n’y a aucun fichier de configuration à remplir. L’installation écrit `config.ini`, qui reste sur votre PC.

Pour tout supprimer, sauf les fichiers reçus :

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\uninstall.ps1
```

## Sécurité

- **À utiliser uniquement sur un réseau de confiance**, comme le Wi-Fi de la maison. Le trafic passe en HTTP non chiffré : d’autres personnes du réseau pourraient voir la clé et les fichiers.
- **Traitez la clé comme un mot de passe.** L’application peut aussi envoyer des fichiers du PC vers l’iPhone. Une personne de votre réseau qui possède la clé peut donc lire les fichiers accessibles à votre compte Windows.
- La clé figure dans le résultat de l’installation, donc aussi dans l’historique de discussion de l’agent.
- Le skill ne modifie jamais le pare-feu. C’est vous qui donnez l’autorisation.

## Limites connues

- L’iPhone trouve le PC par son adresse IP. Si elle change, modifiez le raccourci ou réservez une adresse dans le routeur.
- Les Wi-Fi d’invités, d’entreprise et de campus empêchent souvent les appareils de communiquer entre eux.
- Avec la relance automatique, quitter depuis la zone de notification ne ferme l’application que 5 minutes au plus.
- La relance automatique utilise VBScript, que Microsoft prévoit de retirer d’une future version de Windows.
- Les photos reçues peuvent être plus petites que les originaux. La cause reste inconnue : comparez les tailles avant de supprimer quoi que ce soit de l’iPhone.
- Le raccourci iOS est hébergé par l’auteur d’AirDropPlus et peut changer sans préavis.

## Crédits et licence

[AirDropPlus](https://github.com/yeyt97/AirDropPlus), son raccourci iOS et les captures de cette page sont de yeyt97 (MIT). ([THIRD_PARTY_NOTICES.md](../../THIRD_PARTY_NOTICES.md))

Ce skill est publié sous [licence MIT](../../LICENSE). Il n’est affilié ni à Apple, ni à Microsoft, ni à l’auteur d’AirDropPlus. AirDrop et iPhone sont des marques d’Apple Inc.

*Page traduite par IA. En cas de différence, la [version anglaise](../../README.md) fait foi.*
