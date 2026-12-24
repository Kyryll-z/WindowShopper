# Runs the daily check ("watch") and prints one line per step, so the window
# shows progress instead of sitting blank until the end. Task Scheduler runs this.
param([string]$Prompt = 'watch')

Set-Location (Split-Path $PSScriptRoot -Parent)
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$Host.UI.RawUI.WindowTitle = 'WindowShopper daily check'

function Write-Step([string]$text, [string]$color = 'Gray') {
    Write-Host ('{0}  {1}' -f (Get-Date -Format 'HH:mm:ss'), $text) -ForegroundColor $color
}

function Get-Host([string]$url) {
    try { ([Uri]$url).Host -replace '^www\.', '' } catch { $url }
}

function Get-StepText($tool) {
    $in = $tool.input
    switch -Regex ($tool.name) {
        'navigate$|lupa__open$'     { return 'Opening ' + (Get-Host $in.url) }
        'db_write$'                 { return 'Saving to the page' }
        'db_(list|get|query)$'      { return 'Reading the page' }
        'get_page_text$|read_page$|lupa__part$' { return 'Reading the store page' }
        'find$'                     { return 'Looking on the page' }
        'computer$'                 { if ($in.action -eq 'screenshot') { return 'Looking at the page' } return $null }
        '^(Read|Grep|Glob)$'        { return 'Reading the rules' }
        'tabs_close'                { return 'Closing tabs' }
        default                     { return $null }
    }
}

Write-Step 'Daily check started' 'Cyan'
$last = ''
& claude --chrome -p $Prompt --output-format stream-json --verbose 2>&1 | ForEach-Object {
    $line = [string]$_
    if (-not $line.StartsWith('{')) { return }
    try { $e = $line | ConvertFrom-Json } catch { return }

    if ($e.type -eq 'assistant') {
        foreach ($b in $e.message.content) {
            if ($b.type -eq 'text' -and $b.text.Trim()) {
                $first = ($b.text.Trim() -split "`n")[0]
                if ($first.Length -gt 110) { $first = $first.Substring(0, 110) + '...' }
                Write-Step $first 'White'
            } elseif ($b.type -eq 'tool_use') {
                $t = Get-StepText $b
                if ($t -and $t -ne $last) { Write-Step $t; $last = $t }
            }
        }
    } elseif ($e.type -eq 'user') {
        foreach ($b in $e.message.content) {
            if ($b.type -eq 'tool_result' -and $b.is_error) {
                $msg = if ($b.content -is [string]) { $b.content } else { ($b.content | ForEach-Object { $_.text }) -join ' ' }
                if ($msg.Length -gt 110) { $msg = $msg.Substring(0, 110) + '...' }
                Write-Step "  refused: $msg" 'DarkYellow'
            }
        }
    } elseif ($e.type -eq 'result') {
        Write-Host ''
        Write-Host $e.result
        Write-Host ''
        $min = [Math]::Round($e.duration_ms / 60000, 1)
        if ($e.is_error) { Write-Step "Daily check ended with an error after $min min" 'Red' }
        else { Write-Step "Daily check finished in $min min" 'Green' }
    }
}
