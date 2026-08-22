function Export-AdaptiveCard {
    <#
    .SYNOPSIS
    Writes an Adaptive Card to a UTF-8 JSON file.
    .EXAMPLE
    $card | Export-AdaptiveCard -Path '.\alert.json'
    #>
    [CmdletBinding()]
    [OutputType([System.IO.FileInfo])]
    param(
        [Parameter(Mandatory, ValueFromPipeline)]
        [ValidateNotNull()]
        [object] $Card,

        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string] $Path,

        [switch] $Compress
    )

    process {
        try {
            $fullPath = [System.IO.Path]::GetFullPath($ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Path))
            $parentPath = [System.IO.Path]::GetDirectoryName($fullPath)
            if (-not [System.IO.Directory]::Exists($parentPath)) {
                throw [System.IO.DirectoryNotFoundException]::new("The destination directory does not exist: $parentPath")
            }

            $json = ConvertTo-AdaptiveCardJson -Card $Card -Compress:$Compress
            $utf8WithoutBom = [System.Text.UTF8Encoding]::new($false)
            [System.IO.File]::WriteAllText($fullPath, $json, $utf8WithoutBom)
            Get-Item -LiteralPath $fullPath
        }
        catch {
            $errorRecord = [System.Management.Automation.ErrorRecord]::new(
                $_.Exception,
                'AdaptiveCardExportFailed',
                [System.Management.Automation.ErrorCategory]::WriteError,
                $Path
            )
            $PSCmdlet.ThrowTerminatingError($errorRecord)
        }
    }
}
