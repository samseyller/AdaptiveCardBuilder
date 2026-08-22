function New-ACTable {
    <#
    .SYNOPSIS
    Creates an Adaptive Card 1.5 Table from PowerShell objects.
    .DESCRIPTION
    Column names and order are derived from the first input object's properties. Cell text wraps.
    .EXAMPLE
    Get-Process | Select-Object -First 3 Name, Id | New-ACTable -ShowGridLines
    #>
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(ValueFromPipeline)]
        [AllowNull()]
        [AllowEmptyCollection()]
        [object[]] $InputObject,

        [switch] $ShowGridLines,

        [switch] $FirstRowAsHeader = $true,

        [ValidateSet('Default', 'Emphasis', 'Good', 'Attention', 'Warning', 'Accent')]
        [string] $GridStyle
    )

    begin {
        $inputRows = [System.Collections.Generic.List[object]]::new()
    }

    process {
        foreach ($item in $InputObject) {
            if ($null -ne $item) { $inputRows.Add($item) }
        }
    }

    end {
        $table = [ordered]@{
            type              = 'Table'
            firstRowAsHeaders = [bool] $FirstRowAsHeader
            columns           = @()
            rows              = @()
        }

        if ($PSBoundParameters.ContainsKey('ShowGridLines')) {
            $table.showGridLines = [bool] $ShowGridLines
        }
        if ($PSBoundParameters.ContainsKey('GridStyle')) {
            $table.gridStyle = $GridStyle
        }

        if ($inputRows.Count -eq 0) {
            return [pscustomobject] $table
        }

        $propertyNames = @($inputRows[0].PSObject.Properties | ForEach-Object { $_.Name })
        $table.columns = @($propertyNames | ForEach-Object {
            [pscustomobject] [ordered]@{ width = 1 }
        })

        $tableRows = [System.Collections.Generic.List[object]]::new()
        if ($FirstRowAsHeader) {
            $headerCells = foreach ($propertyName in $propertyNames) {
                [pscustomobject] [ordered]@{
                    type  = 'TableCell'
                    items = @([pscustomobject] [ordered]@{
                        type   = 'TextBlock'
                        text   = [string] $propertyName
                        weight = 'Bolder'
                        wrap   = $true
                    })
                }
            }
            $tableRows.Add([pscustomobject] [ordered]@{ type = 'TableRow'; cells = @($headerCells) })
        }

        foreach ($inputRow in $inputRows) {
            $cells = foreach ($propertyName in $propertyNames) {
                $value = $inputRow.PSObject.Properties[$propertyName].Value
                [pscustomobject] [ordered]@{
                    type  = 'TableCell'
                    items = @([pscustomobject] [ordered]@{
                        type = 'TextBlock'
                        text = if ($null -eq $value) { '' } else { [string] $value }
                        wrap = $true
                    })
                }
            }
            $tableRows.Add([pscustomobject] [ordered]@{ type = 'TableRow'; cells = @($cells) })
        }

        $table.rows = @($tableRows)
        [pscustomobject] $table
    }
}
