param(
    [ValidateSet("All", "CPU", "Memory")]
    [string]$Module = "All",

    [switch]$Watch,

    [ValidateRange(1,60)]
    [int]$RefreshInterval = 2
)


if (-not $IsLinux){
    Write-Host "PusleShell is available at linux" -ForegroundColor DarkRed
    exit 1
}


. "$PSScriptRoot/src/Collectors/CPU.ps1"

. "$PSScriptRoot/src/Collectors/Memory.ps1"

. "$PSScriptRoot/src/UI/Dashboard.ps1"

function Start-PulseShell {
    try {
        do{
            $cpuData= $null
            $memoryData= $null

            if ($Module -eq "All" -or $Module -eq "CPU") {
                $cpuData= Get-CpuUsage
            }

            if ($Module -eq "All" -or $Module -eq "Memory") {
                $memoryData = Get-MemoryUsage
            }
            Show-PulseShellDashboard `
                -CPU $cpuData `
                -Memory $memoryData `
                -Module $Module
            
                if($Watch){
                    Start-Sleep -Seconds $RefreshInterval
                }
        }while($Watch)
    }
    catch {

        Write-Host ""
        Write-Host "PULSESHELL ERROR" -ForegroundColor Red

        Write-Host $_.Exception.Message -ForegroundColor Yellow

        Write-Host "Press Enter to exit..." -ForegroundColor Gray

        Read-Host
    }
}

Start-PulseShell
    


