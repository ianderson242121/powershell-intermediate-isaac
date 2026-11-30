$Employees1 = Import-Csv -Path "$Home\Downloads\employees-1.csv"

$Employees1 | Get-Member -MemberType NoteProperty

foreach ($Employee in $Employees1) {
    "$($Employee.FirstName) $($Employee.LastName)"
}