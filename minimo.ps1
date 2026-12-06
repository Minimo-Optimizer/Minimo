# Mínimo v2 - optimización de Windows 10/11 con interfaz gráfica
# Uso (PowerShell como administrador):  irm https://raw.githubusercontent.com/TU_USUARIO/minimo/main/minimo.ps1 | iex
$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $admin) { Write-Host "Abre PowerShell como administrador y vuelve a ejecutar Mínimo." -ForegroundColor Yellow; return }
Add-Type -AssemblyName PresentationFramework

function Reg($p, $n, $v, $t = 'DWord') { if (-not (Test-Path $p)) { New-Item $p -Force | Out-Null }; Set-ItemProperty -Path $p -Name $n -Value $v -Type $t }
function Svc($n, $mode) { $s = Get-Service $n -ErrorAction SilentlyContinue; if ($s) { Set-Service $n -StartupType $mode; if ($mode -eq 'Disabled') { Stop-Service $n -Force -ErrorAction SilentlyContinue } } }
$pers='HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'; $cdm='HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'
$bga='HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications'; $dvr='HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR'
$adv='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; $mm='HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile'

$L = New-Object Collections.Generic.List[object]
function T($g, $n, $d, $r, $tags, $do, $undo) { $L.Add([pscustomobject]@{G=$g;N=$n;D=$d;R=$r;Tags=$tags;Do=$do;Undo=$undo}) }

T 'Energía' 'Plan de energía equilibrado' 'El procesador baja de frecuencia cuando no hace falta.' 'Seguro' @('ahorro','fortnite') {powercfg /setactive SCHEME_BALANCED} {powercfg /setactive SCHEME_MIN}
T 'Energía' 'Apagar pantalla a los 5 min (3 con batería)' 'La pantalla se apaga sola tras 5 minutos sin tocar el equipo (3 si usa batería). Es el ahorro de energía más grande en una notebook. No cierra tus programas.' 'Seguro' @('ahorro') {powercfg /change monitor-timeout-ac 5; powercfg /change monitor-timeout-dc 3} {powercfg /change monitor-timeout-ac 15}
T 'Energía' 'Suspender a los 15 min (10 con batería)' 'El equipo entra en reposo tras 15 minutos sin usarlo (10 con batería). Casi no gasta energía y al mover el ratón sigues donde lo dejaste. No lo uses si dejas descargas o renders trabajando solos.' 'Seguro' @('ahorro') {powercfg /change standby-timeout-ac 15; powercfg /change standby-timeout-dc 10} {powercfg /change standby-timeout-ac 0}
T 'Energía' 'Ahorro de batería desde el 50%' 'Cuando la notebook baja del 50% de carga, Windows activa el ahorro de energía: baja el brillo y limita apps en segundo plano. Solo afecta cuando usas batería.' 'Seguro' @('ahorro') {powercfg /setdcvalueindex SCHEME_CURRENT SUB_ENERGYSAVER ESBATTTHRESHOLD 50; powercfg /setactive SCHEME_CURRENT} {powercfg /setdcvalueindex SCHEME_CURRENT SUB_ENERGYSAVER ESBATTTHRESHOLD 20; powercfg /setactive SCHEME_CURRENT}

T 'Rendimiento' 'Bloquear apps en segundo plano' 'Apps como Correo, Clima o Noticias siguen trabajando aunque las cierres. Esto las frena hasta que las abras. Libera RAM y batería, pero pueden dejar de avisarte de novedades.' 'Seguro' @('ahorro','gaming','streamer','fortnite') {Reg $bga GlobalUserDisabled 1} {Reg $bga GlobalUserDisabled 0}
T 'Rendimiento' 'Activar Modo Juego' 'Windows da prioridad al juego que tienes abierto para que otras tareas no le roben CPU y GPU. Menos tirones. Es seguro.' 'Seguro' @('gaming','streamer','fortnite') {Reg 'HKCU:\Software\Microsoft\GameBar' AutoGameModeEnabled 1} {Reg 'HKCU:\Software\Microsoft\GameBar' AutoGameModeEnabled 0}
T 'Rendimiento' 'Desactivar grabación de Xbox Game Bar' 'Si no grabas partidas, no hace falta.' 'Seguro' @('ahorro','gaming','streamer','fortnite') {Reg $dvr AppCaptureEnabled 0; Reg 'HKCU:\System\GameConfigStore' GameDVR_Enabled 0} {Reg $dvr AppCaptureEnabled 1; Reg 'HKCU:\System\GameConfigStore' GameDVR_Enabled 1}
T 'Rendimiento' 'Programación de GPU acelerada por hardware' 'La tarjeta gráfica gestiona su propia memoria de video para bajar la latencia. Ayuda en NVIDIA GTX 10 o más nuevas y AMD RX 5000 o más nuevas, pero en equipos viejos puede dar fallos o tirones. Requiere reiniciar.' 'Revisa antes' @('gaming') {Reg 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers' HwSchMode 2} {Reg 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers' HwSchMode 1}
T 'Rendimiento' 'Priorizar juegos y primer plano' 'Reduce la CPU reservada para tareas de fondo como audio y video y deja más para el juego. En equipos muy justos puede cortar el sonido.' 'Revisa antes' @('gaming') {Reg $mm SystemResponsiveness 0} {Reg $mm SystemResponsiveness 20}
T 'Rendimiento' 'Quitar aceleración del ratón' 'Quita la aceleración del puntero: el cursor recorre la misma distancia sin importar qué tan rápido muevas el ratón. Lo usan los jugadores de shooters para apuntar con precisión. En el escritorio notarás el ratón distinto.' 'Seguro' @('gaming','fortnite') {Reg 'HKCU:\Control Panel\Mouse' MouseSpeed '0' 'String'; Reg 'HKCU:\Control Panel\Mouse' MouseThreshold1 '0' 'String'; Reg 'HKCU:\Control Panel\Mouse' MouseThreshold2 '0' 'String'} {Reg 'HKCU:\Control Panel\Mouse' MouseSpeed '1' 'String'; Reg 'HKCU:\Control Panel\Mouse' MouseThreshold1 '6' 'String'; Reg 'HKCU:\Control Panel\Mouse' MouseThreshold2 '10' 'String'}
T 'Rendimiento' 'Quitar retraso al iniciar programas' 'Windows espera unos segundos antes de abrir los programas del inicio. Esto quita esa espera y el escritorio queda listo antes. Si tienes muchos programas en el inicio, al principio puede sentirse más cargado.' 'Seguro' @('gaming') {Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize' StartupDelayInMSec 0} {Remove-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize' StartupDelayInMSec -ErrorAction SilentlyContinue}

T 'Rendimiento' 'Reducir latencia de red (Nagle)' 'Desactiva el algoritmo de Nagle: Windows deja de juntar paquetes pequeños antes de enviarlos y los manda al instante. Baja el ping en juegos online. Cambia la configuración de todas tus conexiones; si notas fallos de red, usa Deshacer.' 'Revisa antes' @('gaming') {Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces' | ForEach-Object { Reg $_.PSPath TcpAckFrequency 1; Reg $_.PSPath TCPNoDelay 1 }} {Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces' | ForEach-Object { Remove-ItemProperty -Path $_.PSPath -Name TcpAckFrequency, TCPNoDelay -ErrorAction SilentlyContinue }}
T 'Rendimiento' 'Prioridad alta de GPU y CPU para juegos' 'Le indica a Windows que los juegos tienen prioridad alta de GPU y CPU en el planificador multimedia. Ayuda a mantener los FPS estables cuando hay otros programas abiertos.' 'Seguro' @('gaming','streamer','fortnite') {Reg "$mm\Tasks\Games" 'GPU Priority' 8; Reg "$mm\Tasks\Games" Priority 6; Reg "$mm\Tasks\Games" 'Scheduling Category' 'High' 'String'; Reg "$mm\Tasks\Games" 'SFIO Priority' 'High' 'String'} {Reg "$mm\Tasks\Games" Priority 2; Reg "$mm\Tasks\Games" 'Scheduling Category' 'Medium' 'String'; Reg "$mm\Tasks\Games" 'SFIO Priority' 'Normal' 'String'}
T 'Rendimiento' 'Evitar el aviso de Teclas especiales' 'Evita la ventana de Teclas especiales que aparece si pulsas Shift cinco veces seguidas y te saca del juego. No afecta al teclado en lo demás.' 'Seguro' @('gaming','fortnite') {Reg 'HKCU:\Control Panel\Accessibility\StickyKeys' Flags '506' 'String'; Reg 'HKCU:\Control Panel\Accessibility\ToggleKeys' Flags '58' 'String'; Reg 'HKCU:\Control Panel\Accessibility\Keyboard Response' Flags '122' 'String'} {Reg 'HKCU:\Control Panel\Accessibility\StickyKeys' Flags '510' 'String'; Reg 'HKCU:\Control Panel\Accessibility\ToggleKeys' Flags '62' 'String'; Reg 'HKCU:\Control Panel\Accessibility\Keyboard Response' Flags '126' 'String'}
T 'Rendimiento' 'No apagar los puertos USB por ahorro' 'Windows apaga puertos USB que parecen inactivos para ahorrar energía y a veces el ratón o el teclado tardan en responder o se desconectan. Esto lo evita. Gasta un poco más de energía.' 'Seguro' @('gaming','streamer','fortnite') {powercfg /setacvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0; powercfg /setactive SCHEME_CURRENT} {powercfg /setacvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 1; powercfg /setactive SCHEME_CURRENT}
T 'Rendimiento' 'Quitar avisos de Xbox Game Bar' 'Quita el aviso de Game Bar que aparece al abrir un juego y las sugerencias de su overlay. Menos ventanas encima de tu partida.' 'Seguro' @('gaming','streamer','fortnite') {Reg 'HKCU:\Software\Microsoft\GameBar' ShowStartupPanel 0; Reg 'HKCU:\Software\Microsoft\GameBar' UseNexusForGameBarEnabled 0} {Reg 'HKCU:\Software\Microsoft\GameBar' ShowStartupPanel 1; Reg 'HKCU:\Software\Microsoft\GameBar' UseNexusForGameBarEnabled 1}
T 'Rendimiento' 'Silenciar notificaciones de Windows' 'Desactiva las notificaciones emergentes de Windows y de las apps para que no te interrumpan ni causen microtirones mientras juegas. Puedes volver a activarlas con Deshacer.' 'Seguro' @('gaming','streamer','fortnite') {Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\PushNotifications' ToastEnabled 0} {Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\PushNotifications' ToastEnabled 1}
T 'Rendimiento' 'Detener SysMain (Superfetch)' 'Detiene el servicio que precarga programas en RAM. En un SSD libera memoria y evita lecturas de fondo. En un disco duro mecánico puede empeorar los tiempos de carga: no lo uses ahí.' 'Revisa antes' @('gaming') {Svc 'SysMain' 'Disabled'} {Svc 'SysMain' 'Automatic'; Start-Service SysMain -ErrorAction SilentlyContinue}
T 'Privacidad' 'Reducir telemetría' 'Envía solo datos mínimos a Microsoft.' 'Seguro' @('ahorro') {Reg 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection' AllowTelemetry 0} {Remove-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection' AllowTelemetry -ErrorAction SilentlyContinue}
T 'Privacidad' 'Detener servicio de telemetría (DiagTrack)' 'Un proceso menos en segundo plano.' 'Seguro' @('ahorro','gaming','streamer','fortnite') {Svc 'DiagTrack' 'Disabled'} {Svc 'DiagTrack' 'Automatic'; Start-Service DiagTrack -ErrorAction SilentlyContinue}
T 'Privacidad' 'Desactivar ID de publicidad' 'Las apps no lo usan para anuncios.' 'Seguro' @('ahorro') {Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo' Enabled 0} {Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo' Enabled 1}
T 'Privacidad' 'Quitar sugerencias y anuncios de Windows' 'Menos avisos y apps sugeridas.' 'Seguro' @('ahorro') {Reg $cdm 'SubscribedContent-338389Enabled' 0; Reg $cdm SoftLandingEnabled 0} {Reg $cdm 'SubscribedContent-338389Enabled' 1; Reg $cdm SoftLandingEnabled 1}
T 'Privacidad' 'Quitar Bing de la búsqueda' 'Al escribir en el menú Inicio, Windows deja de enviar lo que buscas a Bing y muestra solo resultados de tu PC. Es más rápido, más privado y evita un proceso extra.' 'Seguro' @('ahorro') {Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Search' BingSearchEnabled 0} {Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Search' BingSearchEnabled 1}
T 'Privacidad' 'Desactivar Copilot' 'Oculta Copilot y libera memoria.' 'Seguro' @('ahorro','gaming') {Reg 'HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot' TurnOffWindowsCopilot 1} {Reg 'HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot' TurnOffWindowsCopilot 0}
T 'Privacidad' 'No compartir actualizaciones con otros PC' 'Por defecto Windows puede usar tu internet para enviar actualizaciones a otros PC. Esto lo apaga: solo descarga lo tuyo. Ahorra datos de subida y evita lag en juegos mientras Windows actualiza.' 'Seguro' @('ahorro','gaming','streamer','fortnite') {Reg 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\DeliveryOptimization\Config' DODownloadMode 0} {Reg 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\DeliveryOptimization\Config' DODownloadMode 1}

T 'Servicios' 'Vaciar cola de impresión y apagar el Spooler' 'Borra los trabajos de impresión atascados y apaga el servicio de impresión, que ocupa memoria y a veces se cuelga. Importante: mientras esté apagado no podrás imprimir. Para volver a imprimir usa Deshacer.' 'Revisa antes' @('zerodelay') {Stop-Service Spooler -Force -ErrorAction SilentlyContinue; Remove-Item "$env:WINDIR\System32\spool\PRINTERS\*" -Force -ErrorAction SilentlyContinue; Svc 'Spooler' 'Disabled'} {Svc 'Spooler' 'Automatic'; Start-Service Spooler -ErrorAction SilentlyContinue}
T 'Servicios' 'Apagar servicios que casi nadie usa' 'Apaga servicios que corren en segundo plano y casi no se usan: Fax, mapas sin conexión, modo demostración de tienda, ubicación, informe de errores de Windows y control parental. Menos procesos y menos memoria. Si usas la ubicación (por ejemplo en el clima) puede dejar de funcionar.' 'Revisa antes' @('zerodelay') {foreach ($s in 'Fax','MapsBroker','RetailDemo','lfsvc','WerSvc','WpcMonSvc') { Svc $s 'Disabled' }} {foreach ($s in 'Fax','RetailDemo','lfsvc','WerSvc','WpcMonSvc') { Svc $s 'Manual' }; Svc 'MapsBroker' 'Automatic'}
T 'Servicios' 'Detener la indexación de búsqueda' 'Windows deja de indexar tus archivos en segundo plano, así que no gasta disco ni CPU mientras juegas. Las búsquedas de archivos serán más lentas. En un SSD el efecto es menor.' 'Revisa antes' @('zerodelay') {Svc 'WSearch' 'Disabled'} {Svc 'WSearch' 'Automatic'; Start-Service WSearch -ErrorAction SilentlyContinue}
T 'Latencia' 'Pantalla completa sin capa de Windows' 'Desactiva las optimizaciones de pantalla completa: el juego controla la pantalla directamente, sin la capa intermedia de Windows. Puede bajar el retraso de entrada (input lag) en juegos competitivos. Si un juego se ve raro o parpadea, usa Deshacer.' 'Seguro' @('zerodelay','fortnite') {Reg 'HKCU:\System\GameConfigStore' GameDVR_FSEBehaviorMode 2; Reg 'HKCU:\System\GameConfigStore' GameDVR_HonorUserFSEBehaviorMode 1; Reg 'HKCU:\System\GameConfigStore' GameDVR_FSEBehavior 2; Reg 'HKCU:\System\GameConfigStore' GameDVR_DXGIHonorFSEWindowsCompatible 1} {Reg 'HKCU:\System\GameConfigStore' GameDVR_FSEBehaviorMode 0; Reg 'HKCU:\System\GameConfigStore' GameDVR_HonorUserFSEBehaviorMode 0; Reg 'HKCU:\System\GameConfigStore' GameDVR_FSEBehavior 0; Reg 'HKCU:\System\GameConfigStore' GameDVR_DXGIHonorFSEWindowsCompatible 0}
T 'Latencia' 'Tarjeta de red siempre activa' 'Evita que Windows reduzca o apague tu tarjeta de red para ahorrar energía, lo que puede causar picos de ping. Gasta un poco más de energía: en una notebook con batería dura menos.' 'Seguro' @('zerodelay','streamer','fortnite') {Get-NetAdapter -Physical | ForEach-Object { Disable-NetAdapterPowerManagement -Name $_.Name -NoRestart -ErrorAction SilentlyContinue }} {Get-NetAdapter -Physical | ForEach-Object { Enable-NetAdapterPowerManagement -Name $_.Name -NoRestart -ErrorAction SilentlyContinue }}
T 'Latencia' 'Apagado completo (sin inicio rápido)' 'Cuando eliges Apagar, Windows se apaga de verdad en vez de guardar un estado. Reduce fallos de drivers que causan tirones o desconexiones. El encendido tarda unos segundos más.' 'Seguro' @('zerodelay') {Reg 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power' HiberbootEnabled 0} {Reg 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power' HiberbootEnabled 1}
T 'Fortnite' 'Prioridad alta de CPU para Fortnite' 'Le dice a Windows que el proceso de Fortnite tiene prioridad alta de CPU cada vez que se abre. Ayuda a mantener los FPS cuando hay otros programas abiertos. Solo afecta a Fortnite y no modifica archivos del juego. Fortnite usa un sistema anti-trampas: si prefieres evitar cualquier riesgo, no lo actives.' 'Revisa antes' @() {Reg 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\FortniteClient-Win64-Shipping.exe\PerfOptions' CpuPriorityClass 3} {Remove-Item 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\FortniteClient-Win64-Shipping.exe\PerfOptions' -Recurse -Force -ErrorAction SilentlyContinue}
T 'Rendimiento' 'Priorizar el programa en primer plano' 'Ajusta cómo Windows reparte el tiempo del procesador: da turnos más cortos y frecuentes al juego que tienes abierto. Mejora la respuesta cuando hay otros programas abiertos. No sube el consumo por sí solo.' 'Seguro' @('fortnite') {Reg 'HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl' Win32PrioritySeparation 38} {Reg 'HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl' Win32PrioritySeparation 2}
T 'Rendimiento' 'Desactivar MPO (menos tirones de imagen)' 'Apaga Multiplane Overlay, una función de dibujo de Windows que en algunas tarjetas NVIDIA y AMD causa tirones o parpadeos. Si tu juego ya va fluido, quizás no notes nada. Si algo se ve raro, usa Deshacer. Requiere reiniciar.' 'Revisa antes' @() {Reg 'HKLM:\SOFTWARE\Microsoft\Windows\Dwm' OverlayTestMode 5} {Remove-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\Dwm' OverlayTestMode -ErrorAction SilentlyContinue}
T 'Rendimiento' 'Teclado con respuesta más rápida' 'Reduce el tiempo que Windows espera antes de repetir una tecla y acelera la repetición. Solo cambia el teclado de tu usuario.' 'Seguro' @('fortnite') {Reg 'HKCU:\Control Panel\Keyboard' KeyboardDelay '0' 'String'; Reg 'HKCU:\Control Panel\Keyboard' KeyboardSpeed '31' 'String'} {Reg 'HKCU:\Control Panel\Keyboard' KeyboardDelay '1' 'String'; Reg 'HKCU:\Control Panel\Keyboard' KeyboardSpeed '31' 'String'}
T 'Rendimiento' 'Desactivar Widgets de Windows' 'Cierra el panel de Widgets (noticias y clima) de Windows 11, que corre en segundo plano y ocupa memoria. En Windows 10 el efecto es menor.' 'Seguro' @('fortnite') {Reg 'HKLM:\SOFTWARE\Policies\Microsoft\Dsh' AllowNewsAndInterests 0} {Remove-ItemProperty 'HKLM:\SOFTWARE\Policies\Microsoft\Dsh' AllowNewsAndInterests -ErrorAction SilentlyContinue}
T 'Streamer' 'Nunca suspender con corriente' 'Evita que el PC se suspenda o apague la pantalla mientras está enchufado, para que un directo largo no se corte. Gasta más energía si lo dejas encendido sin usar. Si usas también el Plan Laptop, este lo contradice.' 'Seguro' @('streamer') {powercfg /change standby-timeout-ac 0; powercfg /change monitor-timeout-ac 0} {powercfg /change standby-timeout-ac 15; powercfg /change monitor-timeout-ac 5}
T 'Streamer' 'Evitar reinicios de Windows Update en horas de directo' 'Marca como horas activas de 12:00 a 06:00 para que Windows no se reinicie solo a mitad de un directo. Sigue actualizando, solo evita reiniciar en ese horario.' 'Seguro' @('streamer') {Reg 'HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings' ActiveHoursStart 12; Reg 'HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings' ActiveHoursEnd 6} {Reg 'HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings' ActiveHoursStart 8; Reg 'HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings' ActiveHoursEnd 17}
T 'Streamer' 'No bajar el volumen al recibir llamadas' 'Windows baja el volumen de los demás sonidos cuando detecta una llamada o chat de voz, por ejemplo Discord. Esto lo desactiva para que el juego y la música del directo mantengan su volumen.' 'Seguro' @('streamer') {Reg 'HKCU:\Software\Microsoft\Multimedia\Audio' UserDuckingPreference 3} {Reg 'HKCU:\Software\Microsoft\Multimedia\Audio' UserDuckingPreference 1}
T 'Rendimiento' 'Detener tareas de análisis de compatibilidad' 'Windows ejecuta tareas en segundo plano que analizan tus programas para enviar datos de compatibilidad, y a veces usan CPU y disco en mal momento. Esto las desactiva. Puedes volver a activarlas con Deshacer.' 'Seguro' @('fortnite','streamer') {foreach ($n in 'Microsoft Compatibility Appraiser','ProgramDataUpdater') { Disable-ScheduledTask -TaskPath '\Microsoft\Windows\Application Experience\' -TaskName $n -ErrorAction SilentlyContinue | Out-Null }} {foreach ($n in 'Microsoft Compatibility Appraiser','ProgramDataUpdater') { Enable-ScheduledTask -TaskPath '\Microsoft\Windows\Application Experience\' -TaskName $n -ErrorAction SilentlyContinue | Out-Null }}
T 'Privacidad' 'Detener tareas de recopilación de datos de uso' 'Desactiva tareas programadas del Programa de mejora de la experiencia del usuario de Windows, que recogen datos de uso y se ejecutan en segundo plano. Menos actividad que no necesitas.' 'Seguro' @('fortnite','streamer') {foreach ($n in 'Consolidator','UsbCeip','KernelCeipTask') { Disable-ScheduledTask -TaskPath '\Microsoft\Windows\Customer Experience Improvement Program\' -TaskName $n -ErrorAction SilentlyContinue | Out-Null }} {foreach ($n in 'Consolidator','UsbCeip','KernelCeipTask') { Enable-ScheduledTask -TaskPath '\Microsoft\Windows\Customer Experience Improvement Program\' -TaskName $n -ErrorAction SilentlyContinue | Out-Null }}
T 'Privacidad' 'Quitar destacados de búsqueda' 'Quita los destacados y las imágenes del cuadro de búsqueda de Windows, que cargan contenido de internet en segundo plano. La búsqueda sigue funcionando igual.' 'Seguro' @('fortnite','streamer') {Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\SearchSettings' IsDynamicSearchBoxEnabled 0} {Reg 'HKCU:\Software\Microsoft\Windows\CurrentVersion\SearchSettings' IsDynamicSearchBoxEnabled 1}
T 'Visual' 'Menús sin retraso' 'Los menús de Windows aparecen al instante en lugar de esperar una fracción de segundo. Solo cambia la rapidez de la interfaz.' 'Seguro' @('fortnite') {Reg 'HKCU:\Control Panel\Desktop' MenuShowDelay '0' 'String'} {Reg 'HKCU:\Control Panel\Desktop' MenuShowDelay '400' 'String'}
T 'Visual' 'Sin animaciones en la barra de tareas' 'Quita las animaciones de la barra de tareas al abrir y cerrar programas. Menos efectos para dibujar.' 'Seguro' @('fortnite') {Reg $adv TaskbarAnimations 0} {Reg $adv TaskbarAnimations 1}
T 'Visual' 'Quitar transparencias' 'Menos carga de GPU y memoria.' 'Seguro' @('ahorro','gaming','fortnite') {Reg $pers EnableTransparency 0} {Reg $pers EnableTransparency 1}
T 'Visual' 'Desactivar animaciones de ventanas' 'Las ventanas se abren al instante.' 'Seguro' @('ahorro','gaming','fortnite') {Reg 'HKCU:\Control Panel\Desktop\WindowMetrics' MinAnimate '0' 'String'} {Reg 'HKCU:\Control Panel\Desktop\WindowMetrics' MinAnimate '1' 'String'}
T 'Visual' 'Mostrar extensiones de archivo' 'Muestra el final del nombre de cada archivo (.exe, .pdf, .jpg). Sirve para detectar archivos falsos, como una foto que en realidad es un .exe. No cambia el rendimiento.' 'Seguro' @() {Reg $adv HideFileExt 0} {Reg $adv HideFileExt 1}

T 'Limpieza' 'Vaciar papelera' 'Borra definitivamente lo que hay en la papelera.' 'Revisa antes' @() {Clear-RecycleBin -Force -ErrorAction SilentlyContinue} $null
T 'Limpieza' 'Borrar archivos temporales' 'Vacía tu carpeta temporal. No se puede deshacer.' 'Revisa antes' @('ahorro') {Remove-Item "$env:TEMP\*" -Recurse -Force -ErrorAction SilentlyContinue; Remove-Item "$env:WINDIR\Temp\*" -Recurse -Force -ErrorAction SilentlyContinue} $null
T 'Limpieza' 'Desactivar hibernación' 'Libera varios GB. Pierdes el inicio rápido.' 'Revisa antes' @() {powercfg /hibernate off} {powercfg /hibernate on}

[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
 Title="Minimo" Width="1000" Height="700" MinWidth="860" MinHeight="580" WindowStartupLocation="CenterScreen"
 Background="#000000" Foreground="#E6EFF3" FontFamily="Segoe UI Variable Text, Segoe UI" FontSize="13" UseLayoutRounding="True">
 <Window.Resources>
  <DrawingImage x:Key="Logo"><DrawingImage.Drawing><DrawingGroup>
   <GeometryDrawing Brush="Transparent"><GeometryDrawing.Geometry><RectangleGeometry Rect="0,0,100,100"/></GeometryDrawing.Geometry></GeometryDrawing>
   <GeometryDrawing><GeometryDrawing.Pen><Pen Brush="#0A90FF" Thickness="4" StartLineCap="Round" EndLineCap="Round" LineJoin="Round"/></GeometryDrawing.Pen><GeometryDrawing.Geometry><GeometryGroup>
    <RectangleGeometry Rect="22,22,56,56" RadiusX="12" RadiusY="12"/>
    <PathGeometry Figures="M 36 8V 22M 50 8V 22M 64 8V 22M 36 78V 92M 50 78V 92M 64 78V 92M 8 36H 22M 8 50H 22M 8 64H 22M 78 36H 92M 78 50H 92M 78 64H 92"/>
    <PathGeometry Figures="M 37,62 A 18,18 0 1,1 63,62"/>
   </GeometryGroup></GeometryDrawing.Geometry></GeometryDrawing>
   <GeometryDrawing><GeometryDrawing.Pen><Pen Brush="#0A90FF" Thickness="4" StartLineCap="Round" EndLineCap="Round"/></GeometryDrawing.Pen><GeometryDrawing.Geometry><PathGeometry Figures="M 50,52 L 59,41"/></GeometryDrawing.Geometry></GeometryDrawing>
   <GeometryDrawing Brush="#0A90FF"><GeometryDrawing.Geometry><EllipseGeometry Center="50,52" RadiusX="4" RadiusY="4"/></GeometryDrawing.Geometry></GeometryDrawing>
  </DrawingGroup></DrawingImage.Drawing></DrawingImage>
  <Style x:Key="Switch" TargetType="CheckBox">
   <Setter Property="Cursor" Value="Hand"/>
   <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="CheckBox">
    <Border x:Name="Track" Width="44" Height="24" CornerRadius="12" Background="#2C2C31">
     <Ellipse x:Name="Thumb" Width="18" Height="18" Fill="White" HorizontalAlignment="Left" Margin="3,0,0,0"/>
    </Border>
    <ControlTemplate.Triggers><Trigger Property="IsChecked" Value="True">
     <Setter TargetName="Track" Property="Background" Value="#0A90FF"/>
     <Setter TargetName="Thumb" Property="HorizontalAlignment" Value="Right"/>
     <Setter TargetName="Thumb" Property="Margin" Value="0,0,3,0"/>
    </Trigger></ControlTemplate.Triggers>
   </ControlTemplate></Setter.Value></Setter>
  </Style>
  <Style x:Key="Nav" TargetType="RadioButton">
   <Setter Property="Foreground" Value="#9FB2BD"/><Setter Property="Cursor" Value="Hand"/>
   <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="RadioButton">
    <Border x:Name="Bd" CornerRadius="6" Padding="14,10" Margin="0,2" Background="Transparent">
     <ContentPresenter TextElement.Foreground="{TemplateBinding Foreground}"/>
    </Border>
    <ControlTemplate.Triggers>
     <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Bd" Property="Background" Value="#151518"/></Trigger>
     <Trigger Property="IsChecked" Value="True"><Setter TargetName="Bd" Property="Background" Value="#0F2A47"/><Setter Property="Foreground" Value="White"/></Trigger>
    </ControlTemplate.Triggers>
   </ControlTemplate></Setter.Value></Setter>
  </Style>
  <Style x:Key="Btn" TargetType="Button">
   <Setter Property="Foreground" Value="#E6EFF3"/><Setter Property="Background" Value="#1B1B20"/><Setter Property="Cursor" Value="Hand"/>
   <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button">
    <Border x:Name="Bd" Background="{TemplateBinding Background}" CornerRadius="6" Padding="16,8">
     <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center" TextElement.Foreground="{TemplateBinding Foreground}"/>
    </Border>
    <ControlTemplate.Triggers>
     <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Bd" Property="Opacity" Value="0.85"/></Trigger>
     <Trigger Property="IsEnabled" Value="False"><Setter TargetName="Bd" Property="Opacity" Value="0.4"/></Trigger>
    </ControlTemplate.Triggers>
   </ControlTemplate></Setter.Value></Setter>
  </Style>
 </Window.Resources>
 <Grid>
  <Grid.ColumnDefinitions><ColumnDefinition Width="230"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
  <Border Background="#050505" Padding="16,22">
   <DockPanel>
    <StackPanel DockPanel.Dock="Top" Orientation="Horizontal" Margin="6,0,0,22">
     <Image Source="{StaticResource Logo}" Width="40" Height="40" Margin="0,0,10,0"/>
     <StackPanel VerticalAlignment="Center"><TextBlock Text="Minimo" FontSize="26" FontWeight="Light" FontFamily="Jost, Segoe UI Light"/>
     <TextBlock Text="O P T I M I Z E R" Foreground="#8B93A1" FontSize="10" Margin="1,2,0,0"/></StackPanel>
    </StackPanel>
    <StackPanel DockPanel.Dock="Bottom">
     <TextBlock x:Name="Counter" Text="0 seleccionados" FontWeight="SemiBold" Margin="6,0,0,8"/>
     <StackPanel Orientation="Horizontal" Margin="6,0,0,0"><Ellipse Width="8" Height="8" Fill="#2ECC9A" Margin="0,0,8,0"/><TextBlock Text="Administrador" Foreground="#8B93A1" FontSize="12"/></StackPanel>
    </StackPanel>
    <StackPanel x:Name="NavPanel"/>
   </DockPanel>
  </Border>
  <Grid Grid.Column="1" Margin="28,22,28,18" ClipToBounds="True">
   <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
   <Image Source="{StaticResource Logo}" Grid.RowSpan="5" Width="460" Height="460" Opacity="0.2" HorizontalAlignment="Center" VerticalAlignment="Center" SnapsToDevicePixels="True" IsHitTestVisible="False"/>
   <StackPanel Grid.Row="0">
    <TextBlock x:Name="PageTitle" FontSize="24" FontWeight="SemiBold"/>
    <TextBlock x:Name="PageSub" Foreground="#9A9AA2" Margin="0,2,0,0"/>
   </StackPanel>
   <WrapPanel x:Name="Presets" Grid.Row="1" Margin="0,14,0,14"/>
   <ScrollViewer x:Name="Scroll" Grid.Row="2" VerticalScrollBarVisibility="Auto"/>
   <Border Grid.Row="3" Background="#050505" CornerRadius="8" Padding="12" Margin="0,12,0,12">
    <StackPanel>
     <ProgressBar x:Name="Prog" Height="4" Foreground="#0A90FF" Background="#1B1B20" BorderThickness="0" Margin="0,0,0,8"/>
     <TextBox x:Name="LogBox" Height="78" IsReadOnly="True" Background="Transparent" BorderThickness="0" Foreground="#9FB2BD" FontFamily="Consolas" FontSize="12" TextWrapping="Wrap" VerticalScrollBarVisibility="Auto"/>
    </StackPanel>
   </Border>
   <StackPanel Grid.Row="4" Orientation="Horizontal" HorizontalAlignment="Right">
    <Button x:Name="BtnUndo" Style="{StaticResource Btn}" Content="Deshacer" Margin="0,0,10,0"/>
    <Button x:Name="BtnApply" Style="{StaticResource Btn}" Content="Aplicar seleccionados" Background="#0A90FF" Foreground="#06121C" FontWeight="SemiBold"/>
   </StackPanel>
  </Grid>
 </Grid>
</Window>
'@
$ok = [Windows.MessageBox]::Show("Antes de usar Minimo, lee esto:`r`n`r`n - Es gratis y no tiene plan de pago.`r`n - Cada tweak explica qué hace. Léelo antes de aplicarlo.`r`n - Si aplicas algo sin leer y te sale mal, es tu responsabilidad y no la de los creadores.`r`n - Se crea un punto de restauración y todo se puede deshacer.`r`n`r`n¿Continuar?", 'Minimo: lee antes de aplicar', 'YesNo', 'Warning')
if ($ok -ne 'Yes') { return }
$win = [Windows.Markup.XamlReader]::Load((New-Object Xml.XmlNodeReader $xaml))
foreach ($n in 'NavPanel','PageTitle','PageSub','Presets','Scroll','Prog','LogBox','Counter','BtnUndo','BtnApply') { Set-Variable -Name "ui$n" -Value $win.FindName($n) }
$Brush = New-Object Windows.Media.BrushConverter
function B($c) { $Brush.ConvertFromString($c) }
$desc = @{ 'Energía'='Menos vatios cuando no usas el equipo.'; 'Rendimiento'='Más fluidez y menos procesos en segundo plano.'; 'Privacidad'='Menos telemetría, anuncios y servicios que no necesitas.'; 'Visual'='Una interfaz más ligera para la GPU.'; 'Limpieza'='Recupera espacio en disco. Revisa antes de aplicar.'; 'Servicios'='Apaga servicios que no necesitas para jugar. Cada uno explica sus efectos.'; 'Streamer'='Directos estables: sin suspensión, sin reinicios y sin avisos en pantalla.'; 'Fortnite'='Ajustes hechos para Fortnite.'; 'Latencia'='Ajustes para reducir el retraso entre tu movimiento y lo que ves en pantalla.' }
$boxes = New-Object Collections.Generic.List[object]; $pages = @{}

function Update-Count { $uiCounter.Text = "$(@($boxes | Where-Object IsChecked).Count) seleccionados" }
function Log($m) { $uiLogBox.AppendText("$m`r`n"); $uiLogBox.ScrollToEnd() }
function Flush { $win.Dispatcher.Invoke([Action]{}, [Windows.Threading.DispatcherPriority]::Background) }
function Pick($f) { foreach ($b in $boxes) { $b.IsChecked = [bool](& $f $b.Tag) } }
function NewBtn($txt) { $b = New-Object Windows.Controls.Button; $b.Content = $txt; $b.Style = $win.FindResource('Btn'); $b.Margin = '0,0,8,6'; $uiPresets.Children.Add($b) | Out-Null; $b }

foreach ($g in ($L | ForEach-Object G | Select-Object -Unique)) {
    $sp = New-Object Windows.Controls.StackPanel; $sp.Margin = '0,0,12,0'
    foreach ($t in ($L | Where-Object G -eq $g)) {
        $card = New-Object Windows.Controls.Border; $card.Background = B '#B00D0D10'; $card.CornerRadius = '8'; $card.Padding = '16,12'; $card.Margin = '0,0,0,8'
        $row = New-Object Windows.Controls.Grid
        $c1 = New-Object Windows.Controls.ColumnDefinition; $c1.Width = '*'; $c2 = New-Object Windows.Controls.ColumnDefinition; $c2.Width = 'Auto'
        $row.ColumnDefinitions.Add($c1); $row.ColumnDefinitions.Add($c2)
        $left = New-Object Windows.Controls.StackPanel
        $nm = New-Object Windows.Controls.StackPanel; $nm.Orientation = 'Horizontal'
        $tn = New-Object Windows.Controls.TextBlock; $tn.Text = $t.N; $tn.FontSize = 14; $tn.FontWeight = 'SemiBold'; $tn.VerticalAlignment = 'Center'
        $bd = New-Object Windows.Controls.Border; $bd.CornerRadius = '10'; $bd.Padding = '8,1'; $bd.Margin = '10,0,0,0'; $bd.VerticalAlignment = 'Center'
        $bt = New-Object Windows.Controls.TextBlock; $bt.FontSize = 11; $bt.Text = $t.R
        if ($t.R -eq 'Seguro') { $bd.Background = B '#123D33'; $bt.Foreground = B '#2ECC9A' } else { $bd.Background = B '#47340F'; $bt.Foreground = B '#F5A524' }
        $bd.Child = $bt; $nm.Children.Add($tn) | Out-Null; $nm.Children.Add($bd) | Out-Null
        $ds = New-Object Windows.Controls.TextBlock; $ds.Text = $t.D; $ds.Foreground = B '#9A9AA2'; $ds.TextWrapping = 'Wrap'; $ds.Margin = '0,3,0,0'
        $left.Children.Add($nm) | Out-Null; $left.Children.Add($ds) | Out-Null
        $cb = New-Object Windows.Controls.CheckBox; $cb.Style = $win.FindResource('Switch'); $cb.VerticalAlignment = 'Center'; $cb.Margin = '16,0,0,0'; $cb.Tag = $t
        $cb.Add_Checked({ Update-Count }); $cb.Add_Unchecked({ Update-Count })
        [Windows.Controls.Grid]::SetColumn($cb, 1)
        $row.Children.Add($left) | Out-Null; $row.Children.Add($cb) | Out-Null; $card.Child = $row
        $sp.Children.Add($card) | Out-Null; $boxes.Add($cb)
    }
    $pages[$g] = $sp
    $rb = New-Object Windows.Controls.RadioButton; $rb.Content = $g; $rb.Tag = $g; $rb.GroupName = 'nav'; $rb.Style = $win.FindResource('Nav')
    $rb.Add_Checked({ param($s, $e) $uiScroll.Content = $pages[$s.Tag]; $uiPageTitle.Text = $s.Tag; $uiPageSub.Text = $desc[$s.Tag] })
    $uiNavPanel.Children.Add($rb) | Out-Null
}
$gs = New-Object Windows.Controls.StackPanel; $gs.Margin = '0,0,12,0'
$note = New-Object Windows.Controls.TextBlock; $note.TextWrapping = 'Wrap'; $note.Foreground = B '#F5A524'; $note.Margin = '0,0,0,6'
$note.Text = 'Lee antes de aplicar. Si no lees y algo sale mal, es tu responsabilidad y no del creador. Todo se puede deshacer, excepto borrar temporales y vaciar la papelera.'
$gs.Children.Add($note) | Out-Null
foreach ($g in ($L | ForEach-Object G | Select-Object -Unique)) {
    $h = New-Object Windows.Controls.TextBlock; $h.Text = $g; $h.FontSize = 18; $h.FontWeight = 'SemiBold'; $h.Margin = '0,16,0,6'; $gs.Children.Add($h) | Out-Null
    foreach ($t in ($L | Where-Object G -eq $g)) {
        $tb = New-Object Windows.Controls.TextBlock; $tb.TextWrapping = 'Wrap'; $tb.Margin = '0,0,0,12'
        $r1 = New-Object Windows.Documents.Run; $r1.Text = $t.N + '   [' + $t.R + ']'; $r1.FontWeight = 'SemiBold'
        if ($t.R -ne 'Seguro') { $r1.Foreground = B '#F5A524' }
        $r2 = New-Object Windows.Documents.Run; $r2.Text = $t.D; $r2.Foreground = B '#9A9AA2'
        $tb.Inlines.Add($r1); $tb.Inlines.Add((New-Object Windows.Documents.LineBreak)); $tb.Inlines.Add($r2)
        $gs.Children.Add($tb) | Out-Null
    }
}
$pages['Guía de tweaks'] = $gs; $desc['Guía de tweaks'] = 'Todos los tweaks explicados: qué hace cada uno y qué riesgo tiene.'
$rb = New-Object Windows.Controls.RadioButton; $rb.Content = 'Guía de tweaks'; $rb.Tag = 'Guía de tweaks'; $rb.GroupName = 'nav'; $rb.Style = $win.FindResource('Nav'); $rb.Margin = '0,14,0,0'
$rb.Add_Checked({ param($s, $e) $uiScroll.Content = $pages[$s.Tag]; $uiPageTitle.Text = $s.Tag; $uiPageSub.Text = $desc[$s.Tag] })
$uiNavPanel.Children.Add($rb) | Out-Null
$gd = New-Object Windows.Controls.StackPanel; $gd.Margin = '0,0,12,0'
function GT($txt, $size, $weight, $color, $margin) {
    $t = New-Object Windows.Controls.TextBlock; $t.Text = $txt; $t.TextWrapping = 'Wrap'; $t.FontSize = $size; $t.Foreground = B $color; $t.Margin = $margin
    if ($weight) { $t.FontWeight = $weight }
    $gd.Children.Add($t) | Out-Null
}
function Opts($group, $items) {
    $arr = @()
    foreach ($o in $items) { $r = New-Object Windows.Controls.RadioButton; $r.Content = $o; $r.GroupName = $group; $r.Foreground = B '#E6EFF3'; $r.Margin = '10,4,0,4'; $gd.Children.Add($r) | Out-Null; $arr += $r }
    $arr[0].IsChecked = $true
    return ,$arr
}
GT 'Responde dos preguntas y te recomiendo un plan. No necesitas saber nada de Windows.' 14 $null '#E6EFF3' '0,0,0,6'
GT '1. ¿Qué equipo usas?' 16 'SemiBold' '#E6EFF3' '0,14,0,4'
$q1 = Opts 'q1' @('Notebook (laptop)', 'PC de escritorio', 'No sé')
GT '2. ¿Para qué lo usas más?' 16 'SemiBold' '#E6EFF3' '0,14,0,4'
$q2 = Opts 'q2' @('Uso general (navegar, estudiar, trabajar)', 'Jugar Fortnite', 'Jugar otros juegos', 'Transmitir (streaming)')
$gb = New-Object Windows.Controls.Button; $gb.Style = $win.FindResource('Btn'); $gb.Content = 'Ver mi recomendación'; $gb.Background = B '#0A90FF'; $gb.Foreground = B '#04101C'; $gb.FontWeight = 'SemiBold'; $gb.HorizontalAlignment = 'Left'; $gb.Margin = '0,18,0,0'
$gd.Children.Add($gb) | Out-Null
$res = New-Object Windows.Controls.Border; $res.Background = B '#151518'; $res.CornerRadius = '10'; $res.Padding = '16'; $res.Margin = '0,16,0,0'; $res.Visibility = 'Collapsed'
$rs = New-Object Windows.Controls.StackPanel; $res.Child = $rs
$resTitle = New-Object Windows.Controls.TextBlock; $resTitle.FontSize = 18; $resTitle.FontWeight = 'SemiBold'; $resTitle.TextWrapping = 'Wrap'
$resText = New-Object Windows.Controls.TextBlock; $resText.TextWrapping = 'Wrap'; $resText.Margin = '0,6,0,10'; $resText.Foreground = B '#9A9AA2'
$pick = New-Object Windows.Controls.Button; $pick.Style = $win.FindResource('Btn'); $pick.Content = 'Elegir este plan'; $pick.Background = B '#0A90FF'; $pick.Foreground = B '#04101C'; $pick.FontWeight = 'SemiBold'; $pick.HorizontalAlignment = 'Left'
$resNext = New-Object Windows.Controls.TextBlock; $resNext.TextWrapping = 'Wrap'; $resNext.Margin = '0,12,0,0'; $resNext.Foreground = B '#F5A524'
$resNext.Text = 'Después: 1) Revisa la lista en las pestañas de la izquierda o en la Guía de tweaks. 2) Pulsa Aplicar seleccionados. 3) Reinicia el PC. Si algo no te gusta, usa Deshacer.'
foreach ($c in $resTitle, $resText, $pick, $resNext) { $rs.Children.Add($c) | Out-Null }
$gd.Children.Add($res) | Out-Null
$gb.Add_Click({
    $dev = [string]($q1 | Where-Object IsChecked).Content; $use = [string]($q2 | Where-Object IsChecked).Content
    if ($use -like 'Transmitir*') { $name = 'Plan Streamer'; $why = 'Mantiene el PC estable durante un directo: sin suspensión, sin reinicios de Windows Update y sin avisos en pantalla.' }
    elseif ($use -like 'Jugar*') { $name = 'Fortnite Competitivo'; $why = 'Reduce el retraso y los procesos de fondo. Sirve para Fortnite y para la mayoría de los juegos.'; if ($dev -like 'Notebook*') { $why += ' En notebook, juega con el cargador conectado.' } }
    elseif ($dev -like 'Notebook*') { $name = 'Plan Laptop'; $why = 'Ahorra batería y energía y deja Windows más liviano.' }
    else { $name = 'Plan Estándar'; $why = 'Deja Windows más liviano y privado, sin cambios arriesgados.' }
    $btn = $planBtns | Where-Object { $_.Tag.Name -eq $name } | Select-Object -First 1
    $n = @($L | Where-Object { & $btn.Tag.Filter $_ }).Count
    $resTitle.Text = "Te recomiendo: $name ($n tweaks)"
    $resText.Text = "$why`r`nTodos los tweaks del plan son de riesgo bajo."
    $pick.Tag = $name; $res.Visibility = 'Visible'
})
$pick.Add_Click({ param($s, $e)
    $btn = $planBtns | Where-Object { $_.Tag.Name -eq $s.Tag } | Select-Object -First 1
    if ($btn) { Select-Plan $btn }
})
$pages['Modo guiado'] = $gd; $desc['Modo guiado'] = 'Para quien no sabe qué elegir: responde y te recomiendo un plan.'
$rbg = New-Object Windows.Controls.RadioButton; $rbg.Content = 'Modo guiado'; $rbg.Tag = 'Modo guiado'; $rbg.GroupName = 'nav'; $rbg.Style = $win.FindResource('Nav'); $rbg.Margin = '0,0,0,14'
$rbg.Add_Checked({ param($s, $e) $uiScroll.Content = $pages[$s.Tag]; $uiPageTitle.Text = $s.Tag; $uiPageSub.Text = $desc[$s.Tag] })
$uiNavPanel.Children.Insert(0, $rbg)
$uiNavPanel.Children[0].IsChecked = $true

$planBtns = New-Object Collections.Generic.List[object]
function Select-Plan($b) {
    $f = $b.Tag.Filter
    $items = @($L | Where-Object { & $f $_ })
    if ($b.Tag.Gaming) {
        $warn = @($items | Where-Object { $_.R -ne 'Seguro' }); $safe = @($items | Where-Object { $_.R -eq 'Seguro' })
        $msg = "$($b.Tag.Name.ToUpper()): incluye $($items.Count) tweaks`r`n$($b.Tag.Sub)`r`nLee cada punto antes de aplicar.`r`n`r`nIMPORTANTE: lee todo antes de aplicar. Si no lees y algo sale mal, es tu responsabilidad y no del creador.`r`n`r`n"
        if ($warn) { $msg += "AVISOS (revisa antes de aplicar):`r`n" + (($warn | ForEach-Object { " - $($_.N): $($_.D)" }) -join "`r`n") + "`r`n`r`n" }
        $msg += "TWEAKS SEGUROS:`r`n" + (($safe | ForEach-Object { " - $($_.N): $($_.D)" }) -join "`r`n")
        $msg += "`r`n`r`nSe crea un punto de restauración antes de aplicar y todo se puede deshacer con el botón Deshacer.`r`n`r`n¿Seleccionar este plan?"
        if ([Windows.MessageBox]::Show($msg, $b.Tag.Name, 'YesNo', 'Warning') -ne 'Yes') { return }
    }
    foreach ($c in $boxes) { $c.IsChecked = ($items -contains $c.Tag) }
    foreach ($x in $planBtns) { $x.Background = B '#1B1B20' }
    $b.Background = B '#0F2A47'
    Log "$($b.Tag.Name): $($items.Count) tweaks seleccionados. Revisa y pulsa Aplicar."
}
function NewPlan($name, $sub, $filter, $gaming) {
    $b = New-Object Windows.Controls.Button; $b.Style = $win.FindResource('Btn'); $b.Margin = '0,0,10,6'; $b.Width = 176
    $sp = New-Object Windows.Controls.StackPanel
    $t1 = New-Object Windows.Controls.TextBlock; $t1.Text = $name; $t1.FontWeight = 'SemiBold'; $t1.FontSize = 15; $t1.TextAlignment = 'Center'
    $t2 = New-Object Windows.Controls.TextBlock; $t2.Text = $sub; $t2.FontSize = 11; $t2.Opacity = 0.7; $t2.TextWrapping = 'Wrap'; $t2.TextAlignment = 'Center'
    $sp.Children.Add($t1) | Out-Null; $sp.Children.Add($t2) | Out-Null; $b.Content = $sp
    $b.Tag = @{ Name = $name; Sub = $sub; Filter = $filter; Gaming = $gaming }
    $b.Add_Click({ param($s, $e) Select-Plan $s })
    $uiPresets.Children.Add($b) | Out-Null; $planBtns.Add($b)
}
NewPlan 'Plan Estándar' 'PC en general: más liviano y privado.' { param($t) $t.Tags -contains 'ahorro' -and $t.R -eq 'Seguro' -and ($t.G -ne 'Energía' -or $t.N -like 'Plan de energía*') } $false
NewPlan 'Plan Laptop' 'Ahorra batería y energía.' { param($t) $t.Tags -contains 'ahorro' -and $t.R -eq 'Seguro' } $false
NewPlan 'Plan Streamer' 'Directos estables, sin cortes ni avisos.' { param($t) $t.Tags -contains 'streamer' -and $t.R -eq 'Seguro' } $true
NewPlan 'Fortnite Competitivo' 'Ajustes pensados para Fortnite.' { param($t) $t.Tags -contains 'fortnite' -and $t.R -eq 'Seguro' } $true
(NewBtn 'Limpiar').Add_Click({ Pick { $false }; foreach ($x in $planBtns) { $x.Background = B '#1B1B20' } })

function Run($mode) {
    $sel = @($boxes | Where-Object IsChecked)
    if (-not $sel) { Log 'No hay nada elegido.'; return }
    $uiBtnApply.IsEnabled = $false; $uiBtnUndo.IsEnabled = $false; $uiProg.Maximum = $sel.Count; $uiProg.Value = 0
    if ($mode -eq 'Do') {
        Log 'Creando punto de restauración...'; Flush
        try { Enable-ComputerRestore -Drive "$env:SystemDrive\"; Reg 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SystemRestore' SystemRestorePointCreationFrequency 0; Checkpoint-Computer -Description 'Minimo' -RestorePointType MODIFY_SETTINGS -ErrorAction Stop 3>$null; Log 'Punto de restauración creado.' }
        catch {
            Log 'No se pudo crear el punto de restauración.'
            if ([Windows.MessageBox]::Show('No se pudo crear el punto de restauración. ¿Quieres aplicar los cambios igualmente?', 'Minimo', 'YesNo', 'Warning') -ne 'Yes') { $uiBtnApply.IsEnabled = $true; $uiBtnUndo.IsEnabled = $true; Log 'Cancelado. No se aplicó nada.'; return }
        }
    }
    $n = 0
    foreach ($c in $sel) {
        $blk = $c.Tag.$mode
        if (-not $blk) { Log "Omitido (sin reversa): $($c.Tag.N)" }
        else { try { & $blk *>$null; $n++; Log "OK  $($c.Tag.N)" } catch { Log "ERROR  $($c.Tag.N): $($_.Exception.Message)" } }
        $uiProg.Value++; Flush
    }
    Log "$n tweaks procesados. Reinicia para aplicar todo."
    $uiBtnApply.IsEnabled = $true; $uiBtnUndo.IsEnabled = $true
}
$uiBtnApply.Add_Click({ Run 'Do' })
$uiBtnUndo.Add_Click({ Run 'Undo' })
Log 'Listo. Elige tweaks con los interruptores y pulsa Aplicar.'
$win.ShowDialog() | Out-Null
