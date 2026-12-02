# 🚂 Railway.app Quick Start Guide

Deploy RailSwitch to Railway in 3 simple steps!

## Prerequisites

- Railway account: [Sign up here](https://railway.app)
- API keys for:
  - GROQ: [console.groq.com](https://console.groq.com)
  - Gemini: [makersuite.google.com](https://makersuite.google.com/app/apikey)

## Method 1: Automated Script (Easiest) ⭐

```powershell
# 1. Run the deployment script
.\deploy.ps1
```

The script will:
- ✅ Verify your setup
- ✅ Install Railway CLI if needed
- ✅ Login to Railway
- ✅ Set environment variables
- ✅ Deploy your project

## Method 2: Manual Steps

### Step 1: Install Railway CLI

```powershell
# Using npm (recommended)
npm install -g @railway/cli

# Or using PowerShell
iwr https://railway.app/install.ps1 | iex
```

### Step 2: Verify Setup

```powershell
python verify_deployment.py
```

### Step 3: Deploy

```powershell
# Login to Railway
railway login

# Initialize project
railway init

# Set environment variables
railway variables set GROQ_API_KEY="your_groq_key_here"
railway variables set GEMINI_API_KEY="your_gemini_key_here"
railway variables set RAILSWITCH_MODELS="qwen/qwen3.8-27b,gemini-3.5-flash-lite"
railway variables set PYTHONPATH="."

# Deploy!
railway up
```

## Method 3: Deploy via GitHub

1. **Push to GitHub**:
   ```powershell
   git add .
   git commit -m "Add Railway deployment"
   git push origin main
   ```

2. **Connect on Railway**:
   - Go to [railway.app/new](https://railway.app/new)
   - Click "Deploy from GitHub repo"
   - Select your repository
   - Add environment variables in the dashboard

## After Deployment

### View Logs
```powershell
railway logs
```

### Open Dashboard
```powershell
railway open
```

### Monitor Status
```powershell
railway status
```

### Update Deployment
```powershell
# After making changes
railway up
```

## Expected Output

Your pipeline will execute these steps:
1. 🎨 Render schematic diagrams
2. 🖼️ Render realistic overhead views
3. 📊 Generate ground truth data
4. ❓ Generate evaluation questions
5. 🤖 Evaluate models (Gemini & Qwen)
6. 📈 Output benchmark results

Typical execution time: **5-10 minutes**

## Troubleshooting

### "Railway CLI not found"
Install using npm: `npm install -g @railway/cli`

### "No topology files found"
Ensure your `data/topologies/` directory contains JSON files.

### "API key invalid"
Double-check your keys:
```powershell
railway variables
```

### "Build failed"
Check logs: `railway logs --build`

### "Out of memory"
Railway free tier has 512MB RAM. Options:
- Upgrade to Hobby plan ($5/month)
- Reduce image resolution in renderer

## Cost Estimate

- **Free Tier**: $5 worth of usage/month (enough for testing)
- **Hobby Plan**: $5/month + usage
- **Estimated cost**: $1-3/month for occasional runs

## Need Help?

- 📖 Full guide: See `DEPLOYMENT.md`
- 💬 Railway Discord: [discord.gg/railway](https://discord.gg/railway)
- 📚 Railway Docs: [docs.railway.app](https://docs.railway.app)

## What's Next?

Consider building a web dashboard to visualize your benchmark results:
- Deploy the dashboard on **Vercel** (free for frontends)
- Display real-time evaluation metrics
- Share your research with beautiful visualizations

Happy deploying! 🚀
