function Convert-CryptoCurrency {
    <#
    .SYNOPSIS
        Converts a decimal value between specified crypto and/or non-crypto currencies

    .DESCRIPTION
        Uses the Coin Base API (https://api.coinbase.com/v2/exchange-rates) to perform currency conversions.
        Caches the conversion rates for the specified currency for a number of seconds if -CacheSeconds is specified.

    .PARAMETER Value
        The amount you want to convert between currencies.

    .PARAMETER From
        The currency to convert from. Defaults to the value saved with Set-CurrencyDefault -From, if any.

    .PARAMETER To
        The currency to convert to. Defaults to the value saved with Set-CurrencyDefault -To, if any.

    .PARAMETER CacheSeconds
        Number of seconds to cache the result. Default: 0.

    .INPUTS
        A numerical value, can be provided via the pipeline.

    .EXAMPLE
        100 | Convert-CryptoCurrency -From BTC -To ETH

        Description
        -----------
        Converts the value 100 (provided via the pipeline) from BTC (Bitcount) to ETH (Ether), example result: 2149.6130696474600

    .EXAMPLE
        Convert-CryptoCurrency -Value 100 -From ETH -To GBP

        Description
        -----------
        Converts the value 100 from ETH (Ether) to GBP (British Pound), example result: 245122.500

    .EXAMPLE
        Convert-CryptoCurrency -Value 1 -From BTC -To ETH | Format-Currency

        Description
        -----------
        Converts 1 BTC to ETH and pipes the result to Format-Currency, which picks up the destination currency (ETH) from the pipeline, example result: Ξ21.4961307

    .EXAMPLE
        Set-CurrencyDefault -From BTC -To ETH
        Convert-CryptoCurrency -Value 1

        Description
        -----------
        Saves BTC/ETH as the default currencies to convert between, then converts 1 BTC to ETH without needing to specify -From/-To.

    .LINK
        https://github.com/markwragg/PowerShell-CurrencyConverter/wiki/Convert-CryptoCurrency
    #>
    [cmdletbinding()]
    [OutputType([decimal])]
    param(
        [parameter(ValueFromPipeline, Mandatory, Position = 0)]
        [decimal]
        $Value,

        [validateset('00', '1INCH', 'AAVE', 'ABT', 'ACH', 'ACS', 'ADA', 'AED', 'AERGO', 'AERO', 'AFN', 'AGLD', 'AIOZ', 'AKT', 'ALCX', 'ALEPH', 'ALGO', 'ALICE', 'ALL', 'AMD', 'AMP', 'ANG', 'ANKR', 'ANT', 'AOA', 'APE', 'API3', 'APT', 'ARB', 'ARKM', 'ARPA', 'ARS', 'ASM', 'AST', 'ATA', 'ATOM', 'AUCTION', 'AUD', 'AUDIO', 'AURORA', 'AVAX', 'AVT', 'AWG', 'AXL', 'AXS', 'AZN', 'BADGER', 'BAL', 'BAM', 'BAND', 'BAT', 'BBD', 'BCH', 'BDT', 'BGN', 'BHD', 'BICO', 'BIF', 'BIGTIME', 'BIT', 'BLUR', 'BLZ', 'BMD', 'BND', 'BNT', 'BOB', 'BOBA', 'BOND', 'BONK', 'BRL', 'BSD', 'BTC', 'BTN', 'BTRST', 'BUSD', 'BWP', 'BYN', 'BZD', 'C98', 'CAD', 'CBETH', 'CDF', 'CELR', 'CGLD', 'CHF', 'CHZ', 'CLP', 'CLV', 'CNY', 'COMP', 'COP', 'COTI', 'COVAL', 'CRC', 'CRO', 'CRPT', 'CRV', 'CTSI', 'CTX', 'CUP', 'CVC', 'CVE', 'CVX', 'CZK', 'DAI', 'DAR', 'DASH', 'DDX', 'DESO', 'DEXT', 'DIA', 'DIMO', 'DJF', 'DKK', 'DNT', 'DOGE', 'DOP', 'DOT', 'DREP', 'DRIFT', 'DYP', 'DZD', 'EGLD', 'EGP', 'ELA', 'ENJ', 'ENS', 'EOS', 'ERN', 'ETB', 'ETC', 'ETH', 'EUR', 'EUROC', 'FARM', 'FET', 'FIDA', 'FIL', 'FIS', 'FJD', 'FKP', 'FLOW', 'FLR', 'FORT', 'FORTH', 'FOX', 'FX', 'GAL', 'GALA', 'GBP', 'GEL', 'GFI', 'GHS', 'GHST', 'GIP', 'GLM', 'GMD', 'GMT', 'GNF', 'GNO', 'GNT', 'GODS', 'GRT', 'GST', 'GTC', 'GTQ', 'GUSD', 'GYD', 'GYEN', 'HBAR', 'HFT', 'HIGH', 'HKD', 'HNL', 'HNT', 'HONEY', 'HOPR', 'HRK', 'HTG', 'HUF', 'ICP', 'IDEX', 'IDR', 'ILS', 'ILV', 'IMX', 'INDEX', 'INJ', 'INR', 'INV', 'IOTX', 'IQD', 'IRR', 'ISK', 'JASMY', 'JMD', 'JOD', 'JPY', 'JTO', 'JUP', 'KARRAT', 'KAVA', 'KEEP', 'KES', 'KGS', 'KHR', 'KMF', 'KNC', 'KRL', 'KRW', 'KSM', 'KWD', 'KYD', 'KZT', 'LAK', 'LBP', 'LCX', 'LDO', 'LINK', 'LIT', 'LKR', 'LOKA', 'LOOM', 'LPT', 'LQTY', 'LRC', 'LRD', 'LSETH', 'LSL', 'LTC', 'LYD', 'MAD', 'MAGIC', 'MANA', 'MASK', 'MATH', 'MATIC', 'MCO2', 'MDL', 'MDT', 'MEDIA', 'METIS', 'MGA', 'MINA', 'MIR', 'MKD', 'MKR', 'MLN', 'MMK', 'MNDE', 'MNT', 'MOBILE', 'MONA', 'MOP', 'MPL', 'MRU', 'MSOL', 'MTL', 'MULTI', 'MUR', 'MUSD', 'MUSE', 'MVR', 'MWK', 'MXC', 'MXN', 'MYR', 'MZN', 'NAD', 'NCT', 'NEAR', 'NEON', 'NEST', 'NGN', 'NIO', 'NKN', 'NMR', 'NOK', 'NPR', 'NU', 'NZD', 'OCEAN', 'OGN', 'OMG', 'OMNI', 'OMR', 'ONDO', 'OOKI', 'OP', 'ORCA', 'ORN', 'OSMO', 'OXT', 'PAB', 'PAX', 'PEN', 'PERP', 'PGK', 'PHP', 'PKR', 'PLA', 'PLN', 'PLU', 'PNG', 'POLS', 'POLY', 'POND', 'POWR', 'PRIME', 'PRO', 'PRQ', 'PUNDIX', 'PYG', 'PYR', 'PYUSD', 'QAR', 'QI', 'QNT', 'QSP', 'QUICK', 'RAD', 'RAI', 'RARE', 'RARI', 'RBN', 'REN', 'RENDER', 'REP', 'REQ', 'RGT', 'RLC', 'RLY', 'RNDR', 'RON', 'RONIN', 'ROSE', 'RPL', 'RSD', 'RUB', 'RWF', 'SAFE', 'SAND', 'SAR', 'SBD', 'SCR', 'SDG', 'SEAM', 'SEI', 'SEK', 'SGD', 'SHDW', 'SHIB', 'SHP', 'SHPING', 'SKL', 'SNT', 'SNX', 'SOL', 'SOS', 'SPA', 'SPELL', 'SRD', 'SSP', 'STG', 'STORJ', 'STRK', 'STX', 'SUI', 'SUKU', 'SUPER', 'SUSHI', 'SWFTC', 'SYLO', 'SYN', 'SYP', 'SZL', 'T', 'TBTC', 'THB', 'TIA', 'TIME', 'TJS', 'TMT', 'TND', 'TNSR', 'TONE', 'TOP', 'TRAC', 'TRB', 'TRIBE', 'TRU', 'TRY', 'TTD', 'TVK', 'TWD', 'TZS', 'UAH', 'UGX', 'UMA', 'UNFI', 'UNI', 'UPI', 'USD', 'USDC', 'USDT', 'UST', 'UYU', 'UZS', 'VARA', 'VELO', 'VES', 'VET', 'VGX', 'VND', 'VOXEL', 'VTHO', 'VUV', 'WAMPL', 'WAXL', 'WBTC', 'WCFG', 'WLUNA', 'WST', 'XAF', 'XCD', 'XCN', 'XLM', 'XMON', 'XOF', 'XPF', 'XRP', 'XTZ', 'XYO', 'YER', 'YFI', 'YFII', 'ZAR', 'ZEC', 'ZEN', 'ZETA', 'ZMW', 'ZRX')]
        [string]
        $From = (Get-CurrencyDefaultValue -Name 'From'),

        [validateset('00', '1INCH', 'AAVE', 'ABT', 'ACH', 'ACS', 'ADA', 'AED', 'AERGO', 'AERO', 'AFN', 'AGLD', 'AIOZ', 'AKT', 'ALCX', 'ALEPH', 'ALGO', 'ALICE', 'ALL', 'AMD', 'AMP', 'ANG', 'ANKR', 'ANT', 'AOA', 'APE', 'API3', 'APT', 'ARB', 'ARKM', 'ARPA', 'ARS', 'ASM', 'AST', 'ATA', 'ATOM', 'AUCTION', 'AUD', 'AUDIO', 'AURORA', 'AVAX', 'AVT', 'AWG', 'AXL', 'AXS', 'AZN', 'BADGER', 'BAL', 'BAM', 'BAND', 'BAT', 'BBD', 'BCH', 'BDT', 'BGN', 'BHD', 'BICO', 'BIF', 'BIGTIME', 'BIT', 'BLUR', 'BLZ', 'BMD', 'BND', 'BNT', 'BOB', 'BOBA', 'BOND', 'BONK', 'BRL', 'BSD', 'BTC', 'BTN', 'BTRST', 'BUSD', 'BWP', 'BYN', 'BZD', 'C98', 'CAD', 'CBETH', 'CDF', 'CELR', 'CGLD', 'CHF', 'CHZ', 'CLP', 'CLV', 'CNY', 'COMP', 'COP', 'COTI', 'COVAL', 'CRC', 'CRO', 'CRPT', 'CRV', 'CTSI', 'CTX', 'CUP', 'CVC', 'CVE', 'CVX', 'CZK', 'DAI', 'DAR', 'DASH', 'DDX', 'DESO', 'DEXT', 'DIA', 'DIMO', 'DJF', 'DKK', 'DNT', 'DOGE', 'DOP', 'DOT', 'DREP', 'DRIFT', 'DYP', 'DZD', 'EGLD', 'EGP', 'ELA', 'ENJ', 'ENS', 'EOS', 'ERN', 'ETB', 'ETC', 'ETH', 'EUR', 'EUROC', 'FARM', 'FET', 'FIDA', 'FIL', 'FIS', 'FJD', 'FKP', 'FLOW', 'FLR', 'FORT', 'FORTH', 'FOX', 'FX', 'GAL', 'GALA', 'GBP', 'GEL', 'GFI', 'GHS', 'GHST', 'GIP', 'GLM', 'GMD', 'GMT', 'GNF', 'GNO', 'GNT', 'GODS', 'GRT', 'GST', 'GTC', 'GTQ', 'GUSD', 'GYD', 'GYEN', 'HBAR', 'HFT', 'HIGH', 'HKD', 'HNL', 'HNT', 'HONEY', 'HOPR', 'HRK', 'HTG', 'HUF', 'ICP', 'IDEX', 'IDR', 'ILS', 'ILV', 'IMX', 'INDEX', 'INJ', 'INR', 'INV', 'IOTX', 'IQD', 'IRR', 'ISK', 'JASMY', 'JMD', 'JOD', 'JPY', 'JTO', 'JUP', 'KARRAT', 'KAVA', 'KEEP', 'KES', 'KGS', 'KHR', 'KMF', 'KNC', 'KRL', 'KRW', 'KSM', 'KWD', 'KYD', 'KZT', 'LAK', 'LBP', 'LCX', 'LDO', 'LINK', 'LIT', 'LKR', 'LOKA', 'LOOM', 'LPT', 'LQTY', 'LRC', 'LRD', 'LSETH', 'LSL', 'LTC', 'LYD', 'MAD', 'MAGIC', 'MANA', 'MASK', 'MATH', 'MATIC', 'MCO2', 'MDL', 'MDT', 'MEDIA', 'METIS', 'MGA', 'MINA', 'MIR', 'MKD', 'MKR', 'MLN', 'MMK', 'MNDE', 'MNT', 'MOBILE', 'MONA', 'MOP', 'MPL', 'MRU', 'MSOL', 'MTL', 'MULTI', 'MUR', 'MUSD', 'MUSE', 'MVR', 'MWK', 'MXC', 'MXN', 'MYR', 'MZN', 'NAD', 'NCT', 'NEAR', 'NEON', 'NEST', 'NGN', 'NIO', 'NKN', 'NMR', 'NOK', 'NPR', 'NU', 'NZD', 'OCEAN', 'OGN', 'OMG', 'OMNI', 'OMR', 'ONDO', 'OOKI', 'OP', 'ORCA', 'ORN', 'OSMO', 'OXT', 'PAB', 'PAX', 'PEN', 'PERP', 'PGK', 'PHP', 'PKR', 'PLA', 'PLN', 'PLU', 'PNG', 'POLS', 'POLY', 'POND', 'POWR', 'PRIME', 'PRO', 'PRQ', 'PUNDIX', 'PYG', 'PYR', 'PYUSD', 'QAR', 'QI', 'QNT', 'QSP', 'QUICK', 'RAD', 'RAI', 'RARE', 'RARI', 'RBN', 'REN', 'RENDER', 'REP', 'REQ', 'RGT', 'RLC', 'RLY', 'RNDR', 'RON', 'RONIN', 'ROSE', 'RPL', 'RSD', 'RUB', 'RWF', 'SAFE', 'SAND', 'SAR', 'SBD', 'SCR', 'SDG', 'SEAM', 'SEI', 'SEK', 'SGD', 'SHDW', 'SHIB', 'SHP', 'SHPING', 'SKL', 'SNT', 'SNX', 'SOL', 'SOS', 'SPA', 'SPELL', 'SRD', 'SSP', 'STG', 'STORJ', 'STRK', 'STX', 'SUI', 'SUKU', 'SUPER', 'SUSHI', 'SWFTC', 'SYLO', 'SYN', 'SYP', 'SZL', 'T', 'TBTC', 'THB', 'TIA', 'TIME', 'TJS', 'TMT', 'TND', 'TNSR', 'TONE', 'TOP', 'TRAC', 'TRB', 'TRIBE', 'TRU', 'TRY', 'TTD', 'TVK', 'TWD', 'TZS', 'UAH', 'UGX', 'UMA', 'UNFI', 'UNI', 'UPI', 'USD', 'USDC', 'USDT', 'UST', 'UYU', 'UZS', 'VARA', 'VELO', 'VES', 'VET', 'VGX', 'VND', 'VOXEL', 'VTHO', 'VUV', 'WAMPL', 'WAXL', 'WBTC', 'WCFG', 'WLUNA', 'WST', 'XAF', 'XCD', 'XCN', 'XLM', 'XMON', 'XOF', 'XPF', 'XRP', 'XTZ', 'XYO', 'YER', 'YFI', 'YFII', 'ZAR', 'ZEC', 'ZEN', 'ZETA', 'ZMW', 'ZRX')]
        [string]
        $To = (Get-CurrencyDefaultValue -Name 'To'),

        [validaterange(0, [int]::MaxValue)]
        $CacheSeconds = 0
    )

    process {
        $Value = ConvertTo-ExactDecimal $Value

        if (-not $From -or -not $To) {
            Write-Error "A -From and -To currency are required. Specify them explicitly, or save defaults with Set-CurrencyDefault."
            return
        }

        if ($From -eq $To) {
            $Value | Add-Member -NotePropertyName Currency -NotePropertyValue $To -PassThru
        }
        else {
            $ExchangeRates = Get-CryptoRateData -Currency $From -CacheSeconds $CacheSeconds

            if ($ExchangeRates.rates.$To) {
                $Value * (ConvertTo-ExactDecimal $ExchangeRates.rates.$To) | Add-Member -NotePropertyName Currency -NotePropertyValue $To -PassThru
            }
            else {
                Write-Error "Could not convert crypto currency."
            }
        }
    }
}