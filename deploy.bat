@echo off
REM HR System - Quick Deployment Script for Vercel (Windows)

echo ==========================================
echo HR Management System - Vercel Deployment
echo ==========================================
echo.

REM Check if git is installed
where git >nul 2>nul
if %errorlevel% neq 0 (
    echo X Git is not installed. Please install Git first.
    exit /b 1
)

REM Check if npm is installed
where npm >nul 2>nul
if %errorlevel% neq 0 (
    echo X npm is not installed. Please install Node.js first.
    exit /b 1
)

echo OK Git and npm found
echo.

REM Step 1: Git Setup
echo Step 1: Initializing Git Repository...
echo ========================================

if not exist ".git" (
    git init
    echo OK Git repository initialized
) else (
    echo OK Git repository already exists
)

git add .
git commit -m "HR System - Production deployment"

echo.

REM Step 2: Install Dependencies
echo Step 2: Installing Dependencies...
echo ====================================

call npm install
if %errorlevel% neq 0 (
    echo X Failed to install dependencies
    exit /b 1
)

echo OK Dependencies installed successfully
echo.

REM Step 3: Build Check
echo Step 3: Running Build Check...
echo ===============================

call npm run build
if %errorlevel% neq 0 (
    echo X Build failed. Please fix errors above.
    exit /b 1
)

echo OK Build successful
echo.

REM Step 4: Check Environment
echo Step 4: Checking Environment...
echo ================================

if not exist ".env.local" (
    if not exist ".env.production.local" (
        echo ! No .env file found
        echo Please create .env.local with the following variables:
        echo   DATABASE_URL=postgresql://...
        echo   NEXTAUTH_SECRET=your-secret-key
        echo   NEXTAUTH_URL=https://your-vercel-url.vercel.app
    )
) else (
    echo OK Environment file found
)

echo.

REM Step 5: Git Push
echo Step 5: Preparing For GitHub Push...
echo ========================================

echo Repository ready for GitHub push.
echo.
echo Next steps:
echo 1. Create a GitHub repository at https://github.com/new
echo 2. Run in PowerShell/CMD:
echo    git remote add origin https://github.com/YOUR_USERNAME/hr-management-system.git
echo    git branch -M main
echo    git push -u origin main
echo.
echo 3. Then visit https://vercel.com to connect and deploy:
echo    - Click 'Add New' -^> 'Project'
echo    - Select 'Import Git Repository'
echo    - Paste your GitHub URL
echo    - Click 'Deploy'
echo.

REM Step 6: Vercel CLI Setup
echo Step 6: Optional - Vercel CLI Setup...
echo ========================================

set /p installVercel="Install Vercel CLI globally? (y/n): "

if /i "%installVercel%"=="y" (
    call npm install -g vercel
    echo OK Vercel CLI installed
    echo.
    echo You can now run:
    echo   vercel link          - Link to your Vercel project
    echo   vercel env pull      - Pull environment variables
    echo   vercel deploy        - Deploy from CLI
) else (
    echo Skip Vercel CLI installation
)

echo.
echo ==========================================
echo OK Your HR System is ready to deploy!
echo ==========================================
echo.
echo Follow the instructions in DEPLOY_NOW.md for step-by-step deployment.
echo.

pause
