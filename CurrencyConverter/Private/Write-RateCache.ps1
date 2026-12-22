function Write-RateCache {
    <#
    .SYNOPSIS
        Caches exchange rate data at the specified path. Failing to do so is only a warning, as the rates
        themselves can still be used.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]
        $Path,

        [Parameter(Mandatory)]
        $Data
    )

    try {
        $Directory = Split-Path $Path -Parent

        if (-not (Test-Path $Directory)) {
            New-Item -ItemType Directory -Path $Directory -Force -ErrorAction Stop | Out-Null
        }

        $Data | ConvertTo-Json | Out-File $Path -Force -ErrorAction Stop
    }
    catch {
        Write-Warning "Could not cache the exchange rates: $_"
    }
}
