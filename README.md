# Order Operations – Timesheet & Analytics Portal

A full-stack web application replacing Excel-based order tracking with a centralized, role-based system featuring live timers, weekly time views, and manager-only analytics dashboards.

---

## Tech Stack

| Layer        | Technology                                        |
|-------------|---------------------------------------------------|
| Frontend    | React 18 + TypeScript, Vite, Redux Toolkit, Tailwind CSS, Recharts |
| Backend     | ASP.NET Core 8 Web API, Dapper, JWT Auth          |
| Database    | SQL Server 2019+                                  |
| Excel Export| ClosedXML                                         |

---

## Project Structure

```
Hackthebox/
├── database/
│   ├── 01_schema.sql          # Tables, indexes, constraints
│   └── 02_seed_data.sql       # Activity taxonomy + 8 users + 25 orders + 31 time entries
├── backend/
│   └── OrderOperations.API/
│       ├── Controllers/       # Auth, Orders, TimeEntries, Analytics, Admin
│       ├── Services/          # Business logic layer
│       ├── Data/              # DapperContext
│       ├── Models/            # Domain models
│       ├── DTOs/              # Request/Response DTOs
│       ├── Helpers/           # JwtHelper
│       └── appsettings.json   # Connection string + JWT settings
└── frontend/
    └── src/
        ├── pages/             # Login, WorkItems, TimeEntry, AllOrders, Analytics, Admin
        ├── components/        # Layout (Sidebar), ProtectedRoute
        ├── store/             # Redux auth slice
        ├── services/          # Axios API client
        └── types/             # TypeScript interfaces
```

---

## Quick Start

### 1. Database

```sql
-- Run in SSMS or sqlcmd:
sqlcmd -S localhost -i database/01_schema.sql
sqlcmd -S localhost -i database/02_seed_data.sql
```

### 2. Backend

```powershell
cd backend/OrderOperations.API

# Update connection string in appsettings.json if needed:
# "DefaultConnection": "Server=YOUR_SERVER;Database=OrderOperationsDB;..."

dotnet run
# API runs on https://localhost:5279
# Swagger UI: https://localhost:5279/swagger
```

### 3. Frontend

```powershell
cd frontend
# Update .env if backend port differs:
# VITE_API_URL=http://localhost:5279/api

npm run dev
# App runs on http://localhost:5173
```

---

## Demo Credentials

All passwords: **Password@123**

| Role    | Email                          |
|---------|--------------------------------|
| Agent   | anjali.sharma@company.com      |
| Agent   | rahul.mehta@company.com        |
| Agent   | priya.nair@company.com         |
| Manager | deepa.krishnan@company.com     |
| Manager | arjun.shetty@company.com       |
| Admin   | admin@company.com              |

---

## Pages & Features

### Page 1 – Work Items (Agent)
- Create/Edit/Delete orders with full form
- Table with search, status filter, pagination
- View popup with order details + time entry history (date-wise time series)

### Page 2 – Time Entry (Agent)
- **Live Timer**: Start/Pause/Resume/Stop with guardrail (no overlapping timers per agent)
- Pause requires a reason; stop saves directly as a time entry
- **Weekly calendar view** with day-column layout and week navigation
- Manual time entry form with start/stop times or direct duration
- Edit reason required for any edits (full audit trail)

### Page 3 – All Orders (Manager)
- Filterable, paginated table of all team orders
- Drill-through side panel with order detail + full time entry history
- **Export to Excel** (ClosedXML)

### Page 4 – Analytics (Manager)
- **KPI cards**: total orders, active orders, total hours, agent count
- **Pie chart**: time distribution by activity
- **Line chart**: daily time trend
- **Bar chart**: top 10 high-effort orders
- **Bar chart**: agent productivity (hours + order count)
- **Bottleneck tracker**: activities ranked by average duration + variance
- All charts support date range, region, and order type filters

### Page 5 – Admin
- User management (create/edit/deactivate), role assignment
- Activity taxonomy management (toggle active/inactive)
- Audit trail viewer (paginated log of all CREATE/UPDATE/DELETE/LOGIN actions)

---

## Access Control

| Resource              | Agent | Manager | Admin |
|-----------------------|-------|---------|-------|
| Own orders (CRUD)     | ✅    | ✅      | ✅    |
| Own time entries      | ✅    | ✅      | ✅    |
| All orders (view)     | ❌    | ✅      | ✅    |
| Analytics dashboards  | ❌    | ✅      | ✅    |
| Export Excel          | ❌    | ✅      | ✅    |
| User management       | ❌    | ❌      | ✅    |
| Activity taxonomy     | ❌    | ❌      | ✅    |
| Audit logs            | ❌    | ❌      | ✅    |

Enforced via:
- **JWT claims** (`Role` claim validated on every request)
- **ASP.NET Authorization Policies** (`ManagerOrAdmin`, `AdminOnly`)
- **Row-level filtering** in SQL queries (agents see only their own data)

---

## Activity Taxonomy

| Activity                | Sub-Activities                                              |
|------------------------|-------------------------------------------------------------|
| Initial Scheduling     | Calendar Analysis, Priority Assessment, FE Assignment, Client Confirmation |
| Re-scheduling          | Client-Requested, FE-Requested, Last-Minute, Transfer Verification |
| Outreach               | Email, Phone Call, FSM Follow-up, Broker Contact            |
| Internal Coordination  | AE, GMFE, WAC Correspondence, Team Meeting                  |
| Documentation/Updates  | Outlook Invite, FSM Update, Notes, Status Update            |
| Exceptions/Escalations | Urgent Escalation, Risk Mitigation, Compliance Exception    |
| Planning & Review      | Daily Checklist, Workload Review, Schedule Optimization     |
| Waiting/Dependency     | Waiting for Client, FE, or Approval                        |

---

## Data Dictionary

### `Users`
| Column | Type | Notes |
|--------|------|-------|
| UserID | INT PK | Auto-increment |
| EmployeeID | NVARCHAR(50) | Unique, e.g. LSS001 |
| FullName | NVARCHAR(100) | |
| Email | NVARCHAR(200) | Unique, login identity |
| PasswordHash | NVARCHAR(500) | BCrypt hash |
| Role | NVARCHAR(20) | Agent / Manager / Admin |
| IsActive | BIT | Soft delete |

### `Orders`
| Column | Type | Notes |
|--------|------|-------|
| OrderID | INT PK | |
| OrderNumber | NVARCHAR(50) | Auto-generated ORD-YYYY-NNNN |
| AgentID | INT FK | Owner agent |
| ClientName | NVARCHAR(200) | |
| DueDate | DATE | Mandatory |
| Status | NVARCHAR(50) | Active / In Progress / Completed / On Hold / Cancelled |
| TotalTimeMinutes | Computed | SUM of linked TimeEntries |

### `TimeEntries`
| Column | Type | Notes |
|--------|------|-------|
| EntryID | INT PK | |
| OrderID | INT FK | |
| AgentID | INT FK | |
| ActivityID | INT FK | |
| SubActivityID | INT FK NULL | |
| StartTime / StopTime | DATETIME2 | |
| DurationMinutes | INT | Auto-computed on timer stop |
| IsPaused | BIT | |
| PauseReason | NVARCHAR(500) | |
| IsEdited | BIT | Set when manually edited |
| EditReason | NVARCHAR(500) | Required on edit |

### `TimerSessions`
| Column | Type | Notes |
|--------|------|-------|
| AgentID | INT UNIQUE | Only 1 active timer per agent |
| Status | NVARCHAR(20) | Running / Paused |
| PausedAt | DATETIME2 NULL | |

---

## API Endpoints

```
POST   /api/auth/login
GET    /api/auth/me

GET    /api/orders                    (agent: own; manager: all, paginated)
POST   /api/orders
PUT    /api/orders/{id}
DELETE /api/orders/{id}
GET    /api/orders/my-orders          (dropdown list for agent)

GET    /api/time-entries/activities
GET    /api/time-entries              (weekly/filtered)
GET    /api/time-entries/weekly
POST   /api/time-entries
PUT    /api/time-entries/{id}
DELETE /api/time-entries/{id}
GET    /api/time-entries/timer/active
POST   /api/time-entries/timer/start
POST   /api/time-entries/timer/pause
POST   /api/time-entries/timer/resume
POST   /api/time-entries/timer/stop

GET    /api/analytics/overview        [Manager+]
GET    /api/analytics/time-by-activity
GET    /api/analytics/high-effort-orders
GET    /api/analytics/agent-productivity
GET    /api/analytics/daily-trends
GET    /api/analytics/bottlenecks

GET    /api/admin/users               [Admin]
POST   /api/admin/users
PUT    /api/admin/users/{id}
DELETE /api/admin/users/{id}
GET    /api/admin/activities
POST   /api/admin/activities
PATCH  /api/admin/activities/{id}/toggle
GET    /api/admin/audit-logs
GET    /api/admin/export/orders       [Manager+]
```
