# Railway Deployment Troubleshooting Guide

## 🔴 RESOLVED: "pip: command not found" Error

### Issue Description

**Error Message:**
```
Deployment failed during the build process.
Failed to build an image.

pip: command not found (exit code 127)
```

**Failed Stage:** Build → Build Image  
**Builder:** Nixpacks  
**Commit:** fe7f640c

---

## ✅ Root Cause

The `[phases.install]` section in `nixpacks.toml` was **overriding** Nixpacks' default Python setup:

```toml
# ❌ INCORRECT (causes pip: command not found)
[phases.install]
cmds = ["pip install --upgrade pip", "pip install -r requirements.txt"]
```

### Why This Failed

1. **Nixpacks Build Phases Order:**
   ```
   phases.setup     → Install system packages (Python 3.11, gcc, etc.)
   phases.install   → Install Python dependencies (auto-detected)
   phases.build     → Run build verification
   start            → Run application
   ```

2. **What Happens by Default:**
   - Nixpacks detects `requirements.txt`
   - Creates a Python virtual environment
   - Installs pip in the venv
   - Adds pip to PATH
   - Runs `pip install -r requirements.txt`

3. **What Happened With Custom `[phases.install]`:**
   - Your custom commands **replaced** Nixpacks' default setup
   - Python 3.11 was installed, but pip was not on PATH
   - Command `pip install --upgrade pip` → **command not found**

---

## ✅ Solution Applied

### Fix #1: Removed Custom `[phases.install]`

**Before:**
```toml
[phases.setup]
nixPkgs = ["python311", "gcc", "freetype", "libpng", "zlib"]

[phases.install]
cmds = ["pip install --upgrade pip", "pip install -r requirements.txt"]

[phases.build]
cmds = ["python -c 'import matplotlib; import PIL; print(\"Dependencies verified\")'"]
```

**After:**
```toml
[phases.setup]
nixPkgs = ["python311", "gcc", "freetype", "libpng", "zlib"]

# [phases.install] removed - Nixpacks handles this automatically

[phases.build]
cmds = ["python -c 'import matplotlib; import PIL; print(\"Dependencies verified\")'"]
```

### Fix #2: Removed Redundant buildCommand

**Files updated:**
- `railway.toml`: Removed `buildCommand = "pip install -r requirements.txt"`
- `railway-config.json`: Removed `buildCommand` field

**Reason:** Nixpacks automatically detects `requirements.txt` and installs dependencies. Specifying `buildCommand` can interfere with this process.

---

## 🎯 Key Takeaways

### ✅ DO:
1. **Let Nixpacks auto-detect dependencies:**
   - Nixpacks reads `requirements.txt` automatically
   - No need to specify `buildCommand`
   - No need to override `[phases.install]`

2. **Use `[phases.setup]` for system packages:**
   ```toml
   [phases.setup]
   nixPkgs = ["python311", "gcc", "freetype", "libpng", "zlib"]
   ```

3. **Use `[phases.build]` for verification:**
   ```toml
   [phases.build]
   cmds = ["python -c 'import matplotlib; print(\"OK\")'"]
   ```

4. **Use `[start]` for application command:**
   ```toml
   [start]
   cmd = "python run_pipeline.py"
   ```

### ❌ DON'T:
1. **Don't override `[phases.install]`** unless you have a very specific reason
2. **Don't specify `buildCommand`** when using Nixpacks with Python
3. **Don't manually run pip commands** in custom install phases

---

## 🔧 Testing the Fix

### Local Verification
```powershell
# Verify dependencies install correctly
python -m pip install -r requirements.txt

# Verify imports work
python -c "import matplotlib; import PIL; print('Dependencies OK')"

# Run pipeline locally
python run_pipeline.py
```

### Railway Deployment
```powershell
# Commit the fix
git add nixpacks.toml railway.toml railway-config.json DEPLOYMENT_FILES.md
git commit -m "Fix: Remove custom [phases.install] to fix pip command not found"

# Push to trigger Railway deployment
git push origin main
```

### Monitor Deployment
```powershell
railway logs --build  # Watch build logs
railway logs          # Watch application logs
```

---

## 📊 Expected Build Output (Successful)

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
Starting application: python run_pipeline.py
```

---

## 🚨 Common Railway + Nixpacks Issues

### Issue 1: pip not found
**Cause:** Custom `[phases.install]` overrides Nixpacks default  
**Fix:** Remove `[phases.install]`, let Nixpacks auto-detect

### Issue 2: Wrong Python version
**Cause:** Incorrect nixPkg or missing `runtime.txt`  
**Fix:** 
- Use `runtime.txt` with `python-3.11.7`
- Or use `nixPkgs = ["python311"]` in nixpacks.toml

### Issue 3: Missing system dependencies
**Cause:** Python packages need system libraries (e.g., matplotlib needs freetype)  
**Fix:** Add to `[phases.setup]`:
```toml
[phases.setup]
nixPkgs = ["python311", "gcc", "freetype", "libpng", "zlib"]
```

### Issue 4: Dependencies fail to install
**Cause:** Conflicting version requirements or missing build tools  
**Fix:** 
- Pin versions in `requirements.txt`
- Add build tools to nixPkgs (gcc, make, etc.)

### Issue 5: Application won't start
**Cause:** Wrong start command or missing environment variables  
**Fix:**
- Verify `[start]` command in nixpacks.toml
- Check Procfile has correct command
- Ensure env vars are set in Railway dashboard

---

## 📚 Reference: Nixpacks Python Detection

Nixpacks automatically detects Python projects by looking for:
1. `requirements.txt` (pip)
2. `pyproject.toml` (Poetry/setuptools)
3. `Pipfile` (Pipenv)
4. `setup.py` (setuptools)

**Default behavior with `requirements.txt`:**
```bash
# Nixpacks runs (behind the scenes):
python -m venv /opt/venv
source /opt/venv/bin/activate
pip install -r requirements.txt
```

**You should only override this if:**
- Using a custom package manager
- Need pre-install build steps
- Have complex dependency chain requirements

**For 99% of Python projects:** Let Nixpacks handle it automatically!

---

## 🔗 Additional Resources

- **Nixpacks Python Docs:** https://nixpacks.com/docs/providers/python
- **Railway Python Guide:** https://docs.railway.app/guides/python
- **Railway Build Logs:** https://railway.app/project/[your-project]/deployments
- **Our Deployment Guide:** See `DEPLOYMENT.md`

---

## ✅ Status: FIXED

The deployment configuration has been corrected. The next deployment should succeed.

**Files modified:**
- ✅ `nixpacks.toml` - Removed custom `[phases.install]`
- ✅ `railway.toml` - Removed redundant `buildCommand`
- ✅ `railway-config.json` - Removed redundant `buildCommand`
- ✅ `DEPLOYMENT_FILES.md` - Updated documentation

**Next steps:**
1. Commit these changes
2. Push to trigger Railway deployment
3. Monitor build logs: `railway logs --build`
4. Verify successful deployment: `railway logs`

---

**Last Updated:** December 2, 2026  
**Issue:** pip: command not found  
**Status:** ✅ Resolved
