$taskName = "PomodoroBlocker"
$task = Get-ScheduledTask -TaskName $taskName

# Garante: sem limite de tempo de execução
$task.Settings.ExecutionTimeLimit = "PT0S"   # 0 = sem limite

# Garante: se cair, reinicia
$task.Settings.RestartCount    = 999
$task.Settings.RestartInterval = "PT1M"

# Evita parar por energia/idle
$task.Settings.DisallowStartIfOnBatteries = $false
$task.Settings.StopIfGoingOnBatteries     = $false
$task.Settings.IdleSettings.StopOnIdleEnd = $false
$task.Settings.IdleSettings.RestartOnIdle = $true

Set-ScheduledTask -TaskName $taskName -Settings $task.Settings

Start-ScheduledTask -TaskName "PomodoroBlocker"
Start-Sleep 3
Get-ScheduledTaskInfo -TaskName "PomodoroBlocker"
