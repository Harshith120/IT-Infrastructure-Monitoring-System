# IT Infrastructure Monitoring System

A PowerShell-based tool for checking the health of a Windows host. It collects CPU, memory, disk, service, uptime, and network metrics; evaluates them against configurable thresholds; records alerts and monitoring history; and generates an HTML report.

## Features

- Monitors CPU, memory, disk usage, configured Windows services, system uptime, and network targets.
- Classifies resource health using configurable warning and critical thresholds.
- Logs detected issues, appends timestamped snapshots to JSON Lines history, and creates timestamped HTML reports.
- Can run on a recurring schedule using Windows Task Scheduler.

## Requirements

- Windows, with PowerShell 7 (`pwsh`) installed and available on `PATH`.
- Pester is required only to run the test suite.

## Getting started

Clone the repository and open PowerShell in its root directory. Run a monitoring pass with:

```powershell
pwsh -File .\src\Main.ps1
```

The script reads `config/settings.json` and creates the `logs`, `reports`, and `data` directories as needed. Review the generated report under `reports/`, alerts in `logs/monitoring-alerts.log`, and appended snapshots in `data/monitoring-history.jsonl`.

## Configuration

Edit `config/settings.json` to adjust the monitoring thresholds, network targets, service names, and monitoring settings. The checked-in defaults include CPU warning/critical thresholds of 75%/90%, memory thresholds of 80%/90%, disk thresholds of 80%/90%, network targets `8.8.8.8` and `1.1.1.1`, and the Windows services `Winmgmt`, `EventLog`, `Schedule`, and `Dnscache`.

## Scheduled monitoring

To register the `InfrastructureMonitoring` scheduled task, run PowerShell as an administrator from the repository root:

```powershell
pwsh -File .\scripts\Register-MonitoringTask.ps1
```

The task runs the monitoring script every five minutes. It uses the `pwsh` executable found on `PATH` when the task is registered.

## Tests

Install Pester if it is not already available:

```powershell
Install-Module Pester -Scope CurrentUser
```

Run the existing health-engine tests from the repository root:

```powershell
Invoke-Pester .\tests\Monitoring.Tests.ps1
```

See [`docs/Test-Plan.md`](docs/Test-Plan.md) for additional test scenarios and guidance.

## Repository structure

```text
config/     Monitoring configuration
 data/      Appended monitoring history (JSON Lines)
docs/       Test plan and documentation
logs/       Monitoring alert log
reports/    Generated HTML reports
scripts/    Scheduled-task registration script
src/        Main entry point and monitoring modules
tests/      Pester tests
```

