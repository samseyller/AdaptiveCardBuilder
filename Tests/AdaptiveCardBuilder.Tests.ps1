$modulePath = Join-Path (Split-Path $PSScriptRoot -Parent) 'AdaptiveCardBuilder.psd1'
Import-Module $modulePath -Force

Describe 'AdaptiveCardBuilder' {
    Context 'New-AdaptiveCard' {
        It 'creates the required version 1.5 root structure' {
            $card = New-AdaptiveCard -Body @()
            $card.'$schema' | Should Be 'http://adaptivecards.io/schemas/adaptive-card.json'
            $card.type | Should Be 'AdaptiveCard'
            $card.version | Should Be '1.5'
            @($card.body).Count | Should Be 0
        }
    }

    Context 'Element builders' {
        It 'omits unused TextBlock properties' {
            $text = New-ACTextBlock -Text 'Hello'
            @($text.PSObject.Properties.Name) | Should Be @('type', 'text')
        }

        It 'sets supplied TextBlock properties' {
            $text = New-ACTextBlock -Text 'Alert' -Size Large -Weight Bolder -Color Attention -Wrap -Subtle -MaxLines 2 -HorizontalAlignment Center -Spacing Medium
            $text.size | Should Be 'Large'
            $text.weight | Should Be 'Bolder'
            $text.color | Should Be 'Attention'
            $text.wrap | Should Be $true
            $text.isSubtle | Should Be $true
            $text.maxLines | Should Be 2
            $text.horizontalAlignment | Should Be 'Center'
            $text.spacing | Should Be 'Medium'
        }

        It 'converts fact values to strings' {
            $factSet = New-ACFactSet -Facts @{ Count = 42 }
            $factSet.type | Should Be 'FactSet'
            $factSet.facts[0].value | Should Be '42'
        }

        It 'preserves ordered dictionary order' {
            $factSet = New-ACFactSet -Facts ([ordered]@{ First = 1; Second = 2; Third = 3 })
            @($factSet.facts.title) | Should Be @('First', 'Second', 'Third')
        }

        It 'creates facts from a PowerShell object and preserves property order' {
            $inputObject = [pscustomobject] [ordered]@{
                ComputerName     = 'example.com'
                RemotePort       = 443
                TcpTestSucceeded = $true
            }

            $factSet = New-ACFactSet -InputObject $inputObject
            @($factSet.facts.title) | Should Be @('ComputerName', 'RemotePort', 'TcpTestSucceeded')
            @($factSet.facts.value) | Should Be @('example.com', '443', 'True')
        }

        It 'accepts one object from the pipeline and selects properties in requested order' {
            $inputObject = [pscustomobject] [ordered]@{
                ComputerName = 'example.com'
                RemoteAddress = '192.0.2.10'
                RemotePort = 443
                TcpTestSucceeded = $true
            }

            $factSet = $inputObject | New-ACFactSet -Property TcpTestSucceeded, ComputerName
            @($factSet.facts.title) | Should Be @('TcpTestSucceeded', 'ComputerName')
            @($factSet.facts.value) | Should Be @('True', 'example.com')
        }

        It 'converts null object properties to empty strings' {
            $factSet = [pscustomobject]@{ Result = $null } | New-ACFactSet
            $factSet.facts[0].value | Should Be ''
        }

        It 'rejects a requested property that does not exist' {
            $errorMessage = $null
            try {
                [pscustomobject]@{ Name = 'one' } |
                    New-ACFactSet -Property Missing -ErrorAction Stop
            }
            catch {
                $errorMessage = $_.Exception.Message
            }

            $errorMessage | Should Match "property named 'Missing'"
        }

        It 'rejects multiple pipeline objects and recommends a table' {
            $errorMessage = $null
            try {
                @([pscustomobject]@{ Name = 'one' }, [pscustomobject]@{ Name = 'two' }) |
                    New-ACFactSet -ErrorAction Stop
            }
            catch {
                $errorMessage = $_.Exception.Message
            }

            $errorMessage | Should Match 'New-ACTable'
        }

        It 'creates an Action.OpenUrl button' {
            $button = New-ACButton -Text 'Open' -Url 'https://example.com' -Style Positive
            $button.type | Should Be 'Action.OpenUrl'
            $button.title | Should Be 'Open'
            $button.url | Should Be 'https://example.com'
            $button.style | Should Be 'Positive'
        }

        It 'creates an Input.Text element' {
            $input = New-ACTextInput -Id Notes -Label 'Notes' -Placeholder 'Enter notes' -Multiline -IsRequired -ErrorMessage 'Required' -MaxLength 500
            $input.type | Should Be 'Input.Text'
            $input.id | Should Be 'Notes'
            $input.isMultiline | Should Be $true
            $input.isRequired | Should Be $true
            $input.maxLength | Should Be 500
        }
    }

    Context 'New-ACTable' {
        BeforeEach {
            $script:tableData = @(
                [pscustomobject] [ordered]@{ Hostname = 'WS01'; Severity = 'Critical'; CVE = 'CVE-1' }
                [pscustomobject] [ordered]@{ Hostname = 'WS02'; Severity = 'High'; CVE = 'CVE-2' }
            )
        }

        It 'derives ordered headers and creates multiple rows' {
            $table = New-ACTable -InputObject $tableData
            @($table.rows[0].cells.items.text) | Should Be @('Hostname', 'Severity', 'CVE')
            $table.rows.Count | Should Be 3
            $table.rows[1].cells[0].items[0].text | Should Be 'WS01'
            $table.rows[2].cells[0].items[0].text | Should Be 'WS02'
        }

        It 'wraps every table cell TextBlock' {
            $table = $tableData | New-ACTable
            foreach ($row in $table.rows) {
                foreach ($cell in $row.cells) { $cell.items[0].wrap | Should Be $true }
            }
        }

        It 'handles empty input' {
            $table = New-ACTable -InputObject @()
            @($table.columns).Count | Should Be 0
            @($table.rows).Count | Should Be 0
        }
    }

    Context 'JSON and export' {
        It 'serializes nested content without truncation and parses as JSON' {
            $nested = [pscustomobject]@{ type = 'TextBlock'; text = 'deep value' }
            foreach ($number in 1..20) { $nested = [pscustomobject]@{ type = 'Container'; items = @($nested) } }
            $card = New-AdaptiveCard -Body @($nested)
            $parsed = $card | ConvertTo-AdaptiveCardJson | ConvertFrom-Json
            $cursor = $parsed.body[0]
            foreach ($number in 1..20) { $cursor = $cursor.items[0] }
            $cursor.text | Should Be 'deep value'
        }

        It 'exports valid UTF-8 JSON' {
            $path = Join-Path $TestDrive 'card.json'
            $unicodeText = 'caf' + [char] 0x00E9
            $file = New-AdaptiveCard -Body @(New-ACTextBlock -Text $unicodeText) | Export-AdaptiveCard -Path $path
            $file.FullName | Should Be $path
            (Get-Content -LiteralPath $path -Raw -Encoding UTF8 | ConvertFrom-Json).body[0].text | Should Be $unicodeText
        }
    }

    Context 'Teams webhook transport' {
        BeforeEach {
            $global:ACBTestSentBody = $null
            Mock Invoke-RestMethod -ModuleName AdaptiveCardBuilder {
                param($Uri, $Method, $ContentType, $Body, $ErrorAction)
                $global:ACBTestSentBody = $Body
                1
            }
        }

        It 'posts the documented Teams attachment envelope and returns a safe result' {
            $secretUrl = 'https://example.invalid/webhook/secret-token'
            $result = New-AdaptiveCard -Body @(New-ACTextBlock -Text 'Test') | Send-AdaptiveCard -WebhookUrl $secretUrl
            Assert-MockCalled Invoke-RestMethod -ModuleName AdaptiveCardBuilder -Times 1 -Exactly -Scope It
            $payload = $global:ACBTestSentBody | ConvertFrom-Json
            $payload.type | Should Be 'message'
            $payload.attachments[0].contentType | Should Be 'application/vnd.microsoft.card.adaptive'
            $payload.attachments[0].content.version | Should Be '1.5'
            $result.Success | Should Be $true
            $result.WasSent | Should Be $true
            ($result | Out-String) | Should Not Match ([regex]::Escape($secretUrl))
        }

        It 'does not transmit under WhatIf' {
            $result = New-AdaptiveCard -Body @() | Send-AdaptiveCard -WebhookUrl 'https://example.invalid/webhook/secret' -WhatIf
            Assert-MockCalled Invoke-RestMethod -ModuleName AdaptiveCardBuilder -Times 0 -Exactly -Scope It
            $result.WasSent | Should Be $false
        }
    }
}

Remove-Variable ACBTestSentBody -Scope Global -ErrorAction SilentlyContinue
