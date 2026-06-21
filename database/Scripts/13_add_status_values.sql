-- Extend the Orders.Status CHECK constraint to include new calendar-based status values.

-- Step 1: Find and drop the existing auto-generated CHECK constraint on Status
DECLARE @constraintName NVARCHAR(256);

SELECT @constraintName = cc.name
FROM   sys.check_constraints cc
JOIN   sys.columns           col ON cc.parent_object_id = col.object_id
                                 AND cc.parent_column_id = col.column_id
JOIN   sys.tables            t   ON cc.parent_object_id = t.object_id
WHERE  t.name   = 'Orders'
AND    col.name = 'Status';

IF @constraintName IS NOT NULL
    EXEC('ALTER TABLE Orders DROP CONSTRAINT [' + @constraintName + ']');

-- Step 2: Add the updated CHECK constraint with all status values
ALTER TABLE Orders
    ADD CONSTRAINT CK_Orders_Status CHECK (Status IN (
        'Active',
        'In Progress',
        'Confirmed',
        'Tentative',
        'Completed',
        'On Hold',
        'Cancelled',
        'Confirmed Site Visit',
        'Confirmed Site Visit – Agenda to be sent',
        'Office based',
        'Out of Office',
        'Preplanning Site Visit',
        'Report Writing',
        'Schedule Local Visits',
        'Tentative Site Visit',
        'Training',
        'Travel'
    ));
