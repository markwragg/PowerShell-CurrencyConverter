function ConvertTo-ExactDecimal {
    <#
    .SYNOPSIS
        Converts a number to a decimal, without the extra digits that come from how doubles are stored.

    .DESCRIPTION
        From .NET 11 (PowerShell 7.7), casting a double such as 0.79 to a decimal returns
        0.7900000000000000355271367880. Earlier versions rounded it to 15 significant digits, returning 0.79.
        This function returns the latter on all versions.

        A value that is already a decimal, such as from a [decimal] parameter, is only changed if it's the
        result of casting a double. Any other decimal is returned as is, with its full precision.
    #>
    [CmdletBinding()]
    [OutputType([decimal])]
    param(
        # The number to convert. Strings are accepted, as some APIs return rates as strings.
        [Parameter(Mandatory)]
        $Number
    )

    $Double = [double]$Number
    $Format = 'G15'

    if ($Number -is [decimal]) {
        if ($Number -eq [decimal]::Truncate($Number) -or $Number -ne [decimal]$Double) {
            return $Number
        }

        # The shortest text that identifies the double, so that no digits the user specified are lost.
        $Format = 'R'
    }

    $Culture = [cultureinfo]::InvariantCulture
    $Result = [decimal]::Parse($Double.ToString($Format, $Culture), [System.Globalization.NumberStyles]::Float, $Culture)

    # Before .NET 11 any short decimal matches its double above, so return the original if it had no extra
    # digits. This keeps any trailing zeros, such as 1.10.
    if ($Number -is [decimal] -and $Result -eq $Number) {
        return $Number
    }

    $Result
}
