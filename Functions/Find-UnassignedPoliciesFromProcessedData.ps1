function Find-UnassignedPoliciesFromProcessedData {
    <#
    .SYNOPSIS
        Finds unassigned policies from already processed policy data (for HTML report efficiency).

    .DESCRIPTION
        Analyzes policy data that has already been retrieved and processed to identify
        policies without any assignments. This function does NOT make API calls.

    .PARAMETER Policies
        Array of policy objects with their assignment data already populated.
    #>
    param (
        [Parameter(Mandatory = $true)]
        [array]$Policies
    )

    return @($Policies | Where-Object {
        $null -ne $_ -and (
            [string]::IsNullOrWhiteSpace($_.AssignmentType) -or
            $_.AssignmentType -eq 'None'
        )
    })
}
