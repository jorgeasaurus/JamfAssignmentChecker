function Find-UnassignedProfilesFromProcessedData {
    <#
    .SYNOPSIS
        Finds unassigned profiles from already processed profile data (for HTML report efficiency).
    #>
    param (
        [Parameter(Mandatory = $true)]
        [array]$Profiles
    )
    
    $unassignedProfiles = @()
    
    foreach ($profile in $Profiles) {
        if ($null -eq $profile) { continue }

        $profileObject = if ($profile -is [hashtable]) { [pscustomobject]$profile } else { $profile }

        if ($profileObject.PSObject.Properties.Name -contains 'AssignmentType') {
            if ([string]::IsNullOrWhiteSpace($profileObject.AssignmentType) -or $profileObject.AssignmentType -eq 'None') {
                $unassignedProfiles += $profile
            }
            continue
        }

        $hasAssignments = $false

        if ($profileObject.Scope) {
            if ($profileObject.Type -eq "macOS Configuration Profile") {
                if ($profileObject.Scope.AllComputers -or
                    $profileObject.Scope.Computers.Count -gt 0 -or
                    $profileObject.Scope.ComputerGroups.Count -gt 0 -or
                    $profileObject.Scope.Users.Count -gt 0 -or
                    $profileObject.Scope.UserGroups.Count -gt 0) {
                    $hasAssignments = $true
                }
            } elseif ($profileObject.Type -eq "Mobile Device Configuration Profile") {
                if ($profileObject.Scope.AllMobileDevices -or
                    $profileObject.Scope.MobileDevices.Count -gt 0 -or
                    $profileObject.Scope.MobileDeviceGroups.Count -gt 0 -or
                    $profileObject.Scope.Users.Count -gt 0 -or
                    $profileObject.Scope.UserGroups.Count -gt 0) {
                    $hasAssignments = $true
                }
            }
        }

        if (-not $hasAssignments) {
            $profileId = if ($profileObject.PSObject.Properties.Name -contains 'Id') { $profileObject.Id } elseif ($profileObject.PSObject.Properties.Name -contains 'ID') { $profileObject.ID } else { $null }
            $profileType = if ($profileObject.Type) { $profileObject.Type } else { 'Configuration Profile' }

            $unassignedProfiles += @{
                Id             = $profileId
                ID             = $profileId
                Name           = $profileObject.Name
                Type           = $profileType
                AssignmentType = 'None'
                AssignedTo     = 'Not Assigned'
                Exclusions     = ''
            }
        }
    }
    
    return $unassignedProfiles
}
