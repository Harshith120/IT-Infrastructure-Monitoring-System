# Infrastructure Monitoring Test Plan

## Objective

Verify that the monitoring system correctly classifies resource usage, detects service and network issues, reports collection failures, and produces its expected outputs.

## Test environment and approach

- Run PowerShell tests from the repository root with Pester.
- Use controlled test data or mocks for resource metrics, Windows services, and network targets. Do not stop production services or disconnect a live host to simulate failures.
- Use a writable test directory for generated reports, logs, and monitoring history.
- Thresholds are read from `config/settings.json`: CPU warning/critical at 75%/90%, memory at 80%/90%, and disk at 80%/90%.
- For “exceeds” scenarios, use values above the threshold (not equal to it).

## Test cases

| ID | Test scenario | Test setup / action | Expected result |
|---|---|---|---|

| TC-01 | CPU usage exceeds 75% | Supply CPU usage of 80% with the configured CPU thresholds. | CPU status is **Warning** and the issue is included in monitoring output. |

| TC-02 | CPU usage exceeds 90% | Supply CPU usage of 95% with the configured CPU thresholds. | CPU status is **Critical** and the issue is included in monitoring output. |

| TC-03 | Memory usage exceeds 80% | Supply memory usage of 85%, below the configured 90% critical threshold. | Memory status is **Warning** and the issue is included in monitoring output. |

| TC-04 | Disk usage exceeds 90% | Supply a disk usage value of 95%. | Disk status is **Critical** and the issue is included in monitoring output. |

| TC-05 | Critical Windows service stops | Supply a non-running status for a configured critical service, such as `EventLog`. | An alert identifies the stopped service and is written to the monitoring alert log. |

| TC-06 | Network target becomes unreachable | Supply an unreachable result for a configured network target. | An alert identifies the unreachable target and is written to the monitoring alert log. |

| TC-07 | Monitoring data cannot be collected | Mock a metric collector to return or raise a collection failure. | A collection error is surfaced; the failure is not reported as a healthy measurement. |

| TC-08 | All systems are healthy | Supply in-threshold metrics, running configured services, reachable network targets, and no collection errors. | Overall status is **Healthy**; no issue alerts are emitted. |

| TC-09 | HTML report is generated | Run report generation with representative monitoring data and a writable report directory. | A timestamped `Infrastructure-Report-*.html` file is saved successfully and contains the generated monitoring summary. |

| TC-10 | Scheduled task executes | Register and run the `InfrastructureMonitoring` scheduled task in a test environment, then inspect monitoring history. | The task completes a monitoring run and appends a new snapshot to `data/monitoring-history.jsonl`. |

## Execution and evidence

Run the existing Pester suite with:

```powershell
Invoke-Pester .\tests\Monitoring.Tests.ps1
```

For each case, record the result (Pass/Fail), execution date, and relevant evidence. Evidence may include captured status or alert output, the generated report path, the new history entry, or the scheduled task's last-run status.
