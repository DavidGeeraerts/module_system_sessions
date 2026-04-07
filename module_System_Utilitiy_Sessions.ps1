# qwinsta (short for Query Windows Station)
# is a command-line utility used to display information about Remote Desktop Services (RDS) sessions on a local or remote server.


[CmdletBinding()]
param (
    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$ComputerName = "localhost",
	
	[int]$CycleTime = 900
)	
	
$Host.UI.RawUI.WindowTitle = 'module_system_Utility_Sessions'

while ($true) {
    Write-Host "module: module_system_Utility_Sessions" -ForegroundColor Blue
    Write-Host "Server: $ComputerName" -ForegroundColor Magenta
    Write-Host "Last Updated: $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")" -ForegroundColor Cyan
    Write-Host "Update cycle: $CycleTime seconds" -ForegroundColor Cyan
    Write-Host "------------------------------------------"
    
    # 1. Get Session Info (qwinsta)
    qwinsta /server:$ComputerName /counter
    
    # 2. Get Memory Info
    $RAM = Get-CimInstance -ClassName Win32_OperatingSystem -ComputerName $ComputerName | Select-Object CSName,
        @{Name="TotalRAM_GB"; Expression={[Math]::Round($_.TotalVisibleMemorySize / 1MB, 2)}},
        @{Name="FreeRAM_GB";  Expression={[Math]::Round($_.FreePhysicalMemory / 1MB, 2)}},
        @{Name="PercentUsed"; Expression={[Math]::Round((($_.TotalVisibleMemorySize - $_.FreePhysicalMemory) / $_.TotalVisibleMemorySize) * 100, 2)}}
    
    # Convert object to string so it doesn't break the Write-Host sequence
    $RAM | Out-String | Write-Host
    Start-Sleep -Seconds $CycleTime
}