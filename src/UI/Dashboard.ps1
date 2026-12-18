function Write-PulseStatus{
    param(
        [string]$Status
    )

    switch ($Status) {
        "HEALTHY" {
            Write-Host "HEALTHY" -ForegroundColor Green
        }
        "WARNING" {
            Write-Host "WARNING" -ForegroundColor Green
        }
        "CRITICAL" {
            Write-Host "CRITICAL" -ForegroundColor Green
        }
        Default {
            Write-Host "UNKOWN" -ForegroundColor Gray
        }
    }
}

function Write-PulseBar {
    param (
        [double]$Percent,
        [int]$Width = 30
    )
    $Percent =[Math]::Max(0, [Math]::Min(100, $Percent))

    $filled = [int][Math]::Round(($Percent/100) *$Width)

    $empty = $Width - $filled

    if ($Percent -ge 90) {
        $color = "Red"
    }
    elseif ($Percent -ge 75){
        $color = "Yellow"
    }
    else {
        $color="Green"
    }

    Write-Host "[" -NoNewline
    Write-Host ("█" *$filled) -ForegroundColor $color -NoNewline
    Write-Host ("░" *$empty) -ForegroundColor DarkGray -NoNewline
    Write-Host "] $([Math]::Round($Percent,2))%"
    
}

function Show-PulseShellDashboard {
    param (
        $CPU,
        $Memory,
        [ValidateSet("All", "CPU", "Memory")]
        [string]$Module = "All"
    )
    
    Clear-Host

    $now = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

    Write-Host ""
    Write-Host "  ==================================================" -ForegroundColor Cyan
    Write-Host "                PULSESHELL v0.1.0" -ForegroundColor Cyan
    Write-Host "          LINUX SYSTEM HEALTH MONITOR" -ForegroundColor DarkCyan
    Write-Host "  ==================================================" -ForegroundColor Cyan

    Write-Host ""
    Write-Host "  System Time: $now" -ForegroundColor Gray
    Write-Host "  Platform    : Linux / Poweshell" -ForegroundColor Gray

    if($Module -eq "All" -or $Module -eq "CPU"){
        Write-Host ""
        Write-Host "  [CPU Monitor]" -ForegroundColor Cyan
        Write-Host "  ----------------------------------------------" -ForegroundColor DarkGray

        Write-Host "  Model       : $($CPU.Model)"
        Write-Host "  CPU Cores   : $($CPU.Cores)"

        Write-Host "  Usage       :"  -NoNewline
        Write-PulseBar -Percent $CPU.Usage
        
        Write-Host "  Status      :" -NoNewline
        Write-PulseStatus -Status $CPU.Status
        Write-Host "  ----------------------------------------------" -ForegroundColor DarkGray
    }
    
    if ($Module -eq "All" -or $Module -eq "Memory"){
        Write-Host ""
         Write-Host "  [ MEMORY MONITOR ]" -ForegroundColor Cyan

        Write-Host "  ----------------------------------------------" -ForegroundColor DarkGray

        Write-Host "  Total RAM   : $($Memory.TotalGB) GB"
        Write-Host "  Used RAM    : $($Memory.UsedGB) GB"
        Write-Host "  Available   : $($Memory.AvailableGB) GB"

        Write-Host "  Usage       : " -NoNewline
        Write-PulseBar -Percent $Memory.Usage

        Write-Host "  Status      : " -NoNewline
        Write-PulseStatus -Status $Memory.Status
        Write-Host "  ----------------------------------------------" -ForegroundColor DarkGray
    }

    Write-Host ""
    Write-Host "  PulseShell | Monitoring your Linux system" -ForegroundColor DarkCyan
    Write-Host "  Press Ctrl+C to stop monitoring." -ForegroundColor Gray
    Write-Host ""
}

