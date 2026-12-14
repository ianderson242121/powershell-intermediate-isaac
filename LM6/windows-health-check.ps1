#Setting up the functions
$ExportPath = "$Home\Downloads\windows-health-check.txt"
$Date = Get-Date
$ComputerName = $env:COMPUTERNAME

#Making the title for the report and outputing it in the txt file
@"
--------------------------------------------------------------
Windows Health Check Report | $ComputerName $Date
--------------------------------------------------------------
"@ | Out-File -FilePath $ExportPath -Append -Encoding UTF8

#Gathering any services running during this script execution and outputing it in the txt file
"|||| SERVICES ||||" | Out-File -FilePath $ExportPath -Append -Encoding UTF8
Get-Service |
    Select-Object Name, DisplayName, Status, StartType |
    Format-Table -AutoSize |
    Out-String -Width 4096 |
    Out-File -FilePath $ExportPath -Append -Encoding UTF8

#Gathering any process running during this script execution and outputing it in the txt file
"|||| PROCESSES ||||" | Out-File -FilePath $ExportPath -Append -Encoding UTF8
Get-Process |
    Sort-Object CPU -Descending |
    Select-Object Name, Id, CPU, StartTime |
    Format-Table -AutoSize |
    Out-String -Width 4096 |
    Out-File -FilePath $ExportPath -Append -Encoding UTF8

#Gathering 5 Event Logs for each Error and Warning types and outtputing in the txt file
"|||| EVENT LOGS ||||" | Out-File -FilePath $ExportPath -Append -Encoding UTF8
"-Last 5 Error Events-" | Out-File -FilePath $ExportPath -Append -Encoding UTF8
Get-EventLog -LogName System -EntryType Error -Newest 5 |
    Select-Object TimeGenerated, Source, EventID, Message |
    Format-Table -AutoSize |
    Out-String -Width 4096 |
    Out-File -FilePath $ExportPath -Append -Encoding UTF8
"-Last 5 Warning Events-" | Out-File -FilePath $ExportPath -Append -Encoding UTF8
Get-EventLog -LogName System -EntryType Warning -Newest 5 |
    Select-Object TimeGenerated, Source, EventID, Message |
    Format-Table -AutoSize |
    Out-String -Width 4096 |
    Out-File -FilePath $ExportPath -Append -Encoding UTF8

#Gathering Scheduled Tasks that are only in the Ready state and outputing in the txt file
"|||| SCHEDULED TASKS ||||" | Out-File -FilePath $ExportPath -Append -Encoding UTF8
Get-ScheduledTask |
    Where-Object State -eq 'Ready' |
    Select-Object TaskName, State, LastRunTime, NextRunTime |
    Format-Table -AutoSize |
    Out-String -Width 4096 |
    Out-File -FilePath $ExportPath -Append -Encoding UTF8