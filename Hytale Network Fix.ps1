# --- Info ---
# All Network Adapter Settings are according to Hytales' own recommendations as per https://support.hytale.com/hc/en-us/articles/45419578597403-Slow-Connection-World-Not-Loading-on-Server (as of Feb 2, 2026)

# --- Force Admin Rights ---
if (!([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "Requesting Administrator privileges..." -ForegroundColor Yellow
    Start-Process powershell.exe "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
    exit
}

# --- Network Script ---
$Adapters = Get-NetAdapter -Physical | Where-Object { $_.Status -eq 'Up' }

foreach ($Adapter in $Adapters) {
    $N = $Adapter.Name
    Write-Host "--- Starting optimization for: $N ---" -ForegroundColor Cyan
    
    Write-Host "Disabling adapter to apply configuration..." -ForegroundColor Gray
    Disable-NetAdapter -Name $N -Confirm:$false

    $Settings = @{
        "Advanced EEE"                = "Disabled"
        "ARP Offload"                 = "Disabled"
        "Energy-Efficient Ethernet"   = "Disabled"
        "Energy Efficient Ethernet"   = "Off"
        "Flow Control"                = "Disabled"
        "Green Ethernet"              = "Disabled"
        "Gigabit Lite"                = "Disabled"
        "Interrupt Moderation"        = "Disabled"
        "IPv4 Checksum Offload"       = "Rx & Tx Enabled"
        "Jumbo Frame"                 = "Disabled"
        "Large Send Offload v2 (IPv4)" = "Disabled"
        "Large Send Offload v2 (IPv6)" = "Disabled"
        "Maximum Number of RSS Queues" = "4 Queues"
        "NS Offload"                  = "Disabled"
        "Power Saving Mode"           = "Disabled"
        "Priority & VLAN"             = "Priority & VLAN Disabled"
        "Receive Buffers"              = "512"
        "Receive Side Scaling"        = "Enabled"
        "Shutdown Wake-On-Lan"        = "Disabled"
        "Speed & Duplex"              = "Auto"
        "TCP Checksum Offload (IPv4)"  = "Disabled"
        "TCP Checksum Offload (IPv6)"  = "Disabled"
        "Transmit Buffers"             = "1024"
        "Recv Segment Coalescing (IPv4)" = "Disabled"
        "Recv Segment Coalescing (IPv6)" = "Disabled"
        "UDP Checksum Offload (IPv4)"  = "Disabled"
        "UDP Checksum Offload (IPv6)"  = "Disabled"
        "Wake on Magic Packet"        = "Disabled"
        "Wake on magic packet when system is in the S0ix power state" = "Disabled"
        "Wake on pattern match"       = "Disabled"
        "WOL & Shutdown Link Speed"   = "Not Speed Down"
    }

    foreach ($Key in $Settings.Keys) {
        Set-NetAdapterAdvancedProperty -Name $N -DisplayName $Key -DisplayValue $Settings[$Key] -ErrorAction SilentlyContinue
    }

    Write-Host "Enabling adapter with new settings..." -ForegroundColor Green
    Enable-NetAdapter -Name $N -Confirm:$false
    Write-Host "Optimization complete for $N!" -ForegroundColor Green
    Write-Host "------------------------------------------------"
}

# --- Registry modification to prolong the idle timeout for MsQuic ---
Write-Host "Applying Registry modification for MsQuic..." -ForegroundColor Cyan
$registryPath = "HKLM:\SYSTEM\CurrentControlSet\Services\MsQuic\Parameters"
$name = "IdleTimeoutMs"
$value = 9999999

if (!(Test-Path $registryPath)) {
    New-Item -Path $registryPath -Force | Out-Null
}

Set-ItemProperty -Path $registryPath -Name $name -Value $value -Type QWord

Write-Host "Registry value $name set to $value." -ForegroundColor Green
Write-Host "------------------------------------------------"
Write-Host "All operations finished. Press any key to exit..." -ForegroundColor White
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
