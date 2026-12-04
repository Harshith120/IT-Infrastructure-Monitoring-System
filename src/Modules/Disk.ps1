function Get-DiskMetrics {

    try {

        $disks = Get-CimInstance Win32_LogicalDisk `
            -Filter "DriveType=3" `
            -ErrorAction Stop

        $results = foreach ($disk in $disks) {

            if ($disk.Size -gt 0) {

                $usedSpace = $disk.Size - $disk.FreeSpace

                $usage = (
                    $usedSpace / $disk.Size
                ) * 100

                [PSCustomObject]@{

                    Drive = $disk.DeviceID

                    TotalGB = [math]::Round(
                        $disk.Size / 1GB, 2
                    )

                    UsedGB = [math]::Round(
                        $usedSpace / 1GB, 2
                    )

                    FreeGB = [math]::Round(
                        $disk.FreeSpace / 1GB, 2
                    )

                    UsagePercent = [math]::Round(
                        $usage, 2
                    )

                    Status = "Collected"

                    Timestamp = Get-Date
                }
            }
        }

        return $results
    }
    catch {

        Write-Warning "Disk collection failed: $_"

        return @()
    }
}