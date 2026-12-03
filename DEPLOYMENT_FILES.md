# Deployment Files Overview

This document explains every file created for Railway.app deployment.

## 📁 File Tree

```
RailSwitch/
├── 🚀 DEPLOYMENT FILES (Core)
│   ├── requirements.txt          # Python dependencies
│   ├── runtime.txt               # Python version (3.11.7)
│   ├── Procfile                  # Process type (worker)
│   ├── nixpacks.toml             # Build configuration
│   ├── railway.toml              # Railway settings
│   └── railway-config.json       # Alternative config
│
├── 🔧 HELPER SCRIPTS
│   ├── deploy.ps1                # Automated deployment (PowerShell)
│   └── verify_deployment.py      # Pre-deployment verification
│
├── 📚 DOCUMENTATION
│   ├── START_HERE.md             # 👈 Your starting point!
│   ├── RAILWAY_QUICKSTART.md     # 3-step quick guide
│   ├── DEPLOYMENT.md             # Complete deployment guide
│   ├── ARCHITECTURE.md           # System architecture
│   ├── DEPLOYMENT_OPTIONS.md     # Platform comparison
│   ├── DEPLOYMENT_SUMMARY.md     # Checklist & summary
│   └── DEPLOYMENT_FILES.md       # This file
│
├── ⚙️ CONFIGURATION
│   ├── .env.example              # Environment variables template
│   └── .gitignore                # Updated to exclude Railway files
│
└── 📂 YOUR PROJECT
    ├── src/                      # Source code
    ├── data/                     # Topology data
    ├── run_pipeline.py           # Main pipeline
    └── README.md                 # Project overview
```

## 📄 File Details

### 🚀 Core Deployment Files

#### `requirements.txt`
```txt
matplotlib>=3.7.0,<4.0.0
Pillow>=10.0.0,<11.0.0
python-dotenv>=1.0.0,<2.0.0
```
**Purpose**: Lists Python packages Railway will install  
**When modified**: When you add new Python dependencies  
**Used by**: Railway build process (pip install)

---

#### `runtime.txt`
```txt
python-3.11.7
```
**Purpose**: Specifies Python version  
**When modified**: When upgrading Python version  
**Used by**: Railway builder to select Python runtime

---

#### `Procfile`
```txt
worker: python run_pipeline.py
```
**Purpose**: Defines process type and start command  
**When modified**: When changing entry point or process type  
**Used by**: Railway to know how to run your app  
**Note**: "worker" means batch processing (not a web server)

---

#### `nixpacks.toml`
```toml
[phases.setup]
nixPkgs = ["python311", "gcc", "freetype", "libpng", "zlib"]

# Note: [phases.install] removed to allow Nixpacks default Python setup
# Nixpacks will automatically detect requirements.txt and run:
# pip install -r requirements.txt

[phases.build]
cmds = ["python -c 'import matplotlib; import PIL; print(\"Dependencies verified\")'"]

[start]
cmd = "python run_pipeline.py"
```
**Purpose**: Advanced build configuration  
**Key features**:
- Installs system dependencies (gcc, image libraries)
- Verifies dependencies after installation
- Lets Nixpacks handle Python dependency installation automatically
- Defines build phases

**When modified**: When you need additional system packages  
**Used by**: Nixpacks builder (Railway's build system)

**IMPORTANT**: Do NOT override `[phases.install]` - this breaks Nixpacks' Python setup!

---

#### `railway.toml`
```toml
[build]
builder = "NIXPACKS"
# buildCommand removed - Nixpacks auto-detects requirements.txt

[deploy]
startCommand = "python run_pipeline.py"
restartPolicyType = "ON_FAILURE"
restartPolicyMaxRetries = 3
```
**Purpose**: Railway-specific configuration  
**Key settings**:
- Builder type: NIXPACKS
- Restart policy: Retry up to 3 times on failure
- Health check timeout: 300 seconds
- Nixpacks auto-detects and installs from requirements.txt

**When modified**: When changing deployment behavior  
**Used by**: Railway deployment system

---

#### `railway-config.json`
```json
{
  "build": {
    "builder": "NIXPACKS"
  },
  "deploy": {
    "startCommand": "python run_pipeline.py",
    "restartPolicyType": "ON_FAILURE",
    "restartPolicyMaxRetries": 3
  }
}
```
**Purpose**: Alternative to railway.toml (JSON format)  
**When modified**: Same as railway.toml  
**Used by**: Railway (if railway.toml is not present)  
**Note**: You only need ONE of railway.toml or railway-config.json. Nixpacks auto-detects requirements.txt.

---

### 🔧 Helper Scripts

#### `deploy.ps1`
**Purpose**: Automated deployment script for Windows PowerShell  
**What it does**:
1. ✅ Checks if Railway CLI is installed
2. ✅ Runs pre-deployment verification
3. ✅ Logs you into Railway
4. ✅ Initializes Railway project
5. ✅ Sets environment variables (optionally)
6. ✅ Deploys your application
7. ✅ Shows deployment status

**When to use**: First-time deployment or updates  
**How to use**: `.\deploy.ps1`

**Key features**:
- Interactive prompts for API keys
- Automatic error handling
- Color-coded output
- Secure password input

---

#### `verify_deployment.py`
**Purpose**: Pre-deployment verification script  
**What it checks**:
1. ✅ Deployment files exist
2. ✅ Project structure is correct
3. ✅ Topology data files present
4. ✅ Python dependencies can be imported
5. ✅ Environment variables are set

**When to use**: Before deploying (automatically run by deploy.ps1)  
**How to use**: `python verify_deployment.py`

**Output**:
- ✅ PASS for successful checks
- ❌ FAIL for issues
- ⚠️ WARNING for optional items

---

### 📚 Documentation Files

#### `START_HERE.md` ⭐
**Purpose**: Your first stop! Navigation hub for all documentation  
**When to read**: Before doing anything else  
**Length**: 3 minutes  
**Contains**: Quick start, checklist, documentation guide

---

#### `RAILWAY_QUICKSTART.md`
**Purpose**: Fast-track deployment guide  
**When to read**: When you want to deploy immediately  
**Length**: 2 minutes  
**Contains**: 3 deployment methods with step-by-step commands

---

#### `DEPLOYMENT.md`
**Purpose**: Comprehensive deployment guide  
**When to read**: When you need details or troubleshooting  
**Length**: 10 minutes  
**Contains**: 
- 3 deployment methods (detailed)
- Environment variable setup
- Persistent storage options
- Cost estimates
- Monitoring & logging
- Troubleshooting section

---

#### `ARCHITECTURE.md`
**Purpose**: System design and architecture overview  
**When to read**: When you want to understand how everything works  
**Length**: 15 minutes  
**Contains**:
- System diagrams
- Component details
- Data flow
- Deployment architecture
- Performance characteristics
- Scaling considerations

---

#### `DEPLOYMENT_OPTIONS.md`
**Purpose**: Platform comparison guide  
**When to read**: When deciding between Railway and alternatives  
**Length**: 8 minutes  
**Contains**:
- Railway vs Vercel vs AWS vs others
- Pros/cons for each platform
- Cost comparison
- Feature matrix
- Recommendation for your use case

---

#### `DEPLOYMENT_SUMMARY.md`
**Purpose**: Quick reference and checklist  
**When to read**: For a quick refresher or checklist  
**Length**: 5 minutes  
**Contains**:
- Files created summary
- Pre-deployment checklist
- Quick commands
- Next steps
- Cost estimates

---

#### `DEPLOYMENT_FILES.md`
**Purpose**: This file - explains all deployment files  
**When to read**: When you want to understand what each file does  

---

### ⚙️ Configuration Files

#### `.env.example`
```bash
GROQ_API_KEY=your_groq_api_key_here
GEMINI_API_KEY=your_gemini_api_key_here
RAILSWITCH_MODELS=qwen/qwen3.8-27b,gemini-3.5-flash-lite
```
**Purpose**: Template for environment variables  
**When to use**: As reference for required variables  
**How to use**: 
- DON'T edit this file
- Copy values to Railway dashboard
- Or set via CLI: `railway variables set KEY=value`

**Security**: Never commit actual API keys to git!

---

#### `.gitignore` (updated)
```
# Railway
.railway/

# Environment variables
.env
```
**Purpose**: Prevents Railway artifacts from being committed  
**What's excluded**:
- `.railway/` - Railway CLI metadata
- `.env` - Local environment variables (if you create one)

---

## 🔄 Deployment Flow

```
1. You run: .\deploy.ps1
           ↓
2. Script verifies setup (verify_deployment.py)
           ↓
3. Railway CLI authenticates you
           ↓
4. Railway reads: railway.toml (or railway-config.json)
           ↓
5. Railway builds using: nixpacks.toml
   - Installs system packages
   - Runs: pip install -r requirements.txt
   - Verifies: Python dependencies
           ↓
6. Railway starts process from: Procfile
   - Runs: python run_pipeline.py
           ↓
7. Pipeline executes with environment variables:
   - GROQ_API_KEY
   - GEMINI_API_KEY
   - RAILSWITCH_MODELS
   - PYTHONPATH
           ↓
8. Results logged to Railway dashboard
```

## 🎯 Which Files Do What?

### During Build Phase
```
Used:
├── runtime.txt          → Select Python version
├── nixpacks.toml        → Install system packages
├── requirements.txt     → Install Python packages
└── railway.toml         → Build configuration
```

### During Deployment
```
Used:
├── Procfile            → Start command
├── railway.toml        → Deployment settings
└── Environment vars    → API keys, config
```

### For You (Developer)
```
Used:
├── deploy.ps1              → Automate deployment
├── verify_deployment.py    → Check before deploy
├── .env.example            → Reference for env vars
└── Documentation/*.md      → Learn & troubleshoot
```

## 🔧 Customization Guide

### Add Python Package
1. Edit `requirements.txt`
2. Add: `package-name>=1.0.0`
3. Redeploy: `railway up`

### Change Python Version
1. Edit `runtime.txt`
2. Change to: `python-3.12.0`
3. Redeploy: `railway up`

### Add System Package
1. Edit `nixpacks.toml`
2. Add to nixPkgs: `["python311", "gcc", "your-package"]`
3. Redeploy: `railway up`

### Change Entry Point
1. Edit `Procfile`
2. Change to: `worker: python your_script.py`
3. Redeploy: `railway up`

### Adjust Restart Policy
1. Edit `railway.toml`
2. Modify `restartPolicyMaxRetries: 5`
3. Redeploy: `railway up`

## 📊 File Size Reference

```
File                      Size      Type
─────────────────────────────────────────
requirements.txt          ~267 B    Config
runtime.txt               ~13 B     Config
Procfile                  ~31 B     Config
nixpacks.toml             ~309 B    Config
railway.toml              ~423 B    Config
railway-config.json       ~239 B    Config
.env.example              ~404 B    Template
deploy.ps1                ~5.3 KB   Script
verify_deployment.py      ~5.1 KB   Script
START_HERE.md             ~5.0 KB   Docs
RAILWAY_QUICKSTART.md     ~3.3 KB   Docs
DEPLOYMENT.md             ~5.2 KB   Docs
ARCHITECTURE.md           ~12 KB    Docs
DEPLOYMENT_OPTIONS.md     ~8.9 KB   Docs
DEPLOYMENT_SUMMARY.md     ~6.5 KB   Docs
─────────────────────────────────────────
Total                     ~53 KB
```

## ✅ Verification Checklist

Before deploying, ensure:

- [ ] `requirements.txt` lists all dependencies
- [ ] `runtime.txt` has correct Python version
- [ ] `Procfile` points to correct entry script
- [ ] `.env.example` documents all required env vars
- [ ] `.gitignore` excludes `.env` and `.railway/`
- [ ] All documentation files present
- [ ] `verify_deployment.py` runs without errors

## 🚀 Ready to Deploy!

You have everything you need:

1. **Configuration files** ✅ (railway.toml, Procfile, etc.)
2. **Helper scripts** ✅ (deploy.ps1, verify_deployment.py)
3. **Documentation** ✅ (6 comprehensive guides)
4. **Templates** ✅ (.env.example)

**Next step**: Open [`START_HERE.md`](START_HERE.md) and choose your deployment method!

---

**Questions?** Each file is documented here. For deployment help, see the documentation guides.
