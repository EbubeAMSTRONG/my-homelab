# Check-PCHealth.ps1
# Project 7 - PowerShell PC Health Check
# Read-only: this script reports, it does not change anything.
# Run it in PowerShell from the folder you saved it in:
#   .\Check-PCHealth.ps1
# If PowerShell blocks it, run this once in the same window, then try again:
#   Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass

param(
    [string]$OutputPath = (Join-Path (Get-Location) "PC-Health-Report.txt"),
    [int]$LowDiskWarningPercent = 15
)

$lines = New-Object System.Collections.Generic.List[string]
function Add-Line([string]$Text = "") { $lines.Add($Text) }

$now = Get-Date
$os = Get-CimInstance Win32_OperatingSystem
$computer = Get-CimInstance Win32_ComputerSystem
$disk = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"

$uptime = $now - $os.LastBootUpTime
$diskSizeGB = [math]::Round($disk.Size / 1GB, 1)
$diskFreeGB = [math]::Round($disk.FreeSpace / 1GB, 1)
$diskFreePercent = [math]::Round(($disk.FreeSpace / $disk.Size) * 100, 1)
$ramTotalGB = [math]::Round($os.TotalVisibleMemorySize / 1MB, 1)
$ramFreeGB = [math]::Round($os.FreePhysicalMemory / 1MB, 1)

Add-Line "PC Health Report"
Add-Line "================"
Add-Line "Generated: $($now.ToString('yyyy-MM-dd HH:mm:ss'))"
Add-Line ""
Add-Line "Computer"
Add-Line "--------"
Add-Line "Name: $($computer.Name)"
Add-Line "Manufacturer/model: $($computer.Manufacturer) $($computer.Model)"
Add-Line "Operating system: $($os.Caption) (build $($os.BuildNumber))"
Add-Line "Last boot: $($os.LastBootUpTime)"
Add-Line "Uptime: $($uptime.Days) days, $($uptime.Hours) hours, $($uptime.Minutes) minutes"
Add-Line ""
Add-Line "Disk C:"
Add-Line "-------"
Add-Line "Size: $diskSizeGB GB"
Add-Line "Free: $diskFreeGB GB ($diskFreePercent%)"
if ($diskFreePercent -lt $LowDiskWarningPercent) {
    Add-Line "WARNING: free disk space is below $LowDiskWarningPercent%."
} else {
    Add-Line "Disk space OK (warning threshold: $LowDiskWarningPercent% free)."
}
Add-Line ""
Add-Line "Memory"
Add-Line "------"
Add-Line "RAM total visible to Windows: $ramTotalGB GB"
Add-Line "RAM free now: $ramFreeGB GB"
Add-Line ""
Add-Line "Network"
Add-Line "-------"

$configs = Get-NetIPConfiguration | Where-Object { $_.IPv4DefaultGateway }
foreach ($config in $configs) {
    Add-Line "Interface: $($config.InterfaceAlias)"
    foreach ($address in $config.IPv4Address) {
        Add-Line "  IPv4 address: $($address.IPAddress)"
    }
    if ($config.IPv4DefaultGateway) {
        Add-Line "  Default gateway: $($config.IPv4DefaultGateway.NextHop)"
    }
    if ($config.DNSServer.ServerAddresses) {
        Add-Line "  DNS servers: $($config.DNSServer.ServerAddresses -join ', ')"
    }
}

$internetOk = Test-Connection -ComputerName 8.8.8.8 -Count 2 -Quiet -ErrorAction SilentlyContinue
if ($internetOk) {
    Add-Line "Internet ping test (8.8.8.8): OK"
} else {
    Add-Line "Internet ping test (8.8.8.8): FAILED"
}

try {
    $dnsResult = Resolve-DnsName -Name microsoft.com -ErrorAction Stop |
        Where-Object { $_.IPAddress } | Select-Object -First 1
    Add-Line "DNS test (microsoft.com): OK, resolved to $($dnsResult.IPAddress)"
} catch {
    Add-Line "DNS test (microsoft.com): FAILED - $($_.Exception.Message)"
}

Add-Line ""
Add-Line "End of report."

$report = $lines -join "`r`n"
Write-Host $report
$report | Out-File -FilePath $OutputPath -Encoding UTF8
Write-Host ""
Write-Host "Saved to: $OutputPath"
