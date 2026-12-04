function Get-NetworkMetrics {

    param(
        [string[]]$Targets
    )

    $results = foreach ($target in $Targets) {

        try {

            $result = Test-NetConnection `
                -ComputerName $target `
                -Port 443 `
                -InformationLevel Detailed `
                -WarningAction SilentlyContinue

            [PSCustomObject]@{

                Target = $target

                Reachable = $result.TcpTestSucceeded

                RemoteAddress = "$($result.RemoteAddress)"

                Port = 443

                Status = if ($result.TcpTestSucceeded) {
                    "Connected"
                }
                else {
                    "Unreachable"
                }

                Timestamp = Get-Date
            }

        }
        catch {

            [PSCustomObject]@{

                Target = $target

                Reachable = $false

                RemoteAddress = ""

                Port = 443

                Status = "Error"

                Timestamp = Get-Date
            }
        }
    }

    return $results
}