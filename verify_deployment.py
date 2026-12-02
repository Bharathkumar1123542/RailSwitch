"""
Verify RailSwitch deployment readiness for Railway.app
Run this before deploying to catch configuration issues early.
"""
import os
import sys
from pathlib import Path

def check_file_exists(filepath: str) -> bool:
    """Check if a file exists and is not empty."""
    path = Path(filepath)
    if not path.exists():
        print(f"❌ Missing: {filepath}")
        return False
    if path.stat().st_size == 0:
        print(f"⚠️  Empty file: {filepath}")
        return False
    print(f"✅ Found: {filepath}")
    return True

def check_python_imports() -> bool:
    """Verify critical Python dependencies can be imported."""
    print("\n🔍 Checking Python dependencies...")
    dependencies = {
        'matplotlib': 'matplotlib',
        'PIL': 'Pillow (PIL)',
        'json': 'json (stdlib)',
        'pathlib': 'pathlib (stdlib)',
    }
    
    all_ok = True
    for module, name in dependencies.items():
        try:
            __import__(module)
            print(f"✅ {name}")
        except ImportError:
            print(f"❌ {name} - Install with: pip install {module}")
            all_ok = False
    
    return all_ok

def check_env_variables() -> bool:
    """Check if required environment variables are set."""
    print("\n🔍 Checking environment variables...")
    required_vars = ['GROQ_API_KEY', 'GEMINI_API_KEY']
    optional_vars = ['RAILSWITCH_MODELS', 'PYTHONPATH']
    
    all_ok = True
    for var in required_vars:
        if os.getenv(var):
            print(f"✅ {var} is set")
        else:
            print(f"❌ {var} is NOT set (required for model evaluation)")
            all_ok = False
    
    for var in optional_vars:
        if os.getenv(var):
            print(f"✅ {var} is set: {os.getenv(var)}")
        else:
            print(f"⚠️  {var} not set (optional)")
    
    return all_ok

def check_project_structure() -> bool:
    """Verify project directory structure."""
    print("\n🔍 Checking project structure...")
    required_dirs = [
        'src/generator',
        'src/renderer',
        'src/evaluation',
        'data/topologies',
        'data/generated/schematic',
        'data/generated/realistic',
        'data/annotations/topology',
    ]
    
    all_ok = True
    for dir_path in required_dirs:
        if Path(dir_path).exists():
            print(f"✅ {dir_path}")
        else:
            print(f"❌ Missing directory: {dir_path}")
            all_ok = False
    
    return all_ok

def check_deployment_files() -> bool:
    """Verify Railway deployment files are present."""
    print("\n🔍 Checking Railway deployment files...")
    deployment_files = [
        'requirements.txt',
        'runtime.txt',
        'Procfile',
        'nixpacks.toml',
        'railway-config.json',
        '.env.example',
    ]
    
    all_ok = True
    for file in deployment_files:
        if not check_file_exists(file):
            all_ok = False
    
    return all_ok

def check_data_files() -> bool:
    """Check if topology data files exist."""
    print("\n🔍 Checking topology data files...")
    topo_dir = Path('data/topologies')
    
    if not topo_dir.exists():
        print(f"❌ Topology directory not found: {topo_dir}")
        return False
    
    json_files = list(topo_dir.glob('*.json'))
    if len(json_files) == 0:
        print(f"❌ No topology JSON files found in {topo_dir}")
        return False
    
    print(f"✅ Found {len(json_files)} topology files")
    return True

def main():
    """Run all verification checks."""
    print("=" * 60)
    print("🚂 RailSwitch Railway.app Deployment Verification")
    print("=" * 60)
    
    checks = [
        ("Deployment Files", check_deployment_files()),
        ("Project Structure", check_project_structure()),
        ("Data Files", check_data_files()),
        ("Python Dependencies", check_python_imports()),
        ("Environment Variables", check_env_variables()),
    ]
    
    print("\n" + "=" * 60)
    print("📊 SUMMARY")
    print("=" * 60)
    
    all_passed = True
    for check_name, passed in checks:
        status = "✅ PASS" if passed else "❌ FAIL"
        print(f"{status} - {check_name}")
        if not passed:
            all_passed = False
    
    print("=" * 60)
    
    if all_passed:
        print("\n🎉 All checks passed! Ready to deploy to Railway.")
        print("\nNext steps:")
        print("1. Install Railway CLI: npm install -g @railway/cli")
        print("2. Login: railway login")
        print("3. Initialize: railway init")
        print("4. Set environment variables:")
        print("   railway variables set GROQ_API_KEY='your_key'")
        print("   railway variables set GEMINI_API_KEY='your_key'")
        print("5. Deploy: railway up")
        print("\nSee DEPLOYMENT.md for detailed instructions.")
        return 0
    else:
        print("\n⚠️  Some checks failed. Fix the issues above before deploying.")
        print("See DEPLOYMENT.md for troubleshooting guidance.")
        return 1

if __name__ == '__main__':
    sys.exit(main())
