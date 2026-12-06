#Importing the ActiveDirectory Mdule
Import-Module ActiveDirectory

#Finding the users who are missing values for Department, EmaillAddress, and OfficePhone
$MissingInfo = Get-ADUser -Filter * -Properties Department, EmailAddress, OfficePhone | 
	Where-Object {
		[string]::IsNullOrWhiteSpace($_.Department) -or
		[string]::IsNullOrWhiteSpace($_.EmailAddress) -or
		[string]::IsNullOrWhiteSpace($_.OfficePhone)
	}

#Exporting our results into the downloads folder as a csv file
$ExportPath = "$Home\Downloads\Missing-Info.csv"
$MissingInfo | Export-Csv -Path  $ExportPath
