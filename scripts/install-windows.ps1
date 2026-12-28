# CGNForce AI FinallyCore Windows installer (PowerShell 5.1+)
$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $PSScriptRoot
Set-Location $Root

function New-Secret([int]$Bytes = 36) {
  $buffer = New-Object byte[] $Bytes
  $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
  try { $rng.GetBytes($buffer) } finally { $rng.Dispose() }
  return [Convert]::ToBase64String($buffer).TrimEnd('=').Replace('+','-').Replace('/','_')
}

function Set-EnvValue([string]$Text, [string]$Key, [string]$Value) {
  $pattern = "(?m)^" + [regex]::Escape($Key) + "=.*$"
  $line = $Key + "=" + $Value
  if ([regex]::IsMatch($Text, $pattern)) {
    return [regex]::Replace($Text, $pattern, [System.Text.RegularExpressions.MatchEvaluator]{ param($m) $line })
  }
  return $Text.TrimEnd() + "`r`n" + $line + "`r`n"
}

function Test-LocalPortAvailable([int]$Port) {
  $listener = $null
  try {
    $listener = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Any, $Port)
    $listener.Start()
    return $true
  } catch {
    return $false
  } finally {
    if ($listener) { $listener.Stop() }
  }
}

if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
  throw "Docker CLI was not found. Install Docker Desktop first: https://www.docker.com/products/docker-desktop/"
}
docker info *> $null
if ($LASTEXITCODE -ne 0) {
  throw "Docker Desktop engine is not running. Start Docker Desktop and confirm 'docker version' shows Client and Server."
}

$EnvPath = Join-Path $Root ".env"
$ExamplePath = Join-Path $Root ".env.example"
if (-not (Test-Path $EnvPath)) {
  Copy-Item $ExamplePath $EnvPath
  Write-Host "Created local .env from .env.example"
}
$Text = Get-Content $EnvPath -Raw

$Generated = @{
  ARTIFACT_DB_PASSWORD = New-Secret 24
  ARTIFACT_JWT_SECRET = New-Secret 48
  ARTIFACT_ADMIN_PASSWORD = New-Secret 18
  N8N_WEBHOOK_SECRET = New-Secret 48
  N8N_ENCRYPTION_KEY = New-Secret 48
  N8N_BASIC_AUTH_PASSWORD = New-Secret 24
  CGN_WEBHOOK_SECRET = New-Secret 48
}
foreach ($key in $Generated.Keys) {
  $current = [regex]::Match($Text, "(?m)^" + [regex]::Escape($key) + "=(.*)$")
  if (-not $current.Success -or $current.Groups[1].Value -match "^CHANGE_ME") {
    $Text = Set-EnvValue $Text $key $Generated[$key]
  }
}

$portMatch = [regex]::Match($Text, "(?m)^CGN_AI_CENTER_PORT=([0-9]+)$")
$aiPort = if ($portMatch.Success) { [int]$portMatch.Groups[1].Value } else { 3000 }
if ($aiPort -lt 1 -or $aiPort -gt 65535) {
  throw "CGN_AI_CENTER_PORT must be between 1 and 65535."
}
if ($aiPort -eq 3001 -or $aiPort -eq 5678 -or -not (Test-LocalPortAvailable $aiPort)) {
  $requestedPort = $aiPort
  $aiPort = 0
  for ($candidate = 3000; $candidate -le 3099; $candidate++) {
    if ($candidate -eq 3001 -or $candidate -eq 5678) { continue }
    if (Test-LocalPortAvailable $candidate) { $aiPort = $candidate; break }
  }
  if ($aiPort -eq 0) { throw "No available host port found for CGN AI Center in range 3000-3099." }
  Write-Warning "Port $requestedPort is unavailable. CGN AI Center will use port $aiPort."
}
$Text = Set-EnvValue $Text "CGN_AI_CENTER_PORT" ([string]$aiPort)
[System.IO.File]::WriteAllText($EnvPath, $Text, ([System.Text.UTF8Encoding]::new($false)))

Write-Host ""
Write-Host "Starting CGNForce AI FinallyCore services. The first build may take several minutes."
docker compose up -d --build
if ($LASTEXITCODE -ne 0) {
  docker compose ps
  throw "Docker Compose failed. Inspect details with: docker compose logs --tail=150"
}

$FinalEnv = Get-Content $EnvPath
$AdminEmail = (($FinalEnv | Where-Object { $_ -match '^ARTIFACT_ADMIN_EMAIL=' }) -replace '^ARTIFACT_ADMIN_EMAIL=', '')
$AdminPassword = (($FinalEnv | Where-Object { $_ -match '^ARTIFACT_ADMIN_PASSWORD=' }) -replace '^ARTIFACT_ADMIN_PASSWORD=', '')

Write-Host ""
Write-Host "CGNForce AI FinallyCore containers have been started."
Write-Host "Artifact Hub:  http://localhost:3001"
Write-Host "AI Center:     http://localhost:$aiPort"
Write-Host "n8n:           http://localhost:5678"
Write-Host "Artifact Hub initial owner email: $AdminEmail"
Write-Host "Artifact Hub initial owner password: $AdminPassword"
Write-Host ""
Write-Host "Configure SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY in .env before database-backed AI Center operations."
Write-Host "Keep .env private and store the initial owner password securely."
