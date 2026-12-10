# Task 1
## Username Created
jbennett "aka Jordan Bennet
## OU location
IT and Departments
## Command Used
New-ADUser

# Task 2
## Accounts corrected
7
## Information Added
Correct departments and office phone numbers.
## Commands used
Get-ADUser
Set-ADUser
[string]::IsNullOrWhiteSpace()
-match
.Trim().ToLower()
Write-Host

# Task 3
## Users corrected
3
## Original Value
Unknown
ITT
Finanace
## Updated Value
IT

# Task 4
## User Added
jbennett
## User removed
svc_backup
## Commands used
Add-ADGroupMember
Get-ADGroupMember
Remove-ADGroupMember

# Task 5
## Current Membership
svc_backup belonged to ServerAdmins
## Action Taken
Removed from the group
## Commands used
Remove-ADGroupMember
## Why?
A backup account should only have the permissions they need, granting total admin creates risk if it were to be compromised.

# Task 6
## Commands used
Disable-ADAccount
