#Setting up the functions
$ExportPath = "$Home\Downloads\windows-health-check.txt"
$Date = Get-Date
$ComputerName = $env:COMPUTERNAME

@"
--------------------------------------------------------------
Windows Health Check Report | $ComputerName $Date
--------------------------------------------------------------
"@ | Out-File -FilePath $ExportPath -Append -Encoding UTF8

"|||| SERVICES ||||" | Out-File -FilePath $ExportPath -Append -Encoding UTF8
Get-Service |
    Select-Object Name, DisplayName, Status, StartType |
    Format-Table -AutoSize |
    Output-String -Width 4096 |
    Out-File -FilePath $ExportPath -Append -Encoding UTF8

"|||| PROCESSES ||||" | Out-File -FilePath $ExportPath -Append -Encoding UTF8
Get-Process |
    Sort-Object CPU -Descending |
    Select-Object Name, Id, CPU, StartTime |
    Format-Table -AutoSize |
    Output-String -Width 4096 |
    Out-File -FilePath $ExportPath -Append -Encoding UTF8

"|||| EVENT LOGS ||||" | Out-File -FilePath $ExportPath -Append -Encoding UTF8
"-Last 5 Error Events-" | Out-File -FilePath $ExportPath -Append -Encoding UTF8
Get-EventLog -LogName System -EntryType Error -Newest 5 |
    Select-Object TimeGenerated, Source, EventID, Message |
    Format-Table -AutoSize |
    Output-String -Width 4096 |
    Out-File -FilePath $ExportPath -Append -Encoding UTF8
"-Last 5 Warning Events-" | Out-File -FilePath $ExportPath -Append -Encoding UTF8
Get-EventLog -LogName System -EntryType Warning -Newest 5 |
    Select-Object TimeGenerated, Source, EventID, Message |
    Format-Table -AutoSize |
    Output-String -Width 4096 |
    Out-File -FilePath $ExportPath -Append -Encoding UTF8
"|||| SCHEDULED TASKS ||||" | Out-File -FilePath $ExportPath -Append -Encoding UTF8
Get-ScheduledTask |
    Select-Object TaskName, State, LastRunTime, NextRunTime |
    Format-Table -AutoSize |
    Output-String -Width 4096 |
    Out-File -FilePath $ExportPath -Append -Encoding UTF8