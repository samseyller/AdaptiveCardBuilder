@{
    RootModule        = 'AdaptiveCardBuilder.psm1'
    ModuleVersion     = '1.0.0'
    GUID              = 'c3e673fd-1c72-43a1-a992-dd5cb4a85793'
    Author            = 'AdaptiveCardBuilder contributors'
    CompanyName       = 'Community'
    Copyright         = '(c) 2026 AdaptiveCardBuilder contributors. MIT License.'
    Description       = 'Build, inspect, export, and send Adaptive Card 1.5 objects from PowerShell.'
    PowerShellVersion = '5.1'
    FunctionsToExport = @(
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
    CmdletsToExport   = @()
    VariablesToExport = @()
    AliasesToExport   = @()
    PrivateData       = @{
        PSData = @{
            Tags       = @('AdaptiveCards', 'MicrosoftTeams', 'Webhook')
            LicenseUri = 'https://opensource.org/license/mit'
        }
    }
}
