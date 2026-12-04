$ProjectRoot = Split-Path $PSScriptRoot -Parent

$MainScript = Join-Path $ProjectRoot "src/Main.ps1"

$PowerShell = (Get-Command pwsh).Source

$Action = New-ScheduledTaskAction `
    -Execute $PowerShell `
    -Argument "-NoProfile -NonInteractive -File `"$MainScript`""

$Trigger = New-ScheduledTaskTrigger `
    -Once `
    -At (Get-Date).AddMinutes(1) `
    -RepetitionInterval (New-TimeSpan -Minutes 5) `
    -RepetitionDuration (New-TimeSpan -Days 3650)

$Settings = New-ScheduledTaskSettingsSet `
    -StartWhenAvailable `
    -ExecutionTimeLimit (New-TimeSpan -Minutes 4)

Register-ScheduledTask `
    -TaskName "InfrastructureMonitoring" `
    -Action $Action `
    -Trigger $Trigger `
    -Settings $Settings `
    -Description "Automated IT Infrastructure Monitoring" `
    -Force

Write-Host "Monitoring task registered successfully!"