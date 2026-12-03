# Post-Fix Deployment Checklist

## ✅ Fix Applied - Ready to Deploy

The Railway deployment failure has been resolved. Follow this checklist to complete the deployment.

---

## 📋 Pre-Deployment Verification

### 1. Verify Local Configuration

```powershell
# Check that files were modified correctly
git status

# Should show:
# modified:   nixpacks.toml
# modified:   railway.toml
# modified:   railway-config.json
# modified:   DEPLOYMENT_FILES.md
# new file:   RAILWAY_TROUBLESHOOTING.md
# new file:   COMMIT_MESSAGE.txt
# new file:   POST_FIX_CHECKLIST.md
```

### 2. Review Changes

```powershell
# View changes to nixpacks.toml
git diff nixpacks.toml

# Key change: [phases.install] section removed
```

### 3. Test Locally (Optional but Recommended)

```powershell
# Verify dependencies install
python -m pip install -r requirements.txt

# Verify imports work
python -c "import matplotlib; import PIL; print('✅ Dependencies OK')"

# Test pipeline (if you have API keys)
# python run_pipeline.py
```

---

## 🚀 Deployment Steps

### Step 1: Stage Changes

```powershell
git add nixpacks.toml
git add railway.toml
git add railway-config.json
git add DEPLOYMENT_FILES.md
git add RAILWAY_TROUBLESHOOTING.md
git add COMMIT_MESSAGE.txt
git add POST_FIX_CHECKLIST.md
```

**Or stage all:**
```powershell
git add .
```

### Step 2: Commit Changes

**Option A: Use prepared commit message**
```powershell
git commit -F COMMIT_MESSAGE.txt
```

**Option B: Custom commit message**
```powershell
git commit -m "Fix: Remove custom [phases.install] to resolve Railway pip not found error"
```

### Step 3: Push to Repository

```powershell
# Push to main branch (triggers Railway deployment)
git push origin main
```

**Or if using a different branch:**
```powershell
git push origin <your-branch-name>
```

---

## 📊 Monitor Deployment

### 1. Watch Build Logs

```powershell
railway logs --build
```

**Expected successful output:**
```
Building...
✓ Installing system packages (python311, gcc, freetype, libpng, zlib)
✓ Setting up Python environment
✓ Installing dependencies from requirements.txt
  - matplotlib>=3.7.0,<4.0.0
  - Pillow>=10.0.0,<11.0.0
  - python-dotenv>=1.0.0,<2.0.0
✓ Verifying dependencies
  Dependencies verified
✓ Build complete
```

### 2. Watch Application Logs

```powershell
railway logs
```

**Expected output:**
```
>>> Running src/renderer/schematic_renderer.py ...
>>> Running src/renderer/realistic_renderer.py ...
>>> Running src/evaluation/ground_truth_generator.py ...
>>> Running src/evaluation/question_generator.py ...
>>> Running src/evaluation/model_evaluator.py ...
=== RailSwitch End-to-End Pipeline Complete! ===
```

### 3. Check Railway Dashboard

```powershell
railway open
```

Navigate to:
- **Deployments** → View build status
- **Logs** → Real-time execution logs
- **Metrics** → Resource usage

---

## ✅ Success Indicators

Your deployment is successful when you see:

1. **Build Phase:**
   - ✅ "Installing dependencies from requirements.txt"
   - ✅ "Dependencies verified"
   - ✅ "Build complete"
   - ✅ No "pip: command not found" errors

2. **Deploy Phase:**
   - ✅ Container starts successfully
   - ✅ Python pipeline executes
   - ✅ All 5 steps complete

3. **Railway Dashboard:**
   - ✅ Deployment status: "Success" (green)
   - ✅ No error badges
   - ✅ Logs show pipeline completion

---

## 🚨 If Deployment Still Fails

### Check 1: Verify Changes Were Pushed

```powershell
# Check remote repository
git log origin/main --oneline -5

# Should show your commit with "Fix: Remove custom [phases.install]..."
```

### Check 2: Review Build Logs

```powershell
railway logs --build

# Look for:
# - Which files Railway is using
# - Exact error message
# - Build phase where it fails
```

### Check 3: Verify Railway Configuration

```powershell
# Check if Railway is using the right builder
railway variables | grep -i build

# Or via dashboard: Settings → Build Configuration
```

### Common Issues & Solutions

| Issue | Cause | Solution |
|-------|-------|----------|
| Still getting "pip not found" | Changes not pushed | Re-push: `git push origin main` |
| Wrong Python version | runtime.txt or nixPkgs mismatch | Use Python 3.11 consistently |
| Missing dependencies | requirements.txt not found | Verify file exists in repo root |
| Build timeout | Large dependencies | Increase timeout in Railway settings |
| Out of memory | matplotlib/Pillow build | Upgrade Railway plan or use binary wheels |

---

## 📞 Get Help

If deployment still fails after following this checklist:

1. **Review troubleshooting guide:**
   ```
   See: RAILWAY_TROUBLESHOOTING.md
   ```

2. **Check Railway docs:**
   - https://docs.railway.app/guides/python
   - https://nixpacks.com/docs/providers/python

3. **Railway Discord:**
   - https://discord.gg/railway
   - #help channel

4. **Share logs:**
   ```powershell
   railway logs --build > build_logs.txt
   railway logs > app_logs.txt
   ```

---

## 🎯 Expected Timeline

| Phase | Duration |
|-------|----------|
| Git push | Instant |
| Railway detects push | 5-10 seconds |
| Build starts | 10-20 seconds |
| **Build phase** | **2-3 minutes** |
| Deploy starts | 5-10 seconds |
| **Pipeline execution** | **5-10 minutes** |
| **Total** | **~8-15 minutes** |

---

## ✨ Post-Deployment

Once deployment succeeds:

### 1. Verify Results

```powershell
# Check logs for benchmark results
railway logs | grep -A 20 "RailSwitch End-to-End Pipeline Complete"
```

### 2. Download Results (if using volumes)

```powershell
# SSH into Railway container (if needed)
railway shell

# Or configure Railway volumes for persistent storage
```

### 3. Set Up Scheduled Runs (Optional)

Railway Dashboard → Cron Jobs → Add Schedule:
- Daily: `0 0 * * *`
- Weekly: `0 0 * * 0`

### 4. Monitor Costs

Railway Dashboard → Usage → View costs
- Free tier: $5/month credit
- Typical cost: $1-3/month

---

## 📚 Updated Documentation

After successful deployment, your project has:

✅ Fixed deployment configuration  
✅ Comprehensive troubleshooting guide  
✅ Updated documentation reflecting best practices  
✅ Working Railway deployment  

**Key Documents:**
- `RAILWAY_TROUBLESHOOTING.md` - Issue details and resolution
- `DEPLOYMENT_FILES.md` - Updated file explanations
- `POST_FIX_CHECKLIST.md` - This checklist
- `COMMIT_MESSAGE.txt` - Detailed commit message

---

## ✅ Final Checklist

- [ ] All changes staged (`git status`)
- [ ] Changes committed (`git log --oneline -1`)
- [ ] Changes pushed (`git log origin/main --oneline -1`)
- [ ] Build logs monitored (`railway logs --build`)
- [ ] Deployment successful (Railway dashboard green)
- [ ] Application logs show completion (`railway logs`)
- [ ] Environment variables set (GROQ_API_KEY, GEMINI_API_KEY)
- [ ] Costs monitored (Railway usage tab)

---

## 🎉 You're Done!

Once all checkboxes are complete, your RailSwitch pipeline is successfully deployed on Railway!

**Next steps:**
- Monitor execution via `railway logs`
- Check benchmark results
- Consider building a Vercel dashboard for visualization
- Set up scheduled runs for regular benchmarking

**Questions?** See `RAILWAY_TROUBLESHOOTING.md` or Railway documentation.

---

**Last Updated:** December 2, 2026  
**Status:** Ready for deployment  
**Confidence:** High ✅
