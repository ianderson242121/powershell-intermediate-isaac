# Toolkit Purpose
Provide assistance to everyday certain tasks that involve Active Directory and Windows System Administration. Such capabilties is onboarding and offboarding employees, and generating reports like disk usage and audits.

# System Requirements and Prerequisites
Requires windows and powershell. Active directory is a must imported module which already is imported in the script. Without it, script functionality in some areas could fall apart. Toolkit-config.json must exist in the "Capstone" directory. 

# Instructions for executing the toolkit
First have your terminal lined up in the directory of the script. Once you do that, enter ".\SysAdminToolkit". You will be prompted to select certain actions regarding Active Directory and Windows System Administration. Choose your option following the number system, 0 - 6. Regarding employee actions, ensure you have the necessary files in input before proceeding. With offboarding, you must enter the username of the employee. Each action completed will bring you back to the menu of the toolkit, if you wish to exit, enter 0. 

# Description of Available Functions
## Onboard New Employees
- Like the title, you can onboard new employees based on the csv you provide in the input folder.
## Update Existing Employees
- Like the title, you can update existing employees through a csv you provide in the input folder.
## Offboard an employee
- Like the title, you can offboard an employee. It requires the usersname from your input and confirmation before proceeding.
## Generate Active Directory Audit
- This function will provide you a list that looks like this... 
- "ReportDate":  "2026-12-16",
    "Domain":  "nwtc.local",
    "TotalUsers":  112,
    "EnabledUsers":  106,
    "DisabledUsers":  6,
    "IncompleteUsers":  13,
    "EmptySecurityGroups":  41,
    "TotalComputers":  48
## Generate Disk Usage Report
- This function will give you a list that looks like this...
- "DC01","C:","29.45","2.19","7.44","Below Minimum (20%)"
## Perform Windows Health Audit
- This function will give you a list of what's happening in the background of a system. It provides processes, services, as well as other information you may find interesting. 

# Instructions for modifying the JSON configuration
Go into the provided toolkit-config.json, there you'll see properties you can edit or add. You may add more groups and OUs for departments, or you could add more events captured. Edit and then save. 

# Description of input files and generated reports
Like the above answers for each function, each have their own purpose in terms of the reports. The input files that you give should be in a structured format like in the example already there. There is a format you must follow, review the csvs in regards to future updates and new employees. If you needed to add more, just edit the file and keep the structure the same. The generated reports that are given from the scripts will be thrown into the reports folder. You can navigate to that foldert to view it. Each report is based on a function from the script.

# Known limitations
Passwords are supplied across the board instead of one by one. Reports are on a fixed name basis, if you want to edit the file, you must do so yourself. 