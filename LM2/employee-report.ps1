## TASK 1
$Employees1 = Import-Csv -Path "$Home\Downloads\employees-1.csv"

## TASK 2 | COMPLETED, Deactivated as it's no longer needed
#$Employees1 | Get-Member -MemberType NoteProperty

## TASK 3 | COMPLETED, Deactivated as it's no longer needed
#foreach ($Employee in $Employees1) {
    #"$($Employee.FirstName) $($Employee.LastName)"
#}

## TASK 4
$Report = $Employees1 | Select-Object -Property `
    @{Name = 'Employee Name'; Expression = { "$($_.FirstName) $($_.LastName)" } },
    Department,
    Location

#$Report

## TASK 5
$ExportPath = "$Home\Downloads\employee-report-CSV.csv"
$Report | Export-Csv -Path $ExportPath

## TASK 6
$ExportPath2 = "$Home\Downloads\employee-report-JSON.json"
$Report | ConvertTo-Json | Out-File -FilePath $ExportPath2