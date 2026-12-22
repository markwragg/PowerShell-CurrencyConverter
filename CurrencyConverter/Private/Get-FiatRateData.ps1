function Get-FiatRateData {
    <#
    .SYNOPSIS
        Returns the ExchangeRate-API response for a currency, from the cache if it is still current.

    .DESCRIPTION
        If the API can't be reached an error is written, and the expired cached rates (if any) are returned.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]
        $Currency,

        [string]
        $APIKey,

        # Returns the historical rates for this date. Requires an -APIKey. Not typed as [datetime], so that
        # callers can pass on their own -Date when it hasn't been specified.
        $Date
    )

    $Currency = $Currency.ToUpperInvariant()

    if ($Date) {
        $Cached = Get-CurrencyCachePath -Name "${Currency}_$($Date.ToString('yyyy-MM-dd', [cultureinfo]::InvariantCulture))v6"
        $APIUrl = "https://v6.exchangerate-api.com/v6/${APIKey}/history/${Currency}/$($Date.Year)/$($Date.Month)/$($Date.Day)"
    }
    elseif ($APIKey) {
        $Cached = Get-CurrencyCachePath -Name "${Currency}v6"
        $APIUrl = "https://v6.exchangerate-api.com/v6/${APIKey}/latest/${Currency}"
    }
    else {
        $Cached = Get-CurrencyCachePath -Name $Currency
        $APIUrl = "https://open.er-api.com/v6/latest/${Currency}"
    }

    $ExchangeRates = Read-RateCache -Path $Cached

    # Historical rates for a given date never change, so once cached they don't need to be refreshed.
    $NeedsRefresh = -not $ExchangeRates -or
        (-not $Date -and [datetime]::UtcNow -gt ($ExchangeRates.time_next_update_unix | ConvertFrom-UnixTime))

    if ($NeedsRefresh) {
        try {
            $ExchangeRates = Invoke-RestMethod $APIUrl -ErrorAction Stop

            if ($ExchangeRates) {
                Write-RateCache -Path $Cached -Data $ExchangeRates
            }
        }
        catch {
            Write-Error $_
        }
    }

    $ExchangeRates
}
