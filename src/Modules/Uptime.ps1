function Get-UptimeMetrics {

    try {

        $os = Get-CimInstance Win32_OperatingSystem `
            -ErrorAction Stop

        $lastBoot = $os.LastBootUpTime

        $uptime = (Get-Date) - $lastBoot

        return [PSCustomObject]@{

            LastBootTime = $lastBoot

            UptimeDays = $uptime.Days

            UptimeHours = $uptime.Hours

            UptimeMinutes = $uptime.Minutes

            TotalHours = [math]::Round(
                $uptime.TotalHours, 2
            )

            Status = "Collected"

            Timestamp = Get-Date
        }

    }
    catch {

        Write-Warning "Unable to collect uptime: $_"

        return [PSCustomObject]@{
            Status = "Error"
            Timestamp = Get-Date
        }
    }
}