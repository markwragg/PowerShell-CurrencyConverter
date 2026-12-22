Describe 'Get-CryptoExchangeRate' {

    BeforeAll {
        . $PSScriptRoot/../CurrencyConverter/Public/Get-CryptoExchangeRate.ps1
        . $PSScriptRoot/../CurrencyConverter/Private/Get-CurrencyDefaultValue.ps1
        . $PSScriptRoot/../CurrencyConverter/Private/Get-CurrencyCachePath.ps1
        . $PSScriptRoot/../CurrencyConverter/Private/Read-RateCache.ps1
        . $PSScriptRoot/../CurrencyConverter/Private/Write-RateCache.ps1
        . $PSScriptRoot/../CurrencyConverter/Private/Get-FiatRateData.ps1
        . $PSScriptRoot/../CurrencyConverter/Private/Get-CryptoRateData.ps1
        . $PSScriptRoot/../CurrencyConverter/Private/ConvertFrom-UnixTime.ps1

        # Pretend no defaults are saved, so these tests aren't affected by real preferences saved on the
        # machine running them (Get-CurrencyDefaultValue would otherwise read $HOME/.currencyconverter).
        Mock Get-CurrencyDefaultValue { $Value }

        # Keep the cache out of the real user profile.
        Mock Get-CurrencyCachePath { Join-Path $TestDrive "cache/$Name.json" }

        Mock Invoke-RestMethod {
            [pscustomobject]@{
                data = @{
                    currency = 'BTC'
                    rates    = @{
                        AAVE  = 756.4296520423600605
                        ABT   = 15987.300371124144476664
                        ACH   = 2281519.852388437092592704
                        ACS   = 27195731.508634734440052536
                        ADA   = 138888.8888888888888889
                        AED   = 245251.96173826991314036
                        AERGO = 531192.999204455050924256
                        AERO  = 62900.977367466614420144
                        AEVO  = 81895.181249992645481
                        AFN   = 4779954.550464930848624712
                        AGLD  = 63191.179671603652026976
                        AIOZ  = 79636.185819070906620056
                        AKT   = 11558.0682014886593058
                        ALCX  = 2692.920346844120184344
                        ALEPH = 185089.28620928620910112
                        ALGO  = 361010.8303249097472924
                        ALICE = 56609.54641797372039424
                        ALL   = 6155377.736053655961240176
                        AMD   = 25836213.10702616
                    }
                }
            }
        }

        Mock Get-Content {
            @"
            {
                "currency": "BTC",
                "rates": {
                  "1INCH": "7885.375796178344025927",
                  "AAVE": "34.808637462745385169",
                  "ABT": "15987.300371124144476664"
                },
                "Expires": "2299-05-18T16:29:32.474651+01:00"
            } 
"@
        }

        Mock Out-File
    }
   
    It 'Gets exchange rates for GBP' {

        Mock Test-Path { $true }

        $result = Get-CryptoExchangeRate -Currency BTC
        $result | Should -BeOfType [pscustomobject]

        Should -Invoke Get-Content -Exactly 1
        Should -Not -Invoke Invoke-RestMethod
        Should -Not -Invoke Out-File
    }
    
    It 'Gets exchange rates for BTC via the pipeline' {

        Mock Test-Path { $true }

        $result = 'BTC' | Get-CryptoExchangeRate
        $result | Should -BeOfType [pscustomobject]

        Should -Invoke Get-Content -Exactly 1
        Should -Not -Invoke Invoke-RestMethod
        Should -Not -Invoke Out-File
    }

    It 'Gets the exchange rate from BTC to ABT' {

        Mock Test-Path { $true }

        $result = Get-CryptoExchangeRate -From BTC -To ABT
        $result | Should -Be 15987.300371124144476664

        Should -Invoke Get-Content -Exactly 1
        Should -Not -Invoke Invoke-RestMethod
        Should -Not -Invoke Out-File
    }

    It 'Gets exchange rates for BTC using API' {

        Mock Test-Path { $false }

        $result = Get-CryptoExchangeRate -Currency BTC
        $result | Should -BeOfType [pscustomobject]

        Should -Not -Invoke Get-Content
        Should -Invoke Invoke-RestMethod -Exactly 1
        Should -Not -Invoke Out-File
    }

    It 'Gets the exchange rate from BTC to ABT using API' {

        Mock Test-Path { $false }

        $result = Get-CryptoExchangeRate -From BTC -To ABT
        $result | Should -Be 15987.300371124144476664

        Should -Not -Invoke Get-Content
        Should -Invoke Invoke-RestMethod -Exactly 1
        Should -Not -Invoke Out-File
    }

    It 'Gets the exchange rate from BTC to ABT using API and caches the result' {

        Mock Test-Path { $false }

        $result = Get-CryptoExchangeRate -From BTC -To ABT -CacheSeconds 60
        $result | Should -Be 15987.300371124144476664

        Should -Not -Invoke Get-Content
        Should -Invoke Invoke-RestMethod -Exactly 1
        Should -Invoke Out-File -Exactly 1
    }

    It 'Gets all exchange rates for BTC using API' {

        Mock Test-Path { $false }

        $result = Get-CryptoExchangeRate -Currency BTC -Rates
        $result.Count | Should -Be 19

        Should -Not -Invoke Get-Content
        Should -Invoke Invoke-RestMethod -Exactly 1
        Should -Not -Invoke Out-File
    }

    It 'Gets exchanges rates for BTC using API and update out of date cached currency' {

        Mock Test-Path { $false }
        Mock Get-Content {
            @"
            {
                "currency": "BTC",
                "rates": {
                  "1INCH": "7885.375796178344025927",
                  "AAVE": "34.808637462745385169",
                  "ABT": "15987.300371124144476664"
                },
                "Expires": "2299-05-18T16:29:32.474651+01:00"
            } 
"@
        }

        $result = Get-CryptoExchangeRate -Currency BTC
        $result | Should -BeOfType [pscustomobject]

        Should -Not -Invoke Get-Content
        Should -Invoke Invoke-RestMethod -Exactly 1
        Should -Not -Invoke Out-File
    }

    It 'Returns an error if the API fails' {

        Mock Test-Path { $true }

        Mock Get-Content {
            @"
            {
                "currency": "BTC",
                "rates": {
                  "1INCH": "7885.375796178344025927",
                  "AAVE": "34.808637462745385169",
                  "ABT": "15987.300371124144476664"
                },
                "Expires": "2021-05-18T16:29:32.474651+01:00"
            } 
"@
        }

        Mock Invoke-RestMethod {}
        Mock Write-Error

        $result = Get-CryptoExchangeRate -Currency BTC
            
        Should -Invoke Get-Content -Exactly 1
        Should -Invoke Invoke-RestMethod -Exactly 1
        Should -Not -Invoke Out-File -Exactly 1
        Should -Invoke Write-Error
    }

    It 'Should return an error if Invoke-RestMethod fails' {

        Mock Test-Path { $false }

        Mock Invoke-RestMethod { throw 'some failure' }
        Mock Write-Error

        $result = Get-CryptoExchangeRate -Currency BTC
        $result | Should -BeNullOrEmpty
        
        Should -Not -Invoke Get-Content
        Should -Invoke Invoke-RestMethod -Exactly 1
        Should -Not -Invoke Out-File -Exactly 1
        Should -Invoke Write-Error
    }

    It 'Uses the saved default for -Currency/-From and -To when not specified' {

        Mock Test-Path { $true }
        Mock Get-CurrencyDefaultValue {
            switch ($Name) {
                'From' { 'BTC' }
                'To' { 'ABT' }
                default { $Value }
            }
        }

        $result = Get-CryptoExchangeRate
        $result | Should -Be 15987.300371124144476664
    }

    It 'Returns an error if no -Currency/-From is specified and no default is saved' {

        Mock Write-Error

        $result = Get-CryptoExchangeRate
        $result | Should -BeNullOrEmpty

        Should -Invoke Write-Error
    }

    It 'Returns the rate as a number when the API returns it as a string' {

        Mock Test-Path { $true }

        Get-CryptoExchangeRate -From BTC -To ABT | Should -BeOfType [double]
    }

    It 'Does not return the rates of the previous currency when one from the pipeline fails' {

        Mock Test-Path { $false }
        Mock Invoke-RestMethod { throw 'some failure' } -ParameterFilter { $Uri -like '*=ETH' }

        $result = @('BTC', 'ETH' | Get-CryptoExchangeRate -ErrorAction SilentlyContinue)
        $result.Count | Should -Be 1
    }
}
