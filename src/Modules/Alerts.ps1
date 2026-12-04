function Send-MonitoringAlerts {

    param(
        [string[]]$Issues,
        [string]$LogPath
    )

    if ($Issues.Count -eq 0) {

        Write-Host "Infrastructure Status: HEALTHY" `
            -ForegroundColor Green

        return
    }

    foreach ($issue in $Issues) {

        $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

        $message = "[$timestamp] ALERT: $issue"

        Write-Host $message -ForegroundColor Red

        Add-Content -Path $LogPath -Value $message
    }
}