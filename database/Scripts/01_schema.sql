-- =============================================================
-- Order Operations Timesheet System - Database Schema
-- SQL Server 2019+
-- =============================================================

USE master;
GO

IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = 'OrderOperationsDB')
    CREATE DATABASE OrderOperationsDB;
GO

USE OrderOperationsDB;
GO

-- =============================================================
-- USERS TABLE
-- =============================================================
IF OBJECT_ID('dbo.Users', 'U') IS NULL
CREATE TABLE Users (
    UserID        INT PRIMARY KEY IDENTITY(1,1),
    EmployeeID    NVARCHAR(50)  UNIQUE NOT NULL,
    FullName      NVARCHAR(100) NOT NULL,
    Email         NVARCHAR(200) UNIQUE NOT NULL,
    PasswordHash  NVARCHAR(500) NOT NULL,
    Role          NVARCHAR(20)  NOT NULL CHECK (Role IN ('Agent','Manager','Admin')),
    Department    NVARCHAR(100) NULL,
    IsActive      BIT           NOT NULL DEFAULT 1,
    CreatedAt     DATETIME2     NOT NULL DEFAULT GETUTCDATE(),
    LastLoginAt   DATETIME2     NULL
);
GO

-- =============================================================
-- ACTIVITY TAXONOMY
-- =============================================================
IF OBJECT_ID('dbo.Activities', 'U') IS NULL
CREATE TABLE Activities (
    ActivityID    INT PRIMARY KEY IDENTITY(1,1),
    Name          NVARCHAR(100) NOT NULL,
    Description   NVARCHAR(500) NULL,
    IsActive      BIT           NOT NULL DEFAULT 1,
    DisplayOrder  INT           NOT NULL DEFAULT 0,
    CreatedAt     DATETIME2     NOT NULL DEFAULT GETUTCDATE()
);
GO

IF OBJECT_ID('dbo.SubActivities', 'U') IS NULL
CREATE TABLE SubActivities (
    SubActivityID INT PRIMARY KEY IDENTITY(1,1),
    ActivityID    INT           NOT NULL REFERENCES Activities(ActivityID),
    Name          NVARCHAR(100) NOT NULL,
    Description   NVARCHAR(500) NULL,
    IsActive      BIT           NOT NULL DEFAULT 1,
    DisplayOrder  INT           NOT NULL DEFAULT 0,
    CreatedAt     DATETIME2     NOT NULL DEFAULT GETUTCDATE()
);
GO

-- =============================================================
-- ORDERS TABLE
-- =============================================================
IF OBJECT_ID('dbo.Orders', 'U') IS NULL
CREATE TABLE Orders (
    OrderID       INT PRIMARY KEY IDENTITY(1,1),
    OrderNumber   NVARCHAR(50)  UNIQUE NOT NULL,
    AgentID       INT           NOT NULL REFERENCES Users(UserID),
    ClientName    NVARCHAR(200) NOT NULL,
    Location      NVARCHAR(300) NULL,
    Region        NVARCHAR(100) NULL,
    OrderType     NVARCHAR(100) NULL,  -- Initial Visit, Re-inspection, Annual Review, etc.
    DueDate       DATE          NOT NULL,
    ScheduledDate DATE          NULL,
    Status        NVARCHAR(50)  NOT NULL DEFAULT 'Active'
                  CHECK (Status IN ('Active','In Progress','Confirmed','Tentative','Completed','On Hold','Cancelled')),
    Priority      NVARCHAR(20)  NULL CHECK (Priority IN ('High','Medium','Low')),
    FERequired    NVARCHAR(200) NULL,  -- Field Engineer requirements
    RiskTime      NVARCHAR(100) NULL,
    Notes         NVARCHAR(MAX) NULL,
    CreatedAt     DATETIME2     NOT NULL DEFAULT GETUTCDATE(),
    UpdatedAt     DATETIME2     NOT NULL DEFAULT GETUTCDATE()
);
GO

-- =============================================================
-- TIME ENTRIES TABLE
-- =============================================================
IF OBJECT_ID('dbo.TimeEntries', 'U') IS NULL
CREATE TABLE TimeEntries (
    EntryID          INT PRIMARY KEY IDENTITY(1,1),
    OrderID          INT           NOT NULL REFERENCES Orders(OrderID),
    AgentID          INT           NOT NULL REFERENCES Users(UserID),
    ActivityID       INT           NOT NULL REFERENCES Activities(ActivityID),
    SubActivityID    INT           NULL REFERENCES SubActivities(SubActivityID),
    WorkDescription  NVARCHAR(MAX) NULL,
    EntryDate        DATE          NOT NULL,
    StartTime        DATETIME2     NOT NULL,
    StopTime         DATETIME2     NULL,
    DurationMinutes  INT           NULL,  -- computed on stop
    IsPaused         BIT           NOT NULL DEFAULT 0,
    PauseReason      NVARCHAR(500) NULL,
    TotalPausedMins  INT           NOT NULL DEFAULT 0,
    Notes            NVARCHAR(MAX) NULL,
    IsEdited         BIT           NOT NULL DEFAULT 0,
    EditReason       NVARCHAR(500) NULL,
    CreatedAt        DATETIME2     NOT NULL DEFAULT GETUTCDATE(),
    UpdatedAt        DATETIME2     NOT NULL DEFAULT GETUTCDATE()
);
GO

-- =============================================================
-- TIMER SESSIONS (active timer state per agent)
-- =============================================================
IF OBJECT_ID('dbo.TimerSessions', 'U') IS NULL
CREATE TABLE TimerSessions (
    SessionID     INT PRIMARY KEY IDENTITY(1,1),
    AgentID       INT           NOT NULL REFERENCES Users(UserID),
    OrderID       INT           NOT NULL REFERENCES Orders(OrderID),
    ActivityID    INT           NOT NULL REFERENCES Activities(ActivityID),
    SubActivityID INT           NULL REFERENCES SubActivities(SubActivityID),
    StartedAt     DATETIME2     NOT NULL,
    PausedAt      DATETIME2     NULL,
    Status        NVARCHAR(20)  NOT NULL DEFAULT 'Running'
                  CHECK (Status IN ('Running','Paused','Stopped')),
    PauseReason   NVARCHAR(500) NULL,
    CreatedAt     DATETIME2     NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT UQ_AgentActiveTimer UNIQUE (AgentID)  -- only one active timer per agent
);
GO

-- =============================================================
-- AUDIT LOGS
-- =============================================================
IF OBJECT_ID('dbo.AuditLogs', 'U') IS NULL
CREATE TABLE AuditLogs (
    LogID       INT PRIMARY KEY IDENTITY(1,1),
    UserID      INT           NOT NULL,
    UserName    NVARCHAR(100) NOT NULL,
    Action      NVARCHAR(100) NOT NULL,  -- CREATE, UPDATE, DELETE, LOGIN, LOGOUT
    TableName   NVARCHAR(100) NOT NULL,
    RecordID    INT           NULL,
    OldValues   NVARCHAR(MAX) NULL,
    NewValues   NVARCHAR(MAX) NULL,
    IPAddress   NVARCHAR(50)  NULL,
    Timestamp   DATETIME2     NOT NULL DEFAULT GETUTCDATE()
);
GO

-- =============================================================
-- INDEXES
-- =============================================================
CREATE INDEX IX_Orders_AgentID     ON Orders(AgentID);
CREATE INDEX IX_Orders_Status      ON Orders(Status);
CREATE INDEX IX_Orders_DueDate     ON Orders(DueDate);
CREATE INDEX IX_TimeEntries_OrderID ON TimeEntries(OrderID);
CREATE INDEX IX_TimeEntries_AgentID ON TimeEntries(AgentID);
CREATE INDEX IX_TimeEntries_EntryDate ON TimeEntries(EntryDate);
CREATE INDEX IX_AuditLogs_UserID   ON AuditLogs(UserID);
CREATE INDEX IX_AuditLogs_Timestamp ON AuditLogs(Timestamp);
GO

PRINT 'Schema created successfully.';
GO
