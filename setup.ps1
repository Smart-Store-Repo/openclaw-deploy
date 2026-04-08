# OpenClaw Setup for Windows (PowerShell)
$ErrorActionPreference = "Stop"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  OpenClaw Setup" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Set-Location $PSScriptRoot

# Check Docker
try {
    docker compose version | Out-Null
    Write-Host "[OK] Docker is available" -ForegroundColor Green
} catch {
    Write-Host "ERROR: Docker is not installed or not running." -ForegroundColor Red
    exit 1
}

# Create .env if missing
if (-not (Test-Path .env)) {
    Copy-Item .env.example .env
    Write-Host "[OK] Created .env from .env.example" -ForegroundColor Green
} else {
    Write-Host "[OK] .env already exists" -ForegroundColor Green
}

# Read current .env
$envContent = Get-Content .env -Raw

# Generate gateway token if empty
if ($envContent -match 'OPENCLAW_GATEWAY_TOKEN=\s*$' -or $envContent -match 'OPENCLAW_GATEWAY_TOKEN=$') {
    $bytes = New-Object byte[] 32
    [System.Security.Cryptography.RandomNumberGenerator]::Fill($bytes)
    $token = ($bytes | ForEach-Object { $_.ToString("x2") }) -join ""
    $envContent = $envContent -replace 'OPENCLAW_GATEWAY_TOKEN=.*', "OPENCLAW_GATEWAY_TOKEN=$token"
    Set-Content .env $envContent -NoNewline
    Write-Host "[OK] Generated gateway token" -ForegroundColor Green
} else {
    $token = ($envContent | Select-String 'OPENCLAW_GATEWAY_TOKEN=(.+)').Matches.Groups[1].Value
    Write-Host "[OK] Gateway token already set" -ForegroundColor Green
}

# Prompt for OpenRouter API key if empty
$envContent = Get-Content .env -Raw
if ($envContent -match 'OPENROUTER_API_KEY=\s*$' -or $envContent -match 'OPENROUTER_API_KEY=$') {
    Write-Host ""
    Write-Host "You need an OpenRouter API key." -ForegroundColor Yellow
    Write-Host "Get one free at: https://openrouter.ai/keys" -ForegroundColor Yellow
    Write-Host ""
    $apiKey = Read-Host "Paste your OpenRouter API key"
    if ([string]::IsNullOrWhiteSpace($apiKey)) {
        Write-Host "ERROR: API key is required." -ForegroundColor Red
        exit 1
    }
    $envContent = $envContent -replace 'OPENROUTER_API_KEY=.*', "OPENROUTER_API_KEY=$apiKey"
    Set-Content .env $envContent -NoNewline
    Write-Host "[OK] API key saved" -ForegroundColor Green
} else {
    $apiKey = ($envContent | Select-String 'OPENROUTER_API_KEY=(.+)').Matches.Groups[1].Value
    Write-Host "[OK] OpenRouter API key already set" -ForegroundColor Green
}

# Create config directories
New-Item -ItemType Directory -Force -Path config/identity, config/agents/main/agent, config/agents/main/sessions | Out-Null

# Inject secrets into config
$configPath = "config/openclaw.json"
$config = Get-Content $configPath -Raw
$config = $config -replace '__GATEWAY_TOKEN__', $token
$config = $config -replace '__OPENROUTER_API_KEY__', $apiKey
Set-Content $configPath $config -NoNewline
Write-Host "[OK] Config updated" -ForegroundColor Green

# Build and start
Write-Host ""
Write-Host "Building Docker image (this may take a few minutes on first run)..."
docker compose build --quiet

Write-Host ""
Write-Host "Starting OpenClaw..."
docker compose up -d

Write-Host ""
Write-Host "Waiting for gateway to be ready..."
Start-Sleep -Seconds 8

$port = if ($envContent -match 'OPENCLAW_PORT=(\d+)') { $Matches[1] } else { "18800" }

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  OpenClaw is running!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "  Dashboard:  http://127.0.0.1:$port"
Write-Host "  Token:      $token"
Write-Host ""
Write-Host "  Paste the token in the Gateway-Token"
Write-Host "  field and click Connect."
Write-Host ""
Write-Host "  To switch AI models in chat:"
Write-Host "    /model moonshot/kimi-k2.5"
Write-Host "    /model qwen/qwen3-coder-480b:free"
Write-Host "    /model anthropic/claude-opus-4-6"
Write-Host "    /model openai/gpt-4o"
Write-Host "========================================" -ForegroundColor Green
