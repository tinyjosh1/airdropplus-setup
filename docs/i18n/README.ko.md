<div align="center">

<img src="../cover.png" alt="iPhone에서 Windows로 사진과 파일을 AirDrop처럼 보내도록 AI가 설정해 주는 스킬입니다." width="100%">

# airdropplus-setup

**iPhone에서 Windows로 사진과 파일을 AirDrop처럼 보내도록 AI가 설정해 주는 스킬입니다.**

[English](../../README.md) | [简体中文](../../README.zh-CN.md) | [繁體中文](README.zh-TW.md) | [日本語](README.ja.md) | 한국어 | [Español](README.es.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Русский](README.ru.md)

</div>

Claude Code나 Codex에 "AirDropPlus 설정해 줘"라고 말하면 PC에 설치한 뒤 iPhone에 입력할 값을 알려 줍니다. 그다음부터는 **공유 → AirDrop Plus**만 누르면 되고, PC에서 수락할 필요가 없습니다.

실제 전송은 yeyt97이 만든 [AirDropPlus](https://github.com/yeyt97/AirDropPlus)가 담당합니다. 이 저장소에는 설치, 설정, 문제 해결을 맡는 스킬만 있습니다.

| iPhone 공유 시트에서 보내기 | PC에 바로 도착 |
|:---:|:---:|
| <img src="../../assets/send_file.png" alt="iPhone 공유 시트에서 보내기" height="380"> | <img src="../../assets/send_file_pc.png" alt="PC에 바로 도착" height="300"> |

## 작동 방식

<img src="../how-it-works.png" alt="작동 방식" width="100%">

파일은 내 네트워크 안에서 iPhone에서 PC로 바로 전송됩니다. 클라우드, 계정, 케이블이 필요 없습니다.

## 이 스킬이 더하는 것

- **검증된 다운로드**: AirDropPlus v1.5.2로 고정하고 SHA-256을 확인합니다. Microsoft Defender를 사용 중이면 검사도 합니다.
- **더 안전한 키**: 기본값 `123456`을 무작위 8자리 숫자로 바꾸고, 재설치해도 그대로 유지합니다.
- **관리자 권한 불필요**: 현재 사용자에게만 설치합니다.
- **자동 재실행(선택)**: 앱이 종료되면 5분 안에 다시 엽니다. 추가하기 전에 먼저 묻습니다.
- **순서대로 문제 해결**: 전송이 멈추면 AI가 가능한 원인을 하나씩 확인합니다.

## 필요한 것

- Windows 10 또는 11(기본 포함된 Windows PowerShell 5.1 사용)
- 단축어 앱이 있는 iPhone
- 같은 로컬 네트워크에 연결된 두 기기
- [Claude Code](https://claude.com/claude-code), Codex 또는 `SKILL.md`를 지원하는 다른 AI 에이전트. [직접 실행](#manual)할 수도 있습니다

## 스킬 설치

Windows PC의 PowerShell에서 사용하는 도구에 맞는 줄을 실행하세요.

```powershell
# Claude Code
git clone https://github.com/tinyjosh1/airdropplus-setup "$HOME\.claude\skills\airdropplus-setup"

# Codex
git clone https://github.com/tinyjosh1/airdropplus-setup "$HOME\.codex\skills\airdropplus-setup"
```

Git이 없다면 **Code → Download ZIP**으로 내려받아 압축을 풀고, 폴더 이름을 `airdropplus-setup`으로 바꿔 위의 `skills` 폴더에 넣으세요.

에이전트를 다시 시작한 뒤 이렇게 말하세요.

> iPhone 사진을 이 PC로 보낼 수 있게 AirDropPlus를 설정해 줘.

## 단계별 설정

### 1. PC

에이전트가 설치 프로그램을 실행합니다. Windows가 네트워크 접근을 물으면 **허용**(그림에서는 "允许")을 클릭하세요.

<img src="../../assets/network.png" alt="Windows" width="380">

iPhone에 입력할 세 값, 즉 PC의 **IP 주소**, **키**, **포트**를 받게 됩니다.

### 2. iPhone에 단축어 추가

Safari에서 [AirDrop Plus 단축어](https://www.icloud.com/shortcuts/c499c9a3d9b04e189cce38d9560b3e2e)를 열어 추가합니다. 단축어 앱에서 카드의 **⋯**를 누르고 두 개의 **사전**(그림에서는 "词典")을 수정합니다.

| 첫 번째 사전 | 두 번째 사전 |
|:---:|:---:|
| <img src="../../assets/shortcut_conf.png" alt="첫 번째 사전" width="330"> | <img src="../../assets/shortcut_conf_2.png" alt="두 번째 사전" width="330"> |
| **host**: PC의 IP(예: `192.168.1.20`)<br>**key**: 내 키<br>**port**: `53843` | `MYHOME`을 내 Wi-Fi 이름으로 바꾸고 오른쪽에 PC의 IP를 입력하세요.<br>`XXX-EDU` 행은 삭제하세요. |

그런 다음 **설정 → 앱 → 단축어 → 고급 → 대용량 데이터 공유 허용**을 켜세요. 켜지 않으면 사진 여러 장을 한 번에 보낼 때 실패합니다.

### 3. 공유 시트에 추가

사진 앱에서 공유를 누르고 맨 아래 **동작 편집**에서 AirDrop Plus를 추가하세요.

<img src="../../assets/edit_actions.png" alt="공유 시트에 추가" height="300"> <img src="../../assets/edit_actions_2.png" alt="공유 시트에 추가" height="300">

### 4. 사진 보내기

처음에는 **항상 허용**을 선택하세요. 사진은 `Pictures\iPhone`(사진 폴더)에 저장됩니다.

## 이렇게 말해 보세요

- "iPhone 파일을 `D:\Phone`에 저장해 줘."
- "iPhone이 전송 중에 멈췄어. 원인을 찾아 줘."
- "AirDropPlus 자동 재실행을 켜 줘."
- "AirDropPlus를 제거해 줘."

<a id="manual"></a>

## 에이전트 없이 설치

스킬 폴더에서 실행하세요.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\install.ps1 -KeepAlive
```

| 옵션 | 기본값 | 설명 |
|---|---|---|
| `-SavePath <path>` | `Pictures\iPhone` | 받은 파일을 저장할 위치 |
| `-Key <digits>` | 현재 키, 없으면 무작위 | 0으로 시작하지 않는 6~12자리 숫자 |
| `-Port <number>` | `53843` | PC가 수신하는 포트 |
| `-Language en\|zh\|ru` | Windows 표시 언어 | 앱 언어 |
| `-KeepAlive` | 꺼짐 | 앱이 종료되면 다시 엽니다. 이 옵션 없이 재설치하면 꺼집니다 |
| `-NoStartup` | 꺼짐 | Windows와 함께 시작하지 않음 |
| `-NoLaunch` | 꺼짐 | 설치만 하고 실행하지 않음 |
| `-Latest` | 꺼짐 | 최신 버전을 사용하며 체크섬을 검증하지 **않습니다** |

직접 작성할 설정 파일은 없습니다. 설치 프로그램이 `config.ini`를 만들며, 이 파일은 PC에만 남습니다.

제거(받은 파일은 유지됩니다):

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\uninstall.ps1
```

## 보안

- **집 Wi-Fi처럼 신뢰하는 네트워크에서만 사용하세요.** 암호화되지 않은 HTTP로 전송하므로 같은 네트워크의 다른 사람이 키와 파일을 볼 수 있습니다.
- **키를 비밀번호처럼 다루세요.** 앱은 PC 파일을 iPhone으로 보낼 수도 있으므로, 같은 네트워크에서 키를 아는 사람은 내 Windows 계정으로 열 수 있는 파일을 읽을 수 있습니다.
- 키는 설치 결과에 표시되므로 에이전트의 대화 기록에도 남습니다.
- 스킬은 방화벽을 변경하지 않습니다. 허용은 직접 해야 합니다.

## 알려진 제한

- iPhone은 IP 주소로 PC를 찾습니다. 주소가 바뀌면 단축어를 수정하거나 공유기에서 PC의 IP를 고정하세요.
- 게스트, 회사, 학교 Wi-Fi는 기기 간 연결을 막는 경우가 많습니다.
- 자동 재실행을 켜면 트레이에서 종료해도 최대 5분 뒤 다시 열립니다.
- 자동 재실행은 VBScript를 사용하며, Microsoft는 향후 Windows에서 이를 제거할 계획입니다.
- 받은 사진이 원본보다 작을 수 있으며 원인은 아직 모릅니다. iPhone에서 삭제하기 전에 파일 크기를 비교하세요.
- iOS 단축어는 AirDropPlus 제작자가 호스팅하며 예고 없이 바뀔 수 있습니다.

## 크레딧 및 라이선스

[AirDropPlus](https://github.com/yeyt97/AirDropPlus), iOS 단축어, 이 페이지의 스크린샷은 yeyt97의 저작물입니다(MIT). ([THIRD_PARTY_NOTICES.md](../../THIRD_PARTY_NOTICES.md))

이 스킬은 [MIT 라이선스](../../LICENSE)로 배포됩니다. Apple, Microsoft, AirDropPlus 제작자와 관련이 없습니다. AirDrop과 iPhone은 Apple Inc.의 상표입니다.

*이 페이지는 AI로 번역했습니다. 내용이 다르면 [영어판](../../README.md)을 따릅니다.*
