-- =============================================================
-- Seed Data – Activities, Sub-Activities, Users & Sample Orders
-- Run AFTER 01_schema.sql
-- =============================================================
USE OrderOperationsDB;
GO

-- =============================================================
-- ACTIVITY TAXONOMY
-- =============================================================
SET IDENTITY_INSERT Activities ON;
INSERT INTO Activities (ActivityID, Name, Description, DisplayOrder) VALUES
(1, 'Initial Scheduling',      'First-time scheduling of a new visit/order',       1),
(2, 'Re-scheduling',           'Rescheduling an existing appointment',              2),
(3, 'Outreach',                'Client or field-engineer communication',            3),
(4, 'Internal Coordination',   'AE / GMFE / WAC coordination',                     4),
(5, 'Documentation / Updates', 'Updating FSM, Outlook invites, notes',             5),
(6, 'Exceptions / Escalations','Handling escalations, exceptions, urgent matters', 6),
(7, 'Planning & Review',       'Calendar review, priority assessment, checklists', 7),
(8, 'Waiting / Dependency',    'Waiting on external party or dependency',          8);
SET IDENTITY_INSERT Activities OFF;
GO

SET IDENTITY_INSERT SubActivities ON;
INSERT INTO SubActivities (SubActivityID, ActivityID, Name, DisplayOrder) VALUES
-- Initial Scheduling
(1,  1, 'Calendar Analysis',           1),
(2,  1, 'Priority Assessment',         2),
(3,  1, 'FE Assignment',               3),
(4,  1, 'Client Confirmation',         4),
-- Re-scheduling
(5,  2, 'Client-Requested Reschedule', 1),
(6,  2, 'FE-Requested Reschedule',     2),
(7,  2, 'Last-Minute Change',          3),
(8,  2, 'Transfer Verification',       4),
-- Outreach
(9,  3, 'Email',                       1),
(10, 3, 'Phone Call',                  2),
(11, 3, 'FSM Follow-up',               3),
(12, 3, 'Broker Contact',              4),
-- Internal Coordination
(13, 4, 'AE Correspondence',           1),
(14, 4, 'GMFE Correspondence',         2),
(15, 4, 'WAC Correspondence',          3),
(16, 4, 'Team Meeting',                4),
-- Documentation
(17, 5, 'Outlook Invite Update',       1),
(18, 5, 'FSM Update',                  2),
(19, 5, 'Notes / Remarks',             3),
(20, 5, 'Status Update',               4),
-- Exceptions
(21, 6, 'Urgent Escalation',           1),
(22, 6, 'Risk Mitigation',             2),
(23, 6, 'Compliance Exception',        3),
-- Planning
(24, 7, 'Daily Checklist Review',      1),
(25, 7, 'Workload Review',             2),
(26, 7, 'Schedule Optimization',       3),
-- Waiting
(27, 8, 'Waiting for Client',          1),
(28, 8, 'Waiting for FE',              2),
(29, 8, 'Waiting for Approval',        3);
SET IDENTITY_INSERT SubActivities OFF;
GO

-- =============================================================
-- USERS  (passwords are BCrypt hashes of "Password@123")
-- =============================================================
DECLARE @hash NVARCHAR(500) = N'$2a$11$2/UQzZUoE7TzGUjgsmxUveNzM6wmQbKN0uSnZttuWKdAZeNsNsK7G';

SET IDENTITY_INSERT Users ON;
INSERT INTO Users (UserID, EmployeeID, FullName, Email, PasswordHash, Role, Department) VALUES
-- Agents / LSS
(1,  'LSS001', 'Anjali Sharma',   'anjali.sharma@company.com',   @hash, 'Agent',   'Location Scheduling'),
(2,  'LSS002', 'Rahul Mehta',     'rahul.mehta@company.com',     @hash, 'Agent',   'Location Scheduling'),
(3,  'LSS003', 'Priya Nair',      'priya.nair@company.com',      @hash, 'Agent',   'Location Scheduling'),
(4,  'LSS004', 'Vikram Patel',    'vikram.patel@company.com',    @hash, 'Agent',   'Location Scheduling'),
(5,  'LSS005', 'Sneha Rao',       'sneha.rao@company.com',       @hash, 'Agent',   'Location Scheduling'),
-- Managers
(6,  'MGR001', 'Deepa Krishnan',  'deepa.krishnan@company.com',  @hash, 'Manager', 'Location Scheduling'),
(7,  'MGR002', 'Arjun Shetty',    'arjun.shetty@company.com',    @hash, 'Manager', 'Location Scheduling'),
-- Admin
(8,  'ADM001', 'System Admin',    'admin@company.com',           @hash, 'Admin',   'IT');
SET IDENTITY_INSERT Users OFF;
GO

-- =============================================================
-- ORDERS  (50 sample orders spread across agents / dates)
-- =============================================================
SET IDENTITY_INSERT Orders ON;
INSERT INTO Orders (OrderID,OrderNumber,AgentID,ClientName,Location,Region,OrderType,DueDate,ScheduledDate,Status,Priority,Notes) VALUES
(1,  'ORD-2026-001', 1, 'Acme Corp',          'Mumbai, MH',        'EMEA',  'Initial Visit',   '2026-03-15', '2026-03-10', 'Completed', 'High',   'First visit – new client'),
(2,  'ORD-2026-002', 1, 'TechSol Ltd',        'Pune, MH',          'APAC',  'Re-inspection',   '2026-03-20', '2026-03-18', 'Completed', 'Medium', NULL),
(3,  'ORD-2026-003', 2, 'GlobalMart',         'Delhi, DL',         'EMEA',  'Annual Review',   '2026-03-22', '2026-03-21', 'Completed', 'Low',    NULL),
(4,  'ORD-2026-004', 2, 'SunRise Finance',    'Noida, UP',         'APAC',  'Initial Visit',   '2026-03-25', NULL,          'On Hold',   'High',   'FE unavailable'),
(5,  'ORD-2026-005', 3, 'BlueStar Hotels',    'Bengaluru, KA',     'EMEA',  'Follow-up Visit', '2026-03-28', '2026-03-27', 'Completed', 'Medium', NULL),
(6,  'ORD-2026-006', 3, 'InfoPark Pvt Ltd',   'Chennai, TN',       'APAC',  'Initial Visit',   '2026-04-01', '2026-03-30', 'Completed', 'High',   NULL),
(7,  'ORD-2026-007', 4, 'RealEstate Corp',    'Hyderabad, TS',     'EMEA',  'Re-inspection',   '2026-04-03', NULL,          'Active',    'Medium', NULL),
(8,  'ORD-2026-008', 4, 'Nexgen Systems',     'Kolkata, WB',       'APAC',  'Annual Review',   '2026-04-05', '2026-04-04', 'In Progress','Low',   NULL),
(9,  'ORD-2026-009', 5, 'Prime Logistics',    'Ahmedabad, GJ',     'EMEA',  'Initial Visit',   '2026-04-07', NULL,          'Active',    'High',   'Multiple FEs needed'),
(10, 'ORD-2026-010', 5, 'Capital Ventures',   'Jaipur, RJ',        'APAC',  'Follow-up Visit', '2026-04-10', '2026-04-09', 'Completed', 'Medium', NULL),
(11, 'ORD-2026-011', 1, 'Zenith Healthcare',  'Mumbai, MH',        'EMEA',  'Initial Visit',   '2026-04-12', NULL,          'Active',    'High',   NULL),
(12, 'ORD-2026-012', 2, 'Omega Retail',       'Delhi, DL',         'APAC',  'Re-inspection',   '2026-04-14', '2026-04-13', 'Completed', 'Medium', NULL),
(13, 'ORD-2026-013', 3, 'Sunrise Pharma',     'Bengaluru, KA',     'EMEA',  'Annual Review',   '2026-04-16', NULL,          'Active',    'Low',    NULL),
(14, 'ORD-2026-014', 4, 'Delta Constructions','Hyderabad, TS',     'APAC',  'Initial Visit',   '2026-04-18', NULL,          'Active',    'High',   'Escalated'),
(15, 'ORD-2026-015', 5, 'NovaTech Solutions', 'Surat, GJ',         'EMEA',  'Follow-up Visit', '2026-04-20', NULL,          'Active',    'Medium', NULL),
(16, 'ORD-2026-016', 1, 'Bright Edu Trust',   'Nagpur, MH',        'APAC',  'Initial Visit',   '2026-04-22', NULL,          'Active',    'Low',    NULL),
(17, 'ORD-2026-017', 2, 'Pearl Insurance',    'Chandigarh, CH',    'EMEA',  'Re-inspection',   '2026-04-24', NULL,          'Active',    'Medium', NULL),
(18, 'ORD-2026-018', 3, 'Verde Exports',      'Kochi, KL',         'APAC',  'Annual Review',   '2026-04-26', NULL,          'Active',    'High',   NULL),
(19, 'ORD-2026-019', 4, 'Sterling Infra',     'Bhopal, MP',        'EMEA',  'Initial Visit',   '2026-04-28', NULL,          'Active',    'Medium', NULL),
(20, 'ORD-2026-020', 5, 'Alpine Resorts',     'Shimla, HP',        'APAC',  'Follow-up Visit', '2026-04-30', NULL,          'Active',    'Low',    NULL),
(21, 'ORD-2026-021', 1, 'Crest Chemicals',    'Vadodara, GJ',      'EMEA',  'Initial Visit',   '2026-05-02', NULL,          'Active',    'High',   NULL),
(22, 'ORD-2026-022', 2, 'Metro Builders',     'Lucknow, UP',       'APAC',  'Re-inspection',   '2026-05-04', NULL,          'Active',    'Medium', NULL),
(23, 'ORD-2026-023', 3, 'Blue Horizon Pvt',   'Thiruvananthapuram','EMEA',  'Annual Review',   '2026-05-06', NULL,          'Active',    'Low',    NULL),
(24, 'ORD-2026-024', 4, 'Triumph Autos',      'Indore, MP',        'APAC',  'Initial Visit',   '2026-05-08', NULL,          'Active',    'High',   NULL),
(25, 'ORD-2026-025', 5, 'Cascade Hotels',     'Udaipur, RJ',       'EMEA',  'Follow-up Visit', '2026-05-10', NULL,          'Active',    'Medium', NULL);
SET IDENTITY_INSERT Orders OFF;
GO

-- =============================================================
-- TIME ENTRIES  (realistic entries linked to completed orders)
-- =============================================================
SET IDENTITY_INSERT TimeEntries ON;
INSERT INTO TimeEntries (EntryID,OrderID,AgentID,ActivityID,SubActivityID,WorkDescription,EntryDate,StartTime,StopTime,DurationMinutes,Notes) VALUES
-- ORD-2026-001 (Anjali)
(1,  1, 1, 1, 1,  'Reviewed calendar for available slots',       '2026-03-05','2026-03-05 09:00','2026-03-05 09:25', 25, NULL),
(2,  1, 1, 3, 9,  'Sent initial email to client',                '2026-03-05','2026-03-05 09:30','2026-03-05 09:50', 20, NULL),
(3,  1, 1, 4,13,  'AE briefing call',                            '2026-03-06','2026-03-06 10:00','2026-03-06 10:35', 35, NULL),
(4,  1, 1, 5,17,  'Updated Outlook invite with client details',  '2026-03-07','2026-03-07 11:00','2026-03-07 11:15', 15, NULL),
(5,  1, 1, 3,10,  'Confirmation call with client',               '2026-03-09','2026-03-09 14:00','2026-03-09 14:20', 20, NULL),
-- ORD-2026-002 (Anjali)
(6,  2, 1, 7,24,  'Daily checklist and order review',            '2026-03-10','2026-03-10 09:00','2026-03-10 09:30', 30, NULL),
(7,  2, 1, 1, 2,  'Priority assessment for re-inspection',       '2026-03-10','2026-03-10 10:00','2026-03-10 10:20', 20, NULL),
(8,  2, 1, 3, 9,  'Email to client about re-inspection date',    '2026-03-11','2026-03-11 11:00','2026-03-11 11:15', 15, NULL),
(9,  2, 1, 5,18,  'FSM updated with new appointment',            '2026-03-12','2026-03-12 09:30','2026-03-12 09:45', 15, NULL),
-- ORD-2026-003 (Rahul)
(10, 3, 2, 7,24,  'Checklist review for annual orders',          '2026-03-12','2026-03-12 08:30','2026-03-12 09:00', 30, NULL),
(11, 3, 2, 1, 1,  'Calendar analysis – annual review slot',      '2026-03-12','2026-03-12 09:05','2026-03-12 09:40', 35, NULL),
(12, 3, 2, 4,14,  'GMFE coordination for field engineer',        '2026-03-13','2026-03-13 10:00','2026-03-13 10:50', 50, NULL),
(13, 3, 2, 3,11,  'FSM follow-up sent',                          '2026-03-14','2026-03-14 14:00','2026-03-14 14:10', 10, NULL),
-- ORD-2026-005 (Priya)
(14, 5, 3, 1, 3,  'FE assignment for Bengaluru visit',           '2026-03-18','2026-03-18 09:00','2026-03-18 09:45', 45, NULL),
(15, 5, 3, 3, 9,  'Follow-up email to BlueStar Hotels',          '2026-03-19','2026-03-19 10:00','2026-03-19 10:20', 20, NULL),
(16, 5, 3, 5,17,  'Outlook invite updated',                      '2026-03-20','2026-03-20 11:00','2026-03-20 11:10', 10, NULL),
(17, 5, 3, 4,13,  'AE confirmation',                             '2026-03-22','2026-03-22 09:00','2026-03-22 09:25', 25, NULL),
-- ORD-2026-006 (Priya)
(18, 6, 3, 6,21,  'Escalation raised – urgent client deadline',  '2026-03-24','2026-03-24 09:00','2026-03-24 09:40', 40, 'High priority'),
(19, 6, 3, 2, 5,  'Client requested reschedule, new date set',   '2026-03-25','2026-03-25 10:00','2026-03-25 10:30', 30, NULL),
(20, 6, 3, 5,20,  'Status updated in FSM',                       '2026-03-26','2026-03-26 11:00','2026-03-26 11:20', 20, NULL),
-- ORD-2026-008 (Vikram)
(21, 8, 4, 7,25,  'Workload review – annual orders this week',   '2026-03-28','2026-03-28 08:30','2026-03-28 09:00', 30, NULL),
(22, 8, 4, 1, 1,  'Calendar slot identified for Kolkata',        '2026-03-28','2026-03-28 09:05','2026-03-28 09:35', 30, NULL),
(23, 8, 4, 3,10,  'Phone call with client rep',                  '2026-03-29','2026-03-29 10:00','2026-03-29 10:45', 45, NULL),
(24, 8, 4, 4,14,  'GMFE briefed on FE requirements',             '2026-03-30','2026-03-30 11:00','2026-03-30 11:30', 30, NULL),
-- ORD-2026-010 (Sneha)
(25,10, 5, 1, 4,  'Client confirmation received',                '2026-04-01','2026-04-01 09:00','2026-04-01 09:20', 20, NULL),
(26,10, 5, 3, 9,  'Confirmation email sent',                     '2026-04-01','2026-04-01 09:25','2026-04-01 09:40', 15, NULL),
(27,10, 5, 5,18,  'FSM and invite updated',                      '2026-04-02','2026-04-02 10:00','2026-04-02 10:20', 20, NULL),
-- ORD-2026-012 (Rahul)
(28,12, 2, 2, 7,  'Last-minute reschedule – FE unavailable',     '2026-04-05','2026-04-05 14:00','2026-04-05 14:50', 50, 'FE conflict'),
(29,12, 2, 8,28,  'Waiting for replacement FE confirmation',     '2026-04-06','2026-04-06 09:00','2026-04-06 09:30', 30, NULL),
(30,12, 2, 6,22,  'Risk mitigation – new FE assigned',           '2026-04-06','2026-04-06 10:00','2026-04-06 10:40', 40, NULL),
(31,12, 2, 5,20,  'FSM updated with replacement FE details',     '2026-04-07','2026-04-07 09:00','2026-04-07 09:15', 15, NULL);
SET IDENTITY_INSERT TimeEntries OFF;
GO

PRINT 'Seed data inserted successfully.';
GO
