#Importing ActiveDirectory
Import-Module ActiveDirectory

#Setting our functions
#FOR CSVFile, SET YOUR PATH TO THE FILE
$CSVFile = "#PATH TO THE FILE"
$Password = ConvertTo-SecureString "P@ssword123456" -AsPlainText -Force
$Users = Import-Csv -path $CSVFile

#Automating user creation and group assignment
foreach ($User in $Users) {
	
	#Setting our functions
	$SamAccountName = ($User.FirstName + "." + $User.LastName).ToLower()
	$FullName = "$($User.FirstName) $($User.LastName)"
	$DepartOU = "OU=$($User.Department),OU=Departments,DC=nwtc,DC=local"
	$GroupName = "$($User.Department)_Users"
	
	#Creating the user
	New-ADUser `
		-Name $FullName `
		-GivenName $User.FirstName `
		-Surname $User.LastName `
		-SamAccountName $SamAccountName `
		-UserPrincipalName $User.EmailAddress `
		-EmailAddress $User.EmailAddress `
		-Title $User.Title `
		-Department $User.Department `
		-OfficePhone $User.OfficePhone `
		-Path $DepartOU `
		-AccountPassword $Password `
		-Enabled $true
	
	#Setting the group
	Add-ADGroupMember -Identity $GroupName -Members $SamAccountName
}