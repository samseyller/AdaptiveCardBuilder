# AdaptiveCardBuilder

AdaptiveCardBuilder is a dependency-free PowerShell module for building inspectable Microsoft Adaptive Card 1.5 objects, converting or saving them as JSON, and sending them to Microsoft Teams webhooks. Card creation is kept separate from the Teams transport so the same objects can support other destinations later.

## Requirements and installation

- Windows PowerShell 5.1 or PowerShell 7+
- No third-party runtime dependencies

Clone or copy this directory, then import its manifest:

```powershell
Import-Module .\AdaptiveCardBuilder.psd1 -Force
Get-Command -Module AdaptiveCardBuilder
```

To install it for the current user, copy the whole directory to a folder named `AdaptiveCardBuilder` under a path in `$env:PSModulePath`, then run `Import-Module AdaptiveCardBuilder`.

## Quick start

```powershell
$body = @(
    New-ACTextBlock -Text 'Backup Completed' -Size Large -Weight Bolder -Color Good
    New-ACTextBlock -Text 'The scheduled backup completed successfully.' -Wrap
    New-ACFactSet -Facts ([ordered]@{
        Server = 'FILE01'
        Result = 'Success'
    })
)

$actions = @(
    New-ACButton -Text 'View Backup Console' -Url 'https://example.com/backups'
)

$card = New-AdaptiveCard -Body $body -Actions $actions
$card | ConvertTo-AdaptiveCardJson
```

Builder commands return regular PowerShell objects, not pre-serialized strings. You can inspect or modify `$card` before converting, exporting, or sending it.

## Supported elements

### Text blocks

```powershell
New-ACTextBlock -Text 'Critical alert' -Size Large -Weight Bolder -Color Attention -Wrap
```

Supported optional properties include size, weight, color, wrapping, subtle text, maximum lines, horizontal alignment, and spacing. Properties you do not specify are omitted.

### Fact sets

Use an ordered dictionary when display order matters:

```powershell
New-ACFactSet -Facts ([ordered]@{
    Hostname = 'SERVER01'
    Severity = 'Critical'
    CVE      = 'CVE-2026-12345'
})
```

You can also convert one normal PowerShell object directly. Source property order is preserved,
and `-Property` selects or reorders the displayed facts:

```powershell
Test-NetConnection example.com -Port 443 |
    New-ACFactSet -Property `
        ComputerName,
        RemoteAddress,
        RemotePort,
        TcpTestSucceeded
```

Calculated properties from `Select-Object` can provide friendlier labels or custom formatting:

```powershell
Test-NetConnection example.com -Port 443 |
    Select-Object `
        @{ Name = 'Destination'; Expression = { $_.ComputerName } },
        @{ Name = 'TCP port'; Expression = { $_.RemotePort } },
        @{ Name = 'Connected'; Expression = { $_.TcpTestSucceeded } } |
    New-ACFactSet
```

A FactSet accepts exactly one pipeline object. Use `New-ACTable` when a command returns multiple objects.

### Tables

Headers and their order are derived from the first object's properties. Every cell wraps long text.

```powershell
$rows = @(
    [pscustomobject] [ordered]@{ Computer = 'WS01'; Status = 'Offline'; LastSeen = '08:14' }
    [pscustomobject] [ordered]@{ Computer = 'WS02'; Status = 'Offline'; LastSeen = '08:31' }
)

New-ACTable -InputObject $rows -ShowGridLines -GridStyle Accent

# Pipeline input is also supported.
$rows | New-ACTable
```

### Text inputs

```powershell
New-ACTextInput -Id 'AnalystNotes' -Label 'Analyst Notes' `
    -Placeholder 'Enter investigation notes...' -Multiline -MaxLength 1000
```

`Input.Text` creates valid card content, but an input is not automatically interactive. A receiving bot or workflow must implement an appropriate action and input-processing path. Teams incoming webhooks cannot process `Action.Submit`, which this module intentionally does not provide.

### Buttons

```powershell
New-ACButton -Text 'Open Investigation' `
    -Url 'https://security.example.com/incidents/123' -Style Positive
```

Buttons use `Action.OpenUrl`. Supported styles are `Default`, `Positive`, and `Destructive`.

## Save card JSON

```powershell
$card | Export-AdaptiveCard -Path '.\alert.json'
$card | ConvertTo-AdaptiveCardJson -Compress
```

Exports use UTF-8 without a byte-order mark and overwrite an existing destination file. The destination directory must already exist.

## Send to Microsoft Teams

Webhook URLs grant access to post into their destination and must be treated like passwords. Store one in a secret manager or environment variable; never hardcode it, commit it, or write it to logs.

```powershell
$env:TEAMS_WEBHOOK_URL = Read-Host 'Paste the Teams webhook URL'

# Safe dry run: no HTTP request is made.
$card | Send-AdaptiveCard -WebhookUrl $env:TEAMS_WEBHOOK_URL -WhatIf

# Send and receive a result object.
$result = $card | Send-AdaptiveCard -WebhookUrl $env:TEAMS_WEBHOOK_URL
$result
```

`Send-AdaptiveCard` places the card inside the Teams `message`/`attachments` envelope and posts JSON. Its returned result and errors do not include the webhook URL.

## Teams and schema compatibility

All cards target Adaptive Card schema version 1.5; the version is intentionally fixed. Microsoft Teams is the primary tested transport shape. Current Teams incoming-webhook documentation uses an outer `type: message` payload with an `application/vnd.microsoft.card.adaptive` attachment.

Host support can differ even for valid 1.5 elements. In particular:

- Incoming webhooks do not support `Action.Submit`.
- `Input.Text` requires a separate interactive host/workflow to collect values.
- Workflows are owner-associated and their trigger/action configuration determines whether interactive behavior is available.
- Teams imposes payload-size and rate limits; this module does not split or retry messages.

See Microsoft's [Teams incoming webhook documentation](https://learn.microsoft.com/en-us/microsoftteams/platform/webhooks-and-connectors/how-to/connectors-using) and the [Adaptive Cards schema explorer](https://adaptivecards.io/explorer/).

## Examples

The `Examples` directory contains:

- `SimpleAlert.ps1` — title, message, facts, and button
- `SecurityAlert.ps1` — fictional vulnerability alert
- `TableAlert.ps1` — PowerShell objects rendered as a table

Run one without sending anything:

```powershell
.\Examples\SimpleAlert.ps1
```

## Tests

Tests use Pester and mock all HTTP requests. No real webhook is contacted.

```powershell
Invoke-Pester .\Tests\AdaptiveCardBuilder.Tests.ps1
```

## Public commands

- `New-AdaptiveCard`
- `New-ACTextBlock`
- `New-ACFactSet`
- `New-ACTable`
- `New-ACTextInput`
- `New-ACButton`
- `ConvertTo-AdaptiveCardJson`
- `Export-AdaptiveCard`
- `Send-AdaptiveCard`

## License

MIT
