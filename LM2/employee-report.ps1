$Employees1 = Import-Csv -Path "$Home\Downloads\employees-1.csv"

$Employees1 | Get-Member -MemberType NoteProperty

foreach ($Employee in $Employees1) {
    "$($Employee.FirstName) $($Employee.LastName)"
}

$Report = $Employees1 | Select-Object -Property `
    @{Name = 'Employee Name'; Expression = { "$($_.FirstName) $($_.LastName)" } },
    Department,
    Location

$Report
