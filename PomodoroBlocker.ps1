# PomodoroBlocker.ps1
# Locks workstation every 25 minutes with a tray icon (Pause/Resume/Exit).
# ASCII only.

$ErrorActionPreference = "Stop"

$log = Join-Path $PSScriptRoot "PomodoroBlocker.log"
"=== START $(Get-Date) ===" | Out-File $log -Append -Encoding utf8

while ($true) {
    try {
        # TODO: tua lógica aqui (bloqueio/checagem/etc)

        Start-Sleep -Seconds 5
    }
    catch {
        "[$(Get-Date)] ERROR: $($_.Exception.Message)" | Out-File $log -Append -Encoding utf8
        Start-Sleep -Seconds 10
    }
}

"START  $(Get-Date -Format s)" | Out-File -FilePath $log -Append -Encoding ascii

trap {
    "ERROR  $(Get-Date -Format s)  $($_.Exception.ToString())" | Out-File -FilePath $log -Append -Encoding ascii
    break
}


Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Now WinForms types exist
[System.Windows.Forms.Application]::EnableVisualStyles()

$script:Active = $true

function Show-WarningAndLock {
    [void][System.Windows.Forms.MessageBox]::Show(
        "25 MINUTES COMPLETED! The computer will lock in 10 seconds. Save your work now!",
        "POMODORO TIMER",
        [System.Windows.Forms.MessageBoxButtons]::OK,
        [System.Windows.Forms.MessageBoxIcon]::Warning
    )
    Start-Sleep -Seconds 10
    if ($script:Active) {
        rundll32.exe user32.dll,LockWorkStation
    }
}

# Tray icon
$icon = New-Object System.Windows.Forms.NotifyIcon
$icon.Icon = [System.Drawing.SystemIcons]::Information
$icon.Text = "Pomodoro Blocker - ACTIVE"
$icon.Visible = $true
$icon.ShowBalloonTip(3000, "Pomodoro Blocker", "Started at logon.", [System.Windows.Forms.ToolTipIcon]::Info)


# Context menu
$menu = New-Object System.Windows.Forms.ContextMenuStrip

$itemToggle = New-Object System.Windows.Forms.ToolStripMenuItem
$itemToggle.Text = "Pause"
$itemToggle.Add_Click({
    $script:Active = -not $script:Active
    if ($script:Active) {
        $icon.Text = "Pomodoro Blocker - ACTIVE"
        $itemToggle.Text = "Pause"
    } else {
        $icon.Text = "Pomodoro Blocker - PAUSED"
        $itemToggle.Text = "Resume"
    }
})

$itemExit = New-Object System.Windows.Forms.ToolStripMenuItem
$itemExit.Text = "Exit"
$itemExit.Add_Click({
    $icon.Visible = $false
    $icon.Dispose()
    [System.Windows.Forms.Application]::Exit()
    Stop-Process -Id $PID -Force
})

[void]$menu.Items.Add($itemToggle)
[void]$menu.Items.Add($itemExit)
$icon.ContextMenuStrip = $menu

try {
    while ($true) {
        if ($script:Active) {
            Start-Sleep -Seconds 1500
            if ($script:Active) { Show-WarningAndLock }
        } else {
            Start-Sleep -Seconds 1
        }
        [System.Windows.Forms.Application]::DoEvents() | Out-Null
    }
}
finally {
    $icon.Visible = $false
    $icon.Dispose()

    "END    $(Get-Date -Format s)" | Out-File -FilePath $log -Append -Encoding ascii

}

