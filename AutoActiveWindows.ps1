param(
    [int]$SleepInterval = 30
)

$signature = '[DllImport("kernel32.dll")] public static extern uint SetThreadExecutionState(uint esFlags);'
Add-Type -MemberDefinition $signature -Name 'PowerApi' -Namespace 'Win32' | Out-Null

$ES_CONTINUOUS = [uint32]2147483648
$ES_SYSTEM_REQUIRED = [uint32]1
$ES_DISPLAY_REQUIRED = [uint32]2
$KEEP_AWAKE = $ES_CONTINUOUS -bor $ES_SYSTEM_REQUIRED -bor $ES_DISPLAY_REQUIRED

$status = 'Running'
$exitRequested = $false
$startTime = Get-Date
$pausedAt = $null
$pausedDuration = [timespan]::Zero
$lastPulse = [datetime]::MinValue
$lastElapsed = [timespan]::Zero

Write-Host "=========================================="
Write-Host " Keep Windows Awake (No Sleep / No Display Off)"
Write-Host "=========================================="
Write-Host ""
Write-Host "Script is running..."
Write-Host "Controls: [P]ause  [C]ontinue  [S]top  [R]estart  [Q]uit"
Write-Host ""
Write-Host -NoNewline "Status: Running | Elapsed: 00:00:00"

try {
    while (-not $exitRequested) {
        while ([Console]::KeyAvailable) {
            $key = [Console]::ReadKey($true).Key
            switch ($key) {
                'P' {
                    if ($status -eq 'Running') {
                        $status = 'Paused'
                        $pausedAt = Get-Date
                        [Win32.PowerApi]::SetThreadExecutionState($ES_CONTINUOUS) | Out-Null
                    }
                }
                'C' {
                    if ($status -eq 'Paused') {
                        $pausedDuration += (Get-Date) - $pausedAt
                        $pausedAt = $null
                        $status = 'Running'
                        $lastPulse = [datetime]::MinValue
                    }
                }
                'S' {
                    if ($status -ne 'Stopped') {
                        if ($status -eq 'Paused' -and $pausedAt) {
                            $pausedDuration += (Get-Date) - $pausedAt
                            $pausedAt = $null
                        }
                        $status = 'Stopped'
                        [Win32.PowerApi]::SetThreadExecutionState($ES_CONTINUOUS) | Out-Null
                    }
                }
                'R' {
                    $status = 'Running'
                    $startTime = Get-Date
                    $pausedAt = $null
                    $pausedDuration = [timespan]::Zero
                    $lastPulse = [datetime]::MinValue
                    $lastElapsed = [timespan]::Zero
                }
                'Q' {
                    $exitRequested = $true
                }
            }
        }

        if ($exitRequested) {
            break
        }

        $now = Get-Date
        switch ($status) {
            'Running' {
                if (($now - $lastPulse).TotalSeconds -ge $SleepInterval) {
                    [Win32.PowerApi]::SetThreadExecutionState($KEEP_AWAKE) | Out-Null
                    $lastPulse = $now
                }
                $lastElapsed = $now - $startTime - $pausedDuration
            }
            'Paused' {
                if ($pausedAt) {
                    $lastElapsed = $pausedAt - $startTime - $pausedDuration
                }
            }
            'Stopped' {
            }
        }

        Write-Host -NoNewline ("`rStatus: {0,-7} | Elapsed: {1:hh\:mm\:ss} | [P]ause [C]ontinue [S]top [R]estart [Q]uit   " -f $status, $lastElapsed)
        Start-Sleep -Milliseconds 200
    }
}
finally {
    [Win32.PowerApi]::SetThreadExecutionState($ES_CONTINUOUS) | Out-Null
    Write-Host ''
    Write-Host 'Exiting...'
}
