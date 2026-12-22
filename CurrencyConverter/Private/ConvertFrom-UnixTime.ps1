function ConvertFrom-UnixTime {
    <#
    .SYNOPSIS
        Converts a unix timestamp to a (UTC) datetime object.
    #>
    param(
        [parameter(ValueFromPipeline, Mandatory)]
        $UnixTime
    )
    begin {
        $Origin = New-Object DateTime 1970, 1, 1, 0, 0, 0, ([DateTimeKind]::Utc)
    }
    process {
        $Origin.AddSeconds($UnixTime)
    }
}