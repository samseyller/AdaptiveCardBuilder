function New-ACTextInput {
    <#
    .SYNOPSIS
    Creates an Adaptive Card Input.Text element.
    .NOTES
    Rendering an input does not make a Teams incoming webhook able to process submitted values.
    .EXAMPLE
    New-ACTextInput -Id 'Notes' -Label 'Analyst notes' -Multiline
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string] $Id,
        [string] $Label,
        [string] $Placeholder,
        [string] $Value,
        [switch] $Multiline,
        [switch] $IsRequired,
        [string] $ErrorMessage,
        [ValidateRange(1, [int]::MaxValue)]
        [int] $MaxLength
    )

    $element = [ordered]@{ type = 'Input.Text'; id = $Id }
    foreach ($name in @('Label', 'Placeholder', 'Value', 'ErrorMessage', 'MaxLength')) {
        if ($PSBoundParameters.ContainsKey($name)) {
            $jsonName = $name.Substring(0, 1).ToLowerInvariant() + $name.Substring(1)
            $element[$jsonName] = $PSBoundParameters[$name]
        }
    }
    if ($Multiline.IsPresent) { $element.isMultiline = $true }
    if ($IsRequired.IsPresent) { $element.isRequired = $true }

    [pscustomobject] $element
}
