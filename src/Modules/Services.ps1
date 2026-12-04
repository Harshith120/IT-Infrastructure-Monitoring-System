function Get-ServiceMetrics {

    param(
        [string[]]$ServiceNames
    )

    $results = foreach ($serviceName in $ServiceNames) {

        try {

            $service = Get-Service `
                -Name $serviceName `
                -ErrorAction Stop

            [PSCustomObject]@{

                ServiceName = $service.Name

                DisplayName = $service.DisplayName

                Status = $service.Status.ToString()

                StartType = $service.StartType.ToString()

                Timestamp = Get-Date
            }

        }
        catch {

            [PSCustomObject]@{

                ServiceName = $serviceName

                DisplayName = "Not Found"

                Status = "NotFound"

                StartType = "Unknown"

                Timestamp = Get-Date
            }
        }
    }

    return $results
}