Import-Module (Join-Path $PSScriptRoot '..\AdaptiveCardBuilder.psd1') -Force

$body = @(
    New-ACTextBlock -Text 'Critical Vulnerability Detected' -Size Large -Weight Bolder -Color Attention
    New-ACFactSet -Facts ([ordered]@{
        Hostname = 'WS123'
        CVE      = 'CVE-2026-12345'
        CVSS     = '9.8'
        Status   = 'Remediation Failed'
    })
    New-ACTextBlock -Text 'Automatic remediation failed and analyst review is required.' -Wrap
)

$actions = @(
    New-ACButton -Text 'Open Investigation' -Url 'https://security.example.com/incidents/123'
)

$card = New-AdaptiveCard -Body $body -Actions $actions -FallbackText 'Critical vulnerability detected on WS123.'
$card | ConvertTo-AdaptiveCardJson
