-- Migration: Add VisitType column to Orders table
-- VisitType enum values:
--   0 = Loss
--   1 = Prospect
--   2 = Predisposed (PDL)
--   3 = Baseline
--   4 = Recurring Visit
--   5 = Specialty Industry Visit
--   6 = Risk Improvement
--   7 = Special
--   8 = Project

ALTER TABLE Orders
ADD VisitType INT NULL;

-- Populate existing records with random visit type values (0-8)
UPDATE Orders
SET VisitType = ABS(CHECKSUM(NEWID())) % 9
WHERE VisitType IS NULL;
