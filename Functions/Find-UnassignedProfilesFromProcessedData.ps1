function Find-UnassignedProfilesFromProcessedData {
    <#
    .SYNOPSIS
        Finds unassigned profiles from already processed profile data (for HTML report efficiency).

    .DESCRIPTION
        Analyzes profile data that has already been retrieved and processed to identify
        profiles without any assignments. This function does NOT make API calls.

    .PARAMETER Profiles
        Array of profile objects (both macOS and Mobile Device) with their assignment data already populated.
    #>
    param (
        [Parameter(Mandatory = $true)]
        [array]$Profiles
    )

    return @($Profiles | Where-Object {
        $null -ne $_ -and (
            [string]::IsNullOrWhiteSpace($_.AssignmentType) -or
            $_.AssignmentType -eq 'None'
        )
    })
}
