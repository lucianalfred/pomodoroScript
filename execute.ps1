$taskName = "PomodoroBlocker"
$scriptPath = Join-Path $env:APPDATA "PomodoroBlocker\PomodoroBlocker.ps1"

# (1) Acao: iniciar PowerShell com janela oculta
$action = New-ScheduledTaskAction -Execute "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe" `
  -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$scriptPath`""

# (2) Trigger: ao fazer logon
$trigger = New-ScheduledTaskTrigger -AtLogOn

# (3) Settings: permitir executar indefinidamente
$settings = New-ScheduledTaskSettingsSet `
  -AllowStartIfOnBatteries `
  -DontStopIfGoingOnBatteries `
  -MultipleInstances IgnoreNew `
  -ExecutionTimeLimit (New-TimeSpan -Hours 0)  # 0 = sem limite

# (4) Registrar tarefa para o utilizador atual (interativo)
Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Settings $settings -Force

Write-Host "Task created: $taskName"
