#Telling where the file should go
$ExportPath = "$Home\Downloads\lm4-user-accounts.csv"

#Getting our data and exporting it as a CSV
Get-ADUser -Filter * -SearchBase "OU=Departments,DC=nwtc,DC=local" -Properties Department, Enabled |
	Select-Object Name, Department, @{Name='EnabledStatus';Expression={$_.Enabled}} |
	Export-Csv -Path $ExportPath
