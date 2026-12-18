
# ==========================================
# PulseShell - CPU Collector
# Compatible with variable Linux CPU counters
# ==========================================

function Get-CpuSnapshot {

    $statFile = "/proc/stat"

    if (-not (Test-Path $statFile)) {
        throw "Linux CPU statistics unavailable."
    }

    $line = Get-Content -Path $statFile -TotalCount 1

    $parts = $line.Trim() -split '\s+'

    # Linux requires at least:
    # cpu user nice system idle

    if ($parts.Count -lt 5 -or $parts[0] -ne "cpu") {
        throw "Invalid CPU statistics format: $line"
    }

    # Read up to 8 CPU counters.
    # Guest and guest_nice are excluded because
    # they are already included in user and nice.

    [long]$total = 0

    $counterCount = [Math]::Min(8, $parts.Count - 1)

    for ($i = 1; $i -le $counterCount; $i++) {

        [long]$counter = 0

        if (-not [long]::TryParse(
            $parts[$i],
            [ref]$counter
        )) {
            throw "Invalid CPU counter: $($parts[$i])"
        }

        $total += $counter
    }

    # Idle + optional I/O wait
    [long]$idle = [long]$parts[4]

    if ($parts.Count -gt 5) {
        $idle += [long]$parts[5]
    }

    return [PSCustomObject]@{
        Total = $total
        Idle  = $idle
    }
}


function Get-CpuUsage {

    $previous = Get-CpuSnapshot

    Start-Sleep -Milliseconds 500

    $current = Get-CpuSnapshot

    $totalDelta = $current.Total - $previous.Total
    $idleDelta = $current.Idle - $previous.Idle

    if ($totalDelta -le 0 -or $idleDelta -lt 0) {
        throw "Unable to calculate CPU utilization."
    }

    $usage = (
        ($totalDelta - $idleDelta) / $totalDelta
    ) * 100

    $usage = [Math]::Max(
        0,
        [Math]::Min(100, $usage)
    )

    # CPU model
    $cpuModel = "Unknown CPU"

    $modelLine = Get-Content /proc/cpuinfo |
        Select-String '^model name\s*:' |
        Select-Object -First 1

    if ($modelLine) {
        $cpuModel = ($modelLine.Line -split ':', 2)[1].Trim()
    }

    # Logical CPU cores
    $cores = @(
        Get-Content /proc/cpuinfo |
        Select-String '^processor\s*:'
    ).Count

    return [PSCustomObject]@{
        Usage = [Math]::Round($usage, 2)
        Cores = $cores
        Model = $cpuModel

        Status = if ($usage -ge 90) {
            "CRITICAL"
        }
        elseif ($usage -ge 75) {
            "WARNING"
        }
        else {
            "HEALTHY"
        }
    }
}
