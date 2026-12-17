function Get-CpuSnapshot {
    $statFile = "/proc/stat"

    if(-not (Test-Path $statFile)){
        throw "CPU Statistics Unavailabe: $statFile"
    }

    $line = Get-Content -Path $statFile -TotalCount 1
    $parts = $line.Trim() -split '\s+'

    if($parts.Count -lt 19 -or $parts[0] -ne "cpu") {
        throw "Invalid CPU statistics"
    }

    [long]$total=0

    for ($i=1; $i -le 8; $i++) {
        $total +=[long]$parts[$i] 
    }   

    [long]$idle= [long]$parts[4]+[long]$parts[5]

    return [PSCustomObject]@{
        Total = $total
        Idle  = $idle
    }

}

function Get-CpuUsage {
    
    $previous=Get-CpuSnapshot
    
    Start-Sleep -Milliseconds 500

    $current = Get-CpuSnapshot

    $totalDelta=$current.Total -$previous.Total
    $idleDelta=$current.Idle -$previous.Idle

    if ($totalDelta -le 0){
        throw "Unable to calculate CPU utilization"
    }

    $usage= (($totalDelta-$idleDelta)/$totalDelta)*100

    $usage = [Math]::Max(0, [Math]::Min(100, $usage))

    $cpuModel= "Unknown CPU"

    $modelLine= Get-Content /proc/cpuinfo | Select-String -Pattern '^model name\s*:' | Select-Object -First 1

    if ($modelLine){
        $cpuModel= ($modelLine.Line -split ':', 2)[1].Trim()
    }

    $cores= @(
        Get-Content /proc/cpuinfo | Select-String -Pattern '^processor\s*'
    ).Count

    return [PSCustomObject]@{
        Usage = [Math]::Round($usage,2)
        Cores = $cores
        Model = $cpuModel
        Status = if ($usage -ge 90) {
            "Critical"    
        }
        elseif ($usage -ge 75) {
            "Warning"
        }
        else{
            "Healthy"
        }
    }


}