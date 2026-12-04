function Get-MemoryMetrics {

    try {

        $os = Get-CimInstance Win32_OperatingSystem `
            -ErrorAction Stop

        $totalMemory = $os.TotalVisibleMemorySize

        $freeMemory = $os.FreePhysicalMemory

        $usedMemory = $totalMemory - $freeMemory

        $usagePercentage = (
            $usedMemory / $totalMemory
        ) * 100

        return [PSCustomObject]@{

            Metric = "Memory"

            TotalGB = [math]::Round(
                $totalMemory / 1MB, 2
            )

            UsedGB = [math]::Round(
                $usedMemory / 1MB, 2
            )

            FreeGB = [math]::Round(
                $freeMemory / 1MB, 2
            )

            UsagePercent = [math]::Round(
                $usagePercentage, 2
            )

            Status = "Collected"

            Timestamp = Get-Date
        }

    }
    catch {

        Write-Warning "Unable to collect memory metrics: $_"

        return [PSCustomObject]@{
            Metric = "Memory"
            UsagePercent = $null
            Status = "Error"
            Timestamp = Get-Date
        }
    }
}