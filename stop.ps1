$ErrorActionPreference = "SilentlyContinue"

$Ports = @(8000, 8080, 5173)
$Stopped = 0

function Stop-ProcessTree {
    param([int]$RootProcessId)

    $Processes = Get-CimInstance Win32_Process
    $ToStop = New-Object System.Collections.Generic.List[int]

    $Pending = New-Object System.Collections.Generic.Queue[int]
    $Pending.Enqueue($RootProcessId)

    while ($Pending.Count -gt 0) {
        $ProcessId = $Pending.Dequeue()
        if ($ToStop.Contains($ProcessId)) {
            continue
        }
        $ToStop.Add($ProcessId)

        foreach ($Child in $Processes | Where-Object { $_.ParentProcessId -eq $ProcessId }) {
            $Pending.Enqueue([int]$Child.ProcessId)
        }
    }

    foreach ($ProcessId in $ToStop) {
        $Process = Get-Process -Id $ProcessId -ErrorAction SilentlyContinue
        if ($Process) {
            Stop-Process -Id $ProcessId -Force -ErrorAction SilentlyContinue
            $Stopped++
        }
    }
}

foreach ($Port in $Ports) {
    $Connections = Get-NetTCPConnection -State Listen -LocalPort $Port -ErrorAction SilentlyContinue
    foreach ($Connection in $Connections) {
        Stop-ProcessTree $Connection.OwningProcess
    }
}

Write-Host "Stopped $Stopped process(es) on ports 8000, 8080, and 5173."
