-- Migration 07: Add 'Confirmed' and 'Tentative' to Orders Status constraint
-- The existing constraint name is auto-generated; find and drop it, then recreate.

DECLARE @constraintName NVARCHAR(256);

SELECT @constraintName = cc.name
FROM sys.check_constraints cc
JOIN sys.columns c ON cc.parent_object_id = c.object_id AND cc.parent_column_id = c.column_id
JOIN sys.tables t ON c.object_id = t.object_id
WHERE t.name = 'Orders' AND c.name = 'Status';

IF @constraintName IS NOT NULL
BEGIN
    EXEC('ALTER TABLE dbo.Orders DROP CONSTRAINT [' + @constraintName + ']');
END

ALTER TABLE dbo.Orders
    ADD CONSTRAINT CK_Orders_Status
    CHECK (Status IN ('Active','In Progress','Confirmed','Tentative','Completed','On Hold','Cancelled'));
