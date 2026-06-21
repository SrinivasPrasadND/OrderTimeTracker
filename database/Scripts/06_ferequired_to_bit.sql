-- =============================================================
-- Migration: Convert Orders.FERequired from NVARCHAR to BIT
--   0 = Field Engineer not required
--   1 = Field Engineer required
-- =============================================================

USE OrderOperationsDB;
GO

-- Step 1: Add the replacement BIT column
IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id = OBJECT_ID('dbo.Orders') AND name = 'FERequired_Bool'
)
    ALTER TABLE dbo.Orders ADD FERequired_Bool BIT NOT NULL DEFAULT 0;
GO

-- Step 2: Populate from legacy string — any non-empty string → 1, NULL → 0
UPDATE dbo.Orders
SET    FERequired_Bool = CASE
           WHEN FERequired IS NOT NULL AND FERequired <> '' THEN 1
           ELSE 0
       END
WHERE  FERequired_Bool = 0;   -- safe to re-run
GO

-- Step 3: Drop old NVARCHAR column (only when it still exists as nvarchar)
IF EXISTS (
    SELECT 1
    FROM   sys.columns c
    JOIN   sys.types   t ON c.user_type_id = t.user_type_id
    WHERE  c.object_id = OBJECT_ID('dbo.Orders')
      AND  c.name      = 'FERequired'
      AND  t.name      = 'nvarchar'
)
    ALTER TABLE dbo.Orders DROP COLUMN FERequired;
GO

-- Step 4: Rename FERequired_Bool → FERequired
IF EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id = OBJECT_ID('dbo.Orders') AND name = 'FERequired_Bool'
)
    EXEC sp_rename 'dbo.Orders.FERequired_Bool', 'FERequired', 'COLUMN';
GO
