function New-AdaptiveCard {
    <#
    .SYNOPSIS
    Creates an Adaptive Card 1.5 object.
    .PARAMETER Body
    Adaptive Card body elements.
    .PARAMETER Actions
    Optional Adaptive Card actions.
    .PARAMETER FallbackText
    Text a host can display when it cannot render the card.
    .EXAMPLE
    New-AdaptiveCard -Body @(New-ACTextBlock -Text 'Hello')
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)]
        [AllowEmptyCollection()]
        [object[]] $Body,

        [AllowEmptyCollection()]
        [object[]] $Actions,

        [ValidateNotNullOrEmpty()]
        [string] $FallbackText
    )

    $card = [ordered]@{
        '$schema' = 'http://adaptivecards.io/schemas/adaptive-card.json'
        type      = 'AdaptiveCard'
        version   = '1.5'
        body      = @($Body)
    }

    if ($PSBoundParameters.ContainsKey('Actions') -and $null -ne $Actions -and $Actions.Count -gt 0) {
        $card.actions = @($Actions)
    }
    if ($PSBoundParameters.ContainsKey('FallbackText')) {
        $card.fallbackText = $FallbackText
    }

    [pscustomobject] $card
}
