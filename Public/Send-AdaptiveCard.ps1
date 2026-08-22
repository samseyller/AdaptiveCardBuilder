function Send-AdaptiveCard {
    <#
    .SYNOPSIS
    Sends an Adaptive Card to a Microsoft Teams webhook.
    .DESCRIPTION
    Wraps the card in the Microsoft Teams message attachment envelope. The webhook URL is treated as a secret and is not returned or written to verbose output.
    .EXAMPLE
    $card | Send-AdaptiveCard -WebhookUrl $env:TEAMS_WEBHOOK_URL -WhatIf
    #>
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'Medium')]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory, ValueFromPipeline)]
        [ValidateNotNull()]
        [object] $Card,

        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string] $WebhookUrl
    )

    process {
        $webhookUri = $null
        if (-not [System.Uri]::TryCreate($WebhookUrl, [System.UriKind]::Absolute, [ref] $webhookUri) -or
            $webhookUri.Scheme -notin @('http', 'https')) {
            throw [System.ArgumentException]::new('WebhookUrl must be an absolute HTTP or HTTPS URL.')
        }

        $payload = ConvertTo-TeamsWebhookPayload -Card $Card
        try {
            $payloadJson = ConvertTo-Json -InputObject $payload -Depth 100 -Compress -ErrorAction Stop
        }
        catch {
            throw [System.InvalidOperationException]::new('Teams webhook payload serialization failed.', $_.Exception)
        }

        if (-not $PSCmdlet.ShouldProcess('Microsoft Teams webhook', 'Send Adaptive Card')) {
            return [pscustomobject] [ordered]@{
                Success    = $false
                StatusCode = $null
                Timestamp  = Get-Date
                WasSent    = $false
            }
        }

        try {
            $response = Invoke-RestMethod -Uri $webhookUri -Method Post -ContentType 'application/json' -Body $payloadJson -ErrorAction Stop
            [pscustomobject] [ordered]@{
                Success    = $true
                StatusCode = 200
                Timestamp  = Get-Date
                WasSent    = $true
                Response   = $response
            }
        }
        catch {
            $statusCode = $null
            if ($null -ne $_.Exception.Response -and $null -ne $_.Exception.Response.StatusCode) {
                $statusCode = [int] $_.Exception.Response.StatusCode
            }
            $message = if ($null -ne $statusCode) {
                "Microsoft Teams webhook request failed with HTTP status $statusCode."
            }
            else {
                'Microsoft Teams webhook request failed.'
            }
            $safeException = [System.Net.Http.HttpRequestException]::new($message)
            $errorRecord = [System.Management.Automation.ErrorRecord]::new(
                $safeException,
                'AdaptiveCardWebhookFailed',
                [System.Management.Automation.ErrorCategory]::ConnectionError,
                'Microsoft Teams webhook'
            )
            $PSCmdlet.ThrowTerminatingError($errorRecord)
        }
    }
}
