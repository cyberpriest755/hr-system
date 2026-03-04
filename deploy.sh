#!/bin/bash

# HR System - Quick Deployment Script for Vercel
# This script automates the Vercel deployment process

echo "=========================================="
echo "HR Management System - Vercel Deployment"
echo "=========================================="
echo ""

# Check if git is installed
if ! command -v git &> /dev/null; then
    echo "❌ Git is not installed. Please install Git first."
    exit 1
fi

# Check if npm is installed
if ! command -v npm &> /dev/null; then
    echo "❌ npm is not installed. Please install Node.js first."
    exit 1
fi

echo "✓ Git and npm found"
echo ""

# Step 1: Git Setup
echo "Step 1: Initializing Git Repository..."
echo "========================================"

if [ ! -d ".git" ]; then
    git init
    echo "✓ Git repository initialized"
else
    echo "✓ Git repository already exists"
fi

git add .
git commit -m "HR System - Production deployment" || echo "✓ No changes to commit"

echo ""

# Step 2: Install Dependencies
echo "Step 2: Installing Dependencies..."
echo "===================================="

npm install
if [ $? -eq 0 ]; then
    echo "✓ Dependencies installed successfully"
else
    echo "❌ Failed to install dependencies"
    exit 1
fi

echo ""

# Step 3: Build Check
echo "Step 3: Running Build Check..."
echo "==============================="

npm run build
if [ $? -eq 0 ]; then
    echo "✓ Build successful"
else
    echo "❌ Build failed. Please fix errors above."
    exit 1
fi

echo ""

# Step 4: Check Environment
echo "Step 4: Checking Environment..."
echo "================================"

if [ ! -f ".env.local" ] && [ ! -f ".env.production.local" ]; then
    echo "⚠ No .env file found"
    echo "Please create .env.local with the following variables:"
    echo "  DATABASE_URL=postgresql://..."
    echo "  NEXTAUTH_SECRET=your-secret-key"
    echo "  NEXTAUTH_URL=https://your-vercel-url.vercel.app"
else
    echo "✓ Environment file found"
fi

echo ""

# Step 5: Git Push
echo "Step 5: Preparing For GitHub Push..."
echo "========================================"

echo "Repository ready for GitHub push."
echo ""
echo "Next steps:"
echo "1. Create a GitHub repository at https://github.com/new"
echo "2. Run:"
echo "   git remote add origin https://github.com/YOUR_USERNAME/hr-management-system.git"
echo "   git branch -M main"
echo "   git push -u origin main"
echo ""
echo "3. Then visit https://vercel.com to connect and deploy:"
echo "   - Click 'Add New' > 'Project'"
echo "   - Select 'Import Git Repository'"
echo "   - Paste your GitHub URL"
echo "   - Click 'Deploy'"
echo ""

# Step 6: Vercel CLI Setup
echo "Step 6: Optional - Vercel CLI Setup..."
echo "======================================="

read -p "Install Vercel CLI globally? (y/n) " -n 1 -r
echo ""

if [[ $REPLY =~ ^[Yy]$ ]]; then
    npm install -g vercel
    echo "✓ Vercel CLI installed"
    echo ""
    echo "You can now run:"
    echo "  vercel link          # Link to your Vercel project"
    echo "  vercel env pull      # Pull environment variables"
    echo "  vercel deploy        # Deploy from CLI"
else
    echo "⏭ Skipping Vercel CLI installation"
fi

echo ""
echo "=========================================="
echo "✅ Your HR System is ready to deploy!"
echo "=========================================="
echo ""
echo "Follow the instructions in DEPLOY_NOW.md for step-by-step deployment."
echo ""
