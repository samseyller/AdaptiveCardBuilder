$privateFunctions = Get-ChildItem -Path (Join-Path $PSScriptRoot 'Private') -Filter '*.ps1' -File -ErrorAction SilentlyContinue
$publicFunctions = Get-ChildItem -Path (Join-Path $PSScriptRoot 'Public') -Filter '*.ps1' -File -ErrorAction SilentlyContinue

foreach ($functionFile in @($privateFunctions) + @($publicFunctions)) {
    . $functionFile.FullName
}

Export-ModuleMember -Function @(
    'New-AdaptiveCard'
    'New-ACTextBlock'
    'New-ACFactSet'
    'New-ACTable'
    'New-ACTextInput'
    'New-ACButton'
    'ConvertTo-AdaptiveCardJson'
    'Export-AdaptiveCard'
    'Send-AdaptiveCard'
)
