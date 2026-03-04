# HR & Leave Management System - Deployment Guide

## Overview
This guide provides step-by-step instructions to deploy the HR and Leave Management System for Mainstream Energy Solutions Limited.

## System Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     Frontend (Next.js/React)                │
│  - Leave Management UI                                      │
│  - Attendance Tracking UI                                   │
│  - Performance Review UI                                    │
│  - Payroll Management UI                                    │
│  - Admin Dashboard                                          │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│              API Layer (Next.js API Routes)                 │
│  - Leave API (/api/leave/*)                                 │
│  - Attendance API (/api/attendance/*)                       │
│  - Performance API (/api/performance/*)                     │
│  - Payroll API (/api/payroll/*)                             │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│           Data Layer (PostgreSQL + Prisma ORM)              │
│  - 13 Core Tables                                           │
│  - Relationships & Constraints                              │
│  - Data Validation & Triggers                               │
└─────────────────────────────────────────────────────────────┘
```

## Prerequisites

### Hardware Requirements
- Server: 2GB RAM minimum, 10GB storage
- Database: PostgreSQL 12+ server (separate recommended)
- Network: Stable internet connection for Azure Entra ID

### Software Requirements
- Node.js 16+ LTS
- PostgreSQL 12+
- npm/yarn 7+
- Git 2.0+
- Azure Subscription (for Entra ID)

### Access Requirements
- Azure Entra ID Admin access
- PostgreSQL database admin privileges
- Server SSH access (for deployment)
- Domain admin for Windows Server (if applicable)

---

## Step 1: Environment Setup

### 1.1 Install Node.js and npm

**Windows:**
- Download from https://nodejs.org/ (LTS version)
- Run installer and follow prompts
- Verify installation:
  ```bash
  node --version
  npm --version
  ```

**Linux (Ubuntu/Debian):**
```bash
sudo apt update
sudo apt install nodejs npm
node --version
npm --version
```

### 1.2 Install PostgreSQL

**Windows:**
- Download from https://www.postgresql.org/download/windows/
- Run installer, set admin password
- Note the port (default 5432)

**Linux:**
```bash
sudo apt install postgresql postgresql-contrib
sudo systemctl start postgresql
sudo -u postgres psql -c "ALTER USER postgres PASSWORD 'your_password';"
```

### 1.3 Create Database

```bash
# Connect to PostgreSQL
psql -U postgres -h localhost

# Create database
CREATE DATABASE hr_management;

# Create user
CREATE USER hr_user WITH PASSWORD 'secure_password_here';

# Grant privileges
GRANT ALL PRIVILEGES ON DATABASE hr_management TO hr_user;

\q
```

---

## Step 2: Azure Entra ID Configuration

### 2.1 Register Application in Azure

1. Go to https://portal.azure.com
2. Navigate to Azure Entra ID → App registrations
3. Click "New registration"
4. Fill in details:
   - Name: "HR Management System"
   - Supported account types: "Accounts in this organizational directory only"
5. Click Register

### 2.2 Configure Application Settings

1. Go to Certificates & secrets
2. Create new client secret:
   - Description: "HR System Key"
   - Expires: 24 months
   - Copy and save the value securely
3. Go to API permissions
4. Add permissions:
   - Microsoft Graph → Profile
   - Microsoft Graph → Email

### 2.3 Configure Redirect URIs

1. Go to Authentication
2. Add platform: "Web"
3. Add Redirect URIs:
   - `http://localhost:3001/api/auth/callback`
   - `https://yourdomain.com/api/auth/callback` (production)
4. Front-channel logout URL:
   - `https://yourdomain.com/auth/logout`

### 2.4 Note Down Configuration Values

From the Overview page, copy:
- Client ID (Application ID)
- Tenant ID (Directory ID)

From Certificates & secrets:
- Client Secret value

---

## Step 3: Project Setup

### 3.1 Clone/Copy Project

```bash
cd /path/to/projects
cp -r ICT-INVENTORY-TRACKER/hr-system ./mainstream-hr-system
cd mainstream-hr-system
```

### 3.2 Install Dependencies

```bash
npm install
```

### 3.3 Configure Environment Variables

Create `.env.local` file:

```bash
cp .env.example .env.local
```

Edit `.env.local`:

```env
# Database
DATABASE_URL="postgresql://hr_user:secure_password_here@localhost:5432/hr_management"

# Azure Entra ID
AZURE_TENANT_ID="your-tenant-id-here"
AZURE_CLIENT_ID="your-client-id-here"
AZURE_CLIENT_SECRET="your-client-secret-here"

# Application
NEXTAUTH_URL="http://localhost:3001"
NEXTAUTH_SECRET="your-random-secret-key-here"
NODE_ENV="development"
PORT="3001"
```

To generate a secure secret:
```bash
openssl rand -base64 32
```

### 3.4 Setup Database Schema

```bash
# Create migrations
npm run prisma:migrate

# Generate Prisma client
npm run prisma:generate
```

Output should show:
```
✔ Created migration folder
✔ Created migration files
✔ Generated Prisma Client
```

---

## Step 4: Seed Initial Data

### 4.1 Create Seed Script

Create `prisma/seed.ts`:

```typescript
import { PrismaClient, UserRole } from '@prisma/client'

const prisma = new PrismaClient()

async function main() {
  // Create departments
  const departments = [
    { name: 'Engineering', description: 'Engineering & Technical Team' },
    { name: 'Finance', description: 'Finance & Accounting' },
    { name: 'HSE', description: 'Health, Safety & Environment' },
    { name: 'HR', description: 'Human Resources' },
    { name: 'Sales', description: 'Sales & Business Development' },
    { name: 'Communications', description: 'Communications & PR' },
  ]

  for (const dept of departments) {
    await prisma.department.upsert({
      where: { name: dept.name },
      update: {},
      create: dept,
    })
  }

  // Create leave types
  const leaveTypes = [
    { name: 'Annual Leave', annualAllocation: 20, rolloverMax: 5, requiresDocument: false },
    { name: 'Sick Leave', annualAllocation: 10, rolloverMax: 0, requiresDocument: true },
    { name: 'Personal Leave', annualAllocation: 3, rolloverMax: 0, requiresDocument: false },
    { name: 'Family Leave', annualAllocation: 5, rolloverMax: 10, requiresDocument: false },
  ]

  for (const leaveType of leaveTypes) {
    await prisma.leaveType.upsert({
      where: { name: leaveType.name },
      update: {},
      create: leaveType,
    })
  }

  console.log('✓ Seed completed successfully')
}

main()
  .catch((e) => {
    console.error(e)
    process.exit(1)
  })
  .finally(async () => {
    await prisma.$disconnect()
  })
```

### 4.2 Run Seeding

```bash
npm run prisma:seed
```

---

## Step 5: Local Testing

### 5.1 Start Development Server

```bash
npm run dev
```

Output should show:
```
> next dev
ready - started server on 0.0.0.0:3001
```

### 5.2 Access Application

Open browser and navigate to `http://localhost:3001`

### 5.3 Test Login

1. Click "Login with Azure"
2. Sign in with your Azure Entra ID credentials
3. Verify you're redirected to dashboard

### 5.4 Test Features

- **Leave Management:** Navigate to /leave and submit a test request
- **Attendance:** Go to /attendance and click "Clock In"
- **Performance:** Navigate to /performance and fill the form
- **Payroll:** Check /payroll for salary slip
- **Dashboard:** View analytics and KPIs

---

## Step 6: Production Deployment

### 6.1 Build Application

```bash
npm run build
```

Verify no build errors appear.

### 6.2 Server Deployment (Recommended: Ubuntu 20.04)

**1. Prepare server:**
```bash
sudo apt update && sudo apt upgrade -y
sudo apt install nodejs npm postgresql -y
```

**2. Clone project:**
```bash
cd /var/www
git clone https://github.com/your-repo/hr-system.git
cd hr-system
npm install
```

**3. Setup production database:**
```bash
sudo -u postgres psql

CREATE DATABASE hr_prod;
CREATE USER hr_prod_user WITH PASSWORD 'strong_password_here';
GRANT ALL PRIVILEGES ON DATABASE hr_prod TO hr_prod_user;
```

**4. Configure environment (production):**
```bash
cat > .env.production << EOF
DATABASE_URL="postgresql://hr_prod_user:strong_password_here@localhost:5432/hr_prod"
AZURE_TENANT_ID="your-production-tenant-id"
AZURE_CLIENT_ID="your-production-client-id"
AZURE_CLIENT_SECRET="your-production-secret"
NEXTAUTH_URL="https://hr.yourdomain.com"
NEXTAUTH_SECRET="production-secret-key"
NODE_ENV="production"
PORT="3000"
EOF
chmod 600 .env.production
```

**5. Run migrations:**
```bash
npm run prisma:migrate -- --skip-generate
```

**6. Setup PM2 (Process Manager):**
```bash
sudo npm install -g pm2

pm2 start "npm run start" --name "hr-system"
pm2 startup
pm2 save
```

**7. Setup Nginx Reverse Proxy:**
```bash
sudo apt install nginx -y

sudo cat > /etc/nginx/sites-available/hr-system << 'EOF'
server {
    listen 80;
    server_name hr.yourdomain.com;

    location / {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
    }
}
EOF

sudo ln -s /etc/nginx/sites-available/hr-system /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl restart nginx
```

**8. Setup SSL Certificate (Let's Encrypt):**
```bash
sudo apt install certbot python3-certbot-nginx -y
sudo certbot --nginx -d hr.yourdomain.com
```

### 6.3 Backup Strategy

**Daily automated backups:**
```bash
#!/bin/bash
# /home/ubuntu/backup-hr.sh
BACKUP_DIR="/backups/hr-system"
DATE=$(date +%Y%m%d_%H%M%S)

sudo -u postgres pg_dump hr_prod > $BACKUP_DIR/db_$DATE.sql
tar -czf $BACKUP_DIR/app_$DATE.tar.gz /var/www/hr-system

# Keep only last 30 days
find $BACKUP_DIR -type f -mtime +30 -delete
```

Add to crontab:
```bash
0 2 * * * /home/ubuntu/backup-hr.sh
```

---

## Step 7: Monitoring & Maintenance

### 7.1 System Health Checks

```bash
# Check PM2 status
pm2 status

# View logs
pm2 logs hr-system

# Database connection
psql -U hr_prod_user -d hr_prod -c "SELECT NOW();"
```

### 7.2 Performance Optimization

1. **Index critical columns:**
```sql
CREATE INDEX idx_staff_user ON staff(user_id);
CREATE INDEX idx_leave_staff ON leave_request(staff_id);
CREATE INDEX idx_attendance_user ON attendance(user_id);
```

2. **Cache strategy:** Implement Redis for session caching
3. **Database optimization:** Regular vacuum and analyze

### 7.3 Regular Maintenance

- Monitor disk space
- Check application logs weekly
- Review failed login attempts
- Update dependencies monthly
- Test backup restoration quarterly

---

## Troubleshooting

### Common Issues

**1. Database Connection Failed**
```
Error: connect ECONNREFUSED 127.0.0.1:5432

Solution:
- Verify PostgreSQL is running: sudo systemctl status postgresql
- Check database URL in .env
- Confirm user has access rights
```

**2. Azure Entra ID Login Not Working**
```
Error: Invalid client ID or secret

Solution:
- Verify Azure app registration credentials
- Check redirect URIs in Azure Entra ID
- Ensure client secret hasn't expired
- Check NEXTAUTH_URL matches deployment URL
```

**3. Build Fails with TypeScript Errors**
```
Error: Type "X" is not assignable

Solution:
- Run: npm run prisma:generate
- Delete node_modules and reinstall: rm -rf node_modules && npm install
- Check TypeScript version: npm list typescript
```

**4. Port Already in Use**
```
Error: listen EADDRINUSE :::3000

Solution:
- Kill process: lsof -ti:3000 | xargs kill -9
- Or use different port: PORT=3001 npm run dev
```

---

## Post-Deployment Checklist

- [ ] Database backup configured and tested
- [ ] SSL certificate active (/https)
- [ ] Monitoring and alerting active
- [ ] Admin users created and configured
- [ ] Email notifications setup
- [ ] User documentation distributed
- [ ] Staff training completed
- [ ] Support process documented
- [ ] Disaster recovery plan tested
- [ ] Performance baseline established

---

## Support & Contact

For issues or questions:
- Technical Support: hr-tech@mainstreamenergyonline.com
- HR Admin: hr-admin@mainstreamenergyonline.com
- Documentation: /docs (in application)

---

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.0.0 | 2025-03-04 | Initial release - Leave, Attendance, Performance, Payroll |

---

**Last Updated:** March 4, 2025
**System:** HR & Leave Management System v1.0.0
**Organization:** Mainstream Energy Solutions Limited
