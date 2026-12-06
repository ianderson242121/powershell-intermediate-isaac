#Importing the module ActiveDirectory
Import-Module ActiveDirectory

#Getting our Disabled Users
$DisabledUsers = Get-ADUser -Filter { Enabled -eq $false }

#Exporting the results found into a csv file in the downloads folder
$ExportPath = "$Home\Downloads\Disabled-Users.csv"
$DisabledUsers | Export-Csv -path $ExportPath
