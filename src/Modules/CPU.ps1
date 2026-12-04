function Get-CPUMetrics {

    try {

        $processors = Get-CimInstance Win32_Processor `
            -ErrorAction Stop

        $cpuUsage = [math]::Round(
            ($processors |
                Measure-Object -Property LoadPercentage -Average
            ).Average,
            2
        )

        return [PSCustomObject]@{
            Metric = "CPU"
            UsagePercent = $cpuUsage
            Status = "Collected"
            Timestamp = Get-Date
        }

    }
    catch {

        Write-Warning "Unable to collect CPU metrics: $_"

        return [PSCustomObject]@{
            Metric = "CPU"
            UsagePercent = $null
            Status = "Error"
            Timestamp = Get-Date
        }
    }
}