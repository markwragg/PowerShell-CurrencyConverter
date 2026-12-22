function Get-CryptoExchangeRate {
    <#
    .SYNOPSIS
        Returns all crypto exchange rates for a specified currency, or a specified exchange rate between two currencies.

    .DESCRIPTION
        Uses the Coin Base API (https://api.coinbase.com/v2/exchange-rates) to perform currency conversions.
        Caches the conversion rates for the specified currency for a number of seconds if -CacheSeconds is specified.

    .PARAMETER Currency
        The currency to return exchange rates for. (Alias: From) Defaults to the value saved with
        Set-CurrencyDefault -From, if any.

    .PARAMETER To
        The currency to return the exchange rate to (from the currency specified as -Currency or -From).
        Defaults to the value saved with Set-CurrencyDefault -To, if any.

    .PARAMETER Rates
        Switch: Use to return just the exchange rates for a specified currency.

    .PARAMETER CacheSeconds
        Number of seconds to cache the result. Default: 0.

    .INPUTS
        Currency codes can be provided via the pipeline.

    .EXAMPLE
        Get-CryptoExchangeRate -Currency BTC

        Description
        -----------
        Returns the exchange rates for Bitcoin as a PowerShell object.

    .EXAMPLE
        Get-CryptoExchangeRate -Currency BTC -Rates

        Description
        -----------
        Returns all exchange rates for Bitcoin.
    
    .EXAMPLE
        Get-CryptoExchangeRate -From USD -To BTC

        Description
        -----------
        Returns the exchange rate from US Dollar to Bitcoin, example result: 0.0000149456903504

    .EXAMPLE
        'BTC','ETH' | Get-CryptoExchangeRate

        Description
        -----------
        Returns the exchange rates for Bitcoin and Ether as PowerShell objects.

    .EXAMPLE
        Set-CurrencyDefault -From USD -To BTC
        Get-CryptoExchangeRate

        Description
        -----------
        Saves USD/BTC as the default currencies, then returns the exchange rate from US Dollar to Bitcoin without needing to specify -Currency/-To.

    .LINK
        https://github.com/markwragg/PowerShell-CurrencyConverter/wiki/Get-CryptoExchangeRate
    #>
    [CmdletBinding(DefaultParameterSetName = 'ToRate')]
    [OutputType([pscustomobject])]
    [OutputType([pscustomobject], ParameterSetName = ('Rates'))]
    [OutputType([double], ParameterSetName = ('ToRate'))]
    param(
        [validateset('00', '1INCH', 'AAVE', 'ABT', 'ACH', 'ACS', 'ADA', 'AED', 'AERGO', 'AERO', 'AFN', 'AGLD', 'AIOZ', 'AKT', 'ALCX', 'ALEPH', 'ALGO', 'ALICE', 'ALL', 'AMD', 'AMP', 'ANG', 'ANKR', 'ANT', 'AOA', 'APE', 'API3', 'APT', 'ARB', 'ARKM', 'ARPA', 'ARS', 'ASM', 'AST', 'ATA', 'ATOM', 'AUCTION', 'AUD', 'AUDIO', 'AURORA', 'AVAX', 'AVT', 'AWG', 'AXL', 'AXS', 'AZN', 'BADGER', 'BAL', 'BAM', 'BAND', 'BAT', 'BBD', 'BCH', 'BDT', 'BGN', 'BHD', 'BICO', 'BIF', 'BIGTIME', 'BIT', 'BLUR', 'BLZ', 'BMD', 'BND', 'BNT', 'BOB', 'BOBA', 'BOND', 'BONK', 'BRL', 'BSD', 'BTC', 'BTN', 'BTRST', 'BUSD', 'BWP', 'BYN', 'BZD', 'C98', 'CAD', 'CBETH', 'CDF', 'CELR', 'CGLD', 'CHF', 'CHZ', 'CLP', 'CLV', 'CNY', 'COMP', 'COP', 'COTI', 'COVAL', 'CRC', 'CRO', 'CRPT', 'CRV', 'CTSI', 'CTX', 'CUP', 'CVC', 'CVE', 'CVX', 'CZK', 'DAI', 'DAR', 'DASH', 'DDX', 'DESO', 'DEXT', 'DIA', 'DIMO', 'DJF', 'DKK', 'DNT', 'DOGE', 'DOP', 'DOT', 'DREP', 'DRIFT', 'DYP', 'DZD', 'EGLD', 'EGP', 'ELA', 'ENJ', 'ENS', 'EOS', 'ERN', 'ETB', 'ETC', 'ETH', 'EUR', 'EUROC', 'FARM', 'FET', 'FIDA', 'FIL', 'FIS', 'FJD', 'FKP', 'FLOW', 'FLR', 'FORT', 'FORTH', 'FOX', 'FX', 'GAL', 'GALA', 'GBP', 'GEL', 'GFI', 'GHS', 'GHST', 'GIP', 'GLM', 'GMD', 'GMT', 'GNF', 'GNO', 'GNT', 'GODS', 'GRT', 'GST', 'GTC', 'GTQ', 'GUSD', 'GYD', 'GYEN', 'HBAR', 'HFT', 'HIGH', 'HKD', 'HNL', 'HNT', 'HONEY', 'HOPR', 'HRK', 'HTG', 'HUF', 'ICP', 'IDEX', 'IDR', 'ILS', 'ILV', 'IMX', 'INDEX', 'INJ', 'INR', 'INV', 'IOTX', 'IQD', 'IRR', 'ISK', 'JASMY', 'JMD', 'JOD', 'JPY', 'JTO', 'JUP', 'KARRAT', 'KAVA', 'KEEP', 'KES', 'KGS', 'KHR', 'KMF', 'KNC', 'KRL', 'KRW', 'KSM', 'KWD', 'KYD', 'KZT', 'LAK', 'LBP', 'LCX', 'LDO', 'LINK', 'LIT', 'LKR', 'LOKA', 'LOOM', 'LPT', 'LQTY', 'LRC', 'LRD', 'LSETH', 'LSL', 'LTC', 'LYD', 'MAD', 'MAGIC', 'MANA', 'MASK', 'MATH', 'MATIC', 'MCO2', 'MDL', 'MDT', 'MEDIA', 'METIS', 'MGA', 'MINA', 'MIR', 'MKD', 'MKR', 'MLN', 'MMK', 'MNDE', 'MNT', 'MOBILE', 'MONA', 'MOP', 'MPL', 'MRU', 'MSOL', 'MTL', 'MULTI', 'MUR', 'MUSD', 'MUSE', 'MVR', 'MWK', 'MXC', 'MXN', 'MYR', 'MZN', 'NAD', 'NCT', 'NEAR', 'NEON', 'NEST', 'NGN', 'NIO', 'NKN', 'NMR', 'NOK', 'NPR', 'NU', 'NZD', 'OCEAN', 'OGN', 'OMG', 'OMNI', 'OMR', 'ONDO', 'OOKI', 'OP', 'ORCA', 'ORN', 'OSMO', 'OXT', 'PAB', 'PAX', 'PEN', 'PERP', 'PGK', 'PHP', 'PKR', 'PLA', 'PLN', 'PLU', 'PNG', 'POLS', 'POLY', 'POND', 'POWR', 'PRIME', 'PRO', 'PRQ', 'PUNDIX', 'PYG', 'PYR', 'PYUSD', 'QAR', 'QI', 'QNT', 'QSP', 'QUICK', 'RAD', 'RAI', 'RARE', 'RARI', 'RBN', 'REN', 'RENDER', 'REP', 'REQ', 'RGT', 'RLC', 'RLY', 'RNDR', 'RON', 'RONIN', 'ROSE', 'RPL', 'RSD', 'RUB', 'RWF', 'SAFE', 'SAND', 'SAR', 'SBD', 'SCR', 'SDG', 'SEAM', 'SEI', 'SEK', 'SGD', 'SHDW', 'SHIB', 'SHP', 'SHPING', 'SKL', 'SNT', 'SNX', 'SOL', 'SOS', 'SPA', 'SPELL', 'SRD', 'SSP', 'STG', 'STORJ', 'STRK', 'STX', 'SUI', 'SUKU', 'SUPER', 'SUSHI', 'SWFTC', 'SYLO', 'SYN', 'SYP', 'SZL', 'T', 'TBTC', 'THB', 'TIA', 'TIME', 'TJS', 'TMT', 'TND', 'TNSR', 'TONE', 'TOP', 'TRAC', 'TRB', 'TRIBE', 'TRU', 'TRY', 'TTD', 'TVK', 'TWD', 'TZS', 'UAH', 'UGX', 'UMA', 'UNFI', 'UNI', 'UPI', 'USD', 'USDC', 'USDT', 'UST', 'UYU', 'UZS', 'VARA', 'VELO', 'VES', 'VET', 'VGX', 'VND', 'VOXEL', 'VTHO', 'VUV', 'WAMPL', 'WAXL', 'WBTC', 'WCFG', 'WLUNA', 'WST', 'XAF', 'XCD', 'XCN', 'XLM', 'XMON', 'XOF', 'XPF', 'XRP', 'XTZ', 'XYO', 'YER', 'YFI', 'YFII', 'ZAR', 'ZEC', 'ZEN', 'ZETA', 'ZMW', 'ZRX')]
        [parameter(ValueFromPipeline, ValueFromPipelineByPropertyName, Position = 0)]
        [alias('From')]
        [string]
        $Currency = (Get-CurrencyDefaultValue -Name 'From'),

        [validateset('00', '1INCH', 'AAVE', 'ABT', 'ACH', 'ACS', 'ADA', 'AED', 'AERGO', 'AERO', 'AFN', 'AGLD', 'AIOZ', 'AKT', 'ALCX', 'ALEPH', 'ALGO', 'ALICE', 'ALL', 'AMD', 'AMP', 'ANG', 'ANKR', 'ANT', 'AOA', 'APE', 'API3', 'APT', 'ARB', 'ARKM', 'ARPA', 'ARS', 'ASM', 'AST', 'ATA', 'ATOM', 'AUCTION', 'AUD', 'AUDIO', 'AURORA', 'AVAX', 'AVT', 'AWG', 'AXL', 'AXS', 'AZN', 'BADGER', 'BAL', 'BAM', 'BAND', 'BAT', 'BBD', 'BCH', 'BDT', 'BGN', 'BHD', 'BICO', 'BIF', 'BIGTIME', 'BIT', 'BLUR', 'BLZ', 'BMD', 'BND', 'BNT', 'BOB', 'BOBA', 'BOND', 'BONK', 'BRL', 'BSD', 'BTC', 'BTN', 'BTRST', 'BUSD', 'BWP', 'BYN', 'BZD', 'C98', 'CAD', 'CBETH', 'CDF', 'CELR', 'CGLD', 'CHF', 'CHZ', 'CLP', 'CLV', 'CNY', 'COMP', 'COP', 'COTI', 'COVAL', 'CRC', 'CRO', 'CRPT', 'CRV', 'CTSI', 'CTX', 'CUP', 'CVC', 'CVE', 'CVX', 'CZK', 'DAI', 'DAR', 'DASH', 'DDX', 'DESO', 'DEXT', 'DIA', 'DIMO', 'DJF', 'DKK', 'DNT', 'DOGE', 'DOP', 'DOT', 'DREP', 'DRIFT', 'DYP', 'DZD', 'EGLD', 'EGP', 'ELA', 'ENJ', 'ENS', 'EOS', 'ERN', 'ETB', 'ETC', 'ETH', 'EUR', 'EUROC', 'FARM', 'FET', 'FIDA', 'FIL', 'FIS', 'FJD', 'FKP', 'FLOW', 'FLR', 'FORT', 'FORTH', 'FOX', 'FX', 'GAL', 'GALA', 'GBP', 'GEL', 'GFI', 'GHS', 'GHST', 'GIP', 'GLM', 'GMD', 'GMT', 'GNF', 'GNO', 'GNT', 'GODS', 'GRT', 'GST', 'GTC', 'GTQ', 'GUSD', 'GYD', 'GYEN', 'HBAR', 'HFT', 'HIGH', 'HKD', 'HNL', 'HNT', 'HONEY', 'HOPR', 'HRK', 'HTG', 'HUF', 'ICP', 'IDEX', 'IDR', 'ILS', 'ILV', 'IMX', 'INDEX', 'INJ', 'INR', 'INV', 'IOTX', 'IQD', 'IRR', 'ISK', 'JASMY', 'JMD', 'JOD', 'JPY', 'JTO', 'JUP', 'KARRAT', 'KAVA', 'KEEP', 'KES', 'KGS', 'KHR', 'KMF', 'KNC', 'KRL', 'KRW', 'KSM', 'KWD', 'KYD', 'KZT', 'LAK', 'LBP', 'LCX', 'LDO', 'LINK', 'LIT', 'LKR', 'LOKA', 'LOOM', 'LPT', 'LQTY', 'LRC', 'LRD', 'LSETH', 'LSL', 'LTC', 'LYD', 'MAD', 'MAGIC', 'MANA', 'MASK', 'MATH', 'MATIC', 'MCO2', 'MDL', 'MDT', 'MEDIA', 'METIS', 'MGA', 'MINA', 'MIR', 'MKD', 'MKR', 'MLN', 'MMK', 'MNDE', 'MNT', 'MOBILE', 'MONA', 'MOP', 'MPL', 'MRU', 'MSOL', 'MTL', 'MULTI', 'MUR', 'MUSD', 'MUSE', 'MVR', 'MWK', 'MXC', 'MXN', 'MYR', 'MZN', 'NAD', 'NCT', 'NEAR', 'NEON', 'NEST', 'NGN', 'NIO', 'NKN', 'NMR', 'NOK', 'NPR', 'NU', 'NZD', 'OCEAN', 'OGN', 'OMG', 'OMNI', 'OMR', 'ONDO', 'OOKI', 'OP', 'ORCA', 'ORN', 'OSMO', 'OXT', 'PAB', 'PAX', 'PEN', 'PERP', 'PGK', 'PHP', 'PKR', 'PLA', 'PLN', 'PLU', 'PNG', 'POLS', 'POLY', 'POND', 'POWR', 'PRIME', 'PRO', 'PRQ', 'PUNDIX', 'PYG', 'PYR', 'PYUSD', 'QAR', 'QI', 'QNT', 'QSP', 'QUICK', 'RAD', 'RAI', 'RARE', 'RARI', 'RBN', 'REN', 'RENDER', 'REP', 'REQ', 'RGT', 'RLC', 'RLY', 'RNDR', 'RON', 'RONIN', 'ROSE', 'RPL', 'RSD', 'RUB', 'RWF', 'SAFE', 'SAND', 'SAR', 'SBD', 'SCR', 'SDG', 'SEAM', 'SEI', 'SEK', 'SGD', 'SHDW', 'SHIB', 'SHP', 'SHPING', 'SKL', 'SNT', 'SNX', 'SOL', 'SOS', 'SPA', 'SPELL', 'SRD', 'SSP', 'STG', 'STORJ', 'STRK', 'STX', 'SUI', 'SUKU', 'SUPER', 'SUSHI', 'SWFTC', 'SYLO', 'SYN', 'SYP', 'SZL', 'T', 'TBTC', 'THB', 'TIA', 'TIME', 'TJS', 'TMT', 'TND', 'TNSR', 'TONE', 'TOP', 'TRAC', 'TRB', 'TRIBE', 'TRU', 'TRY', 'TTD', 'TVK', 'TWD', 'TZS', 'UAH', 'UGX', 'UMA', 'UNFI', 'UNI', 'UPI', 'USD', 'USDC', 'USDT', 'UST', 'UYU', 'UZS', 'VARA', 'VELO', 'VES', 'VET', 'VGX', 'VND', 'VOXEL', 'VTHO', 'VUV', 'WAMPL', 'WAXL', 'WBTC', 'WCFG', 'WLUNA', 'WST', 'XAF', 'XCD', 'XCN', 'XLM', 'XMON', 'XOF', 'XPF', 'XRP', 'XTZ', 'XYO', 'YER', 'YFI', 'YFII', 'ZAR', 'ZEC', 'ZEN', 'ZETA', 'ZMW', 'ZRX')]
        [parameter(ValueFromPipelineByPropertyName, ParameterSetName = 'ToRate')]
        [string]
        $To = (Get-CurrencyDefaultValue -Name 'To'),

        [parameter(ValueFromPipelineByPropertyName, ParameterSetName = 'Rates')]
        [switch]
        $Rates,

        [validaterange(0, [int]::MaxValue)]
        $CacheSeconds = 0
    )
    process {
        if (-not $Currency) {
            Write-Error "A -Currency (or -From) is required. Specify it explicitly, or save a default with Set-CurrencyDefault -From."
            return
        }

        $ExchangeRates = Get-CryptoRateData -Currency $Currency -CacheSeconds $CacheSeconds

        if ($ExchangeRates) {

            if ($Rates) {
                $ExchangeRates.rates
            }
            elseif ($To) {
                $Rate = $ExchangeRates.rates.$To

                # The API returns rates as strings, which would otherwise be compared as text by the caller.
                if ($null -ne $Rate) {
                    [double]$Rate
                }
            }
            else {
                $ExchangeRates
            }
        }
        else {
            Write-Error "Failed to retrieve rates for $Currency."
        }
    }
}