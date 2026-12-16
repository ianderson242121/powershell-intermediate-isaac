#Importing module
Import-Module ActiveDirectory

#Setting up our functions and variables
$ConfigPath = "$PSScriptRoot\toolkit-config.json"
$Config = Get-Content -Path $ConfigPath -Raw | ConvertFrom-Json
$Report = "$PSScriptRoot\Reports"

if (-not (Test-Path $Report)) {
    New-Item -Path $Report -ItemType Directory | Out-Null
}

#Onboard new employees section
function Invoke-EmployeeOnboarding {

    param (
        [string]$CsvPath = "$PSScriptRoot\Input\new-employees.csv"
    )

    if (-not (Test-Path $CsvPath)) {
        Write-Host "CSV file not found: $CsvPath"
        return
    }

    $Employees = Import-Csv -Path $CsvPath
    $Password = Read-Host "Enter new password for new employee accounts" -AsSecureString
    $Report = @()

    foreach ($Emp in $Employees) {
        $First = $Emp.FirstName.Trim()
        $Last = $Emp.LastName.Trim()
        $Dept = $Emp.Department.Trim()
        $Title = $Emp.Title.Trim()

        if (-not $First -or -not $Last -or -not $Dept -or -not $Title) {
            Write-Host "Skipping incomplete row: '$First $Last' (Dept: '$Dept')"
            $Report += [PSCustomObject]@{
                Username = "N/A"
                Department = $Dept
                Email = "N/A"
                Result = "Missing required fields"
            }
            continue
        }

        $Username = ($First.Substring(0, 1) + $Last).ToLower()
        $Email    = "$($First.ToLower()).$($Last.ToLower())@$($Config.EmailDomain)"

        $DeptConfig = $Config.Departments | Where-Object { $_.Name -eq $Dept }
        if (-not $DeptConfig) {
            Write-Host "Skipping $Username - Invalid department: $Dept"
            $Report += [PSCustomObject]@{
                Username = $Username
                Department = $Dept
                Email = $Email
                Result = "Invalid selection - Department not found."
            }
            continue
        }

        $ExistingUser = Get-ADUser -Filter "SamAccountName -eq '$Username'"
        if ($ExistingUser) {
            Write-Host "Skipping $Username - Account already exists."
            $Report += [PSCustomObject]@{
                Username = $Username
                Department = $Dept
                Email = $Email
                Result = "Already exists"
            }
            continue
        }

        New-ADUser -Name "$First $Last" `
                   -GivenName $First `
                   -Surname $Last `
                   -SamAccountName $Username `
                   -UserPrincipalName $Email `
                   -EmailAddress $Email `
                   -Department $Dept `
                   -Title $Title `
                   -Path $DeptConfig.OU `
                   -AccountPassword $Password `
                   -Enabled $true

        Add-ADGroupMember -Identity $DeptConfig.Group -Members $Username

        $CreatedUser = Get-ADUser -Filter "SamAccountName -eq '$Username'"
        if ($CreatedUser) {
            Write-Host "Created account for $Username ($Dept)"
            $Status = "Created"
        }
        else {
            Write-Host "Failed to verify account for $Username"
            $Status = "Failed"
        }

        $Report += [PSCustomObject]@{
            Username = $Username
            Department = $Dept
            Email = $Email
            Result = $Status
        }
    }

    $Report | Export-Csv -Path "$Report\onboarding-report.csv"
    Write-Host "Saved report to $Report\onboarding-report.csv"
}

#Update employees section
function Update-EmployeeAccounts {

    param (
        [string]$CsvPath = "$PSScriptRoot\Input\employee-updates.csv"
    )

    if (-not (Test-Path $CsvPath)) {
        Write-Host "CSV file not found: $CsvPath"
        return
    }

    $Updates = Import-Csv -Path $CsvPath
    $Report = @()

    foreach ($Row in $Updates) {
        $Username = $Row.Username.Trim()
        $NewTitle = $Row.Title.Trim()
        $NewPhone = $Row.OfficePhone.Trim()

        $User = Get-ADUser -Filter "SamAccountName -eq '$Username'"
        if (-not $User) {
            Write-Host "User '$Username' does not exist. Skipping."
            $Report += [PSCustomObject]@{
                Username = $Username
                Title = $NewTitle
                OfficePhone = $NewPhone
                Result = "User not found"
            }
            continue
        }

        # Apply property updates
        Set-ADUser -Identity $Username -Title $NewTitle -OfficePhone $NewPhone

        # Verify changes were applied
        $VerifiedUser = Get-ADUser -Identity $Username -Properties Title, OfficePhone
        if ($VerifiedUser.Title -eq $NewTitle -and $VerifiedUser.OfficePhone -eq $NewPhone) {
            Write-Host "Updated $Username successfully." -ForegroundColor Green
            $Status = "Updated"
        }
        else {
            Write-Host "Update verification failed for $Username." -ForegroundColor Red
            $Status = "Verification failed"
        }

        $Report += [PSCustomObject]@{
            Username = $Username
            Title = $VerifiedUser.Title
            OfficePhone = $VerifiedUser.OfficePhone
            Result = $Status
        }
    }

    $Report | Export-Csv -Path "$Report\employee-updates-report.csv" -NoTypeInformation
    Write-Host "Saved report to $Report\employee-updates-report.csv"    
}

#Offboard an employee section
function Invoke-EmployeeOffboarding {

    param (
        [string]$Username
    )

    if (-not $Username) {
        $Username = (Read-Host "Enter username to offboard (e.g., cmorgan)").Trim()
    }

    $User = Get-ADUser -Filter "SamAccountName -eq '$Username'" -Properties Department, Title, Enabled -ErrorAction SilentlyContinue
    if (-not $User) {
        Write-Host "User '$Username' not found."
        return
    }

    $Groups = (Get-ADPrincipalGroupMembership -Identity $Username).Name -join "; "
    $PreviousStatus = if ($User.Enabled) { "Enabled" } else { "Disabled" }

    Write-Host "`nName:      $($User.Name)"
    Write-Host "Username:    $($User.SamAccountName)"
    Write-Host "Department:  $($User.Department)"
    Write-Host "Status:      $PreviousStatus"
    Write-Host "Groups:      $Groups"

    $Confirm = Read-Host "`nConfirm disabling account '$Username'? (Y/N)"
    if ($Confirm -ne "Y" -and $Confirm -ne "y") {
        Write-Host "Cancelling offboarding."
        return
    }

    Disable-ADAccount -Identity $Username

    $UpdatedUser = Get-ADUser -Identity $Username -Properties Department, Enabled
    $CurrentStatus = if ($UpdatedUser.Enabled) { "Enabled" } else { "Disabled" }
    Write-Host "Account '$Username' is now $CurrentStatus."

    $Report = [PSCustomObject]@{
        Username = $UpdatedUser.SamAccountName
        Department = $UpdatedUser.Department
        PreviousStatus = $PreviousStatus
        CurrentStatus = $CurrentStatus
        GroupMemberships = $Groups
        Date = (Get-Date -Format "yyyy-MM-dd")
    }

    $Report | Export-Csv -Path "$Report\offboarding-report.csv"
    Write-Host "Saved report to $Report\offboarding-report.csv"
}

#Active Directory Audit Section
function Invoke-ActiveDirectoryAudit {
    $AllUsers = Get-ADUser -Filter * -Properties Department, EmailAddress, OfficePhone, Enabled

    $DisabledUsers = $AllUsers | Where-Object { $_.Enabled -eq $false } | Select-Object `
        @{Name = "Username"; Expression = { $_.SamAccountName } },
        Name,
        Department

    $IncompleteUsers = @()
    foreach ($User in $AllUsers) {
        $Missing = @()
        if (-not $User.Department) { $Missing += "Department" }
        if (-not $User.EmailAddress) { $Missing += "EmailAddress" }
        if (-not $User.OfficePhone) { $Missing += "OfficePhone" }

        if ($Missing.Count -gt 0) {
            $IncompleteUsers += [PSCustomObject]@{
                Username = $User.SamAccountName
                MissingProperties = ($Missing -join "; ")
            }
        }
    }

    $SecurityGroups = Get-ADGroup -Filter "GroupCategory -eq 'Security'"
    $EmptyGroups = @()
    foreach ($Group in $SecurityGroups) {
        $Members = Get-ADGroupMember -Identity $Group.Name
        if ($Members.Count -eq 0) {
            $EmptyGroups += [PSCustomObject]@{
                GroupName = $Group.Name
            }
        }
    }

    $Computers = Get-ADComputer -Filter * -Properties OperatingSystem | Select-Object `
        @{Name = "ComputerName"; Expression = { $_.Name } },
        OperatingSystem

    $DisabledUsers | Export-Csv -Path "$Report\disabled-users.csv"
    $IncompleteUsers | Export-Csv -Path "$Report\incomplete-users.csv"
    $EmptyGroups | Export-Csv -Path "$Report\empty-groups.csv"
    $Computers | Export-Csv -Path "$Report\computer-inventory.csv"

    $DomainName = (Get-ADDomain).DNSRoot
    $EnabledUsers = $AllUsers | Where-Object { $_.Enabled -eq $true }

    $Summary = [PSCustomObject]@{
        ReportDate = (Get-Date -Format "yyyy-MM-dd")
        Domain = $DomainName
        TotalUsers = $AllUsers.Count
        EnabledUsers = $EnabledUsers.Count
        DisabledUsers = $DisabledUsers.Count
        IncompleteUsers = $IncompleteUsers.Count
        EmptySecurityGroups = $EmptyGroups.Count
        TotalComputers = $Computers.Count
    }

    $Summary | ConvertTo-Json | Out-File -FilePath "$Report\ad-audit-summary.json"
    Write-Host "AD Audit complete. Reports saved to $Report"
}

#Disk Usage Section
function Get-DiskReport {
    param (
        [string]$ComputerName = $env:COMPUTERNAME
    )

    $MinFree = $Config.HealthCheck.MinimumFreeDiskPercent
    $Disks = Get-CimInstance -ClassName Win32_LogicalDisk -ComputerName $ComputerName -Filter "DriveType = 3"
    $Report = @()

    foreach ($Disk in $Disks) {
        $TotalGB = [math]::Round($Disk.Size / 1GB, 2)
        $FreeGB = [math]::Round($Disk.FreeSpace / 1GB, 2)
        $PercentFree = [math]::Round(($Disk.FreeSpace / $Disk.Size) * 100, 2)

        if ($PercentFree -lt $MinFree) {
            $Status = "Below Minimum ($MinFree%)"
        }
        else {
            $Status = "OK"
        }

        $Report += [PSCustomObject]@{
            ComputerName = $ComputerName
            Drive = $Disk.DeviceID
            TotalGB = $TotalGB
            FreeGB = $FreeGB
            PercentFree = $PercentFree
            Status = $Status
        }
    }

    $Report | Export-Csv -Path "$Report\disk-report.csv"
    Write-Host "Saved report to $Report\disk-report.csv"
}

#Health Audit portion
function Invoke-WindowsHealthAudit {
    $Report = "$Report\windows-health-check.txt"
    $Date = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $ProcCount = $Config.HealthCheck.ProcessCount
    $EvtCount = $Config.HealthCheck.EventCount

    "=========================================" | Out-File $Report
    "WINDOWS HEALTH AUDIT REPORT"              | Out-File $Report -Append
    "Computer Name: $env:COMPUTERNAME"         | Out-File $Report -Append
    "Report Date:   $Date"                     | Out-File $Report -Append
    "=========================================" | Out-File $Report -Append

    "`nSERVICES" | Out-File $Report -Append
    Get-Service | Select-Object Name, Status, StartType | Format-Table -AutoSize | Out-String | Out-File $Report -Append

    "`nTOP $ProcCount PROCESSES (BY CPU)" | Out-File $Report -Append
    Get-Process | Sort-Object CPU -Descending | Select-Object -First $ProcCount Name, Id, CPU | Format-Table -AutoSize | Out-String | Out-File $Report -Append

    "`nRECENT $EvtCount SYSTEM ERRORS & WARNINGS" | Out-File $Report -Append
    Get-WinEvent -FilterHashtable @{LogName = 'System'; Level = 2, 3} -MaxEvents $EvtCount -ErrorAction SilentlyContinue |
        Select-Object TimeCreated, Id, LevelDisplayName, Message | Format-Table -AutoSize | Out-String | Out-File $Report -Append

    "`nREADY SCHEDULED TASKS" | Out-File $Report -Append
    Get-ScheduledTask | Where-Object { $_.State -eq 'Ready' } | Select-Object TaskName, State | Format-Table -AutoSize | Out-String | Out-File $Report -Append

    Write-Host "Saved report to $Report"
}

#The toolkit interface when starting the script
while ($true) {
    $Today = Get-Date -Format "MM/dd/yyyy"

    Write-Host "`n====================================="
    Write-Host "SYSTEMS ADMINISTRATION TOOLKIT"
    Write-Host "====================================="
    Write-Host "Organization:  $($Config.Organization)"
    Write-Host "Administrator: $env:USERNAME"
    Write-Host "Date:          $Today"
    Write-Host ""
    Write-Host "ACTIVE DIRECTORY ADMINISTRATION"
    Write-Host "[1] Onboard New Employees"
    Write-Host "[2] Update Existing Employees"
    Write-Host "[3] Offboard an Employee"
    Write-Host "[4] Generate Active Directory Audit"
    Write-Host ""
    Write-Host "WINDOWS SYSTEM ADMINISTRATION"
    Write-Host "[5] Generate Disk Usage Report"
    Write-Host "[6] Perform Windows Health Audit"
    Write-Host ""
    Write-Host "[0] Exit Toolkit"

    $Choice = Read-Host "`nSelect an choice (0 - 6)"

    switch ($Choice) {
        "1" { Invoke-EmployeeOnboarding }
        "2" { Update-EmployeeAccounts }
        "3" { Invoke-EmployeeOffboarding }
        "4" { Invoke-ActiveDirectoryAudit }
        "5" {
            $Computer = Read-Host "Enter a computer name for the report, default selection is your own computer"
            if ($Computer) {
                Get-DiskReport -ComputerName $Computer
            }
            else {
                Get-DiskReport
            }
        }
        "6" { Invoke-WindowsHealthAudit }
        "0" {
            Write-Host "Closing toolkit."
            break
        }
        default {
            Write-Host "Invalid, choose a valid choice (0 - 6)."
        }
    }

    if ($Choice -eq "0") {
        break
    }
}