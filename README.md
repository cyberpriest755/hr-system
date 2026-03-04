# HR & Leave Management System

## Overview
A comprehensive HR and Leave Management System for Mainstream Energy Solutions Limited. Built with Next.js, React, TypeScript, PostgreSQL, and Prisma ORM.

## Features

### 1. Leave Management
- Submit leave requests (Annual, Sick, Personal, Family)
- Two-level approval workflow (Manager → HR)
- Leave balance tracking with auto-reset
- Holiday calendar management
- Leave conflict detection
- Email notifications

### 2. Attendance Tracking
- Daily clock in/out interface
- Attendance calendar and reports
- Tardiness detection and alerts
- Absence tracking integrated with leave
- Monthly attendance analytics

### 3. Employee Performance
- Annual performance reviews
- Goal setting and self-assessment
- Performance ratings (1-5 scale)
- Development planning
- Review workflow with approvals

### 4. Payroll Management
- Salary structure setup (basic salary + allowances)
- Monthly payroll processing
- Automatic deduction calculations
- Salary slip PDF generation and download
- Payroll reports by department

### 5. Admin & Dashboards
- Executive HR dashboard with KPIs
- Role-based access control (RBAC)
- User and department management
- System settings and configurations
- Audit logs and tracking

## Tech Stack

- **Frontend:** Next.js 14+, React 18+, TypeScript, Tailwind CSS
- **Backend:** Next.js API Routes
- **Database:** PostgreSQL with Prisma ORM
- **Authentication:** Azure Entra ID
- **UI Components:** React Hook Form, custom components
- **PDF Generation:** jsPDF

## Getting Started

### Prerequisites
- Node.js 16+ and npm/yarn
- PostgreSQL 12+
- Azure Entra ID tenant account

### Installation

1. **Clone the repository**
   ```bash
   cd hr-system
   npm install
   ```

2. **Setup environment variables**
   ```bash
   cp .env.example .env.local
   ```
   Fill in your PostgreSQL connection string and Azure Entra ID credentials.

3. **Setup database**
   ```bash
   npm run prisma:migrate
   npm run prisma:generate
   ```

4. **Seed initial data (optional)**
   ```bash
   npm run prisma:seed
   ```

5. **Start development server**
   ```bash
   npm run dev
   ```

   Visit `http://localhost:3001`

## Project Structure

```
hr-system/
├── app/
│   ├── api/              # API routes
│   │   ├── leave/        # Leave endpoints
│   │   ├── attendance/   # Attendance endpoints
│   │   ├── performance/  # Performance endpoints
│   │   └── payroll/      # Payroll endpoints
│   ├── leave/            # Leave pages
│   ├── attendance/       # Attendance pages
│   ├── performance/      # Performance pages
│   ├── payroll/          # Payroll pages
│   ├── dashboard/        # Dashboard pages
│   ├── admin/            # Admin pages
│   ├── globals.css       # Global styles
│   ├── layout.tsx        # Root layout
│   └── page.tsx          # Home page
├── components/           # React components
├── lib/
│   ├── auth.ts           # Auth utilities
│   ├── leave-utils.ts    # Leave calculations
│   ├── attendance-utils.ts # Attendance calculations
│   └── payroll-calculations.ts # Payroll calculations
├── prisma/
│   ├── schema.prisma     # Database schema
│   └── migrations/       # Database migrations
├── public/               # Static files
├── .env.example          # Environment template
├── next.config.js        # Next.js config
├── tailwind.config.js    # Tailwind config
├── tsconfig.json         # TypeScript config
└── package.json          # Dependencies
```

## Database Schema

The system uses 13 main tables:

- **User** - Authentication users
- **Staff** - Employee information
- **Department** - Organization structure
- **LeaveType** - Configured leave types
- **LeaveBalance** - Leave available per employee
- **LeaveRequest** - Leave request submissions
- **LeaveApproval** - Approval audit trail
- **Holiday** - Public holidays
- **Attendance** - Daily attendance records
- **PerformanceReview** - Performance evaluations
- **PayrollData** - Salary structure setup
- **PayrollRun** - Monthly payroll processing
- **SalarySlip** - Generated salary slips

## User Roles

1. **Employee**
   - Submit leave requests
   - View own leave balance
   - Clock in/out
   - View own attendance
   - Submit performance self-assessment

2. **Manager**
   - Approve team member leave requests
   - View team attendance
   - Write performance reviews for direct reports
   - Track team metrics

3. **HR Admin**
   - Approve/reject leave at HR level
   - Manage system payroll
   - Generate reports and analytics
   - Manage holidays and leave types

4. **System Admin**
   - Manage users and departments
   - System configuration
   - View audit logs
   - Manage user roles and permissions

## Leave Balance Defaults

- **Annual Leave:** 20 days/year, 5 days carryover max
- **Sick Leave:** 10 days/year, no carryover
- **Personal Leave:** 3 days/year, no carryover
- **Family Leave:** 5 days/year, 10 days carryover max

## Approval Workflow

### Leave Request
```
Employee submits
    ↓
Manager reviews (2 business days)
    ↓
If Manager Approved → HR Review
    ↓
HR Approves/Rejects
    ↓
Balance updated automatically
```

### Performance Review
```
Employee submits self-assessment
    ↓
Manager writes feedback and rating
    ↓
HR reviews and approves
    ↓
Review completed
```

## API Endpoints

### Leave Management
- `POST /api/leave/request` - Submit leave request
- `GET /api/leave/requests` - Get user's leave requests
- `GET /api/leave/balance` - Get leave balance
- `POST /api/leave/approve` - Approve leave (Manager/HR)
- `POST /api/leave/reject` - Reject leave

### Attendance
- `POST /api/attendance/clock-in` - Mark clock-in
- `POST /api/attendance/clock-out` - Mark clock-out
- `GET /api/attendance/record` - Get attendance records
- `GET /api/attendance/report` - Get attendance report

### Performance
- `POST /api/performance/review` - Submit review
- `GET /api/performance/reviews` - Get reviews
- `PUT /api/performance/review/:id` - Update review

### Payroll
- `POST /api/payroll/salary-structure` - Setup salary
- `POST /api/payroll/process` - Process monthly payroll
- `GET /api/payroll/slip/:id` - Get salary slip
- `POST /api/payroll/generate-slip` - Generate salary slip PDF

## Development Guidelines

### Code Style
- Use TypeScript for type safety
- Follow React hooks patterns
- Use Tailwind CSS for styling
- Component naming: PascalCase
- File naming: kebab-case

### Adding New Features
1. Update Prisma schema if needed
2. Create database migration: `npm run prisma:migrate`
3. Create API route in `app/api/`
4. Create page/components in respective folder
5. Add tests

### Deployment

Build for production:
```bash
npm run build
npm start
```

## Security

- Role-based access control (RBAC) on all endpoints
- Azure Entra ID authentication
- Sensitive data encryption
- Audit trails for all transactions
- Session timeout after inactivity
- SQL injection protection via Prisma

## Support

For technical support or bug reports, contact the HR IT team.

## License

Internal use only - Mainstream Energy Solutions Limited
