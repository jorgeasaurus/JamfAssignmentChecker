function Find-UnassignedPoliciesFromProcessedData {
    <#
    .SYNOPSIS
        Finds unassigned policies from raw policy data (for HTML report efficiency).
    #>
    param (
        [Parameter(Mandatory = $true)]
        [array]$Policies
    )
    
    $unassignedPolicies = @()
    
    foreach ($policy in $Policies) {
        if ($null -eq $policy) { continue }

        $policyObject = if ($policy -is [hashtable]) { [pscustomobject]$policy } else { $policy }

        if ($policyObject.PSObject.Properties.Name -contains 'AssignmentType') {
            if ([string]::IsNullOrWhiteSpace($policyObject.AssignmentType) -or $policyObject.AssignmentType -eq 'None') {
                $unassignedPolicies += $policy
            }
            continue
        }

        $policyId = if ($policyObject.PSObject.Properties.Name -contains 'id') { $policyObject.id } elseif ($policyObject.PSObject.Properties.Name -contains 'ID') { $policyObject.ID } else { $null }
        if (-not $policyId) { continue }

        $policyDetails = Get-JamfPolicyDetails -PolicyId $policyId

        if ($policyDetails) {
            $hasAssignments = $false

            # Check for any assignments
            if ($policyDetails.scope.all_computers -eq "true" -or
                $policyDetails.scope.computers.computer -or
                $policyDetails.scope.computer_groups.computer_group) {
                $hasAssignments = $true
            }

            if (-not $hasAssignments) {
                $enabledState = $false
                if ($policyDetails.general -and $policyDetails.general.enabled -ne $null) {
                    $enabledState = [bool]$policyDetails.general.enabled
                }

                $unassignedPolicies += @{
                    Id             = $policyId
                    ID             = $policyId
                    Name           = if ($policyDetails.general.name) { $policyDetails.general.name } else { $policyObject.name }
                    Type           = 'Policy'
                    AssignmentType = 'None'
                    AssignedTo     = 'Not Assigned'
                    Exclusions     = ''
                    Enabled        = $enabledState
                }
            }
        }
    }
    
    return $unassignedPolicies
}
