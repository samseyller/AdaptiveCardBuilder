function New-ACTextBlock {
    <#
    .SYNOPSIS
    Creates an Adaptive Card TextBlock element.
    .EXAMPLE
    New-ACTextBlock -Text 'Critical alert' -Size Large -Weight Bolder -Color Attention -Wrap
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)]
        [AllowEmptyString()]
        [string] $Text,

        [ValidateSet('Small', 'Default', 'Medium', 'Large', 'ExtraLarge')]
        [string] $Size,

        [ValidateSet('Lighter', 'Default', 'Bolder')]
        [string] $Weight,

        [ValidateSet('Default', 'Dark', 'Light', 'Accent', 'Good', 'Warning', 'Attention')]
        [string] $Color,

        [switch] $Wrap,
        [switch] $Subtle,

        [ValidateRange(1, [int]::MaxValue)]
        [int] $MaxLines,

        [ValidateSet('Left', 'Center', 'Right')]
        [string] $HorizontalAlignment,

        [ValidateSet('None', 'Small', 'Default', 'Medium', 'Large', 'ExtraLarge', 'Padding')]
        [string] $Spacing
    )

    $element = [ordered]@{ type = 'TextBlock'; text = $Text }
    foreach ($name in @('Size', 'Weight', 'Color', 'MaxLines', 'HorizontalAlignment', 'Spacing')) {
        if ($PSBoundParameters.ContainsKey($name)) {
            $jsonName = $name.Substring(0, 1).ToLowerInvariant() + $name.Substring(1)
            $element[$jsonName] = $PSBoundParameters[$name]
        }
    }
    if ($Wrap.IsPresent) { $element.wrap = $true }
    if ($Subtle.IsPresent) { $element.isSubtle = $true }

    [pscustomobject] $element
}
