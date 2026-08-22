function New-ACFactSet {
    <#
    .SYNOPSIS
    Creates an Adaptive Card FactSet from a dictionary.
    .DESCRIPTION
    Ordered dictionaries retain their insertion order.
    .EXAMPLE
    New-ACFactSet -Facts ([ordered]@{ Host = 'SERVER01'; Status = 'Healthy' })
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory)]
        [ValidateNotNull()]
        [System.Collections.IDictionary] $Facts
    )

    $items = foreach ($entry in $Facts.GetEnumerator()) {
        [pscustomobject] [ordered]@{
            title = [string] $entry.Key
            value = if ($null -eq $entry.Value) { '' } else { [string] $entry.Value }
        }
    }

    [pscustomobject] [ordered]@{
        type  = 'FactSet'
        facts = @($items)
    }
}
