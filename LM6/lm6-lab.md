# Task 1
## Total services
235
## Total running services
94
## Total stopped services
142
## Example service names
ZTHELPER, WSearch, WlanSvc

# Task 2
## Top CPU-consuming process
MsMpEng
## Top memory-consuming process
MsMpEng

# Task 3
## One Error Event
### Event ID
8193
### Event Level
2
### Brief Description
Volume Shadow Copy Service error: Unexpected error calling rout...
## One Warning Event
### Event ID
226
### Event Level
3
### Brief Description
RDP_Sec: An error was encountered when transitioning from FSTAT...

# Task 4
## Number of tasks found (if any)
203
## Three task names
Proxy, Pre-staged app cleanup, CacheTask
## Task states
Ready, Disabled, Running

# Task 6
## Script Purpose
Generate a health check of the system that runs the script. It will give a report on what services, processes, event logs, and scheduled tasks are running on the system during the execution.
## Commands included
Get-Date, Out-File, Get-Service, Get-Process, Get-EventLog, Get-ScheduledTask
## Potential future improvements
Could add more information that can be gathered for the report. 