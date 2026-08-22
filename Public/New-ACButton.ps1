function New-ACButton {
    <#
    .SYNOPSIS
    Creates an Adaptive Card Action.OpenUrl action.
    .EXAMPLE
    New-ACButton -Text 'Open incident' -Url 'https://example.com/incidents/123'
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string] $Text,

        [Parameter(Mandatory)]
        [ValidateScript({
            $candidate = $null
            [System.Uri]::TryCreate($_, [System.UriKind]::Absolute, [ref] $candidate) -and
                $candidate.Scheme -in @('http', 'https')
        })]
        [string] $Url,

        [ValidateSet('Default', 'Positive', 'Destructive')]
        [string] $Style
    )

    $action = [ordered]@{
        type  = 'Action.OpenUrl'
        title = $Text
        url   = $Url
    }
    if ($PSBoundParameters.ContainsKey('Style')) { $action.style = $Style }
    [pscustomobject] $action
}
