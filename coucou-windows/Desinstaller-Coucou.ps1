# Retire complètement Coucou : l'exclusion Defender, le programme, le raccourci, le démarrage et les données d'appairage.
# Clic droit → « Exécuter avec PowerShell » (il demandera les droits administrateur).
$ErrorActionPreference = 'Continue'
$Dossier = 'C:\Program Files\Coucou'
# Fenêtre à une taille qui tient sur un petit écran
try { $ui = $Host.UI.RawUI; $ui.WindowSize = New-Object Management.Automation.Host.Size ([Math]::Min(100, $ui.WindowSize.Width)), ([Math]::Min(24, $ui.WindowSize.Height)); $ui.BufferSize = New-Object Management.Automation.Host.Size $ui.WindowSize.Width, 300; Clear-Host } catch { }

$admin = (New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $admin) {
    Start-Process powershell -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$($MyInvocation.MyCommand.Path)`""
    return
}

# Fermer Coucou s'il tourne
Get-Process Coucou -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$Dossier\*" } | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Milliseconds 500

# 1. Rendre le dossier de nouveau analysé par Defender
if ((Get-MpPreference).ExclusionPath -contains $Dossier) { Remove-MpPreference -ExclusionPath $Dossier }
# 2. Programme et raccourci
Remove-Item -Recurse -Force $Dossier -ErrorAction SilentlyContinue
Remove-Item -Force "$env:ProgramData\Microsoft\Windows\Start Menu\Programs\Coucou.lnk" -ErrorAction SilentlyContinue
# 3. Démarrage avec Windows et données (appairages) du compte qui a installé Coucou
Remove-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' -Name 'Coucou' -ErrorAction SilentlyContinue
Remove-Item -Recurse -Force "$env:LOCALAPPDATA\Coucou" -ErrorAction SilentlyContinue

$reste = ((Get-MpPreference).ExclusionPath -contains $Dossier) -or (Test-Path $Dossier)
if ($reste) { Write-Host '  Il reste quelque chose : relance ce script.' -ForegroundColor Red }
else { Write-Host '  Coucou est entièrement retiré, et Defender analyse de nouveau ce dossier.' -ForegroundColor Green }
Write-Host ''; Read-Host 'Entrée pour fermer'
