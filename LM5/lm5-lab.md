# Task 1
## Employee Count
15
## Columns Identified 
6
## Departments Identified
6 departments. IT, HR, Finance, Marketing, Operations, Executive

# Task 2
## Number of Accounts created
14, Jordan Bennett was made from the workshop lab. Should already have the requirements
## Commands used
Import-Csv, foreach, New-ADUser
## Any errors encountered
The data given wasn't parsed right for the script, had to correct it. 

# Task 3
## Groups Used
IT_Users, HR_Users, Finance_Users, Marketing_Users, Operations_Users, Executive_Users
## Number of users assigned
15
## Commands used
Import-Csv, foreach, Add-ADGroupMember

# Task 4
## Number of users updated
10
## Fields Modified
Department, Title, Office Phone
## Commands used
Import-Module ActiveDirectory, Import-Csv, foreach, Set-ADUser

# Task 6
## Script Purpose
To automate user creation and group assignment. For any new employees, you can use this script to set them up. 
## Commands included
Import-Module ActiveDirectory, Import-Csv, foreach, New-ADUser, Add-ADGroupMember
## Potential Future Improvements
Instead of having to edit $CSVFile in the script yourself, I want the script to ask you for the destination instead and it will update the function itself. 
