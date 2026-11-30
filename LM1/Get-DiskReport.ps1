
function Get-DiskReport {

    <#
.SYNOPSIS
    Gives a report of disk usage information.
.DESCRIPTION
    This function retrieves disk usage information for the specified computer.
.PARAMETER ComputerName
    The name of the computer for which to retrieve disk usage information.
.EXAMPLE
    PS C:> Get-DiskReport -ComputerName PC01
#>

param (
    $ComputerName
)

    Get-CimInstance Win32_LogicalDisk -ComputerName $ComputerName | Select-Object ` @{Name='ComputerName';Expression={$ComputerName}}, @{Name='DriveLetter';Expression={$_.DeviceID}}, Size, FreeSpace
}