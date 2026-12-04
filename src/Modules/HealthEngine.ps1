function Get-HealthStatus {

    param(
        [double]$Value,
        [double]$WarningThreshold,
        [double]$CriticalThreshold
    )

    if ($Value -ge $CriticalThreshold) {
        return "Critical"
    }

    if ($Value -ge $WarningThreshold) {
        return "Warning"
    }

    return "Healthy"
}

function Get-InfrastructureIssues {

    param(
        $CPU,
        $Memory,
        $Disks,
        $Services,
        $Network,
        $Config
    )

    $issues = @()

    if ($CPU.Status -eq "Error") {

        $issues += "CPU metrics unavailable"
    }
    elseif ($null -ne $CPU.UsagePercent) {

        $status = Get-HealthStatus `
            -Value $CPU.UsagePercent `
            -WarningThreshold $Config.Thresholds.CPUWarning `
            -CriticalThreshold $Config.Thresholds.CPUCritical

        if ($status -ne "Healthy") {

            $issues += "CPU utilization is $status ($($CPU.UsagePercent)%)"
        }
    }

    if ($Memory.Status -eq "Error") {

        $issues += "Memory metrics unavailable"
    }
    elseif ($null -ne $Memory.UsagePercent) {

        $status = Get-HealthStatus `
            -Value $Memory.UsagePercent `
            -WarningThreshold $Config.Thresholds.MemoryWarning `
            -CriticalThreshold $Config.Thresholds.MemoryCritical

        if ($status -ne "Healthy") {

            $issues += "Memory utilization is $status ($($Memory.UsagePercent)%)"
        }
    }

    foreach ($disk in $Disks) {

        $status = Get-HealthStatus `
            -Value $disk.UsagePercent `
            -WarningThreshold $Config.Thresholds.DiskWarning `
            -CriticalThreshold $Config.Thresholds.DiskCritical

        if ($status -ne "Healthy") {

            $issues += "Disk $($disk.Drive) utilization is $status ($($disk.UsagePercent)%)"
        }
    }

    foreach ($service in $Services) {

        if ($service.Status -ne "Running") {

            $issues += "Service $($service.ServiceName) is $($service.Status)"
        }
    }

    foreach ($connection in $Network) {

        if (-not $connection.Reachable) {

            $issues += "Network target $($connection.Target) is unreachable"
        }
    }

    return $issues
}