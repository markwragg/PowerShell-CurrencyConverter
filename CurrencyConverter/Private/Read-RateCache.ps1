function Read-RateCache {
    <#
    .SYNOPSIS
        Returns the exchange rate data cached at the specified path, or nothing if there isn't any.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]
        $Path
    )

    if (Test-Path $Path) {
        try {
            Get-Content $Path -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
        }
        catch {
            # An unreadable cache file is treated as missing, so that it gets replaced.
            Write-Verbose "Ignoring unreadable cache file '$Path': $_"
        }
    }
}
