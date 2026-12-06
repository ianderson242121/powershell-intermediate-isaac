#Importing the ActiveDirectory Module
Import-Module ActiveDirectory

#Getting the results of our computers
$Computers = Get-ADComputer -Filter * -Properties OperatingSystem |
	Select-Object Name, OperatingSystem, DistinguishedName

#Exporting the results into the downloads folder as a Csv file
$ExportPath = "$Home\Downloads\computer-inventory.csv"
$Computers | Export-Csv -Path $ExportPath
