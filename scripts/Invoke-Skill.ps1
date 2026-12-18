<#
.SYNOPSIS
PowerShell runner for standalone skill repository aut-slack-discord-telegram-bots.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/aut-slack-discord-telegram-bots'
)

$ErrorActionPreference = 'Stop'
$SkillId = '239'
$SkillSlug = 'aut-slack-discord-telegram-bots'
$RepoUrl = 'https://github.com/vbc-official/aut-slack-discord-telegram-bots.git'

$RequiredInputs = @(
    @{ Field = 'Target Platform(s)'; Detail = 'Slack (Bolt / Events API / Incoming Webhook), Discord (Interactions / Bot API), or Telegram (Bot API webhook/long-polling).' },
    @{ Field = 'Bot Capabilities'; Detail = 'Outbound-only alerts, slash commands, interactive buttons/modals, and required user/role permissions.' },
    @{ Field = 'Runtime & Hosting'; Detail = 'Node.js/Python service, serverless function (Cloudflare Workers, AWS Lambda), or local polling daemon.' },
    @{ Field = 'Secrets & Allowlists'; Detail = 'Environment variable names for signing secrets/bot tokens and authorized channel or user IDs.' }
)
$Checklist = @(
    'Signature-verified webhook handler or authenticated polling bot.',
    'Fast-ACK (< 3s) + async follow-up pattern for slash commands.',
    'User/channel allowlist check and mention-safe message truncation.',
    'Verified `429` retry handling and staging channel test run.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Building Alerting and Slash-Command Bots for Slack, Discord, and Telegram'
            Category = 'Workflow Automation & Scripting'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
