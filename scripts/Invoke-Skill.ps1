<#
.SYNOPSIS
PowerShell runner for standalone skill repository mob-vscode-ide-extension-builder.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/mob-vscode-ide-extension-builder'
)

$ErrorActionPreference = 'Stop'
$SkillId = '099'
$SkillSlug = 'mob-vscode-ide-extension-builder'
$RepoUrl = 'https://github.com/vbc-official/mob-vscode-ide-extension-builder.git'

$RequiredInputs = @(
    @{ Field = 'Extension Surface'; Detail = 'Commands, sidebar TreeView, WebviewPanel, StatusBar, or Language features.' },
    @{ Field = 'Activation Triggers'; Detail = 'Languages, files, commands, or views that should activate the extension.' },
    @{ Field = 'Bundler & Runtime'; Detail = 'esbuild or webpack bundling for Node/Web extension host compatibility.' },
    @{ Field = 'Distribution Target'; Detail = 'Visual Studio Marketplace, Open VSX, or private .vsix distribution.' }
)
$Checklist = @(
    'Clean package.json with minimal activationEvents and complete contributes schema.',
    'Bundled extension host code with zero leaked Disposables.',
    'Nonce-protected Webview with typed postMessage protocol and state persistence.',
    'Passing @vscode/test-electron suite and lean .vsix package verified with vsce.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Authoring VS Code Extensions with Language Features and Webviews'
            Category = 'Mobile, Desktop & Extensions'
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
