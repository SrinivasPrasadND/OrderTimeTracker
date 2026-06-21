-- =============================================================
-- Migration: Add TIV, RelaunchedCount, Objective to Orders
-- =============================================================

USE OrderOperationsDB;
GO

-- TIV (Total Insured Value) - decimal
IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id = OBJECT_ID('dbo.Orders') AND name = 'TIV'
)
    ALTER TABLE dbo.Orders ADD TIV DECIMAL(18,2) NULL;
GO

-- RelaunchedCount - how many times the order was relaunched
IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id = OBJECT_ID('dbo.Orders') AND name = 'RelaunchedCount'
)
    ALTER TABLE dbo.Orders ADD RelaunchedCount INT NOT NULL DEFAULT 0;
GO

-- Objective - integer that maps to an enum (0=A … 5=F)
--   0 = A : 80% of orders completed within due date + 90 days
--   1 = B : 80% of SI / PDL / Warehouse / Manufacturing orders with TIV > 250 M completed within due date + 30 days
--   2 = C : 100% of SI / PDL / Warehouse / Manufacturing orders with TIV <= 250 M completed within due date + 60 days
--   3 = D : 80% of baseline orders completed within due date
--   4 = E : 100% of baseline orders completed within due date + 60 days
--   5 = F : 100% of orders completed (no additional date buffer)
IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id = OBJECT_ID('dbo.Orders') AND name = 'Objective'
)
    ALTER TABLE dbo.Orders ADD Objective INT NULL
        CONSTRAINT CK_Orders_Objective CHECK (Objective BETWEEN 0 AND 5);
GO
