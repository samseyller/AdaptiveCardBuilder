function New-ACFactSet {
    <#
    .SYNOPSIS
    Creates an Adaptive Card FactSet from a dictionary or PowerShell object.
    .DESCRIPTION
    Ordered dictionaries retain their insertion order. PowerShell object properties retain
    their source order and can be selected or reordered with Property. Pipeline input accepts
    exactly one object; use New-ACTable for multiple objects.
    .PARAMETER Facts
    A dictionary whose keys become fact titles and whose values become fact values.
    .PARAMETER InputObject
    A PowerShell object whose properties become facts.
    .PARAMETER Property
    Property names to include, in display order. By default, all properties are included.
    .EXAMPLE
    New-ACFactSet -Facts ([ordered]@{ Host = 'SERVER01'; Status = 'Healthy' })
    .EXAMPLE
    Test-NetConnection example.com -Port 443 |
        New-ACFactSet -Property ComputerName, RemoteAddress, RemotePort, TcpTestSucceeded
    #>
    [CmdletBinding(DefaultParameterSetName = 'Facts')]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory, ParameterSetName = 'Facts')]
        [ValidateNotNull()]
        [System.Collections.IDictionary] $Facts,

        [Parameter(Mandatory, ValueFromPipeline, ParameterSetName = 'InputObject')]
        [ValidateNotNull()]
        [object] $InputObject,

        [Parameter(ParameterSetName = 'InputObject')]
        [ValidateScript({ -not [string]::IsNullOrWhiteSpace($_) })]
        [string[]] $Property
    )

    begin {
        $receivedObjects = [System.Collections.Generic.List[object]]::new()
    }

    process {
        if ($PSCmdlet.ParameterSetName -eq 'InputObject') {
            $receivedObjects.Add($InputObject)
            if ($receivedObjects.Count -gt 1) {
                throw [System.ArgumentException]::new(
                    'New-ACFactSet accepts exactly one input object. Use New-ACTable for multiple objects.'
                )
            }
        }
    }

    end {
        if ($PSCmdlet.ParameterSetName -eq 'Facts') {
            $items = foreach ($entry in $Facts.GetEnumerator()) {
                [pscustomobject] [ordered]@{
                    title = [string] $entry.Key
                    value = if ($null -eq $entry.Value) { '' } else { [string] $entry.Value }
                }
            }
        }
        else {
            if ($receivedObjects.Count -ne 1) {
                throw [System.ArgumentException]::new(
                    'New-ACFactSet requires exactly one input object. Use New-ACTable for multiple objects.'
                )
            }

            $sourceObject = $receivedObjects[0]
            if ($PSBoundParameters.ContainsKey('Property')) {
                if ($Property.Count -eq 0) {
                    throw [System.ArgumentException]::new('Property must contain at least one property name.')
                }

                $sourceProperties = foreach ($propertyName in $Property) {
                    $sourceProperty = @(
                        $sourceObject.PSObject.Properties |
                            Where-Object { $_.Name -eq $propertyName }
                    )[0]
                    if ($null -eq $sourceProperty) {
                        throw [System.ArgumentException]::new(
                            "Input object does not contain a property named '$propertyName'."
                        )
                    }
                    $sourceProperty
                }
            }
            else {
                $sourceProperties = @($sourceObject.PSObject.Properties)
            }

            $items = foreach ($sourceProperty in $sourceProperties) {
                [pscustomobject] [ordered]@{
                    title = [string] $sourceProperty.Name
                    value = if ($null -eq $sourceProperty.Value) { '' } else { [string] $sourceProperty.Value }
                }
            }
        }

        [pscustomobject] [ordered]@{
            type  = 'FactSet'
            facts = @($items)
        }
    }
}
