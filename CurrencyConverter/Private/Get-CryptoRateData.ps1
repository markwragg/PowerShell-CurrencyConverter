function Get-CryptoRateData {
    <#
    .SYNOPSIS
        Returns the Coinbase exchange rate data for a currency, from the cache if it is still current.

    .DESCRIPTION
        If the API can't be reached an error is written, and the expired cached rates (if any) are returned.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]
        $Currency,

        # Number of seconds to cache a newly retrieved result for. It is not cached if this is 0.
        [int]
        $CacheSeconds = 0
    )

    $Currency = $Currency.ToUpperInvariant()
    $Cached = Get-CurrencyCachePath -Name "Crypto-${Currency}"
    $APIUrl = "https://api.coinbase.com/v2/exchange-rates?currency=${Currency}"

    $ExchangeRates = Read-RateCache -Path $Cached

    # Compared as UTC, as Windows PowerShell and PowerShell 7 read dates back from JSON in different time zones.
    $NeedsRefresh = -not $ExchangeRates.Expires -or
        [datetime]::UtcNow -gt ([datetime]$ExchangeRates.Expires).ToUniversalTime()

    if ($NeedsRefresh) {
        try {
            $ExchangeRates = (Invoke-RestMethod $APIUrl -ErrorAction Stop).data

            if ($ExchangeRates -and $CacheSeconds -gt 0) {
                $ExchangeRates | Add-Member -NotePropertyName Expires -NotePropertyValue (Get-Date).AddSeconds($CacheSeconds) -Force
                Write-RateCache -Path $Cached -Data $ExchangeRates
            }
        }
        catch {
            Write-Error $_
        }
    }

    $ExchangeRates
}
