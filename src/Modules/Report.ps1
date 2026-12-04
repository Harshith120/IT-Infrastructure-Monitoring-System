function New-InfrastructureReport {

    param(
        $CPU,
        $Memory,
        $Disks,
        $Services,
        $Uptime,
        $Network,
        $Issues,
        [string]$ReportDirectory
    )

    $timestamp = Get-Date

    $health = if ($Issues.Count -eq 0) {
        "Healthy"
    }
    else {
        "Issues Detected"
    }

    $summary = @(
        [PSCustomObject]@{
            Metric = "CPU"
            Value = "$($CPU.UsagePercent)%"
        },
        [PSCustomObject]@{
            Metric = "Memory"
            Value = "$($Memory.UsagePercent)%"
        },
        [PSCustomObject]@{
            Metric = "Uptime"
            Value = "$($Uptime.TotalHours) Hours"
        }
    )

    $summaryHtml = $summary |
        ConvertTo-Html -Fragment

    $diskHtml = $Disks |
        Select-Object Drive, TotalGB, UsedGB, FreeGB, UsagePercent |
        ConvertTo-Html -Fragment

    $serviceHtml = $Services |
        Select-Object ServiceName, Status, StartType |
        ConvertTo-Html -Fragment

    $networkHtml = $Network |
        Select-Object Target, Port, Reachable, Status |
        ConvertTo-Html -Fragment

    $issueHtml = if ($Issues.Count -gt 0) {
        $Issues |
            ForEach-Object {
                "<li>$( [System.Net.WebUtility]::HtmlEncode($_) )</li>"
            } | Out-String
    }
    else {
        "<li>No infrastructure issues detected.</li>"
    }

    $safeHealth = [System.Net.WebUtility]::HtmlEncode($health)

    $html = @"
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Infrastructure Health Report</title>
<style>
body {
    font-family: Arial, sans-serif;
    margin: 30px;
    background: #f4f6f9;
    color: #222;
}
h1, h2 {
    color: #17365d;
}
.card {
    background: white;
    padding: 20px;
    margin-bottom: 20px;
    border-radius: 8px;
}
table {
    border-collapse: collapse;
    width: 100%;
    background: white;
}
th, td {
    padding: 10px;
    border: 1px solid #ddd;
    text-align: left;
}
th {
    background: #17365d;
    color: white;
}
</style>
</head>
<body>

<h1>IT Infrastructure Monitoring Report</h1>

<div class="card">
    <h2>System Overview</h2>
    <p>Computer: $([System.Net.WebUtility]::HtmlEncode($env:COMPUTERNAME))</p>
    <p>Generated: $($timestamp.ToString("yyyy-MM-dd HH:mm:ss"))</p>
    <p>Overall Health: $safeHealth</p>
</div>

<div class="card">
    <h2>Performance Summary</h2>
    $summaryHtml
</div>

<div class="card">
    <h2>Disk Monitoring</h2>
    $diskHtml
</div>

<div class="card">
    <h2>Windows Services</h2>
    $serviceHtml
</div>

<div class="card">
    <h2>Network Connectivity</h2>
    $networkHtml
</div>

<div class="card">
    <h2>Infrastructure Alerts</h2>
    <ul>$issueHtml</ul>
</div>

</body>
</html>
"@

    if (-not (Test-Path $ReportDirectory)) {

        New-Item -ItemType Directory `
            -Path $ReportDirectory -Force | Out-Null
    }

    $fileName = "Infrastructure-Report-{0}.html" -f (
        $timestamp.ToString("yyyyMMdd-HHmmss")
    )

    $reportPath = Join-Path $ReportDirectory $fileName

    $html | Out-File -FilePath $reportPath -Encoding utf8

    Write-Host "Report generated: $reportPath" `
        -ForegroundColor Green

    return $reportPath
}