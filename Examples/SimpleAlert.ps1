Import-Module (Join-Path $PSScriptRoot '..\AdaptiveCardBuilder.psd1') -Force

$body = @(
    New-ACTextBlock -Text 'Backup Completed' -Size Large -Weight Bolder -Color Good
    New-ACTextBlock -Text 'The scheduled backup completed successfully.' -Wrap
    New-ACFactSet -Facts ([ordered]@{
        Server   = 'FILE01'
        Duration = '18 minutes'
        Result   = 'Success'
    })
)

$actions = @(
    New-ACButton -Text 'View Backup Console' -Url 'https://example.com/backups'
)

$card = New-AdaptiveCard -Body $body -Actions $actions
$card | ConvertTo-AdaptiveCardJson
