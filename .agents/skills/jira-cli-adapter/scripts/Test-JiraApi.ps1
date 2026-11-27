#Requires -Version 7
param(
    $Site,
    $User
)

$ErrorActionPreference = 'Stop'

$configPath = Join-Path $PSScriptRoot 'jira.config.json'
$config = if (Test-Path $configPath) { Get-Content $configPath -Raw | ConvertFrom-Json } else { $null }

$site   = $Site  ?? $env:JIRA_URL   ?? $config.server
$email  = $User  ?? $env:JIRA_EMAIL ?? $config.email

if (-not $site)  { Write-Error "No site URL. Pass -Site or set JIRA_URL."; exit 1 }
if (-not $email) { Write-Error "No account email. Pass -User or set JIRA_EMAIL."; exit 1 }

$token = $env:JIRA_API_TOKEN
if (-not $token) { $token = [Environment]::GetEnvironmentVariable('JIRA_API_TOKEN', 'User') }
if (-not $token) { $token = [Environment]::GetEnvironmentVariable('JIRA_API_TOKEN', 'Machine') }
if (-not $token) { Write-Error "JIRA_API_TOKEN not found in process, user, or machine scope."; exit 1 }

$auth = 'Basic ' + [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes("${email}:${token}"))

try {
    $me = Invoke-RestMethod -Uri "$site/rest/api/3/myself" -Headers @{ Authorization = $auth } -Method Get -TimeoutSec 15
    "OK 200 — authenticated as: $($me.displayName) ($($me.accountId)) at $site"
} catch {
    $status = $_.Exception.Response.StatusCode.value__
    $detail = if ($status -eq 401) { 'token rejected (401) — check JIRA_API_TOKEN' } else { $_.Exception.Message }
    Write-Error "Jira API test failed: $status $detail"
    exit 1
}
