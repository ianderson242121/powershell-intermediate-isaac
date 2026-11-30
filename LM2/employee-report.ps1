## TASK 1 | Importing the CSV file so we can use it in the script.
$Employees1 = Import-Csv -Path "$Home\Downloads\employees-1.csv"

## TASK 2 | Deactivated as it's no longer needed | Finding what properties are used in the CSV file.
#$Employees1 | Get-Member -MemberType NoteProperty

## TASK 3 | Deactivated as it's no longer needed | Creating the format the lab requests, it displays the full name of the employee. 
#foreach ($Employee in $Employees1) {
    #"$($Employee.FirstName) $($Employee.LastName)"
#}

## TASK 4 | Deactivated the $Report as it's no longer needed | Creating a report that lists the employee's full name, department, and location.
$Report = $Employees1 | Select-Object -Property `
    @{Name = 'Employee Name'; Expression = { "$($_.FirstName) $($_.LastName)" } },
    Department,
    Location

#$Report

## TASK 5 | Listing our export path and exporting our report to a CSV file.
$ExportPath = "$Home\Downloads\employee-report-CSV.csv"
$Report | Export-Csv -Path $ExportPath

## TASK 6 | Same thing as task 5 but we're exporting it as a JSON file instead. 
$ExportPath2 = "$Home\Downloads\employee-report-JSON.json"
$Report | ConvertTo-Json | Out-File -FilePath $ExportPath2