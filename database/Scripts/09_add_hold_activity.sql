-- Migration 09: Add "Hold" activity for time entries created during order release
USE OrderOperationsDB;
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Activities WHERE Name = 'Hold')
BEGIN
    INSERT INTO dbo.Activities (Name, Description, DisplayOrder)
    VALUES ('Hold', 'Time spent while order was on hold', 9);
END
GO
