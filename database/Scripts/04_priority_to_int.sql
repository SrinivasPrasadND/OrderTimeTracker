-- =============================================================
-- Migration: Change Orders.Priority from NVARCHAR to INT
--   1 = High
--   2 = Medium
--   3 = Low
-- =============================================================

USE OrderOperationsDB;
GO

-- Step 1: Add the replacement integer column
IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id = OBJECT_ID('dbo.Orders') AND name = 'Priority_Int'
)
    ALTER TABLE dbo.Orders ADD Priority_Int INT NULL;
GO

-- Step 2: Populate from legacy string values
UPDATE dbo.Orders
SET Priority_Int = CASE Priority
    WHEN 'High'   THEN 1
    WHEN 'Medium' THEN 2
    WHEN 'Low'    THEN 3
    ELSE NULL
END
WHERE Priority_Int IS NULL;
GO

-- Step 3: Drop the auto-generated CHECK constraint on the old Priority column
DECLARE @cname NVARCHAR(200);
SELECT @cname = cc.name
FROM   sys.check_constraints cc
JOIN   sys.columns            c  ON cc.parent_object_id = c.object_id
                                 AND cc.parent_column_id = c.column_id
WHERE  cc.parent_object_id = OBJECT_ID('dbo.Orders')
  AND  c.name = 'Priority';

IF @cname IS NOT NULL
    EXEC ('ALTER TABLE dbo.Orders DROP CONSTRAINT [' + @cname + ']');
GO

-- Step 4: Drop the old NVARCHAR Priority column (only when it still exists as nvarchar)
IF EXISTS (
    SELECT 1
    FROM   sys.columns c
    JOIN   sys.types   t ON c.user_type_id = t.user_type_id
    WHERE  c.object_id = OBJECT_ID('dbo.Orders')
      AND  c.name      = 'Priority'
      AND  t.name      = 'nvarchar'
)
    ALTER TABLE dbo.Orders DROP COLUMN Priority;
GO

-- Step 5: Rename Priority_Int → Priority
IF EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id = OBJECT_ID('dbo.Orders') AND name = 'Priority_Int'
)
    EXEC sp_rename 'dbo.Orders.Priority_Int', 'Priority', 'COLUMN';
GO

-- Step 6: Add a named CHECK constraint (1=High, 2=Medium, 3=Low)
IF NOT EXISTS (
    SELECT 1 FROM sys.check_constraints
    WHERE  parent_object_id = OBJECT_ID('dbo.Orders')
      AND  name = 'CK_Orders_Priority'
)
    ALTER TABLE dbo.Orders
    ADD CONSTRAINT CK_Orders_Priority CHECK (Priority IN (1, 2, 3));
GO
