Import-Module (Join-Path $PSScriptRoot '..\AdaptiveCardBuilder.psd1') -Force

$computers = @(
    [pscustomobject] [ordered]@{ Computer = 'WS01'; Status = 'Offline'; LastSeen = '2026-08-22 08:14' }
    [pscustomobject] [ordered]@{ Computer = 'WS02'; Status = 'Offline'; LastSeen = '2026-08-22 08:31' }
)

$body = @(
    New-ACTextBlock -Text 'Offline Computers' -Size Large -Weight Bolder
    New-ACTable -InputObject $computers -ShowGridLines -GridStyle Accent
)

$card = New-AdaptiveCard -Body $body
$card | ConvertTo-AdaptiveCardJson
