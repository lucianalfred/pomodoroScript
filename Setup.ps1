# Setup.ps1
# Installs PomodoroBlocker into %APPDATA%\PomodoroBlocker
# and creates a Scheduled Task using Register-ScheduledTask (reliable quoting).
# ASCII only.

$ErrorActionPreference = "Stop"

$sourceDir  = Split-Path -Parent $MyInvocation.MyCommand.Path
$installDir = Join-Path $env:APPDATA "PomodoroBlocker"

$srcMain = Join-Path $sourceDir "PomodoroBlocker.ps1"
$dstMain = Join-Path $installDir "PomodoroBlocker.ps1"

if (!(Test-Path $srcMain)) {
    throw "PomodoroBlocker.ps1 not found in: $sourceDir"
}

New-Item -ItemType Directory -Force -Path $installDir | Out-Null
Copy-Item -Force $srcMain $dstMain

$taskName = "PomodoroBlocker"

# Always use Windows PowerShell 5.1 executable (fixed path)
$psExe = Join-Path $env:WINDIR "System32\WindowsPowerShell\v1.0\powershell.exe"

# IMPORTANT: -STA for WinForms/NotifyIcon reliability
$psArgs = "-STA -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$dstMain`""

$action   = New-ScheduledTaskAction -Execute $psExe -Argument $psArgs -WorkingDirectory $installDir
$trigger  = New-ScheduledTaskTrigger -AtLogOn
$settings = New-ScheduledTaskSettingsSet -MultipleInstances IgnoreNew -ExecutionTimeLimit ([TimeSpan]::Zero)

# Remove old task if exists (do not fail if not)
try { Unregister-ScheduledTask -TaskName $taskName -Confirm:$false -ErrorAction SilentlyContinue } catch {}

Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Settings $settings -Force | Out-Null

Write-Host ""
Write-Host "INSTALLATION COMPLETE"
Write-Host "Installed in: $installDir"
Write-Host "Scheduled task created: $taskName"
Write-Host ""
Write-Host "To test now:"
Write-Host "Start-ScheduledTask -TaskName `"$taskName`""
