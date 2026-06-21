-- Add FEId column with FK to FieldEngineers
ALTER TABLE Orders ADD FEId INT NULL;
ALTER TABLE Orders ADD CONSTRAINT FK_Orders_FieldEngineers
    FOREIGN KEY (FEId) REFERENCES FieldEngineers(FieldEngineerID);

-- Populate existing orders with random valid Field Engineer IDs
UPDATE o
SET o.FEId = fe.FieldEngineerID
FROM Orders o
CROSS APPLY (
    SELECT TOP 1 FieldEngineerID
    FROM FieldEngineers
    WHERE IsActive = 1
    ORDER BY NEWID()
) fe
WHERE o.FEId IS NULL;
