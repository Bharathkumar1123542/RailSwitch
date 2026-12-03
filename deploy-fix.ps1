# Railway Deployment Fix - Quick Deploy Script
# This script commits and pushes the fixes to Railway

Write-Host "`n╔════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║   🚀 Railway Deployment Fix - Quick Deploy Script   ║" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════════════════════╝`n" -ForegroundColor Cyan

# Step 1: Show status
Write-Host "📋 Step 1: Checking Git Status..." -ForegroundColor Yellow
Write-Host ""
git status --short

Write-Host "`n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Gray

# Step 2: Confirm
Write-Host "`n🔍 Files to be committed:" -ForegroundColor Yellow
Write-Host "  • nixpacks.toml             - Removed [phases.install]" -ForegroundColor Cyan
Write-Host "  • railway.toml              - Removed buildCommand" -ForegroundColor Cyan
Write-Host "  • railway-config.json       - Removed buildCommand" -ForegroundColor Cyan
Write-Host "  • DEPLOYMENT_FILES.md       - Updated docs" -ForegroundColor Cyan
Write-Host "  • RAILWAY_TROUBLESHOOTING.md - New troubleshooting guide" -ForegroundColor Cyan
Write-Host "  • POST_FIX_CHECKLIST.md     - New deployment checklist" -ForegroundColor Cyan
Write-Host "  • COMMIT_MESSAGE.txt        - Commit message template" -ForegroundColor Cyan
Write-Host "  • deploy-fix.ps1            - This script" -ForegroundColor Cyan

Write-Host "`n━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Gray

$continue = Read-Host "`n❓ Proceed with commit and push? (y/n)"

if ($continue -ne "y" -and $continue -ne "Y") {
    Write-Host "`n⚠️  Deployment cancelled." -ForegroundColor Yellow
    Write-Host "   Run this script again when ready.`n" -ForegroundColor Gray
    exit 0
}

# Step 3: Stage files
Write-Host "`n📦 Step 2: Staging files..." -ForegroundColor Yellow
git add nixpacks.toml
git add railway.toml
git add railway-config.json
git add DEPLOYMENT_FILES.md
git add RAILWAY_TROUBLESHOOTING.md
git add POST_FIX_CHECKLIST.md
git add COMMIT_MESSAGE.txt
git add deploy-fix.ps1

Write-Host "   ✅ Files staged" -ForegroundColor Green

# Step 4: Commit
Write-Host "`n💾 Step 3: Committing changes..." -ForegroundColor Yellow
git commit -F COMMIT_MESSAGE.txt

if ($LASTEXITCODE -eq 0) {
    Write-Host "   ✅ Commit successful" -ForegroundColor Green
} else {
    Write-Host "   ❌ Commit failed" -ForegroundColor Red
    Write-Host "   Check git status and try manually" -ForegroundColor Gray
    exit 1
}

# Step 5: Push
Write-Host "`n🚀 Step 4: Pushing to remote repository..." -ForegroundColor Yellow
Write-Host "   This will trigger Railway deployment..." -ForegroundColor Gray

git push origin main

if ($LASTEXITCODE -eq 0) {
    Write-Host "   ✅ Push successful!" -ForegroundColor Green
} else {
    Write-Host "   ❌ Push failed" -ForegroundColor Red
    Write-Host "   Try manually: git push origin main" -ForegroundColor Gray
    exit 1
}

# Success!
Write-Host "`n╔════════════════════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "║          ✨ Deployment Fix Pushed Successfully! ✨     ║" -ForegroundColor Green
Write-Host "╚════════════════════════════════════════════════════════╝`n" -ForegroundColor Green

Write-Host "📊 Next Steps:" -ForegroundColor Yellow
Write-Host ""
Write-Host "1. Monitor build logs:" -ForegroundColor White
Write-Host "   railway logs --build" -ForegroundColor Cyan
Write-Host ""
Write-Host "2. Monitor application logs:" -ForegroundColor White
Write-Host "   railway logs" -ForegroundColor Cyan
Write-Host ""
Write-Host "3. Open Railway dashboard:" -ForegroundColor White
Write-Host "   railway open" -ForegroundColor Cyan
Write-Host ""
Write-Host "4. Check deployment status:" -ForegroundColor White
Write-Host "   railway status" -ForegroundColor Cyan
Write-Host ""

Write-Host "⏱️  Expected deployment time: 8-15 minutes" -ForegroundColor Gray
Write-Host "   • Build phase: 2-3 minutes" -ForegroundColor Gray
Write-Host "   • Pipeline execution: 5-10 minutes" -ForegroundColor Gray
Write-Host ""

Write-Host "📚 Documentation:" -ForegroundColor Yellow
Write-Host "   • POST_FIX_CHECKLIST.md - Detailed deployment steps" -ForegroundColor Cyan
Write-Host "   • RAILWAY_TROUBLESHOOTING.md - Issue details" -ForegroundColor Cyan
Write-Host ""

Write-Host "🎉 Deployment initiated! Monitor with: railway logs --build`n" -ForegroundColor Green
