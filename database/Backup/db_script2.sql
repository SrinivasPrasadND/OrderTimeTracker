USE [master]
GO
/****** Object:  Database [OrderOperationsDB]    Script Date: 6/1/2026 9:04:16 PM ******/
CREATE DATABASE [OrderOperationsDB]
GO
ALTER DATABASE [OrderOperationsDB] SET COMPATIBILITY_LEVEL = 170
GO
IF (1 = FULLTEXTSERVICEPROPERTY('IsFullTextInstalled'))
begin
EXEC [OrderOperationsDB].[dbo].[sp_fulltext_database] @action = 'enable'
end
GO
ALTER DATABASE [OrderOperationsDB] SET ANSI_NULL_DEFAULT OFF 
GO
ALTER DATABASE [OrderOperationsDB] SET ANSI_NULLS OFF 
GO
ALTER DATABASE [OrderOperationsDB] SET ANSI_PADDING OFF 
GO
ALTER DATABASE [OrderOperationsDB] SET ANSI_WARNINGS OFF 
GO
ALTER DATABASE [OrderOperationsDB] SET ARITHABORT OFF 
GO
ALTER DATABASE [OrderOperationsDB] SET AUTO_CLOSE ON 
GO
ALTER DATABASE [OrderOperationsDB] SET AUTO_SHRINK OFF 
GO
ALTER DATABASE [OrderOperationsDB] SET AUTO_UPDATE_STATISTICS ON 
GO
ALTER DATABASE [OrderOperationsDB] SET CURSOR_CLOSE_ON_COMMIT OFF 
GO
ALTER DATABASE [OrderOperationsDB] SET CURSOR_DEFAULT  GLOBAL 
GO
ALTER DATABASE [OrderOperationsDB] SET CONCAT_NULL_YIELDS_NULL OFF 
GO
ALTER DATABASE [OrderOperationsDB] SET NUMERIC_ROUNDABORT OFF 
GO
ALTER DATABASE [OrderOperationsDB] SET QUOTED_IDENTIFIER OFF 
GO
ALTER DATABASE [OrderOperationsDB] SET RECURSIVE_TRIGGERS OFF 
GO
ALTER DATABASE [OrderOperationsDB] SET  ENABLE_BROKER 
GO
ALTER DATABASE [OrderOperationsDB] SET AUTO_UPDATE_STATISTICS_ASYNC OFF 
GO
ALTER DATABASE [OrderOperationsDB] SET DATE_CORRELATION_OPTIMIZATION OFF 
GO
ALTER DATABASE [OrderOperationsDB] SET TRUSTWORTHY OFF 
GO
ALTER DATABASE [OrderOperationsDB] SET ALLOW_SNAPSHOT_ISOLATION OFF 
GO
ALTER DATABASE [OrderOperationsDB] SET PARAMETERIZATION SIMPLE 
GO
ALTER DATABASE [OrderOperationsDB] SET READ_COMMITTED_SNAPSHOT OFF 
GO
ALTER DATABASE [OrderOperationsDB] SET HONOR_BROKER_PRIORITY OFF 
GO
ALTER DATABASE [OrderOperationsDB] SET RECOVERY SIMPLE 
GO
ALTER DATABASE [OrderOperationsDB] SET  MULTI_USER 
GO
ALTER DATABASE [OrderOperationsDB] SET PAGE_VERIFY CHECKSUM  
GO
ALTER DATABASE [OrderOperationsDB] SET DB_CHAINING OFF 
GO
ALTER DATABASE [OrderOperationsDB] SET FILESTREAM( NON_TRANSACTED_ACCESS = OFF ) 
GO
ALTER DATABASE [OrderOperationsDB] SET TARGET_RECOVERY_TIME = 60 SECONDS 
GO
ALTER DATABASE [OrderOperationsDB] SET DELAYED_DURABILITY = DISABLED 
GO
ALTER DATABASE [OrderOperationsDB] SET OPTIMIZED_LOCKING = OFF 
GO
ALTER DATABASE [OrderOperationsDB] SET ACCELERATED_DATABASE_RECOVERY = OFF  
GO
ALTER DATABASE [OrderOperationsDB] SET QUERY_STORE = ON
GO
ALTER DATABASE [OrderOperationsDB] SET QUERY_STORE (OPERATION_MODE = READ_WRITE, CLEANUP_POLICY = (STALE_QUERY_THRESHOLD_DAYS = 30), DATA_FLUSH_INTERVAL_SECONDS = 900, INTERVAL_LENGTH_MINUTES = 60, MAX_STORAGE_SIZE_MB = 1000, QUERY_CAPTURE_MODE = AUTO, SIZE_BASED_CLEANUP_MODE = AUTO, MAX_PLANS_PER_QUERY = 200, WAIT_STATS_CAPTURE_MODE = ON)
GO
USE [OrderOperationsDB]
GO
/****** Object:  Table [dbo].[Activities]    Script Date: 6/1/2026 9:04:16 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Activities](
	[ActivityID] [int] IDENTITY(1,1) NOT NULL,
	[Name] [nvarchar](100) NOT NULL,
	[Description] [nvarchar](500) NULL,
	[IsActive] [bit] NOT NULL,
	[DisplayOrder] [int] NOT NULL,
	[CreatedAt] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[ActivityID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[AuditLogs]    Script Date: 6/1/2026 9:04:16 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[AuditLogs](
	[LogID] [int] IDENTITY(1,1) NOT NULL,
	[UserID] [int] NOT NULL,
	[UserName] [nvarchar](100) NOT NULL,
	[Action] [nvarchar](100) NOT NULL,
	[TableName] [nvarchar](100) NOT NULL,
	[RecordID] [int] NULL,
	[OldValues] [nvarchar](max) NULL,
	[NewValues] [nvarchar](max) NULL,
	[IPAddress] [nvarchar](50) NULL,
	[Timestamp] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[LogID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[FieldEngineers]    Script Date: 6/1/2026 9:04:16 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[FieldEngineers](
	[FieldEngineerID] [int] IDENTITY(1,1) NOT NULL,
	[Name] [nvarchar](150) NOT NULL,
	[Email] [nvarchar](200) NULL,
	[Phone] [nvarchar](50) NULL,
	[Company] [nvarchar](150) NULL,
	[Region] [nvarchar](50) NULL,
	[Notes] [nvarchar](500) NULL,
	[IsActive] [bit] NOT NULL,
	[CreatedAt] [datetime2](7) NOT NULL,
	[AgentId] [int] NULL,
	[AgentName] [varchar](max) NULL,
PRIMARY KEY CLUSTERED 
(
	[FieldEngineerID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[HoldReasons]    Script Date: 6/1/2026 9:04:16 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[HoldReasons](
	[HoldReasonID] [int] IDENTITY(1,1) NOT NULL,
	[Name] [nvarchar](150) NOT NULL,
	[Description] [nvarchar](500) NULL,
	[IsActive] [bit] NOT NULL,
	[CreatedAt] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[HoldReasonID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Orders]    Script Date: 6/1/2026 9:04:16 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Orders](
	[OrderID] [int] IDENTITY(1,1) NOT NULL,
	[OrderNumber] [nvarchar](50) NOT NULL,
	[AgentID] [int] NOT NULL,
	[ClientName] [nvarchar](200) NOT NULL,
	[Location] [nvarchar](300) NULL,
	[Region] [nvarchar](100) NULL,
	[OrderType] [nvarchar](100) NULL,
	[DueDate] [date] NOT NULL,
	[ScheduledDate] [date] NULL,
	[Status] [nvarchar](50) NOT NULL,
	[RiskTime] [nvarchar](100) NULL,
	[Notes] [nvarchar](max) NULL,
	[CreatedAt] [datetime2](7) NOT NULL,
	[UpdatedAt] [datetime2](7) NOT NULL,
	[TIV] [decimal](18, 2) NULL,
	[RelaunchedCount] [int] NOT NULL,
	[Objective] [int] NULL,
	[Priority] [int] NULL,
	[FERequired] [bit] NULL,
	[OnHoldDateTime] [datetime2](7) NULL,
	[HoldReason] [nvarchar](1000) NULL,
	[FEId] [int] NULL,
	[HoldReasonID] [int] NULL,
PRIMARY KEY CLUSTERED 
(
	[OrderID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[SubActivities]    Script Date: 6/1/2026 9:04:16 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[SubActivities](
	[SubActivityID] [int] IDENTITY(1,1) NOT NULL,
	[ActivityID] [int] NOT NULL,
	[Name] [nvarchar](100) NOT NULL,
	[Description] [nvarchar](500) NULL,
	[IsActive] [bit] NOT NULL,
	[DisplayOrder] [int] NOT NULL,
	[CreatedAt] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[SubActivityID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[TimeEntries]    Script Date: 6/1/2026 9:04:16 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[TimeEntries](
	[EntryID] [int] IDENTITY(1,1) NOT NULL,
	[OrderID] [int] NOT NULL,
	[AgentID] [int] NOT NULL,
	[ActivityID] [int] NOT NULL,
	[SubActivityID] [int] NULL,
	[WorkDescription] [nvarchar](max) NULL,
	[EntryDate] [date] NOT NULL,
	[StartTime] [datetime2](7) NOT NULL,
	[StopTime] [datetime2](7) NULL,
	[DurationMinutes] [int] NULL,
	[IsPaused] [bit] NOT NULL,
	[PauseReason] [nvarchar](500) NULL,
	[TotalPausedMins] [int] NOT NULL,
	[Notes] [nvarchar](max) NULL,
	[IsEdited] [bit] NOT NULL,
	[EditReason] [nvarchar](500) NULL,
	[CreatedAt] [datetime2](7) NOT NULL,
	[UpdatedAt] [datetime2](7) NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[EntryID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[TimerSessions]    Script Date: 6/1/2026 9:04:16 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[TimerSessions](
	[SessionID] [int] IDENTITY(1,1) NOT NULL,
	[AgentID] [int] NOT NULL,
	[OrderID] [int] NOT NULL,
	[ActivityID] [int] NOT NULL,
	[SubActivityID] [int] NULL,
	[StartedAt] [datetime2](7) NOT NULL,
	[PausedAt] [datetime2](7) NULL,
	[Status] [nvarchar](20) NOT NULL,
	[PauseReason] [nvarchar](500) NULL,
	[CreatedAt] [datetime2](7) NOT NULL,
	[AccumulatedPausedSeconds] [int] NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[SessionID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Users]    Script Date: 6/1/2026 9:04:16 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Users](
	[UserID] [int] IDENTITY(1,1) NOT NULL,
	[EmployeeID] [nvarchar](50) NOT NULL,
	[FullName] [nvarchar](100) NOT NULL,
	[Email] [nvarchar](200) NOT NULL,
	[PasswordHash] [nvarchar](500) NOT NULL,
	[Role] [nvarchar](20) NOT NULL,
	[Department] [nvarchar](100) NULL,
	[IsActive] [bit] NOT NULL,
	[CreatedAt] [datetime2](7) NOT NULL,
	[LastLoginAt] [datetime2](7) NULL,
PRIMARY KEY CLUSTERED 
(
	[UserID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
SET IDENTITY_INSERT [dbo].[Activities] ON 
GO
INSERT [dbo].[Activities] ([ActivityID], [Name], [Description], [IsActive], [DisplayOrder], [CreatedAt]) VALUES (1, N'Initial Scheduling', N'First-time scheduling of a new visit/order', 1, 1, CAST(N'2026-05-22T14:42:22.4433333' AS DateTime2))
GO
INSERT [dbo].[Activities] ([ActivityID], [Name], [Description], [IsActive], [DisplayOrder], [CreatedAt]) VALUES (2, N'Re-scheduling', N'Rescheduling an existing appointment', 1, 2, CAST(N'2026-05-22T14:42:22.4433333' AS DateTime2))
GO
INSERT [dbo].[Activities] ([ActivityID], [Name], [Description], [IsActive], [DisplayOrder], [CreatedAt]) VALUES (3, N'Outreach', N'Client or field-engineer communication', 1, 3, CAST(N'2026-05-22T14:42:22.4433333' AS DateTime2))
GO
INSERT [dbo].[Activities] ([ActivityID], [Name], [Description], [IsActive], [DisplayOrder], [CreatedAt]) VALUES (4, N'Internal Coordination', N'AE / GMFE / WAC coordination', 1, 4, CAST(N'2026-05-22T14:42:22.4433333' AS DateTime2))
GO
INSERT [dbo].[Activities] ([ActivityID], [Name], [Description], [IsActive], [DisplayOrder], [CreatedAt]) VALUES (5, N'Documentation / Updates', N'Updating FSM, Outlook invites, notes', 1, 5, CAST(N'2026-05-22T14:42:22.4433333' AS DateTime2))
GO
INSERT [dbo].[Activities] ([ActivityID], [Name], [Description], [IsActive], [DisplayOrder], [CreatedAt]) VALUES (6, N'Exceptions / Escalations', N'Handling escalations, exceptions, urgent matters', 1, 6, CAST(N'2026-05-22T14:42:22.4433333' AS DateTime2))
GO
INSERT [dbo].[Activities] ([ActivityID], [Name], [Description], [IsActive], [DisplayOrder], [CreatedAt]) VALUES (7, N'Planning & Review', N'Calendar review, priority assessment, checklists', 1, 7, CAST(N'2026-05-22T14:42:22.4433333' AS DateTime2))
GO
INSERT [dbo].[Activities] ([ActivityID], [Name], [Description], [IsActive], [DisplayOrder], [CreatedAt]) VALUES (8, N'Waiting / Dependency', N'Waiting on external party or dependency', 1, 8, CAST(N'2026-05-22T14:42:22.4433333' AS DateTime2))
GO
INSERT [dbo].[Activities] ([ActivityID], [Name], [Description], [IsActive], [DisplayOrder], [CreatedAt]) VALUES (1001, N'Hold', N'Time spent while order was on hold', 0, 9, CAST(N'2026-05-28T16:28:10.3333333' AS DateTime2))
GO
SET IDENTITY_INSERT [dbo].[Activities] OFF
GO
SET IDENTITY_INSERT [dbo].[AuditLogs] ON 
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'127.0.0.1', CAST(N'2026-05-22T15:00:51.9400000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (2, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-22T15:02:59.9400000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (3, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-22T15:08:21.7600000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (4, 6, N'Deepa Krishnan', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-22T15:09:18.3033333' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (5, 8, N'System Admin', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-22T15:13:00.6933333' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (6, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-22T15:33:15.8200000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (7, 6, N'Deepa Krishnan', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-22T16:12:30.1900000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (8, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-22T16:16:56.2166667' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (9, 6, N'Deepa Krishnan', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-22T16:17:45.2333333' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (10, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-24T14:50:11.5366667' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (11, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'127.0.0.1', CAST(N'2026-05-24T15:07:38.2000000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (12, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'127.0.0.1', CAST(N'2026-05-24T15:08:00.1500000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (13, 8, N'System Admin', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-24T16:26:54.7300000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (14, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-24T16:42:27.7400000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (15, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-24T17:42:58.4400000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (16, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-25T16:00:20.0466667' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (17, 6, N'Deepa Krishnan', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-25T16:01:27.5033333' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (18, 8, N'System Admin', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-25T16:13:53.2600000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1002, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-26T09:38:21.0800000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1003, 6, N'Deepa Krishnan', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-26T10:29:47.5066667' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1004, 8, N'System Admin', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-26T10:34:20.4000000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1005, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-27T06:35:44.9366667' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1006, 6, N'Deepa Krishnan', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-27T07:28:34.5100000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1007, 8, N'System Admin', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-27T07:34:46.9733333' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1008, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-27T07:41:17.5266667' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1009, 6, N'Deepa Krishnan', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-27T13:53:37.3866667' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1010, 8, N'System Admin', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-27T14:00:02.2733333' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1011, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-27T14:00:18.2133333' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1012, 6, N'Deepa Krishnan', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-27T14:53:37.6900000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1013, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-27T15:07:05.2666667' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1014, 8, N'System Admin', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-27T15:08:06.1866667' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1015, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-27T15:15:32.9266667' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1016, 8, N'System Admin', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-28T13:31:58.3433333' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1017, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-28T13:35:38.0200000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1018, 6, N'Deepa Krishnan', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-28T16:42:38.5300000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1019, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-28T16:44:03.5500000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1020, 6, N'Deepa Krishnan', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-28T16:44:19.8300000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1021, 8, N'System Admin', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-28T16:52:21.0100000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1022, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-28T16:56:23.0233333' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1023, 8, N'System Admin', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-28T17:03:03.4733333' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1024, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-29T05:28:49.1533333' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1025, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-29T05:32:32.8333333' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1026, 6, N'Deepa Krishnan', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-29T05:49:32.3566667' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1027, 8, N'System Admin', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-29T05:50:05.2900000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1028, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-29T05:52:49.8433333' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1029, 6, N'Deepa Krishnan', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-29T07:38:01.9400000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1030, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-29T07:45:57.6333333' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1031, 6, N'Deepa Krishnan', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-29T07:53:30.4100000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1032, 8, N'System Admin', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-29T09:47:13.9700000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1033, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-29T10:00:05.7100000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1034, 6, N'Deepa Krishnan', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-29T10:32:52.3633333' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1035, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-29T10:46:01.5700000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1036, 6, N'Deepa Krishnan', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-29T10:48:02.3800000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1037, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-29T10:48:37.9800000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1038, 6, N'Deepa Krishnan', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-29T10:48:48.6333333' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1039, 8, N'System Admin', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-29T11:23:34.2300000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1040, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-29T11:54:25.0200000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1041, 6, N'Deepa Krishnan', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-29T12:00:28.1000000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1042, 8, N'System Admin', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-29T12:09:53.5233333' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1043, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-29T12:10:31.2400000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1044, 8, N'System Admin', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-29T12:10:54.0966667' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1045, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-29T13:56:44.4700000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1046, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-29T17:11:40.3400000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1047, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-30T04:39:02.3366667' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1048, 6, N'Deepa Krishnan', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-30T05:10:55.4000000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1049, 8, N'System Admin', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-05-30T05:11:53.4733333' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1050, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-06-01T08:58:18.5800000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1051, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-06-01T09:44:50.7766667' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1052, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-06-01T10:16:04.7100000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1053, 6, N'Deepa Krishnan', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-06-01T10:23:48.0300000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1054, 8, N'System Admin', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-06-01T10:25:53.3366667' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1055, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-06-01T13:21:34.7200000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1056, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-06-01T13:27:29.5533333' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1057, 6, N'Deepa Krishnan', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-06-01T13:40:16.5433333' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1058, 8, N'System Admin', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-06-01T13:44:39.7333333' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1059, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-06-01T14:13:00.7900000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1060, 8, N'System Admin', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-06-01T14:19:37.0600000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1061, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-06-01T14:20:10.2300000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1062, 8, N'System Admin', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-06-01T14:48:41.9900000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1063, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-06-01T14:52:11.4700000' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1064, 8, N'System Admin', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-06-01T15:16:43.3866667' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1065, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-06-01T15:23:31.1866667' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1066, 8, N'System Admin', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-06-01T15:24:04.9133333' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1067, 1, N'Anjali Sharma', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-06-01T15:26:13.5233333' AS DateTime2))
GO
INSERT [dbo].[AuditLogs] ([LogID], [UserID], [UserName], [Action], [TableName], [RecordID], [OldValues], [NewValues], [IPAddress], [Timestamp]) VALUES (1068, 8, N'System Admin', N'LOGIN', N'Users', NULL, NULL, NULL, N'::1', CAST(N'2026-06-01T15:26:37.6500000' AS DateTime2))
GO
SET IDENTITY_INSERT [dbo].[AuditLogs] OFF
GO
SET IDENTITY_INSERT [dbo].[FieldEngineers] ON 
GO
INSERT [dbo].[FieldEngineers] ([FieldEngineerID], [Name], [Email], [Phone], [Company], [Region], [Notes], [IsActive], [CreatedAt], [AgentId], [AgentName]) VALUES (1, N'Jonathan Bamford', N'j.bamford@techfield.com', N'+44 7700 900123', N'TechField Solutions', N'EMEA', N'Senior FE, specialises in network infrastructure', 1, CAST(N'2026-05-29T09:50:15.7666667' AS DateTime2), 1, N'Anjali Sharma')
GO
INSERT [dbo].[FieldEngineers] ([FieldEngineerID], [Name], [Email], [Phone], [Company], [Region], [Notes], [IsActive], [CreatedAt], [AgentId], [AgentName]) VALUES (2, N'Mark Bamford', N'm.bamford@techfield.com', N'+44 7700 900124', N'TechField Solutions', N'EMEA', N'Certified in Cisco and Juniper deployments', 1, CAST(N'2026-05-29T09:50:15.7666667' AS DateTime2), 1, N'Anjali Sharma')
GO
INSERT [dbo].[FieldEngineers] ([FieldEngineerID], [Name], [Email], [Phone], [Company], [Region], [Notes], [IsActive], [CreatedAt], [AgentId], [AgentName]) VALUES (3, N'Nutt Jessie', N'j.nutt@apaceng.com', N'+65 9123 4567', N'APAC Engineering Ltd', N'APAC', N'Based in Singapore, covers SEA region', 1, CAST(N'2026-05-29T09:50:15.7666667' AS DateTime2), 1, N'Anjali Sharma')
GO
INSERT [dbo].[FieldEngineers] ([FieldEngineerID], [Name], [Email], [Phone], [Company], [Region], [Notes], [IsActive], [CreatedAt], [AgentId], [AgentName]) VALUES (4, N'Wharton, Hap', N'h.wharton@fieldops.com', N'+1 415 555 0198', N'FieldOps Inc', N'EMEA', N'Available Mon–Fri, requires 48h notice', 1, CAST(N'2026-05-29T09:50:15.7666667' AS DateTime2), 1, N'Anjali Sharma')
GO
INSERT [dbo].[FieldEngineers] ([FieldEngineerID], [Name], [Email], [Phone], [Company], [Region], [Notes], [IsActive], [CreatedAt], [AgentId], [AgentName]) VALUES (5, N'David Rigby', N'd.rigby@rigbytech.co.uk', N'+44 7911 223344', N'Rigby Technical', N'EMEA', N'Specialises in high-voltage survey equipment', 1, CAST(N'2026-05-29T09:50:15.7666667' AS DateTime2), 1, N'Anjali Sharma')
GO
INSERT [dbo].[FieldEngineers] ([FieldEngineerID], [Name], [Email], [Phone], [Company], [Region], [Notes], [IsActive], [CreatedAt], [AgentId], [AgentName]) VALUES (6, N'Jaura Imran', N'i.jaura@apaceng.com', N'+60 12 345 6789', N'APAC Engineering Ltd', N'APAC', N'Covers Malaysia and Indonesia', 1, CAST(N'2026-05-29T09:50:15.7666667' AS DateTime2), 1, N'Anjali Sharma')
GO
INSERT [dbo].[FieldEngineers] ([FieldEngineerID], [Name], [Email], [Phone], [Company], [Region], [Notes], [IsActive], [CreatedAt], [AgentId], [AgentName]) VALUES (7, N'Peters Andrew', N'a.peters@fieldops.com', N'+31 6 1234 5678', N'FieldOps Inc', N'EMEA', N'Dutch-based, fluent in English, Dutch, German', 1, CAST(N'2026-05-29T09:50:15.7666667' AS DateTime2), 1, N'Anjali Sharma')
GO
INSERT [dbo].[FieldEngineers] ([FieldEngineerID], [Name], [Email], [Phone], [Company], [Region], [Notes], [IsActive], [CreatedAt], [AgentId], [AgentName]) VALUES (8, N'Ofer, Karen', N'k.ofer@apaceng.com', N'+61 4 1234 5678', N'APAC Engineering Ltd', N'APAC', N'Australia-based, covers ANZ', 1, CAST(N'2026-05-29T09:50:15.7666667' AS DateTime2), 1, N'Anjali Sharma')
GO
SET IDENTITY_INSERT [dbo].[FieldEngineers] OFF
GO
SET IDENTITY_INSERT [dbo].[HoldReasons] ON 
GO
INSERT [dbo].[HoldReasons] ([HoldReasonID], [Name], [Description], [IsActive], [CreatedAt]) VALUES (1, N'No Contact Available', N'All follow-up attempts exhausted; no reachable contact for this order. AE has been requested to provide alternate contact details.', 1, CAST(N'2026-05-29T11:32:25.7466667' AS DateTime2))
GO
INSERT [dbo].[HoldReasons] ([HoldReasonID], [Name], [Description], [IsActive], [CreatedAt]) VALUES (2, N'Awaiting Alternate Contact', N'AE has been contacted to supply updated or alternate client contact information.', 1, CAST(N'2026-05-29T11:32:25.7466667' AS DateTime2))
GO
INSERT [dbo].[HoldReasons] ([HoldReasonID], [Name], [Description], [IsActive], [CreatedAt]) VALUES (3, N'Client Unresponsive', N'Client has not responded after three follow-up attempts. Order marked Tentative prior to hold.', 1, CAST(N'2026-05-29T11:32:25.7466667' AS DateTime2))
GO
INSERT [dbo].[HoldReasons] ([HoldReasonID], [Name], [Description], [IsActive], [CreatedAt]) VALUES (4, N'Client Requested Callback', N'Client acknowledged contact but requested a callback on a date yet to be confirmed.', 1, CAST(N'2026-05-29T11:32:25.7466667' AS DateTime2))
GO
INSERT [dbo].[HoldReasons] ([HoldReasonID], [Name], [Description], [IsActive], [CreatedAt]) VALUES (5, N'Contact Details Under Verification', N'Provided contact details could not be verified; awaiting confirmation before proceeding.', 1, CAST(N'2026-05-29T11:32:25.7466667' AS DateTime2))
GO
INSERT [dbo].[HoldReasons] ([HoldReasonID], [Name], [Description], [IsActive], [CreatedAt]) VALUES (6, N'Site Under Construction', N'Site visit cannot be conducted as the premises are currently under construction.', 1, CAST(N'2026-05-29T11:32:25.7466667' AS DateTime2))
GO
INSERT [dbo].[HoldReasons] ([HoldReasonID], [Name], [Description], [IsActive], [CreatedAt]) VALUES (7, N'Site Access Restricted', N'Access to the site has been denied or restricted by the client or a third party.', 1, CAST(N'2026-05-29T11:32:25.7466667' AS DateTime2))
GO
INSERT [dbo].[HoldReasons] ([HoldReasonID], [Name], [Description], [IsActive], [CreatedAt]) VALUES (8, N'Site Not Ready for Inspection', N'Site conditions do not meet the requirements for a visit or inspection at this time.', 1, CAST(N'2026-05-29T11:32:25.7466667' AS DateTime2))
GO
INSERT [dbo].[HoldReasons] ([HoldReasonID], [Name], [Description], [IsActive], [CreatedAt]) VALUES (9, N'Access Permit Pending', N'Required access permit or entry clearance has not yet been issued.', 1, CAST(N'2026-05-29T11:32:25.7466667' AS DateTime2))
GO
INSERT [dbo].[HoldReasons] ([HoldReasonID], [Name], [Description], [IsActive], [CreatedAt]) VALUES (10, N'Awaiting Documents from Client', N'Order cannot progress until outstanding documentation is received from the client.', 1, CAST(N'2026-05-29T11:32:25.7466667' AS DateTime2))
GO
INSERT [dbo].[HoldReasons] ([HoldReasonID], [Name], [Description], [IsActive], [CreatedAt]) VALUES (11, N'Client Requested Postponement', N'Client has explicitly asked to postpone the order with no confirmed new date.', 1, CAST(N'2026-05-29T11:32:25.7466667' AS DateTime2))
GO
INSERT [dbo].[HoldReasons] ([HoldReasonID], [Name], [Description], [IsActive], [CreatedAt]) VALUES (12, N'Awaiting Scheduled Date Confirmation', N'A visit has been discussed but the client has not yet confirmed the scheduled date.', 1, CAST(N'2026-05-29T11:32:25.7466667' AS DateTime2))
GO
INSERT [dbo].[HoldReasons] ([HoldReasonID], [Name], [Description], [IsActive], [CreatedAt]) VALUES (13, N'Client Rescheduling', N'Client is in the process of rescheduling; new date has not been provided.', 1, CAST(N'2026-05-29T11:32:25.7466667' AS DateTime2))
GO
INSERT [dbo].[HoldReasons] ([HoldReasonID], [Name], [Description], [IsActive], [CreatedAt]) VALUES (14, N'Resource Unavailable', N'Internal resource required to complete this order is currently unavailable.', 1, CAST(N'2026-05-29T11:32:25.7466667' AS DateTime2))
GO
INSERT [dbo].[HoldReasons] ([HoldReasonID], [Name], [Description], [IsActive], [CreatedAt]) VALUES (15, N'Field Engineer Unavailable', N'The assigned Field Engineer is unavailable for the required period.', 1, CAST(N'2026-05-29T11:32:25.7466667' AS DateTime2))
GO
INSERT [dbo].[HoldReasons] ([HoldReasonID], [Name], [Description], [IsActive], [CreatedAt]) VALUES (16, N'Pending Management Approval', N'Order progression requires management sign-off which has not yet been received.', 1, CAST(N'2026-05-29T11:32:25.7466667' AS DateTime2))
GO
INSERT [dbo].[HoldReasons] ([HoldReasonID], [Name], [Description], [IsActive], [CreatedAt]) VALUES (17, N'Duplicate Order Under Review', N'A potential duplicate has been identified; order is on hold pending review and resolution.', 1, CAST(N'2026-05-29T11:32:25.7466667' AS DateTime2))
GO
INSERT [dbo].[HoldReasons] ([HoldReasonID], [Name], [Description], [IsActive], [CreatedAt]) VALUES (18, N'Awaiting Third-Party Clearance', N'A required third-party sign-off, permit, or inspection has not yet been completed.', 1, CAST(N'2026-05-29T11:32:25.7466667' AS DateTime2))
GO
INSERT [dbo].[HoldReasons] ([HoldReasonID], [Name], [Description], [IsActive], [CreatedAt]) VALUES (19, N'Regulatory Approval Pending', N'Relevant regulatory or compliance approval is outstanding before the order can proceed.', 1, CAST(N'2026-05-29T11:32:25.7466667' AS DateTime2))
GO
INSERT [dbo].[HoldReasons] ([HoldReasonID], [Name], [Description], [IsActive], [CreatedAt]) VALUES (20, N'Insurance Documentation Outstanding', N'Required insurance certificates or policy documents have not been received from the client.', 1, CAST(N'2026-05-29T11:32:25.7466667' AS DateTime2))
GO
SET IDENTITY_INSERT [dbo].[HoldReasons] OFF
GO
SET IDENTITY_INSERT [dbo].[Orders] ON 
GO
INSERT [dbo].[Orders] ([OrderID], [OrderNumber], [AgentID], [ClientName], [Location], [Region], [OrderType], [DueDate], [ScheduledDate], [Status], [RiskTime], [Notes], [CreatedAt], [UpdatedAt], [TIV], [RelaunchedCount], [Objective], [Priority], [FERequired], [OnHoldDateTime], [HoldReason], [FEId], [HoldReasonID]) VALUES (1, N'ORD-2026-001', 1, N'Acme Corp', N'Mumbai, MH', N'APAC', N'Initial Visit', CAST(N'2026-03-15' AS Date), CAST(N'2026-03-10' AS Date), N'Active', NULL, N'First visit – new client', CAST(N'2026-05-22T14:42:22.4966667' AS DateTime2), CAST(N'2026-06-01T15:26:24.5866667' AS DateTime2), CAST(1090556.88 AS Decimal(18, 2)), 0, 2, 1, 1, CAST(N'2026-06-01T13:39:00.0000000' AS DateTime2), NULL, 6, 7)
GO
INSERT [dbo].[Orders] ([OrderID], [OrderNumber], [AgentID], [ClientName], [Location], [Region], [OrderType], [DueDate], [ScheduledDate], [Status], [RiskTime], [Notes], [CreatedAt], [UpdatedAt], [TIV], [RelaunchedCount], [Objective], [Priority], [FERequired], [OnHoldDateTime], [HoldReason], [FEId], [HoldReasonID]) VALUES (2, N'ORD-2026-002', 1, N'TechSol Ltd', N'Pune, MH', N'EMEA', N'Re-inspection', CAST(N'2026-03-20' AS Date), CAST(N'2026-03-18' AS Date), N'On Hold', NULL, NULL, CAST(N'2026-05-22T14:42:22.4966667' AS DateTime2), CAST(N'2026-05-29T11:54:56.3833333' AS DateTime2), CAST(9119996.98 AS Decimal(18, 2)), 0, 0, 2, 1, CAST(N'2026-05-29T11:54:00.0000000' AS DateTime2), NULL, 4, 2)
GO
INSERT [dbo].[Orders] ([OrderID], [OrderNumber], [AgentID], [ClientName], [Location], [Region], [OrderType], [DueDate], [ScheduledDate], [Status], [RiskTime], [Notes], [CreatedAt], [UpdatedAt], [TIV], [RelaunchedCount], [Objective], [Priority], [FERequired], [OnHoldDateTime], [HoldReason], [FEId], [HoldReasonID]) VALUES (3, N'ORD-2026-003', 2, N'GlobalMart', N'Delhi, DL', N'APAC', N'Annual Review', CAST(N'2026-03-22' AS Date), CAST(N'2026-03-21' AS Date), N'Completed', NULL, NULL, CAST(N'2026-05-22T14:42:22.4966667' AS DateTime2), CAST(N'2026-05-27T14:57:11.2900000' AS DateTime2), CAST(2117842.95 AS Decimal(18, 2)), 0, 3, 3, NULL, NULL, NULL, 4, NULL)
GO
INSERT [dbo].[Orders] ([OrderID], [OrderNumber], [AgentID], [ClientName], [Location], [Region], [OrderType], [DueDate], [ScheduledDate], [Status], [RiskTime], [Notes], [CreatedAt], [UpdatedAt], [TIV], [RelaunchedCount], [Objective], [Priority], [FERequired], [OnHoldDateTime], [HoldReason], [FEId], [HoldReasonID]) VALUES (4, N'ORD-2026-004', 2, N'SunRise Finance', N'Noida, UP', N'EMEA', N'Initial Visit', CAST(N'2026-03-25' AS Date), NULL, N'On Hold', NULL, N'FE unavailable', CAST(N'2026-05-22T14:42:22.4966667' AS DateTime2), CAST(N'2026-05-27T14:57:11.2900000' AS DateTime2), CAST(8232632.60 AS Decimal(18, 2)), 0, 1, 1, NULL, NULL, NULL, 4, NULL)
GO
INSERT [dbo].[Orders] ([OrderID], [OrderNumber], [AgentID], [ClientName], [Location], [Region], [OrderType], [DueDate], [ScheduledDate], [Status], [RiskTime], [Notes], [CreatedAt], [UpdatedAt], [TIV], [RelaunchedCount], [Objective], [Priority], [FERequired], [OnHoldDateTime], [HoldReason], [FEId], [HoldReasonID]) VALUES (5, N'ORD-2026-005', 3, N'BlueStar Hotels', N'Bengaluru, KA', N'APAC', N'Follow-up Visit', CAST(N'2026-03-28' AS Date), CAST(N'2026-03-27' AS Date), N'Completed', NULL, NULL, CAST(N'2026-05-22T14:42:22.4966667' AS DateTime2), CAST(N'2026-05-27T14:57:11.2900000' AS DateTime2), CAST(6038003.35 AS Decimal(18, 2)), 0, 3, 2, NULL, NULL, NULL, 4, NULL)
GO
INSERT [dbo].[Orders] ([OrderID], [OrderNumber], [AgentID], [ClientName], [Location], [Region], [OrderType], [DueDate], [ScheduledDate], [Status], [RiskTime], [Notes], [CreatedAt], [UpdatedAt], [TIV], [RelaunchedCount], [Objective], [Priority], [FERequired], [OnHoldDateTime], [HoldReason], [FEId], [HoldReasonID]) VALUES (6, N'ORD-2026-006', 3, N'InfoPark Pvt Ltd', N'Chennai, TN', N'EMEA', N'Initial Visit', CAST(N'2026-04-01' AS Date), CAST(N'2026-03-30' AS Date), N'Completed', NULL, NULL, CAST(N'2026-05-22T14:42:22.4966667' AS DateTime2), CAST(N'2026-05-27T14:57:11.2900000' AS DateTime2), CAST(1681304.22 AS Decimal(18, 2)), 0, 1, 1, NULL, NULL, NULL, 4, NULL)
GO
INSERT [dbo].[Orders] ([OrderID], [OrderNumber], [AgentID], [ClientName], [Location], [Region], [OrderType], [DueDate], [ScheduledDate], [Status], [RiskTime], [Notes], [CreatedAt], [UpdatedAt], [TIV], [RelaunchedCount], [Objective], [Priority], [FERequired], [OnHoldDateTime], [HoldReason], [FEId], [HoldReasonID]) VALUES (7, N'ORD-2026-007', 4, N'RealEstate Corp', N'Hyderabad, TS', N'EMEA', N'Re-inspection', CAST(N'2026-04-03' AS Date), NULL, N'Active', NULL, NULL, CAST(N'2026-05-22T14:42:22.4966667' AS DateTime2), CAST(N'2026-05-27T14:57:11.2900000' AS DateTime2), CAST(21332865.77 AS Decimal(18, 2)), 0, 1, 2, NULL, NULL, NULL, 4, NULL)
GO
INSERT [dbo].[Orders] ([OrderID], [OrderNumber], [AgentID], [ClientName], [Location], [Region], [OrderType], [DueDate], [ScheduledDate], [Status], [RiskTime], [Notes], [CreatedAt], [UpdatedAt], [TIV], [RelaunchedCount], [Objective], [Priority], [FERequired], [OnHoldDateTime], [HoldReason], [FEId], [HoldReasonID]) VALUES (8, N'ORD-2026-008', 4, N'Nexgen Systems', N'Kolkata, WB', N'APAC', N'Annual Review', CAST(N'2026-04-05' AS Date), CAST(N'2026-04-04' AS Date), N'In Progress', NULL, NULL, CAST(N'2026-05-22T14:42:22.4966667' AS DateTime2), CAST(N'2026-05-27T14:57:11.2900000' AS DateTime2), CAST(6490168.07 AS Decimal(18, 2)), 0, 2, 3, NULL, NULL, NULL, 4, NULL)
GO
INSERT [dbo].[Orders] ([OrderID], [OrderNumber], [AgentID], [ClientName], [Location], [Region], [OrderType], [DueDate], [ScheduledDate], [Status], [RiskTime], [Notes], [CreatedAt], [UpdatedAt], [TIV], [RelaunchedCount], [Objective], [Priority], [FERequired], [OnHoldDateTime], [HoldReason], [FEId], [HoldReasonID]) VALUES (9, N'ORD-2026-009', 5, N'Prime Logistics', N'Ahmedabad, GJ', N'APAC', N'Initial Visit', CAST(N'2026-04-07' AS Date), NULL, N'Active', NULL, N'Multiple FEs needed', CAST(N'2026-05-22T14:42:22.4966667' AS DateTime2), CAST(N'2026-05-27T14:57:11.2900000' AS DateTime2), CAST(17606324.64 AS Decimal(18, 2)), 0, 1, 1, NULL, NULL, NULL, 4, NULL)
GO
INSERT [dbo].[Orders] ([OrderID], [OrderNumber], [AgentID], [ClientName], [Location], [Region], [OrderType], [DueDate], [ScheduledDate], [Status], [RiskTime], [Notes], [CreatedAt], [UpdatedAt], [TIV], [RelaunchedCount], [Objective], [Priority], [FERequired], [OnHoldDateTime], [HoldReason], [FEId], [HoldReasonID]) VALUES (10, N'ORD-2026-010', 5, N'Capital Ventures', N'Jaipur, RJ', N'EMEA', N'Follow-up Visit', CAST(N'2026-04-10' AS Date), CAST(N'2026-04-09' AS Date), N'Completed', NULL, NULL, CAST(N'2026-05-22T14:42:22.4966667' AS DateTime2), CAST(N'2026-05-27T14:57:11.2900000' AS DateTime2), CAST(11845069.17 AS Decimal(18, 2)), 0, 4, 2, NULL, NULL, NULL, 4, NULL)
GO
INSERT [dbo].[Orders] ([OrderID], [OrderNumber], [AgentID], [ClientName], [Location], [Region], [OrderType], [DueDate], [ScheduledDate], [Status], [RiskTime], [Notes], [CreatedAt], [UpdatedAt], [TIV], [RelaunchedCount], [Objective], [Priority], [FERequired], [OnHoldDateTime], [HoldReason], [FEId], [HoldReasonID]) VALUES (11, N'ORD-2026-011', 1, N'Zenith Healthcare', N'Mumbai, MH', N'APAC', N'Initial Visit', CAST(N'2026-04-12' AS Date), NULL, N'In Progress', NULL, NULL, CAST(N'2026-05-22T14:42:22.4966667' AS DateTime2), CAST(N'2026-06-01T14:22:06.7833333' AS DateTime2), CAST(3168481.86 AS Decimal(18, 2)), 0, 4, 1, 1, NULL, NULL, 4, NULL)
GO
INSERT [dbo].[Orders] ([OrderID], [OrderNumber], [AgentID], [ClientName], [Location], [Region], [OrderType], [DueDate], [ScheduledDate], [Status], [RiskTime], [Notes], [CreatedAt], [UpdatedAt], [TIV], [RelaunchedCount], [Objective], [Priority], [FERequired], [OnHoldDateTime], [HoldReason], [FEId], [HoldReasonID]) VALUES (12, N'ORD-2026-012', 2, N'Omega Retail', N'Delhi, DL', N'EMEA', N'Re-inspection', CAST(N'2026-04-14' AS Date), CAST(N'2026-04-13' AS Date), N'Completed', NULL, NULL, CAST(N'2026-05-22T14:42:22.4966667' AS DateTime2), CAST(N'2026-05-27T14:57:11.2900000' AS DateTime2), CAST(10376669.83 AS Decimal(18, 2)), 0, 2, 2, NULL, NULL, NULL, 4, NULL)
GO
INSERT [dbo].[Orders] ([OrderID], [OrderNumber], [AgentID], [ClientName], [Location], [Region], [OrderType], [DueDate], [ScheduledDate], [Status], [RiskTime], [Notes], [CreatedAt], [UpdatedAt], [TIV], [RelaunchedCount], [Objective], [Priority], [FERequired], [OnHoldDateTime], [HoldReason], [FEId], [HoldReasonID]) VALUES (13, N'ORD-2026-013', 3, N'Sunrise Pharma', N'Bengaluru, KA', N'APAC', N'Annual Review', CAST(N'2026-04-16' AS Date), NULL, N'Active', NULL, NULL, CAST(N'2026-05-22T14:42:22.4966667' AS DateTime2), CAST(N'2026-05-27T14:57:11.2900000' AS DateTime2), CAST(1645462.30 AS Decimal(18, 2)), 0, 1, 3, NULL, NULL, NULL, 4, NULL)
GO
INSERT [dbo].[Orders] ([OrderID], [OrderNumber], [AgentID], [ClientName], [Location], [Region], [OrderType], [DueDate], [ScheduledDate], [Status], [RiskTime], [Notes], [CreatedAt], [UpdatedAt], [TIV], [RelaunchedCount], [Objective], [Priority], [FERequired], [OnHoldDateTime], [HoldReason], [FEId], [HoldReasonID]) VALUES (14, N'ORD-2026-014', 4, N'Delta Constructions', N'Hyderabad, TS', N'EMEA', N'Initial Visit', CAST(N'2026-04-18' AS Date), NULL, N'Active', NULL, N'Escalated', CAST(N'2026-05-22T14:42:22.4966667' AS DateTime2), CAST(N'2026-05-27T14:57:11.2900000' AS DateTime2), CAST(21004997.64 AS Decimal(18, 2)), 0, 0, 1, NULL, NULL, NULL, 4, NULL)
GO
INSERT [dbo].[Orders] ([OrderID], [OrderNumber], [AgentID], [ClientName], [Location], [Region], [OrderType], [DueDate], [ScheduledDate], [Status], [RiskTime], [Notes], [CreatedAt], [UpdatedAt], [TIV], [RelaunchedCount], [Objective], [Priority], [FERequired], [OnHoldDateTime], [HoldReason], [FEId], [HoldReasonID]) VALUES (15, N'ORD-2026-015', 5, N'NovaTech Solutions', N'Surat, GJ', N'APAC', N'Follow-up Visit', CAST(N'2026-04-20' AS Date), NULL, N'Active', NULL, NULL, CAST(N'2026-05-22T14:42:22.4966667' AS DateTime2), CAST(N'2026-05-27T14:57:11.2900000' AS DateTime2), CAST(16714357.86 AS Decimal(18, 2)), 0, 1, 2, NULL, NULL, NULL, 4, NULL)
GO
INSERT [dbo].[Orders] ([OrderID], [OrderNumber], [AgentID], [ClientName], [Location], [Region], [OrderType], [DueDate], [ScheduledDate], [Status], [RiskTime], [Notes], [CreatedAt], [UpdatedAt], [TIV], [RelaunchedCount], [Objective], [Priority], [FERequired], [OnHoldDateTime], [HoldReason], [FEId], [HoldReasonID]) VALUES (16, N'ORD-2026-016', 1, N'Bright Edu Trust', N'Nagpur, MH', N'APAC', N'Initial Visit', CAST(N'2026-04-22' AS Date), NULL, N'Active', NULL, NULL, CAST(N'2026-05-22T14:42:22.4966667' AS DateTime2), CAST(N'2026-05-29T07:46:31.0500000' AS DateTime2), CAST(2786015.04 AS Decimal(18, 2)), 0, 3, 3, 0, CAST(N'2026-05-28T11:06:00.0000000' AS DateTime2), N'Wating', 4, NULL)
GO
INSERT [dbo].[Orders] ([OrderID], [OrderNumber], [AgentID], [ClientName], [Location], [Region], [OrderType], [DueDate], [ScheduledDate], [Status], [RiskTime], [Notes], [CreatedAt], [UpdatedAt], [TIV], [RelaunchedCount], [Objective], [Priority], [FERequired], [OnHoldDateTime], [HoldReason], [FEId], [HoldReasonID]) VALUES (17, N'ORD-2026-017', 2, N'Pearl Insurance', N'Chandigarh, CH', N'EMEA', N'Re-inspection', CAST(N'2026-04-24' AS Date), NULL, N'Active', NULL, NULL, CAST(N'2026-05-22T14:42:22.4966667' AS DateTime2), CAST(N'2026-05-27T14:57:11.2900000' AS DateTime2), CAST(21940047.95 AS Decimal(18, 2)), 0, 3, 2, NULL, NULL, NULL, 4, NULL)
GO
INSERT [dbo].[Orders] ([OrderID], [OrderNumber], [AgentID], [ClientName], [Location], [Region], [OrderType], [DueDate], [ScheduledDate], [Status], [RiskTime], [Notes], [CreatedAt], [UpdatedAt], [TIV], [RelaunchedCount], [Objective], [Priority], [FERequired], [OnHoldDateTime], [HoldReason], [FEId], [HoldReasonID]) VALUES (18, N'ORD-2026-018', 3, N'Verde Exports', N'Kochi, KL', N'EMEA', N'Annual Review', CAST(N'2026-04-26' AS Date), NULL, N'Active', NULL, NULL, CAST(N'2026-05-22T14:42:22.4966667' AS DateTime2), CAST(N'2026-05-27T14:57:11.2900000' AS DateTime2), CAST(4721630.77 AS Decimal(18, 2)), 0, 1, 1, NULL, NULL, NULL, 4, NULL)
GO
INSERT [dbo].[Orders] ([OrderID], [OrderNumber], [AgentID], [ClientName], [Location], [Region], [OrderType], [DueDate], [ScheduledDate], [Status], [RiskTime], [Notes], [CreatedAt], [UpdatedAt], [TIV], [RelaunchedCount], [Objective], [Priority], [FERequired], [OnHoldDateTime], [HoldReason], [FEId], [HoldReasonID]) VALUES (19, N'ORD-2026-019', 4, N'Sterling Infra', N'Bhopal, MP', N'EMEA', N'Initial Visit', CAST(N'2026-04-28' AS Date), NULL, N'Active', NULL, NULL, CAST(N'2026-05-22T14:42:22.4966667' AS DateTime2), CAST(N'2026-05-27T14:57:11.2900000' AS DateTime2), CAST(6407674.83 AS Decimal(18, 2)), 0, 3, 2, NULL, NULL, NULL, 4, NULL)
GO
INSERT [dbo].[Orders] ([OrderID], [OrderNumber], [AgentID], [ClientName], [Location], [Region], [OrderType], [DueDate], [ScheduledDate], [Status], [RiskTime], [Notes], [CreatedAt], [UpdatedAt], [TIV], [RelaunchedCount], [Objective], [Priority], [FERequired], [OnHoldDateTime], [HoldReason], [FEId], [HoldReasonID]) VALUES (20, N'ORD-2026-020', 5, N'Alpine Resorts', N'Shimla, HP', N'APAC', N'Follow-up Visit', CAST(N'2026-04-30' AS Date), NULL, N'Active', NULL, NULL, CAST(N'2026-05-22T14:42:22.4966667' AS DateTime2), CAST(N'2026-05-27T14:57:11.2900000' AS DateTime2), CAST(5079395.16 AS Decimal(18, 2)), 0, 2, 3, NULL, NULL, NULL, 4, NULL)
GO
INSERT [dbo].[Orders] ([OrderID], [OrderNumber], [AgentID], [ClientName], [Location], [Region], [OrderType], [DueDate], [ScheduledDate], [Status], [RiskTime], [Notes], [CreatedAt], [UpdatedAt], [TIV], [RelaunchedCount], [Objective], [Priority], [FERequired], [OnHoldDateTime], [HoldReason], [FEId], [HoldReasonID]) VALUES (21, N'ORD-2026-021', 1, N'Crest Chemicals', N'Vadodara, GJ', N'APAC', N'Initial Visit', CAST(N'2026-05-02' AS Date), NULL, N'Active', NULL, NULL, CAST(N'2026-05-22T14:42:22.4966667' AS DateTime2), CAST(N'2026-05-27T14:57:11.2900000' AS DateTime2), CAST(1353685.03 AS Decimal(18, 2)), 0, 1, 1, NULL, NULL, NULL, 4, NULL)
GO
INSERT [dbo].[Orders] ([OrderID], [OrderNumber], [AgentID], [ClientName], [Location], [Region], [OrderType], [DueDate], [ScheduledDate], [Status], [RiskTime], [Notes], [CreatedAt], [UpdatedAt], [TIV], [RelaunchedCount], [Objective], [Priority], [FERequired], [OnHoldDateTime], [HoldReason], [FEId], [HoldReasonID]) VALUES (22, N'ORD-2026-022', 2, N'Metro Builders', N'Lucknow, UP', N'APAC', N'Re-inspection', CAST(N'2026-05-04' AS Date), NULL, N'Active', NULL, NULL, CAST(N'2026-05-22T14:42:22.4966667' AS DateTime2), CAST(N'2026-05-27T14:57:11.2900000' AS DateTime2), CAST(2792442.93 AS Decimal(18, 2)), 0, 0, 2, NULL, NULL, NULL, 4, NULL)
GO
INSERT [dbo].[Orders] ([OrderID], [OrderNumber], [AgentID], [ClientName], [Location], [Region], [OrderType], [DueDate], [ScheduledDate], [Status], [RiskTime], [Notes], [CreatedAt], [UpdatedAt], [TIV], [RelaunchedCount], [Objective], [Priority], [FERequired], [OnHoldDateTime], [HoldReason], [FEId], [HoldReasonID]) VALUES (23, N'ORD-2026-023', 3, N'Blue Horizon Pvt', N'Thiruvananthapuram', N'EMEA', N'Annual Review', CAST(N'2026-05-06' AS Date), NULL, N'Active', NULL, NULL, CAST(N'2026-05-22T14:42:22.4966667' AS DateTime2), CAST(N'2026-05-27T14:57:11.2900000' AS DateTime2), CAST(13627171.52 AS Decimal(18, 2)), 0, 2, 3, NULL, NULL, NULL, 4, NULL)
GO
INSERT [dbo].[Orders] ([OrderID], [OrderNumber], [AgentID], [ClientName], [Location], [Region], [OrderType], [DueDate], [ScheduledDate], [Status], [RiskTime], [Notes], [CreatedAt], [UpdatedAt], [TIV], [RelaunchedCount], [Objective], [Priority], [FERequired], [OnHoldDateTime], [HoldReason], [FEId], [HoldReasonID]) VALUES (24, N'ORD-2026-024', 4, N'Triumph Autos', N'Indore, MP', N'APAC', N'Initial Visit', CAST(N'2026-05-08' AS Date), NULL, N'Active', NULL, NULL, CAST(N'2026-05-22T14:42:22.4966667' AS DateTime2), CAST(N'2026-05-27T14:57:11.2900000' AS DateTime2), CAST(14240262.28 AS Decimal(18, 2)), 0, 2, 1, NULL, NULL, NULL, 4, NULL)
GO
INSERT [dbo].[Orders] ([OrderID], [OrderNumber], [AgentID], [ClientName], [Location], [Region], [OrderType], [DueDate], [ScheduledDate], [Status], [RiskTime], [Notes], [CreatedAt], [UpdatedAt], [TIV], [RelaunchedCount], [Objective], [Priority], [FERequired], [OnHoldDateTime], [HoldReason], [FEId], [HoldReasonID]) VALUES (25, N'ORD-2026-025', 5, N'Cascade Hotels', N'Udaipur, RJ', N'EMEA', N'Follow-up Visit', CAST(N'2026-05-10' AS Date), NULL, N'Active', NULL, NULL, CAST(N'2026-05-22T14:42:22.4966667' AS DateTime2), CAST(N'2026-05-27T14:57:11.2900000' AS DateTime2), CAST(9700480.84 AS Decimal(18, 2)), 0, 3, 2, NULL, NULL, NULL, 4, NULL)
GO
SET IDENTITY_INSERT [dbo].[Orders] OFF
GO
SET IDENTITY_INSERT [dbo].[SubActivities] ON 
GO
INSERT [dbo].[SubActivities] ([SubActivityID], [ActivityID], [Name], [Description], [IsActive], [DisplayOrder], [CreatedAt]) VALUES (1, 1, N'Calendar Analysis', NULL, 1, 1, CAST(N'2026-05-22T14:42:22.4666667' AS DateTime2))
GO
INSERT [dbo].[SubActivities] ([SubActivityID], [ActivityID], [Name], [Description], [IsActive], [DisplayOrder], [CreatedAt]) VALUES (2, 1, N'Priority Assessment', NULL, 1, 2, CAST(N'2026-05-22T14:42:22.4666667' AS DateTime2))
GO
INSERT [dbo].[SubActivities] ([SubActivityID], [ActivityID], [Name], [Description], [IsActive], [DisplayOrder], [CreatedAt]) VALUES (3, 1, N'FE Assignment', NULL, 1, 3, CAST(N'2026-05-22T14:42:22.4666667' AS DateTime2))
GO
INSERT [dbo].[SubActivities] ([SubActivityID], [ActivityID], [Name], [Description], [IsActive], [DisplayOrder], [CreatedAt]) VALUES (4, 1, N'Client Confirmation', NULL, 1, 4, CAST(N'2026-05-22T14:42:22.4666667' AS DateTime2))
GO
INSERT [dbo].[SubActivities] ([SubActivityID], [ActivityID], [Name], [Description], [IsActive], [DisplayOrder], [CreatedAt]) VALUES (5, 2, N'Client-Requested Reschedule', NULL, 1, 1, CAST(N'2026-05-22T14:42:22.4666667' AS DateTime2))
GO
INSERT [dbo].[SubActivities] ([SubActivityID], [ActivityID], [Name], [Description], [IsActive], [DisplayOrder], [CreatedAt]) VALUES (6, 2, N'FE-Requested Reschedule', NULL, 1, 2, CAST(N'2026-05-22T14:42:22.4666667' AS DateTime2))
GO
INSERT [dbo].[SubActivities] ([SubActivityID], [ActivityID], [Name], [Description], [IsActive], [DisplayOrder], [CreatedAt]) VALUES (7, 2, N'Last-Minute Change', NULL, 1, 3, CAST(N'2026-05-22T14:42:22.4666667' AS DateTime2))
GO
INSERT [dbo].[SubActivities] ([SubActivityID], [ActivityID], [Name], [Description], [IsActive], [DisplayOrder], [CreatedAt]) VALUES (8, 2, N'Transfer Verification', NULL, 1, 4, CAST(N'2026-05-22T14:42:22.4666667' AS DateTime2))
GO
INSERT [dbo].[SubActivities] ([SubActivityID], [ActivityID], [Name], [Description], [IsActive], [DisplayOrder], [CreatedAt]) VALUES (9, 3, N'Email', NULL, 1, 1, CAST(N'2026-05-22T14:42:22.4666667' AS DateTime2))
GO
INSERT [dbo].[SubActivities] ([SubActivityID], [ActivityID], [Name], [Description], [IsActive], [DisplayOrder], [CreatedAt]) VALUES (10, 3, N'Phone Call', NULL, 1, 2, CAST(N'2026-05-22T14:42:22.4666667' AS DateTime2))
GO
INSERT [dbo].[SubActivities] ([SubActivityID], [ActivityID], [Name], [Description], [IsActive], [DisplayOrder], [CreatedAt]) VALUES (11, 3, N'FSM Follow-up', NULL, 1, 3, CAST(N'2026-05-22T14:42:22.4666667' AS DateTime2))
GO
INSERT [dbo].[SubActivities] ([SubActivityID], [ActivityID], [Name], [Description], [IsActive], [DisplayOrder], [CreatedAt]) VALUES (12, 3, N'Broker Contact', NULL, 1, 4, CAST(N'2026-05-22T14:42:22.4666667' AS DateTime2))
GO
INSERT [dbo].[SubActivities] ([SubActivityID], [ActivityID], [Name], [Description], [IsActive], [DisplayOrder], [CreatedAt]) VALUES (13, 4, N'AE Correspondence', NULL, 1, 1, CAST(N'2026-05-22T14:42:22.4666667' AS DateTime2))
GO
INSERT [dbo].[SubActivities] ([SubActivityID], [ActivityID], [Name], [Description], [IsActive], [DisplayOrder], [CreatedAt]) VALUES (14, 4, N'GMFE Correspondence', NULL, 1, 2, CAST(N'2026-05-22T14:42:22.4666667' AS DateTime2))
GO
INSERT [dbo].[SubActivities] ([SubActivityID], [ActivityID], [Name], [Description], [IsActive], [DisplayOrder], [CreatedAt]) VALUES (15, 4, N'WAC Correspondence', NULL, 1, 3, CAST(N'2026-05-22T14:42:22.4666667' AS DateTime2))
GO
INSERT [dbo].[SubActivities] ([SubActivityID], [ActivityID], [Name], [Description], [IsActive], [DisplayOrder], [CreatedAt]) VALUES (16, 4, N'Team Meeting', NULL, 1, 4, CAST(N'2026-05-22T14:42:22.4666667' AS DateTime2))
GO
INSERT [dbo].[SubActivities] ([SubActivityID], [ActivityID], [Name], [Description], [IsActive], [DisplayOrder], [CreatedAt]) VALUES (17, 5, N'Outlook Invite Update', NULL, 1, 1, CAST(N'2026-05-22T14:42:22.4666667' AS DateTime2))
GO
INSERT [dbo].[SubActivities] ([SubActivityID], [ActivityID], [Name], [Description], [IsActive], [DisplayOrder], [CreatedAt]) VALUES (18, 5, N'FSM Update', NULL, 1, 2, CAST(N'2026-05-22T14:42:22.4666667' AS DateTime2))
GO
INSERT [dbo].[SubActivities] ([SubActivityID], [ActivityID], [Name], [Description], [IsActive], [DisplayOrder], [CreatedAt]) VALUES (19, 5, N'Notes / Remarks', NULL, 1, 3, CAST(N'2026-05-22T14:42:22.4666667' AS DateTime2))
GO
INSERT [dbo].[SubActivities] ([SubActivityID], [ActivityID], [Name], [Description], [IsActive], [DisplayOrder], [CreatedAt]) VALUES (20, 5, N'Status Update', NULL, 1, 4, CAST(N'2026-05-22T14:42:22.4666667' AS DateTime2))
GO
INSERT [dbo].[SubActivities] ([SubActivityID], [ActivityID], [Name], [Description], [IsActive], [DisplayOrder], [CreatedAt]) VALUES (21, 6, N'Urgent Escalation', NULL, 1, 1, CAST(N'2026-05-22T14:42:22.4666667' AS DateTime2))
GO
INSERT [dbo].[SubActivities] ([SubActivityID], [ActivityID], [Name], [Description], [IsActive], [DisplayOrder], [CreatedAt]) VALUES (22, 6, N'Risk Mitigation', NULL, 1, 2, CAST(N'2026-05-22T14:42:22.4666667' AS DateTime2))
GO
INSERT [dbo].[SubActivities] ([SubActivityID], [ActivityID], [Name], [Description], [IsActive], [DisplayOrder], [CreatedAt]) VALUES (23, 6, N'Compliance Exception', NULL, 1, 3, CAST(N'2026-05-22T14:42:22.4666667' AS DateTime2))
GO
INSERT [dbo].[SubActivities] ([SubActivityID], [ActivityID], [Name], [Description], [IsActive], [DisplayOrder], [CreatedAt]) VALUES (24, 7, N'Daily Checklist Review', NULL, 1, 1, CAST(N'2026-05-22T14:42:22.4666667' AS DateTime2))
GO
INSERT [dbo].[SubActivities] ([SubActivityID], [ActivityID], [Name], [Description], [IsActive], [DisplayOrder], [CreatedAt]) VALUES (25, 7, N'Workload Review', NULL, 1, 2, CAST(N'2026-05-22T14:42:22.4666667' AS DateTime2))
GO
INSERT [dbo].[SubActivities] ([SubActivityID], [ActivityID], [Name], [Description], [IsActive], [DisplayOrder], [CreatedAt]) VALUES (26, 7, N'Schedule Optimization', NULL, 1, 3, CAST(N'2026-05-22T14:42:22.4666667' AS DateTime2))
GO
INSERT [dbo].[SubActivities] ([SubActivityID], [ActivityID], [Name], [Description], [IsActive], [DisplayOrder], [CreatedAt]) VALUES (27, 8, N'Waiting for Client', NULL, 1, 1, CAST(N'2026-05-22T14:42:22.4666667' AS DateTime2))
GO
INSERT [dbo].[SubActivities] ([SubActivityID], [ActivityID], [Name], [Description], [IsActive], [DisplayOrder], [CreatedAt]) VALUES (28, 8, N'Waiting for FE', NULL, 1, 2, CAST(N'2026-05-22T14:42:22.4666667' AS DateTime2))
GO
INSERT [dbo].[SubActivities] ([SubActivityID], [ActivityID], [Name], [Description], [IsActive], [DisplayOrder], [CreatedAt]) VALUES (29, 8, N'Waiting for Approval', NULL, 1, 3, CAST(N'2026-05-22T14:42:22.4666667' AS DateTime2))
GO
SET IDENTITY_INSERT [dbo].[SubActivities] OFF
GO
SET IDENTITY_INSERT [dbo].[TimeEntries] ON 
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (1, 1, 1, 1, 1, N'Reviewed calendar for available slots', CAST(N'2026-03-05' AS Date), CAST(N'2026-03-05T09:00:00.0000000' AS DateTime2), CAST(N'2026-03-05T09:25:00.0000000' AS DateTime2), 25, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2), CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (2, 1, 1, 3, 9, N'Sent initial email to client', CAST(N'2026-03-05' AS Date), CAST(N'2026-03-05T09:30:00.0000000' AS DateTime2), CAST(N'2026-03-05T09:50:00.0000000' AS DateTime2), 20, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2), CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (3, 1, 1, 4, 13, N'AE briefing call', CAST(N'2026-03-06' AS Date), CAST(N'2026-03-06T10:00:00.0000000' AS DateTime2), CAST(N'2026-03-06T10:35:00.0000000' AS DateTime2), 35, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2), CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (4, 1, 1, 5, 17, N'Updated Outlook invite with client details', CAST(N'2026-03-07' AS Date), CAST(N'2026-03-07T11:00:00.0000000' AS DateTime2), CAST(N'2026-03-07T11:15:00.0000000' AS DateTime2), 15, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2), CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (5, 1, 1, 3, 10, N'Confirmation call with client', CAST(N'2026-03-09' AS Date), CAST(N'2026-03-09T14:00:00.0000000' AS DateTime2), CAST(N'2026-03-09T14:20:00.0000000' AS DateTime2), 20, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2), CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (6, 2, 1, 7, 24, N'Daily checklist and order review', CAST(N'2026-03-10' AS Date), CAST(N'2026-03-10T09:00:00.0000000' AS DateTime2), CAST(N'2026-03-10T09:30:00.0000000' AS DateTime2), 30, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2), CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (7, 2, 1, 1, 2, N'Priority assessment for re-inspection', CAST(N'2026-03-10' AS Date), CAST(N'2026-03-10T10:00:00.0000000' AS DateTime2), CAST(N'2026-03-10T10:20:00.0000000' AS DateTime2), 20, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2), CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (8, 2, 1, 3, 9, N'Email to client about re-inspection date', CAST(N'2026-03-11' AS Date), CAST(N'2026-03-11T11:00:00.0000000' AS DateTime2), CAST(N'2026-03-11T11:15:00.0000000' AS DateTime2), 15, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2), CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (9, 2, 1, 5, 18, N'FSM updated with new appointment', CAST(N'2026-03-12' AS Date), CAST(N'2026-03-12T09:30:00.0000000' AS DateTime2), CAST(N'2026-03-12T09:45:00.0000000' AS DateTime2), 15, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2), CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (10, 3, 2, 7, 24, N'Checklist review for annual orders', CAST(N'2026-03-12' AS Date), CAST(N'2026-03-12T08:30:00.0000000' AS DateTime2), CAST(N'2026-03-12T09:00:00.0000000' AS DateTime2), 30, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2), CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (11, 3, 2, 1, 1, N'Calendar analysis – annual review slot', CAST(N'2026-03-12' AS Date), CAST(N'2026-03-12T09:05:00.0000000' AS DateTime2), CAST(N'2026-03-12T09:40:00.0000000' AS DateTime2), 35, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2), CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (12, 3, 2, 4, 14, N'GMFE coordination for field engineer', CAST(N'2026-03-13' AS Date), CAST(N'2026-03-13T10:00:00.0000000' AS DateTime2), CAST(N'2026-03-13T10:50:00.0000000' AS DateTime2), 50, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2), CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (13, 3, 2, 3, 11, N'FSM follow-up sent', CAST(N'2026-03-14' AS Date), CAST(N'2026-03-14T14:00:00.0000000' AS DateTime2), CAST(N'2026-03-14T14:10:00.0000000' AS DateTime2), 10, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2), CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (14, 5, 3, 1, 3, N'FE assignment for Bengaluru visit', CAST(N'2026-03-18' AS Date), CAST(N'2026-03-18T09:00:00.0000000' AS DateTime2), CAST(N'2026-03-18T09:45:00.0000000' AS DateTime2), 45, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2), CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (15, 5, 3, 3, 9, N'Follow-up email to BlueStar Hotels', CAST(N'2026-03-19' AS Date), CAST(N'2026-03-19T10:00:00.0000000' AS DateTime2), CAST(N'2026-03-19T10:20:00.0000000' AS DateTime2), 20, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2), CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (16, 5, 3, 5, 17, N'Outlook invite updated', CAST(N'2026-03-20' AS Date), CAST(N'2026-03-20T11:00:00.0000000' AS DateTime2), CAST(N'2026-03-20T11:10:00.0000000' AS DateTime2), 10, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2), CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (17, 5, 3, 4, 13, N'AE confirmation', CAST(N'2026-03-22' AS Date), CAST(N'2026-03-22T09:00:00.0000000' AS DateTime2), CAST(N'2026-03-22T09:25:00.0000000' AS DateTime2), 25, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2), CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (18, 6, 3, 6, 21, N'Escalation raised – urgent client deadline', CAST(N'2026-03-24' AS Date), CAST(N'2026-03-24T09:00:00.0000000' AS DateTime2), CAST(N'2026-03-24T09:40:00.0000000' AS DateTime2), 40, 0, NULL, 0, N'High priority', 0, NULL, CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2), CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (19, 6, 3, 2, 5, N'Client requested reschedule, new date set', CAST(N'2026-03-25' AS Date), CAST(N'2026-03-25T10:00:00.0000000' AS DateTime2), CAST(N'2026-03-25T10:30:00.0000000' AS DateTime2), 30, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2), CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (20, 6, 3, 5, 20, N'Status updated in FSM', CAST(N'2026-03-26' AS Date), CAST(N'2026-03-26T11:00:00.0000000' AS DateTime2), CAST(N'2026-03-26T11:20:00.0000000' AS DateTime2), 20, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2), CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (21, 8, 4, 7, 25, N'Workload review – annual orders this week', CAST(N'2026-03-28' AS Date), CAST(N'2026-03-28T08:30:00.0000000' AS DateTime2), CAST(N'2026-03-28T09:00:00.0000000' AS DateTime2), 30, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2), CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (22, 8, 4, 1, 1, N'Calendar slot identified for Kolkata', CAST(N'2026-03-28' AS Date), CAST(N'2026-03-28T09:05:00.0000000' AS DateTime2), CAST(N'2026-03-28T09:35:00.0000000' AS DateTime2), 30, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2), CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (23, 8, 4, 3, 10, N'Phone call with client rep', CAST(N'2026-03-29' AS Date), CAST(N'2026-03-29T10:00:00.0000000' AS DateTime2), CAST(N'2026-03-29T10:45:00.0000000' AS DateTime2), 45, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2), CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (24, 8, 4, 4, 14, N'GMFE briefed on FE requirements', CAST(N'2026-03-30' AS Date), CAST(N'2026-03-30T11:00:00.0000000' AS DateTime2), CAST(N'2026-03-30T11:30:00.0000000' AS DateTime2), 30, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2), CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (25, 10, 5, 1, 4, N'Client confirmation received', CAST(N'2026-04-01' AS Date), CAST(N'2026-04-01T09:00:00.0000000' AS DateTime2), CAST(N'2026-04-01T09:20:00.0000000' AS DateTime2), 20, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2), CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (26, 10, 5, 3, 9, N'Confirmation email sent', CAST(N'2026-04-01' AS Date), CAST(N'2026-04-01T09:25:00.0000000' AS DateTime2), CAST(N'2026-04-01T09:40:00.0000000' AS DateTime2), 15, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2), CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (27, 10, 5, 5, 18, N'FSM and invite updated', CAST(N'2026-04-02' AS Date), CAST(N'2026-04-02T10:00:00.0000000' AS DateTime2), CAST(N'2026-04-02T10:20:00.0000000' AS DateTime2), 20, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2), CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (28, 12, 2, 2, 7, N'Last-minute reschedule – FE unavailable', CAST(N'2026-04-05' AS Date), CAST(N'2026-04-05T14:00:00.0000000' AS DateTime2), CAST(N'2026-04-05T14:50:00.0000000' AS DateTime2), 50, 0, NULL, 0, N'FE conflict', 0, NULL, CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2), CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (29, 12, 2, 8, 28, N'Waiting for replacement FE confirmation', CAST(N'2026-04-06' AS Date), CAST(N'2026-04-06T09:00:00.0000000' AS DateTime2), CAST(N'2026-04-06T09:30:00.0000000' AS DateTime2), 30, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2), CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (30, 12, 2, 6, 22, N'Risk mitigation – new FE assigned', CAST(N'2026-04-06' AS Date), CAST(N'2026-04-06T10:00:00.0000000' AS DateTime2), CAST(N'2026-04-06T10:40:00.0000000' AS DateTime2), 40, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2), CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (31, 12, 2, 5, 20, N'FSM updated with replacement FE details', CAST(N'2026-04-07' AS Date), CAST(N'2026-04-07T09:00:00.0000000' AS DateTime2), CAST(N'2026-04-07T09:15:00.0000000' AS DateTime2), 15, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2), CAST(N'2026-05-22T14:42:22.5333333' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (35, 16, 1, 4, 14, NULL, CAST(N'2026-05-22' AS Date), CAST(N'2026-05-22T16:00:00.0000000' AS DateTime2), CAST(N'2026-05-22T18:05:00.0000000' AS DateTime2), 125, 0, NULL, 0, NULL, 1, N'd', CAST(N'2026-05-22T16:01:01.6333333' AS DateTime2), CAST(N'2026-05-24T16:19:36.0166667' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (36, 16, 1, 4, 14, NULL, CAST(N'2026-05-22' AS Date), CAST(N'2026-05-22T16:01:00.0000000' AS DateTime2), CAST(N'2026-05-22T16:04:00.0000000' AS DateTime2), 3, 0, NULL, 0, NULL, 1, N'er', CAST(N'2026-05-22T16:01:50.4500000' AS DateTime2), CAST(N'2026-05-24T16:18:10.9233333' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (39, 21, 1, 2, 7, NULL, CAST(N'2026-05-24' AS Date), CAST(N'2026-05-24T14:51:00.0000000' AS DateTime2), CAST(N'2026-05-24T14:54:00.0000000' AS DateTime2), 3, 0, NULL, 0, N'some notes', 1, N'zxcs', CAST(N'2026-05-24T14:51:53.4933333' AS DateTime2), CAST(N'2026-05-24T15:21:52.6900000' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (41, 16, 1, 7, NULL, NULL, CAST(N'2026-05-24' AS Date), CAST(N'2026-05-24T15:27:00.0000000' AS DateTime2), CAST(N'2026-05-24T15:41:00.0000000' AS DateTime2), 14, 0, NULL, 0, N'XZx', 1, N'dfd', CAST(N'2026-05-24T15:27:49.3800000' AS DateTime2), CAST(N'2026-05-24T16:17:53.8166667' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (42, 2, 1, 2, 7, N'gfxfg fdtryt tjfgy ', CAST(N'2026-05-24' AS Date), CAST(N'2026-05-24T15:28:00.0000000' AS DateTime2), CAST(N'2026-05-24T15:33:00.0000000' AS DateTime2), 5, 0, NULL, 0, NULL, 1, N'jbk', CAST(N'2026-05-24T15:28:31.9900000' AS DateTime2), CAST(N'2026-05-24T18:09:23.3333333' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (43, 2, 1, 2, 7, NULL, CAST(N'2026-05-24' AS Date), CAST(N'2026-05-24T15:28:00.0000000' AS DateTime2), CAST(N'2026-05-24T16:28:00.0000000' AS DateTime2), 60, 0, NULL, 0, NULL, 1, N'xc', CAST(N'2026-05-24T15:28:41.5433333' AS DateTime2), CAST(N'2026-05-24T16:19:10.8800000' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (44, 2, 1, 4, NULL, NULL, CAST(N'2026-05-24' AS Date), CAST(N'2026-05-24T15:28:00.0000000' AS DateTime2), CAST(N'2026-05-24T15:31:00.0000000' AS DateTime2), 3, 0, NULL, 0, NULL, 1, N'Zxvd', CAST(N'2026-05-24T15:28:48.5233333' AS DateTime2), CAST(N'2026-05-24T16:17:41.5933333' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (45, 16, 1, 2, 6, NULL, CAST(N'2026-05-15' AS Date), CAST(N'2026-05-15T22:18:00.0000000' AS DateTime2), CAST(N'2026-05-15T22:22:00.0000000' AS DateTime2), 4, 0, NULL, 0, NULL, 1, N'ZX', CAST(N'2026-05-24T15:48:44.4400000' AS DateTime2), CAST(N'2026-05-24T16:17:10.9966667' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (46, 21, 1, 3, 9, N'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry''s standard dummy text ', CAST(N'2026-05-24' AS Date), CAST(N'2026-05-24T16:20:00.0000000' AS DateTime2), CAST(N'2026-05-24T16:21:00.0000000' AS DateTime2), 1, 0, NULL, 0, NULL, 1, N'some Des', CAST(N'2026-05-24T16:21:17.6033333' AS DateTime2), CAST(N'2026-05-24T17:06:56.4400000' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (1001, 21, 1, 4, 15, NULL, CAST(N'2026-05-26' AS Date), CAST(N'2026-05-26T09:57:45.0233333' AS DateTime2), CAST(N'2026-05-26T09:59:34.8100000' AS DateTime2), 1, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-26T09:59:34.8266667' AS DateTime2), CAST(N'2026-05-26T09:59:34.8266667' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (1002, 21, 1, 2, 7, N'sada', CAST(N'2026-05-26' AS Date), CAST(N'2026-05-26T15:32:00.0000000' AS DateTime2), CAST(N'2026-05-26T15:35:00.0000000' AS DateTime2), 3, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-26T10:02:29.1833333' AS DateTime2), CAST(N'2026-05-26T10:02:29.1833333' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (1003, 21, 1, 2, NULL, NULL, CAST(N'2026-05-26' AS Date), CAST(N'2026-05-26T10:16:37.6300000' AS DateTime2), CAST(N'2026-05-26T10:18:09.8966667' AS DateTime2), 1, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-26T10:18:09.9066667' AS DateTime2), CAST(N'2026-05-26T10:18:09.9066667' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (1004, 21, 1, 2, NULL, NULL, CAST(N'2026-05-26' AS Date), CAST(N'2026-05-26T10:19:21.9500000' AS DateTime2), CAST(N'2026-05-26T10:26:14.2033333' AS DateTime2), 6, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-26T10:26:14.2033333' AS DateTime2), CAST(N'2026-05-26T10:26:14.2033333' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (1006, 21, 1, 3, 9, NULL, CAST(N'2026-05-27' AS Date), CAST(N'2026-05-27T06:38:00.0000000' AS DateTime2), CAST(N'2026-05-27T06:41:00.0000000' AS DateTime2), 3, 0, NULL, 0, NULL, 1, N'Update', CAST(N'2026-05-27T06:38:38.1133333' AS DateTime2), CAST(N'2026-05-29T07:07:37.1466667' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (1007, 21, 1, 1, NULL, NULL, CAST(N'2026-05-27' AS Date), CAST(N'2026-05-27T07:00:49.5900000' AS DateTime2), CAST(N'2026-05-27T07:08:36.9866667' AS DateTime2), 7, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-27T07:08:36.9933333' AS DateTime2), CAST(N'2026-05-27T07:08:36.9933333' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (1011, 11, 1, 5, NULL, NULL, CAST(N'2026-05-29' AS Date), CAST(N'2026-05-29T06:43:51.0366667' AS DateTime2), CAST(N'2026-05-29T06:45:16.8600000' AS DateTime2), 1, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-29T06:45:16.8633333' AS DateTime2), CAST(N'2026-05-29T06:45:16.8633333' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (1012, 11, 1, 2, NULL, NULL, CAST(N'2026-05-29' AS Date), CAST(N'2026-05-29T06:45:36.1200000' AS DateTime2), CAST(N'2026-05-29T06:46:48.6633333' AS DateTime2), 1, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-29T06:46:48.6666667' AS DateTime2), CAST(N'2026-05-29T06:46:48.6666667' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (1014, 21, 1, 7, NULL, NULL, CAST(N'2026-05-29' AS Date), CAST(N'2026-05-29T07:00:12.1633333' AS DateTime2), CAST(N'2026-05-29T07:02:28.3633333' AS DateTime2), 3, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-29T07:02:28.3666667' AS DateTime2), CAST(N'2026-05-29T07:02:28.3666667' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (1015, 1, 1, 3, NULL, NULL, CAST(N'2026-05-29' AS Date), CAST(N'2026-05-29T07:00:38.2266667' AS DateTime2), CAST(N'2026-05-29T07:02:45.9733333' AS DateTime2), 3, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-29T07:02:45.9766667' AS DateTime2), CAST(N'2026-05-29T07:02:45.9766667' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (1022, 1, 1, 1001, NULL, N'Order on hold', CAST(N'2026-05-29' AS Date), CAST(N'2026-05-29T10:46:00.0000000' AS DateTime2), CAST(N'2026-05-29T10:48:00.0000000' AS DateTime2), 2, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-05-29T10:48:44.1200000' AS DateTime2), CAST(N'2026-05-29T10:48:44.1200000' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (1023, 16, 1, 1, NULL, NULL, CAST(N'2026-06-01' AS Date), CAST(N'2026-06-01T10:19:49.7833333' AS DateTime2), CAST(N'2026-06-01T10:20:10.0133333' AS DateTime2), 1, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-06-01T10:20:10.0200000' AS DateTime2), CAST(N'2026-06-01T10:20:10.0200000' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (1024, 1, 1, 1001, NULL, N'Order on hold', CAST(N'2026-06-01' AS Date), CAST(N'2026-06-01T10:22:00.0000000' AS DateTime2), CAST(N'2026-06-01T10:25:00.0000000' AS DateTime2), 3, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-06-01T10:23:27.5600000' AS DateTime2), CAST(N'2026-06-01T10:23:27.5600000' AS DateTime2))
GO
INSERT [dbo].[TimeEntries] ([EntryID], [OrderID], [AgentID], [ActivityID], [SubActivityID], [WorkDescription], [EntryDate], [StartTime], [StopTime], [DurationMinutes], [IsPaused], [PauseReason], [TotalPausedMins], [Notes], [IsEdited], [EditReason], [CreatedAt], [UpdatedAt]) VALUES (1025, 1, 1, 1001, NULL, N'Order on hold', CAST(N'2026-06-01' AS Date), CAST(N'2026-06-01T13:39:00.0000000' AS DateTime2), CAST(N'2026-06-01T13:39:00.0000000' AS DateTime2), 0, 0, NULL, 0, NULL, 0, NULL, CAST(N'2026-06-01T13:39:54.7766667' AS DateTime2), CAST(N'2026-06-01T13:39:54.7766667' AS DateTime2))
GO
SET IDENTITY_INSERT [dbo].[TimeEntries] OFF
GO
SET IDENTITY_INSERT [dbo].[Users] ON 
GO
INSERT [dbo].[Users] ([UserID], [EmployeeID], [FullName], [Email], [PasswordHash], [Role], [Department], [IsActive], [CreatedAt], [LastLoginAt]) VALUES (1, N'LSS001', N'Anjali Sharma', N'anjali.sharma@fm.com', N'$2a$11$2/UQzZUoE7TzGUjgsmxUveNzM6wmQbKN0uSnZttuWKdAZeNsNsK7G', N'Agent', N'Location Scheduling', 1, CAST(N'2026-05-22T14:42:22.4733333' AS DateTime2), CAST(N'2026-06-01T15:26:13.5033333' AS DateTime2))
GO
INSERT [dbo].[Users] ([UserID], [EmployeeID], [FullName], [Email], [PasswordHash], [Role], [Department], [IsActive], [CreatedAt], [LastLoginAt]) VALUES (2, N'LSS002', N'Rahul Mehta', N'rahul.mehta@fm.com', N'$2a$11$2/UQzZUoE7TzGUjgsmxUveNzM6wmQbKN0uSnZttuWKdAZeNsNsK7G', N'Agent', N'Location Scheduling', 1, CAST(N'2026-05-22T14:42:22.4733333' AS DateTime2), NULL)
GO
INSERT [dbo].[Users] ([UserID], [EmployeeID], [FullName], [Email], [PasswordHash], [Role], [Department], [IsActive], [CreatedAt], [LastLoginAt]) VALUES (3, N'LSS003', N'Priya Nair', N'priya.nair@fm.com', N'$2a$11$2/UQzZUoE7TzGUjgsmxUveNzM6wmQbKN0uSnZttuWKdAZeNsNsK7G', N'Agent', N'Location Scheduling', 1, CAST(N'2026-05-22T14:42:22.4733333' AS DateTime2), NULL)
GO
INSERT [dbo].[Users] ([UserID], [EmployeeID], [FullName], [Email], [PasswordHash], [Role], [Department], [IsActive], [CreatedAt], [LastLoginAt]) VALUES (4, N'LSS004', N'Vikram Patel', N'vikram.patel@fm.com', N'$2a$11$2/UQzZUoE7TzGUjgsmxUveNzM6wmQbKN0uSnZttuWKdAZeNsNsK7G', N'Agent', N'Location Scheduling', 1, CAST(N'2026-05-22T14:42:22.4733333' AS DateTime2), NULL)
GO
INSERT [dbo].[Users] ([UserID], [EmployeeID], [FullName], [Email], [PasswordHash], [Role], [Department], [IsActive], [CreatedAt], [LastLoginAt]) VALUES (5, N'LSS005', N'Sneha Rao', N'sneha.rao@fm.com', N'$2a$11$2/UQzZUoE7TzGUjgsmxUveNzM6wmQbKN0uSnZttuWKdAZeNsNsK7G', N'Agent', N'Location Scheduling', 1, CAST(N'2026-05-22T14:42:22.4733333' AS DateTime2), NULL)
GO
INSERT [dbo].[Users] ([UserID], [EmployeeID], [FullName], [Email], [PasswordHash], [Role], [Department], [IsActive], [CreatedAt], [LastLoginAt]) VALUES (6, N'MGR001', N'Deepa Krishnan', N'deepa.krishnan@fm.com', N'$2a$11$2/UQzZUoE7TzGUjgsmxUveNzM6wmQbKN0uSnZttuWKdAZeNsNsK7G', N'Manager', N'Location Scheduling', 1, CAST(N'2026-05-22T14:42:22.4733333' AS DateTime2), CAST(N'2026-06-01T13:40:16.5300000' AS DateTime2))
GO
INSERT [dbo].[Users] ([UserID], [EmployeeID], [FullName], [Email], [PasswordHash], [Role], [Department], [IsActive], [CreatedAt], [LastLoginAt]) VALUES (7, N'MGR002', N'Arjun Shetty', N'arjun.shetty@fm.com', N'$2a$11$2/UQzZUoE7TzGUjgsmxUveNzM6wmQbKN0uSnZttuWKdAZeNsNsK7G', N'Manager', N'Location Scheduling', 1, CAST(N'2026-05-22T14:42:22.4733333' AS DateTime2), NULL)
GO
INSERT [dbo].[Users] ([UserID], [EmployeeID], [FullName], [Email], [PasswordHash], [Role], [Department], [IsActive], [CreatedAt], [LastLoginAt]) VALUES (8, N'ADM001', N'System Admin', N'admin@fm.com', N'$2a$11$2/UQzZUoE7TzGUjgsmxUveNzM6wmQbKN0uSnZttuWKdAZeNsNsK7G', N'Admin', N'IT', 1, CAST(N'2026-05-22T14:42:22.4733333' AS DateTime2), CAST(N'2026-06-01T15:26:37.6500000' AS DateTime2))
GO
SET IDENTITY_INSERT [dbo].[Users] OFF
GO
/****** Object:  Index [IX_AuditLogs_Timestamp]    Script Date: 6/1/2026 9:04:17 PM ******/
CREATE NONCLUSTERED INDEX [IX_AuditLogs_Timestamp] ON [dbo].[AuditLogs]
(
	[Timestamp] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_AuditLogs_UserID]    Script Date: 6/1/2026 9:04:17 PM ******/
CREATE NONCLUSTERED INDEX [IX_AuditLogs_UserID] ON [dbo].[AuditLogs]
(
	[UserID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ__Orders__CAC5E743D8FA7B64]    Script Date: 6/1/2026 9:04:17 PM ******/
ALTER TABLE [dbo].[Orders] ADD UNIQUE NONCLUSTERED 
(
	[OrderNumber] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Orders_AgentID]    Script Date: 6/1/2026 9:04:17 PM ******/
CREATE NONCLUSTERED INDEX [IX_Orders_AgentID] ON [dbo].[Orders]
(
	[AgentID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_Orders_DueDate]    Script Date: 6/1/2026 9:04:17 PM ******/
CREATE NONCLUSTERED INDEX [IX_Orders_DueDate] ON [dbo].[Orders]
(
	[DueDate] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [IX_Orders_Status]    Script Date: 6/1/2026 9:04:17 PM ******/
CREATE NONCLUSTERED INDEX [IX_Orders_Status] ON [dbo].[Orders]
(
	[Status] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_TimeEntries_AgentID]    Script Date: 6/1/2026 9:04:17 PM ******/
CREATE NONCLUSTERED INDEX [IX_TimeEntries_AgentID] ON [dbo].[TimeEntries]
(
	[AgentID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_TimeEntries_EntryDate]    Script Date: 6/1/2026 9:04:17 PM ******/
CREATE NONCLUSTERED INDEX [IX_TimeEntries_EntryDate] ON [dbo].[TimeEntries]
(
	[EntryDate] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
/****** Object:  Index [IX_TimeEntries_OrderID]    Script Date: 6/1/2026 9:04:17 PM ******/
CREATE NONCLUSTERED INDEX [IX_TimeEntries_OrderID] ON [dbo].[TimeEntries]
(
	[OrderID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ__Users__7AD04FF09C5282D8]    Script Date: 6/1/2026 9:04:17 PM ******/
ALTER TABLE [dbo].[Users] ADD UNIQUE NONCLUSTERED 
(
	[EmployeeID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ__Users__A9D10534EA3082EF]    Script Date: 6/1/2026 9:04:17 PM ******/
ALTER TABLE [dbo].[Users] ADD UNIQUE NONCLUSTERED 
(
	[Email] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Activities] ADD  DEFAULT ((1)) FOR [IsActive]
GO
ALTER TABLE [dbo].[Activities] ADD  DEFAULT ((0)) FOR [DisplayOrder]
GO
ALTER TABLE [dbo].[Activities] ADD  DEFAULT (getutcdate()) FOR [CreatedAt]
GO
ALTER TABLE [dbo].[AuditLogs] ADD  DEFAULT (getutcdate()) FOR [Timestamp]
GO
ALTER TABLE [dbo].[FieldEngineers] ADD  DEFAULT ((1)) FOR [IsActive]
GO
ALTER TABLE [dbo].[FieldEngineers] ADD  DEFAULT (getutcdate()) FOR [CreatedAt]
GO
ALTER TABLE [dbo].[HoldReasons] ADD  DEFAULT ((1)) FOR [IsActive]
GO
ALTER TABLE [dbo].[HoldReasons] ADD  DEFAULT (getutcdate()) FOR [CreatedAt]
GO
ALTER TABLE [dbo].[Orders] ADD  DEFAULT ('Active') FOR [Status]
GO
ALTER TABLE [dbo].[Orders] ADD  DEFAULT (getutcdate()) FOR [CreatedAt]
GO
ALTER TABLE [dbo].[Orders] ADD  DEFAULT (getutcdate()) FOR [UpdatedAt]
GO
ALTER TABLE [dbo].[Orders] ADD  DEFAULT ((0)) FOR [RelaunchedCount]
GO
ALTER TABLE [dbo].[SubActivities] ADD  DEFAULT ((1)) FOR [IsActive]
GO
ALTER TABLE [dbo].[SubActivities] ADD  DEFAULT ((0)) FOR [DisplayOrder]
GO
ALTER TABLE [dbo].[SubActivities] ADD  DEFAULT (getutcdate()) FOR [CreatedAt]
GO
ALTER TABLE [dbo].[TimeEntries] ADD  DEFAULT ((0)) FOR [IsPaused]
GO
ALTER TABLE [dbo].[TimeEntries] ADD  DEFAULT ((0)) FOR [TotalPausedMins]
GO
ALTER TABLE [dbo].[TimeEntries] ADD  DEFAULT ((0)) FOR [IsEdited]
GO
ALTER TABLE [dbo].[TimeEntries] ADD  DEFAULT (getutcdate()) FOR [CreatedAt]
GO
ALTER TABLE [dbo].[TimeEntries] ADD  DEFAULT (getutcdate()) FOR [UpdatedAt]
GO
ALTER TABLE [dbo].[TimerSessions] ADD  DEFAULT ('Running') FOR [Status]
GO
ALTER TABLE [dbo].[TimerSessions] ADD  DEFAULT (getutcdate()) FOR [CreatedAt]
GO
ALTER TABLE [dbo].[TimerSessions] ADD  DEFAULT ((0)) FOR [AccumulatedPausedSeconds]
GO
ALTER TABLE [dbo].[Users] ADD  DEFAULT ((1)) FOR [IsActive]
GO
ALTER TABLE [dbo].[Users] ADD  DEFAULT (getutcdate()) FOR [CreatedAt]
GO
ALTER TABLE [dbo].[FieldEngineers]  WITH CHECK ADD  CONSTRAINT [FK_FieldEngineers_Users] FOREIGN KEY([AgentId])
REFERENCES [dbo].[Users] ([UserID])
GO
ALTER TABLE [dbo].[FieldEngineers] CHECK CONSTRAINT [FK_FieldEngineers_Users]
GO
ALTER TABLE [dbo].[Orders]  WITH CHECK ADD FOREIGN KEY([AgentID])
REFERENCES [dbo].[Users] ([UserID])
GO
ALTER TABLE [dbo].[Orders]  WITH CHECK ADD  CONSTRAINT [FK_Orders_FieldEngineers] FOREIGN KEY([FEId])
REFERENCES [dbo].[FieldEngineers] ([FieldEngineerID])
GO
ALTER TABLE [dbo].[Orders] CHECK CONSTRAINT [FK_Orders_FieldEngineers]
GO
ALTER TABLE [dbo].[Orders]  WITH CHECK ADD  CONSTRAINT [FK_Orders_HoldReasons] FOREIGN KEY([HoldReasonID])
REFERENCES [dbo].[HoldReasons] ([HoldReasonID])
GO
ALTER TABLE [dbo].[Orders] CHECK CONSTRAINT [FK_Orders_HoldReasons]
GO
ALTER TABLE [dbo].[SubActivities]  WITH CHECK ADD FOREIGN KEY([ActivityID])
REFERENCES [dbo].[Activities] ([ActivityID])
GO
ALTER TABLE [dbo].[TimeEntries]  WITH CHECK ADD FOREIGN KEY([ActivityID])
REFERENCES [dbo].[Activities] ([ActivityID])
GO
ALTER TABLE [dbo].[TimeEntries]  WITH CHECK ADD FOREIGN KEY([AgentID])
REFERENCES [dbo].[Users] ([UserID])
GO
ALTER TABLE [dbo].[TimeEntries]  WITH CHECK ADD FOREIGN KEY([OrderID])
REFERENCES [dbo].[Orders] ([OrderID])
GO
ALTER TABLE [dbo].[TimeEntries]  WITH CHECK ADD FOREIGN KEY([SubActivityID])
REFERENCES [dbo].[SubActivities] ([SubActivityID])
GO
ALTER TABLE [dbo].[TimerSessions]  WITH CHECK ADD FOREIGN KEY([ActivityID])
REFERENCES [dbo].[Activities] ([ActivityID])
GO
ALTER TABLE [dbo].[TimerSessions]  WITH CHECK ADD FOREIGN KEY([AgentID])
REFERENCES [dbo].[Users] ([UserID])
GO
ALTER TABLE [dbo].[TimerSessions]  WITH CHECK ADD FOREIGN KEY([OrderID])
REFERENCES [dbo].[Orders] ([OrderID])
GO
ALTER TABLE [dbo].[TimerSessions]  WITH CHECK ADD FOREIGN KEY([SubActivityID])
REFERENCES [dbo].[SubActivities] ([SubActivityID])
GO
ALTER TABLE [dbo].[Orders]  WITH CHECK ADD  CONSTRAINT [CK_Orders_Objective] CHECK  (([Objective]>=(0) AND [Objective]<=(5)))
GO
ALTER TABLE [dbo].[Orders] CHECK CONSTRAINT [CK_Orders_Objective]
GO
ALTER TABLE [dbo].[Orders]  WITH CHECK ADD  CONSTRAINT [CK_Orders_Status] CHECK  (([Status]='Cancelled' OR [Status]='On Hold' OR [Status]='Completed' OR [Status]='Tentative' OR [Status]='Confirmed' OR [Status]='In Progress' OR [Status]='Active'))
GO
ALTER TABLE [dbo].[Orders] CHECK CONSTRAINT [CK_Orders_Status]
GO
ALTER TABLE [dbo].[TimerSessions]  WITH CHECK ADD CHECK  (([Status]='Stopped' OR [Status]='Paused' OR [Status]='Running'))
GO
ALTER TABLE [dbo].[Users]  WITH CHECK ADD CHECK  (([Role]='Admin' OR [Role]='Manager' OR [Role]='Agent'))
GO
USE [master]
GO
ALTER DATABASE [OrderOperationsDB] SET  READ_WRITE 
GO
