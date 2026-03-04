# HR System Quick Start Guide

## For Developers: Get Running in 5 Minutes

### Step 1: Prerequisites Check
```bash
node --version  # Should be v16+
npm --version   # Should be v7+
```

### Step 2: Install & Configure
```bash
cd hr-system
npm install
cp .env.example .env.local

# Edit .env.local with your PostgreSQL connection
# DATABASE_URL="postgresql://user:password@localhost:5432/hr_management"
```

### Step 3: Setup Database
```bash
npm run prisma:migrate    # Create tables
npm run prisma:generate   # Generate types
```

### Step 4: Start Development Server
```bash
npm run dev
# Open http://localhost:3001
```

### Step 5: Test Features
- Click "Login" (in development, you can skip Azure auth for testing)
- Navigate to different sections using the sidebar
- Submit a test leave request
- Clock in/out for attendance
- Submit a performance review

---

## For HR Managers: Understanding the System

### Leave Management Workflow

1. **Employee Submits Leave**
   - Goes to "Leave Management" section
   - Selects leave type (Annual, Sick, Personal, Family)
   - Chooses dates and enters reason
   - Submit for approval

2. **Manager Reviews**
   - Sees pending leave requests in their dashboard
   - Can approve or request more information
   - Once approved, goes to HR for final approval

3. **HR Final Approval**
   - HR reviews manager's decision
   - Can approve, which auto-deducts balance
   - Can reject if issues found
   - Employee gets notification

### Attendance Tracking

- Employees clock in when arriving (9:00 AM ideal)
- System tracks check-in/out times
- Tardiness auto-detected after 9:30 AM
- Can mark as work-from-home
- Manager can view team attendance
- HR can generate reports by department

### Performance Reviews

**Annual process:**
1. Employee submits self-assessment with goals
2. Manager provides feedback and rating (1-5)
3. HR approves and archives
4. Used for salary/promotion decisions

### Payroll

**Monthly workflow:**
1. HR sets up salary structure per employee
2. System processes payroll each month
3. Salary slips generated automatically
4. Employees download PDFs for their records
5. Finance team processes payments

---

## For Admins: Key Configurations

### Initial Setup Required

1. **Create Departments** (in Admin panel)
   - Engineering
   - Finance
   - HSE
   - HR
   - Sales
   - Communications

2. **Configure Leave Types** (already set, but can customize)
   - Annual Leave: 20 days/year
   - Sick Leave: 10 days/year
   - Personal Leave: 3 days/year
   - Family Leave: 5 days/year

3. **Add Company Holidays**
   - Import public holidays
   - Set company-specific holidays
   - Leave requests forbidden on holidays

4. **Create User Accounts**
   - Import from Azure Entra ID
   - Assign departments
   - Set manager relationships
   - Grant appropriate roles

### User Roles

- **Employee:** Submit leave, clock in/out, view own records
- **Manager:** Approve leaves, view team records, write reviews
- **HR Admin:** Process payroll, final approvals, system management
- **System Admin:** Full system access, user & settings management

---

## Database Tables Explained

### Core Tables

| Table | Purpose | Key Fields |
|-------|---------|-----------|
| **User** | Authentication & identity | email, entraId, role |
| **Staff** | Employee information | employeeId, department, manager |
| **LeaveRequest** | Leave requests | startDate, endDate, status |
| **LeaveBalance** | Available leave per employee | allocatedDays, usedDays |
| **Attendance** | Daily check-in/out | checkInTime, checkOutTime |
| **PerformanceReview** | Annual reviews | rating, feedback, goals |
| **PayrollData** | Salary structure | basicSalary, allowances |
| **SalarySlip** | Generated salary documents | grossSalary, netSalary |

---

## API Endpoints Reference

### Leave Management
- `POST /api/leave/request` - Submit leave request
- `GET /api/leave/request` - Get user's leave requests
- `GET /api/leave/balance` - Get leave balance
- `POST /api/leave/approve` - Approve/reject leave (Manager/HR)

### Attendance
- `POST /api/attendance/clock-in` - Clock in
- `POST /api/attendance/clock-out` - Clock out
- `GET /api/attendance/records` - Get attendance records

### Performance
- `POST /api/performance/review` - Submit performance review
- `GET /api/performance/review` - Get performance reviews

### Payroll
- `POST /api/payroll/salary-structure` - Setup salary
- `POST /api/payroll/process` - Process monthly payroll

---

## Common Tasks

### Add a New Employee

1. Go to Admin Panel → Users
2. Click "Add User"
3. Fill in details (name, email, department, manager)
4. Assign role (usually Employee)
5. System auto-generates login from Azure Entra ID
6. Employee gets welcome email

### Process Monthly Payroll

1. Go to Admin Panel → Payroll
2. Review all salary structures are set
3. Click "Process Payroll" for the month
4. System calculates all deductions
5. Salary slips auto-generated
6. Finance team gets notification
7. Employees can download slips from Payroll section

### Generate HR Reports

1. Dashboard shows key metrics:
   - Today's attendance
   - Leave approvals pending
   - Payroll status
   - Department breakdown

2. Export data for external reporting:
   - Attendance reports by month
   - Leave usage by department
   - Payroll report by cost center

### Manage Leave Requests

**As Manager:**
1. Dashboard shows pending approvals
2. Click request to view details
3. Can approve, reject, or request info
4. Approved requests go to HR

**As HR Admin:**
1. View all leave requests
2. Review manager's decision
3. Final approve or reject
4. System auto-deducts balance on approval

---

## Troubleshooting

### "Can't login with Azure"
- Confirm Azure app registration is created
- Verify Redirect URI matches your domain
- Check client ID and secret in .env
- Ensure user exists in Azure Entra ID

### "Leave balance not deducting"
- Check that leave is marked as HR_APPROVED
- Verify leave type exists in database
- Ensure dates are correct
- Check for conflicting leaves

### "Payroll calculation is wrong"
- Verify salary structure is set up correctly
- Check tax rate configuration
- Confirm leave deductions applied
- Review allowances and deductions

### "Can't access admin panel"
- Ensure your role is set to SYSTEM_ADMIN or HR_ADMIN
- Check you're not using employee account
- Verify role in database

---

## Security Reminders

- Never share Azure secrets in code
- Always use HTTPS in production
- Regular backups required
- Monitor audit logs for suspicious activity
- Rotate database passwords every 90 days
- Keep sensitive salary data encrypted
- Implement VPN access for remote work

---

## Support Resources

- **Documentation:** See README.md
- **Deployment Guide:** See DEPLOYMENT_GUIDE.md
- **API Docs:** See API endpoint definitions in app/api/
- **Database Schema:** See prisma/schema.prisma

---

## Contact

**For questions about:**
- **Technical setup:** IT Department
- **HR processes:** Human Resources
- **Payroll:** Finance Department
- **System administration:** Technology Team

---

**Version:** 1.0.0
**Last Updated:** March 4, 2025
**Organization:** Mainstream Energy Solutions Limited
