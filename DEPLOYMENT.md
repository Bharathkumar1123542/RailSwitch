# RailSwitch Deployment Guide for Railway.app

## Prerequisites

1. **Railway Account**: Sign up at [railway.app](https://railway.app)
2. **API Keys**: Get your API keys:
   - GROQ API Key: [console.groq.com](https://console.groq.com)
   - Gemini API Key: [makersuite.google.com](https://makersuite.google.com/app/apikey)

## Deployment Steps

### Method 1: Deploy via Railway CLI (Recommended)

1. **Install Railway CLI**:
   ```powershell
   # Using npm
   npm install -g @railway/cli
   
   # Or using PowerShell script
   iwr https://railway.app/install.ps1 | iex
   ```

2. **Login to Railway**:
   ```powershell
   railway login
   ```

3. **Initialize Project**:
   ```powershell
   cd "c:\Users\Bharath kumar\RailSwitch"
   railway init
   ```

4. **Set Environment Variables**:
   ```powershell
   railway variables set GROQ_API_KEY="your_groq_key"
   railway variables set GEMINI_API_KEY="your_gemini_key"
   railway variables set RAILSWITCH_MODELS="qwen/qwen3.8-27b,gemini-3.5-flash-lite"
   railway variables set PYTHONPATH="."
   ```

5. **Deploy**:
   ```powershell
   railway up
   ```

### Method 2: Deploy via GitHub (Automatic)

1. **Push to GitHub**:
   ```powershell
   git add .
   git commit -m "Add Railway deployment configuration"
   git push origin main
   ```

2. **Connect on Railway Dashboard**:
   - Go to [railway.app/new](https://railway.app/new)
   - Click "Deploy from GitHub repo"
   - Select your RailSwitch repository
   - Railway will auto-detect Python and deploy

3. **Configure Environment Variables**:
   - In Railway dashboard, go to your project
   - Click "Variables" tab
   - Add:
     - `GROQ_API_KEY`
     - `GEMINI_API_KEY`
     - `RAILSWITCH_MODELS`
     - `PYTHONPATH` = `.`

4. **Trigger Deployment**:
   - Click "Deploy" or push a new commit

### Method 3: Deploy via Railway Dashboard (Manual)

1. **Go to Railway Dashboard**: [railway.app/new](https://railway.app/new)
2. **Select "Empty Project"**
3. **Add Service** → **GitHub Repo** → Select RailSwitch
4. **Configure Settings**:
   - Build Command: `pip install -r requirements.txt`
   - Start Command: `python run_pipeline.py`
5. **Add Environment Variables** (see above)
6. **Deploy**

## Configuration Files Created

- **`requirements.txt`**: Python dependencies
- **`runtime.txt`**: Python version specification
- **`railway.json`**: Railway-specific configuration
- **`Procfile`**: Process definition (worker type)
- **`nixpacks.toml`**: Build configuration with system dependencies
- **`.env.example`**: Template for environment variables

## Important Notes

### 1. Worker vs Web Service
This project runs as a **worker** (not a web service):
- No HTTP endpoint
- Runs the pipeline once and exits
- Perfect for batch processing

### 2. Persistent Storage
Railway provides ephemeral storage by default. Your generated files will be lost after the worker completes. Options:

**Option A: Use Railway Volumes (Recommended)**
```powershell
railway volume create
railway volume attach data-volume /app/data
```

**Option B: Upload to Cloud Storage**
Modify your pipeline to upload results to:
- AWS S3
- Google Cloud Storage
- Cloudinary
- Railway's built-in storage

### 3. Execution Time
- Free tier: Unlimited execution time (but limited monthly hours)
- Your pipeline appears to run for several minutes - this is fine on Railway!

### 4. Monitoring
View logs in real-time:
```powershell
railway logs
```

Or in the Railway dashboard under "Deployments" → "Logs"

## Scheduled Runs (Optional)

To run your pipeline on a schedule:

1. **Install Railway Cron Plugin**:
   - In Railway dashboard, click "New" → "Plugin" → "Cron"
   - Set schedule (e.g., `0 0 * * *` for daily at midnight)
   - Configure to trigger your service

2. **Or use GitHub Actions** to trigger Railway deployments

## Cost Estimates

Railway pricing (as of 2024):
- **Free Tier**: $5 worth of usage monthly
- **Hobby Plan**: $5/month + usage
- Estimated cost for this project: ~$1-3/month (depends on frequency)

## Troubleshooting

### Build Fails
```powershell
# Check logs
railway logs --build

# Common fix: Ensure Python 3.11+
# Check runtime.txt
```

### Missing Dependencies
```powershell
# Add to requirements.txt and redeploy
railway up
```

### API Key Errors
```powershell
# Verify variables are set
railway variables

# Reset if needed
railway variables set GROQ_API_KEY="new_key"
```

### Out of Memory
- Upgrade Railway plan
- Or optimize image generation (reduce resolution)

## Post-Deployment

After successful deployment:

1. **View Results**: Check logs for benchmark results
2. **Download Artifacts**: If using volumes, SSH into Railway to retrieve files
3. **Set Up Notifications**: Configure Railway webhooks for completion alerts

## Next Steps

Consider building a web dashboard to visualize results:
1. Create a Next.js frontend
2. Deploy on Vercel (free)
3. Connect to Railway backend via API
4. Display benchmark results in real-time

## Support

- Railway Docs: [docs.railway.app](https://docs.railway.app)
- Railway Discord: [discord.gg/railway](https://discord.gg/railway)
- RailSwitch Issues: Create issue in your GitHub repo
