function Get-CurrencyCachePath {
    <#
    .SYNOPSIS
        Returns the path to the file used to cache exchange rates under the specified name.

    .DESCRIPTION
        The cache is kept in the user's profile rather than the module's own folder, as that might not be
        writable (e.g. when the module is installed for all users) and is replaced when the module is updated.
    #>
    [CmdletBinding()]
    param(
        # The name of the cache entry, e.g. 'USD', 'USDv6' or 'Crypto-BTC'.
        [Parameter(Mandatory)]
        [string]
        $Name
    )

    $Directory = Join-Path (Join-Path $HOME '.currencyconverter') 'cache'

    Join-Path $Directory "$Name.json"
}
