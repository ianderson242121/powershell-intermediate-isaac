# Tests
## Valid Menu Selection
Lets you select a menu option. It did. Pass
## Invalid Menu Selection
Tells the user that its invalid and puts you back in the menu. It did. Pass
## Valid onboarding CSV
Onboards employees with set properties. It did. Pass
## Duplicate employee
Will skip an employee if it already exists. It did with it outputting theres a duplication. Pass
## Invalid Department
Will ignore an employee that has a invalid department. It did. Pass
## Missing CSV
Will do nothing say the CSV is not found. It did. Pass
## Valid Employee Update
Will update employees based on the csv in input. It did. Pass
## Nonexistant employee
Will skip nonexistent employees. It did. Pass
## Employee offboarding
Will offboard an employee, will list info before about user and ask for confirmatiuon. cmorgan is now disabled, info showed before and did ask for confirmation. Pass
## Active Directory audit
Will give a report based on the summary of the Active Directory system. It provides the report based on the requirements. Pass
## Disk usage report
Provides a report based on disk usage with other information required. It provided it. Pass
## Windows health audit
Generates a report of system information running in the background. Had a problem of it not outputting, fixed. Issue was bad variable name. Now passes
## Modified JSON Configuration
Change processes to 7, will output 7 processes. Health check report adjusted to this new number for processes. Pass 