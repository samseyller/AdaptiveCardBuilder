function ConvertTo-TeamsWebhookPayload {
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory, ValueFromPipeline)]
        [ValidateNotNull()]
        [object] $Card
    )

    process {
        # Validate the card before placing the original object in the transport envelope.
        $null = ConvertTo-AdaptiveCardJson -Card $Card -Compress
        [pscustomobject] [ordered]@{
            type        = 'message'
            attachments = @(
                [pscustomobject] [ordered]@{
                    contentType = 'application/vnd.microsoft.card.adaptive'
                    contentUrl  = $null
                    content     = $Card
                }
            )
        }
    }
}
