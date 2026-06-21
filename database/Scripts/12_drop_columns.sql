-- Drop OrderType, RiskTime, FERequired, and HoldReason columns from Orders table
-- Note: OrderType was already replaced by VisitType in a previous migration.
-- This script drops the remaining obsolete columns.

ALTER TABLE Orders DROP COLUMN IF EXISTS OrderType;
ALTER TABLE Orders DROP COLUMN IF EXISTS RiskTime;
ALTER TABLE Orders DROP COLUMN IF EXISTS FERequired;
ALTER TABLE Orders DROP COLUMN IF EXISTS HoldReason;
