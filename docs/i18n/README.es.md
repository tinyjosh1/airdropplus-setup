<div align="center">

<img src="../cover.png" alt="Una skill para agentes de IA que configura el envío de fotos y archivos del iPhone a Windows, al estilo de AirDrop." width="100%">

# airdropplus-setup

**Una skill para agentes de IA que configura el envío de fotos y archivos del iPhone a Windows, al estilo de AirDrop.**

[English](../../README.md) | [简体中文](../../README.zh-CN.md) | [繁體中文](README.zh-TW.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | Español | [Français](README.fr.md) | [Deutsch](README.de.md) | [Русский](README.ru.md)

</div>

Pide a Claude Code o Codex que «configure AirDropPlus». Instalará la parte del PC y te dará los valores exactos que debes escribir en el iPhone. Después, para enviar una foto basta con **Compartir → AirDrop Plus**, sin aceptar nada en el PC.

La aplicación que hace la transferencia es [AirDropPlus](https://github.com/yeyt97/AirDropPlus), de yeyt97. Este repositorio contiene solo la skill que la instala, la configura y resuelve problemas.

| Envía desde el menú Compartir del iPhone | Llega al PC |
|:---:|:---:|
| <img src="../../assets/send_file.png" alt="Envía desde el menú Compartir del iPhone" height="380"> | <img src="../../assets/send_file_pc.png" alt="Llega al PC" height="300"> |

## Cómo funciona

<img src="../how-it-works.png" alt="Cómo funciona" width="100%">

Los archivos van directamente del iPhone al PC por tu propia red, sin nube, cuentas ni cables.

## Qué aporta la skill

- **Descarga verificada.** Instala una versión fija de AirDropPlus (v1.5.2), comprueba su SHA-256 y la analiza con Microsoft Defender si es tu antivirus activo.
- **Una clave mejor.** Cambia la clave predeterminada `123456` por una aleatoria de 8 dígitos y la conserva al reinstalar.
- **Sin permisos de administrador.** Todo se instala solo para tu usuario.
- **Reapertura automática opcional.** Si la aplicación se cierra, una tarea programada la vuelve a abrir en 5 minutos como máximo. La skill pregunta antes de añadirla.
- **Diagnóstico ordenado.** Si un envío se atasca, el agente revisa las causas probables una por una.

## Requisitos

- Windows 10 u 11 con Windows PowerShell 5.1 (ya incluido)
- Un iPhone con la app Atajos
- Ambos dispositivos en la misma red local
- [Claude Code](https://claude.com/claude-code), Codex u otro agente compatible con `SKILL.md`. También puedes [ejecutar el script tú mismo](#manual)

## Instalar la skill

En PowerShell, en el PC con Windows, ejecuta la línea de tu herramienta:

```powershell
# Claude Code
git clone https://github.com/tinyjosh1/airdropplus-setup "$HOME\.claude\skills\airdropplus-setup"

# Codex
git clone https://github.com/tinyjosh1/airdropplus-setup "$HOME\.codex\skills\airdropplus-setup"
```

¿No tienes Git? Elige **Code → Download ZIP**, descomprímelo, cambia el nombre de la carpeta a `airdropplus-setup` y muévela a la carpeta `skills` correspondiente.

Reinicia el agente y dile:

> Configura AirDropPlus para que pueda enviar fotos del iPhone a este PC.

## Configuración paso a paso

### 1. En el PC

El agente ejecuta el instalador. Cuando Windows pregunte por el acceso a la red, haz clic en **Permitir** («允许» en la imagen).

<img src="../../assets/network.png" alt="Windows" width="380">

Recibirás tres valores para el iPhone: la **dirección IP** del PC, la **clave** y el **puerto**.

### 2. Añade el atajo en el iPhone

Abre el [atajo AirDrop Plus](https://www.icloud.com/shortcuts/c499c9a3d9b04e189cce38d9560b3e2e) en Safari y añádelo. En la app Atajos, toca **⋯** en su tarjeta y edita los dos bloques **Diccionario** («词典» en la imagen):

| Primer diccionario | Segundo diccionario |
|:---:|:---:|
| <img src="../../assets/shortcut_conf.png" alt="Primer diccionario" width="330"> | <img src="../../assets/shortcut_conf_2.png" alt="Segundo diccionario" width="330"> |
| **host**: la IP del PC, por ejemplo `192.168.1.20`<br>**key**: tu clave<br>**port**: `53843` | Cambia `MYHOME` por el nombre de tu Wi-Fi y pon al lado la IP del PC.<br>Borra la fila `XXX-EDU`. |

Después activa **Ajustes → Apps → Atajos → Avanzado → Permitir compartir grandes cantidades de datos**. Sin esto, falla el envío de varias fotos.

### 3. Añádelo al menú Compartir

En Fotos, toca Compartir, baja hasta **Editar acciones** y añade AirDrop Plus.

<img src="../../assets/edit_actions.png" alt="Añádelo al menú Compartir" height="300"> <img src="../../assets/edit_actions_2.png" alt="Añádelo al menú Compartir" height="300">

### 4. Envía una foto

La primera vez, elige **Permitir siempre**. La foto aparecerá en `Pictures\iPhone` (carpeta Imágenes).

## Qué puedes pedirle al agente

- «Guarda los archivos del iPhone en `D:\Phone`».
- «El iPhone se queda atascado al enviar. Averigua por qué».
- «Activa la reapertura automática de AirDropPlus».
- «Desinstala AirDropPlus».

<a id="manual"></a>

## Sin agente

Desde la carpeta de la skill:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\install.ps1 -KeepAlive
```

| Opción | Valor predeterminado | Qué hace |
|---|---|---|
| `-SavePath <path>` | `Pictures\iPhone` | Dónde se guardan los archivos recibidos |
| `-Key <digits>` | la clave actual o una aleatoria | De 6 a 12 dígitos, sin empezar por 0 |
| `-Port <number>` | `53843` | Puerto en el que escucha el PC |
| `-Language en\|zh\|ru` | idioma de Windows | Idioma de la aplicación |
| `-KeepAlive` | desactivado | Reabre la aplicación si se cierra. Omítelo al reinstalar para desactivarlo |
| `-NoStartup` | desactivado | No iniciar con Windows |
| `-NoLaunch` | desactivado | Instalar sin iniciar |
| `-Latest` | desactivado | Usa la última versión, **sin** verificar la suma de comprobación |

No hay que rellenar ningún archivo de configuración. El instalador escribe `config.ini`, que se queda en tu PC.

Para quitarlo todo salvo los archivos recibidos:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\uninstall.ps1
```

## Seguridad

- **Úsalo solo en una red de confianza**, como la Wi-Fi de casa. El tráfico es HTTP sin cifrar, así que otras personas de la red podrían ver la clave y los archivos.
- **Trata la clave como una contraseña.** La aplicación también puede enviar archivos del PC al iPhone, por lo que alguien de tu red que tenga la clave puede leer los archivos que tu cuenta de Windows puede abrir.
- La clave aparece en el resultado del instalador, así que quedará en el historial de chat del agente.
- La skill nunca modifica el firewall. Eso lo autorizas tú.

## Limitaciones conocidas

- El iPhone encuentra el PC por su dirección IP. Si cambia, actualiza el atajo o reserva una dirección en el router.
- Las redes Wi-Fi de invitados, oficinas y universidades suelen impedir la conexión entre dispositivos.
- Con la reapertura automática, salir desde la bandeja solo cierra la aplicación hasta 5 minutos.
- La reapertura automática usa VBScript, que Microsoft prevé eliminar en una versión futura de Windows.
- Las fotos pueden llegar con menor tamaño que las originales. Aún no conocemos la causa: compara los tamaños antes de borrar nada del iPhone.
- El atajo de iOS lo aloja el autor de AirDropPlus y podría cambiar sin aviso.

## Créditos y licencia

[AirDropPlus](https://github.com/yeyt97/AirDropPlus), su atajo de iOS y las capturas de esta página son obra de yeyt97 (MIT). ([THIRD_PARTY_NOTICES.md](../../THIRD_PARTY_NOTICES.md))

Esta skill se publica con la [licencia MIT](../../LICENSE). No está afiliada a Apple, Microsoft ni al autor de AirDropPlus. AirDrop y iPhone son marcas de Apple Inc.

*Página traducida con IA. Si hay diferencias, prevalece la [versión en inglés](../../README.md).*
