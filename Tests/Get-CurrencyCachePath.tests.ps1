Describe 'Get-CurrencyCachePath' {

    BeforeAll {
        . $PSScriptRoot/../CurrencyConverter/Private/Get-CurrencyCachePath.ps1
    }

    It 'Returns a path in the user profile, outside of the module folder' {

        $Expected = Join-Path (Join-Path (Join-Path $HOME '.currencyconverter') 'cache') 'USDv6.json'
        Get-CurrencyCachePath -Name 'USDv6' | Should -Be $Expected
    }
}
