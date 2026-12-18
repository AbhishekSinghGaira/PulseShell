function Get-MemoryUsage{
    $memFile = "/proc/meminfo"

    if (-not (Test-Path $memFile)){
        throw "Information Unavailable" 
    }

    $memory=@{}

    foreach ($line in Get-Content $memFile){
        
        if ($line -match '^(\w+):\s+(\d+)'){
            $key= $matches[1]
            $value = [long]$matches[2]
            $memory[$key] = $value
        }
    }
    if (-not $memory.ContainsKey("MemTotal")){
        throw "Unable to reterieve total memory"
    }
    
    $totalKB = $memory["MemTotal"]

    if ($memory.ContainsKey("MemAvailable")){
        $availableKB= $memory["MemFree"]+$memory["Buffers"]+$memory["Cached"]
    }

    $availableKB= [Math]::Max(0, [Math]::Min($totalKB, $availableKB))

    $usedKB= $totalKB-$availableKB

    $usagePercent= ($usedKB /$totalKB)*100

    $totalGB = $totalKB /1MB
    $usedGB= $usedKB/1MB
    $availableGB = $availableKB/1MB
    
    return [PSCustomObject]@{
        TotalGB = [Math]::Round($totalGB,2)
        UsedGB= [Math]::Round($usedGB,2)

        AvailableGB = [Math]::Round($availableGB,2)

        Usage = [Math]::Round($usagePercent,2)

        Status = if ($usagePercent -ge 90){
            "CRITICAL"
        }
        elseif ($usagePercent -ge 75) {
            "WARNING"
        }
        else {
            "HEALTHY"
        }
    }
}