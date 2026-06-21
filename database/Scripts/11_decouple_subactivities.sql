-- =============================================================
-- Migration: Decouple SubActivities from Activities
-- Removes ActivityID FK; SubActivities become independent entities
-- =============================================================

USE OrderOperationsDB;
GO

-- Step 1: Drop existing FK constraint (ActivityID → Activities)
IF EXISTS (
    SELECT 1 FROM sys.foreign_keys
    WHERE name = 'FK_SubActivities_Activities'
)
    ALTER TABLE SubActivities DROP CONSTRAINT FK_SubActivities_Activities;
GO

-- Step 2: Keep ActivityID column but make it nullable (backward compat for existing data)
-- Then null it out — SubActivities are now standalone
IF EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_NAME = 'SubActivities' AND COLUMN_NAME = 'ActivityID'
      AND IS_NULLABLE = 'NO'
)
BEGIN
    ALTER TABLE SubActivities ALTER COLUMN ActivityID INT NULL;
END
GO

-- Step 3: Add UpdatedAt column if missing
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_NAME = 'SubActivities' AND COLUMN_NAME = 'UpdatedAt'
)
BEGIN
    ALTER TABLE SubActivities ADD UpdatedAt DATETIME2 NOT NULL DEFAULT GETUTCDATE();
END
GO

-- Step 4: Add IsActive if missing (should already exist)
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_NAME = 'SubActivities' AND COLUMN_NAME = 'IsActive'
)
BEGIN
    ALTER TABLE SubActivities ADD IsActive BIT NOT NULL DEFAULT 1;
END
GO

-- Step 5: Add Description if missing
IF NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_NAME = 'SubActivities' AND COLUMN_NAME = 'Description'
)
BEGIN
    ALTER TABLE SubActivities ADD Description NVARCHAR(500) NULL;
END
GO

PRINT 'Migration 11 complete: SubActivities decoupled from Activities.';
GO
