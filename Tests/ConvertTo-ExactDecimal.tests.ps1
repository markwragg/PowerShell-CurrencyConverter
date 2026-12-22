Describe 'ConvertTo-ExactDecimal' {

    BeforeAll {
        . $PSScriptRoot/../CurrencyConverter/Private/ConvertTo-ExactDecimal.ps1
    }

    # Results are compared as text, as comparing numbers could hide a difference in their precision.
    It 'Converts <Number> to <Expected>' -ForEach @(
        @{ Number = 0.79; Expected = '0.79' }
        @{ Number = 1; Expected = '1' }
        @{ Number = 13387.8296; Expected = '13387.8296' }
        @{ Number = '95000.5'; Expected = '95000.5' }
        @{ Number = '1.2E-7'; Expected = '0.00000012' }
    ) {
        $result = ConvertTo-ExactDecimal $Number
        $result | Should -BeOfType [decimal]
        $result.ToString([cultureinfo]::InvariantCulture) | Should -BeExactly $Expected
    }

    It 'Removes the extra digits from a decimal that was cast from the double <Number>' -ForEach @(
        @{ Number = 1.1; Expected = '1.1' }
        @{ Number = -2.675; Expected = '-2.675' }
    ) {
        (ConvertTo-ExactDecimal ([decimal]$Number)).ToString([cultureinfo]::InvariantCulture) | Should -BeExactly $Expected
    }

    It 'Does not change the genuine decimal <_>' -ForEach '0.1234567890123456789012345678', '12345678901234.25', '1152921504606846976', '1.10', '0' {

        $Number = [decimal]::Parse($_, [cultureinfo]::InvariantCulture)
        (ConvertTo-ExactDecimal $Number).ToString([cultureinfo]::InvariantCulture) | Should -BeExactly $_
    }
}
