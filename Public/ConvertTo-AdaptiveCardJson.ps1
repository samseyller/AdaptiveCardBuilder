function ConvertTo-AdaptiveCardJson {
    <#
    .SYNOPSIS
    Converts an Adaptive Card object to JSON.
    .PARAMETER Card
    The card returned by New-AdaptiveCard.
    .PARAMETER Compress
    Emits compact JSON.
    .EXAMPLE
    $card | ConvertTo-AdaptiveCardJson
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory, ValueFromPipeline)]
        [ValidateNotNull()]
        [object] $Card,
        [switch] $Compress
    )

    process {
        if ($Card.type -ne 'AdaptiveCard' -or $Card.version -ne '1.5' -or $null -eq $Card.body) {
            throw [System.ArgumentException]::new('Card data must be an AdaptiveCard version 1.5 with a body property.')
        }

        try {
            $parameters = @{ InputObject = $Card; Depth = 100; ErrorAction = 'Stop' }
            if ($Compress.IsPresent) { $parameters.Compress = $true }
            ConvertTo-Json @parameters
        }
        catch {
            throw [System.InvalidOperationException]::new('Adaptive Card JSON serialization failed.', $_.Exception)
        }
    }
}
