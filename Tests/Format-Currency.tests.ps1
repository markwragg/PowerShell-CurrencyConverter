Describe 'Format-Currency' {

    BeforeAll {
        . $PSScriptRoot/../CurrencyConverter/Public/Format-Currency.ps1
        . $PSScriptRoot/../CurrencyConverter/Public/Convert-Currency.ps1
        . $PSScriptRoot/../CurrencyConverter/Public/Convert-CryptoCurrency.ps1
        . $PSScriptRoot/../CurrencyConverter/Private/ConvertFrom-UnixTime.ps1
        . $PSScriptRoot/../CurrencyConverter/Private/Get-CurrencyDefaultValue.ps1
        . $PSScriptRoot/../CurrencyConverter/Private/ConvertTo-ExactDecimal.ps1
        . $PSScriptRoot/../CurrencyConverter/Private/Get-CurrencyCachePath.ps1
        . $PSScriptRoot/../CurrencyConverter/Private/Read-RateCache.ps1
        . $PSScriptRoot/../CurrencyConverter/Private/Write-RateCache.ps1
        . $PSScriptRoot/../CurrencyConverter/Private/Get-FiatRateData.ps1
        . $PSScriptRoot/../CurrencyConverter/Private/Get-CryptoRateData.ps1

        # Pretend no defaults are saved, so these tests aren't affected by real preferences saved on the
        # machine running them (Get-CurrencyDefaultValue would otherwise read $HOME/.currencyconverter).
        Mock Get-CurrencyDefaultValue { $Value }

        # Keep the cache out of the real user profile.
        Mock Get-CurrencyCachePath { Join-Path $TestDrive "cache/$Name.json" }
    }

    Context 'When given a valid currency and value' {

        It 'Returns the currency symbol and formatted value' {

            $result = Format-Currency -Currency 'USD' -Value 1234.5678
            $result | Should -Be '$1,234.57'
        }

        It 'Returns the currency symbol and formatted value' {

            $result = Format-Currency -Currency 'USD' -Value 1234
            $result | Should -Be '$1,234.00'
        }

        It 'Returns the currency symbol and formatted value after conversion' {

            $result = Format-Currency -Currency 'USD' -Value 1234 -ConvertTo 'USD'
            $result | Should -Be '$1,234.00'
        }

        It 'Returns the formatted value with the symbol at the end' {

            $result = Format-Currency -Currency 'USD' -Value 1234 -SymbolAtEnd
            $result | Should -Be '1,234.00$'
        }

        It 'Returns the currency symbol and formatted value to the specified number of decimal places' {

            $result = Format-Currency -Currency 'USD' -Value 1234.5678 -Decimals 3
            $result | Should -Be '$1,234.568'
        }
    }

    Context 'When the value is exactly halfway between two results' {

        It 'Rounds away from zero' {

            Format-Currency -Currency 'USD' -Value 2.675 | Should -Be '$2.68'
        }
    }

    Context 'When given a value via the pipeline' {

        It 'Returns the currency symbol and formatted value' {

            $result = 1234.5678 | Format-Currency -Currency 'USD'
            $result | Should -Be '$1,234.57'
        }

        It 'Returns the currency symbol and formatted value' {

            $result = 1234 | Format-Currency -Currency 'USD'
            $result | Should -Be '$1,234.00'
        }
    }

    Context 'When given a negative value' {

        It 'Returns the currency symbol and formatted negative value' {

            $result = Format-Currency -Currency 'USD' -Value -1234.5678
            $result | Should -Be '$-1,234.57'
        }
    }

    Context 'When given the output of Convert-Currency via the pipeline' {

        BeforeAll {
            Mock Invoke-RestMethod {
                [pscustomobject]@{
                    rates                 = @{ EUR = 0.85 }
                    time_next_update_unix = [int]([datetimeoffset](Get-Date).AddDays(1)).ToUnixTimeSeconds()
                }
            }
            Mock Test-Path { $false }
            Mock Out-File
        }

        It 'Infers the Currency parameter from the converted currency' {

            $result = Convert-Currency -Value 100 -From USD -To EUR | Format-Currency
            $result | Should -Be '€85.00'
        }

        It 'Infers the Currency parameter when no conversion is performed' {

            $result = Convert-Currency -Value 100 -From USD -To USD | Format-Currency
            $result | Should -Be '$100.00'
        }
    }

    Context 'When given the output of Convert-CryptoCurrency via the pipeline' {

        BeforeAll {
            Mock Invoke-RestMethod {
                [pscustomobject]@{
                    data = @{
                        rates = @{ ETH = 21.4961307 }
                    }
                }
            }
            Mock Test-Path { $false }
            Mock Out-File
        }

        It 'Infers the Currency parameter from the converted currency' {

            $result = Convert-CryptoCurrency -Value 1 -From BTC -To ETH | Format-Currency -Decimals 7
            $result | Should -Be 'Ξ21.4961307'
        }
    }

    Context 'When converting with -ConvertTo' {

        BeforeAll {
            Mock Invoke-RestMethod {
                [pscustomobject]@{ data = [pscustomobject]@{ rates = [pscustomobject]@{ GBP = '70000.5'; BTC = '0.0000001' } } }
            } -ParameterFilter { $Uri -like '*coinbase*' }
            Mock Test-Path { $false }
            Mock Out-File
        }

        It 'Converts from a crypto currency to a non-crypto currency' {

            1 | Format-Currency -Currency BTC -ConvertTo GBP | Should -Be '£70,000.50'
        }

        It 'Converts from a non-crypto currency other than USD, EUR or GBP to a crypto currency' {

            1000 | Format-Currency -Currency JPY -ConvertTo BTC -Decimals 4 | Should -Be '₿0.0001'
        }

        It 'Returns only an error when the rates cannot be retrieved' {

            Mock Invoke-RestMethod { throw 'some failure' }

            $result = 100 | Format-Currency -Currency USD -ConvertTo GBP -ErrorAction SilentlyContinue -ErrorVariable ConversionError
            $result | Should -BeNullOrEmpty
            $ConversionError | Should -Not -BeNullOrEmpty
        }
    }
}
