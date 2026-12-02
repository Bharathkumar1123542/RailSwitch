# RailSwitch Railway Deployment Script
# Run this script to deploy your project to Railway.app

Write-Host "=" -NoNewline -ForegroundColor Cyan
Write-Host ("=" * 59) -ForegroundColor Cyan
Write-Host "🚂 RailSwitch Railway.app Deployment Script" -ForegroundColor Green
Write-Host "=" -NoNewline -ForegroundColor Cyan
Write-Host ("=" * 59) -ForegroundColor Cyan
Write-Host ""

# Check if Railway CLI is installed
Write-Host "🔍 Checking for Railway CLI..." -ForegroundColor Yellow
$railwayExists = Get-Command railway -ErrorAction SilentlyContinue

if (-not $railwayExists) {
    Write-Host "❌ Railway CLI not found!" -ForegroundColor Red
    Write-Host ""
    Write-Host "Install Railway CLI with one of these methods:" -ForegroundColor Yellow
    Write-Host "  1. Using npm: npm install -g @railway/cli" -ForegroundColor Cyan
    Write-Host "  2. Using PowerShell: iwr https://railway.app/install.ps1 | iex" -ForegroundColor Cyan
    Write-Host ""
    exit 1
}

Write-Host "✅ Railway CLI found" -ForegroundColor Green
Write-Host ""

# Run verification script
Write-Host "🔍 Running pre-deployment verification..." -ForegroundColor Yellow
python verify_deployment.py

if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "❌ Verification failed. Please fix the issues above." -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "=" -NoNewline -ForegroundColor Cyan
Write-Host ("=" * 59) -ForegroundColor Cyan
Write-Host "🚀 Starting Railway Deployment" -ForegroundColor Green
Write-Host "=" -NoNewline -ForegroundColor Cyan
Write-Host ("=" * 59) -ForegroundColor Cyan
Write-Host ""

# Check if already logged in
Write-Host "🔐 Checking Railway authentication..." -ForegroundColor Yellow
railway whoami 2>$null

if ($LASTEXITCODE -ne 0) {
    Write-Host "⚠️  Not logged in to Railway" -ForegroundColor Yellow
    Write-Host "Opening browser for login..." -ForegroundColor Cyan
    railway login
    
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ Login failed" -ForegroundColor Red
        exit 1
    }
}

Write-Host "✅ Authenticated with Railway" -ForegroundColor Green
Write-Host ""

# Check if project is initialized
Write-Host "🔍 Checking Railway project..." -ForegroundColor Yellow
railway status 2>$null

if ($LASTEXITCODE -ne 0) {
    Write-Host "⚠️  No Railway project found. Initializing..." -ForegroundColor Yellow
    railway init
    
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ Project initialization failed" -ForegroundColor Red
        exit 1
    }
}

Write-Host "✅ Railway project ready" -ForegroundColor Green
Write-Host ""

# Prompt for environment variables
Write-Host "🔑 Environment Variables Setup" -ForegroundColor Cyan
Write-Host "=" -NoNewline -ForegroundColor Cyan
Write-Host ("=" * 59) -ForegroundColor Cyan
Write-Host ""
Write-Host "You need to set your API keys. Options:" -ForegroundColor Yellow
Write-Host "  1. Set them now interactively" -ForegroundColor White
Write-Host "  2. Set them manually in Railway dashboard" -ForegroundColor White
Write-Host "  3. Skip (if already set)" -ForegroundColor White
Write-Host ""

$choice = Read-Host "Choose option (1/2/3)"

if ($choice -eq "1") {
    Write-Host ""
    $groqKey = Read-Host "Enter GROQ_API_KEY" -AsSecureString
    $geminiKey = Read-Host "Enter GEMINI_API_KEY" -AsSecureString
    
    # Convert SecureString to plain text for Railway CLI
    $groqPlain = [Runtime.InteropServices.Marshal]::PtrToStringAuto(
        [Runtime.InteropServices.Marshal]::SecureStringToBSTR($groqKey))
    $geminiPlain = [Runtime.InteropServices.Marshal]::PtrToStringAuto(
        [Runtime.InteropServices.Marshal]::SecureStringToBSTR($geminiKey))
    
    Write-Host ""
    Write-Host "Setting environment variables..." -ForegroundColor Yellow
    railway variables set GROQ_API_KEY="$groqPlain"
    railway variables set GEMINI_API_KEY="$geminiPlain"
    railway variables set RAILSWITCH_MODELS="qwen/qwen3.8-27b,gemini-3.5-flash-lite"
    railway variables set PYTHONPATH="."
    
    Write-Host "✅ Environment variables set" -ForegroundColor Green
} elseif ($choice -eq "2") {
    Write-Host ""
    Write-Host "⚠️  Remember to set these variables in Railway dashboard:" -ForegroundColor Yellow
    Write-Host "  - GROQ_API_KEY" -ForegroundColor Cyan
    Write-Host "  - GEMINI_API_KEY" -ForegroundColor Cyan
    Write-Host "  - RAILSWITCH_MODELS" -ForegroundColor Cyan
    Write-Host "  - PYTHONPATH" -ForegroundColor Cyan
    Write-Host ""
    Read-Host "Press Enter when ready to continue"
}

Write-Host ""
Write-Host "🚀 Deploying to Railway..." -ForegroundColor Green
railway up

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "=" -NoNewline -ForegroundColor Green
    Write-Host ("=" * 59) -ForegroundColor Green
    Write-Host "🎉 Deployment Complete!" -ForegroundColor Green
    Write-Host "=" -NoNewline -ForegroundColor Green
    Write-Host ("=" * 59) -ForegroundColor Green
    Write-Host ""
    Write-Host "View your deployment:" -ForegroundColor Cyan
    Write-Host "  Dashboard: railway open" -ForegroundColor White
    Write-Host "  Logs: railway logs" -ForegroundColor White
    Write-Host ""
} else {
    Write-Host ""
    Write-Host "❌ Deployment failed. Check the error messages above." -ForegroundColor Red
    Write-Host "Get help: https://docs.railway.app" -ForegroundColor Cyan
    exit 1
}
