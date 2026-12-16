# Installs keyword.local on Windows and starts it at boot.
# Run from an ADMINISTRATOR PowerShell:  .\install.ps1        (uninstall: .\install.ps1 -Uninstall)
param([switch]$Uninstall)
$ErrorActionPreference = "Stop"
$dir  = Join-Path $env:ProgramFiles "keyword-local"
$task = "keyword-local"

if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole("Administrator")) {
    throw "Run this from an Administrator PowerShell."
}

if ($Uninstall) {
    Stop-ScheduledTask -TaskName $task -ErrorAction SilentlyContinue
    Unregister-ScheduledTask -TaskName $task -Confirm:$false -ErrorAction SilentlyContinue
    $m = [Environment]::GetEnvironmentVariable("Path","Machine") -split ";" | Where-Object { $_ -ne $dir }
    [Environment]::SetEnvironmentVariable("Path", ($m -join ";"), "Machine")
    Remove-Item $dir -Recurse -Force -ErrorAction SilentlyContinue
    Write-Host "Removed. (Config kept in $env:ProgramData\keyword-local; hosts entries were cleaned on stop.)"
    return
}

$py = (Get-Command python.exe -ErrorAction SilentlyContinue).Source
if (-not $py) { $py = (Get-Command py.exe -ErrorAction SilentlyContinue).Source }
if (-not $py) { throw "Python 3.9+ not found. Install it from python.org (tick 'Add to PATH') and re-run." }
$exe = & $py -c "import sys; print(sys.executable)"
$pyw = Join-Path (Split-Path $exe) "pythonw.exe"

New-Item -ItemType Directory -Force $dir | Out-Null
Copy-Item (Join-Path $PSScriptRoot "keyword-local") (Join-Path $dir "keyword-local.py") -Force
Set-Content (Join-Path $dir "keyword-local.cmd") "@`"$exe`" `"%~dp0keyword-local.py`" %*" -Encoding ASCII

$machinePath = [Environment]::GetEnvironmentVariable("Path","Machine")
if (($machinePath -split ";") -notcontains $dir) {
    [Environment]::SetEnvironmentVariable("Path", "$machinePath;$dir", "Machine")
}

Stop-ScheduledTask -TaskName $task -ErrorAction SilentlyContinue
$action    = New-ScheduledTaskAction -Execute $pyw -Argument "`"$dir\keyword-local.py`" daemon"
$trigger   = New-ScheduledTaskTrigger -AtStartup
$principal = New-ScheduledTaskPrincipal -UserId "SYSTEM" -RunLevel Highest
$settings  = New-ScheduledTaskSettingsSet -ExecutionTimeLimit ([TimeSpan]::Zero) -RestartCount 99 -RestartInterval (New-TimeSpan -Minutes 1) -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries
Register-ScheduledTask -TaskName $task -Action $action -Trigger $trigger -Principal $principal -Settings $settings -Force | Out-Null
Start-ScheduledTask -TaskName $task
Write-Host "Done. Open a NEW terminal, then try: keyword-local add mc 203.0.113.10:25780 --listen 25565"
