# PulseShell

Linux System Health Monitor built with Powershell 7+

PulseShell is a terminal-based Linux system monitoring tool built using Powershell 7+. It collects system resources statistics, displays them through a live terminal dashboard, and aims to provide useful insights into system performance and health.


PulseShell/
│
├── PulseShell.ps1
│
├── src/
│   ├── Collectors/
│   │   ├── CPU.ps1
│   │   └── Memory.ps1
│   │
│   │
│   ├── UI/
│      └── Dashboard.ps1
│  
│
│
│
└── README.md

Requirements

Linux operating system or WSL2 with Ubuntu

PowerShell 7 or later

Terminal supporting ANSI colors and Unicode characters

Check PowerShell version

pwsh --version

If PowerShell is not installed, follow the official installation guide.

Installation

Clone the repository:

git clone https://github.com/AbhishekSinghGaira/PulseShell.git

Navigate to the project directory:

cd PulseShell

Run PulseShell:

pwsh ./PulseShell.ps1

Usage

1. Start the dashboard

pwsh ./PulseShell.ps1

Displays a single system health snapshot.

2. Live monitoring

pwsh ./PulseShell.ps1 -Watch

Continuously refreshes the dashboard.

3. Custom refresh interval

pwsh ./PulseShell.ps1 -Watch -RefreshInterval 5

Refreshes the dashboard every 5 seconds.

4. Monitor individual modules

CPU only:

pwsh ./PulseShell.ps1 -Module CPU

Memory only:

pwsh ./PulseShell.ps1 -Module Memory