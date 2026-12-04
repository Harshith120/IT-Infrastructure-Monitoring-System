BeforeAll {

    . "$PSScriptRoot/../src/Modules/HealthEngine.ps1"
}

Describe "Infrastructure Health Engine" {

    It "Should identify healthy CPU usage" {

        $result = Get-HealthStatus `
            -Value 40 `
            -WarningThreshold 75 `
            -CriticalThreshold 90

        $result | Should -Be "Healthy"
    }

    It "Should identify warning CPU usage" {

        $result = Get-HealthStatus `
            -Value 80 `
            -WarningThreshold 75 `
            -CriticalThreshold 90

        $result | Should -Be "Warning"
    }

    It "Should identify critical CPU usage" {

        $result = Get-HealthStatus `
            -Value 95 `
            -WarningThreshold 75 `
            -CriticalThreshold 90

        $result | Should -Be "Critical"
    }

    It "Should identify critical memory usage" {

        $result = Get-HealthStatus `
            -Value 95 `
            -WarningThreshold 80 `
            -CriticalThreshold 90

        $result | Should -Be "Critical"
    }
}