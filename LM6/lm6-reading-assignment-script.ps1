#Setting up our functions
$os = Get-ComputerInfo
$cpu = Get-CimInstance Win32_Processor
$memory = [math]::round((Get-CimInstance Win32_PhysicalMemory | Measure-Object -Property Capacity -Sum).Sum / 1GB, 2)

#Outputting the information we need from our functions
[PSCustomObject]@{
    ComputerName = $os.CsName
    OperatingSystem = $os.WindowsProductName
    ProcessorName = $cpu.Name
    LogicalProcessors = $cpu.NumberOfLogicalProcessors
    TotalMemoryGB = $memory
}