-- Migration 08: Add OnHoldDateTime and HoldReason columns to Orders table
IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id = OBJECT_ID('dbo.Orders') AND name = 'OnHoldDateTime'
)
BEGIN
    ALTER TABLE dbo.Orders ADD OnHoldDateTime DATETIME2 NULL;
END

IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE object_id = OBJECT_ID('dbo.Orders') AND name = 'HoldReason'
)
BEGIN
    ALTER TABLE dbo.Orders ADD HoldReason NVARCHAR(1000) NULL;
END
