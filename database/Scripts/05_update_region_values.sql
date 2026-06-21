-- =============================================================
-- Migration: Normalise Orders.Region to EMEA / APAC
-- Old values: North, South, East, West, Central (and any others)
-- Mapping: odd OrderID → EMEA, even OrderID → APAC
--          Any unrecognised value is left as-is (already EMEA/APAC
--          or NULL) so the script is safe to re-run.
-- =============================================================

USE OrderOperationsDB;
GO

UPDATE dbo.Orders
SET    Region = CASE
                   WHEN Region NOT IN ('EMEA', 'APAC') OR Region IS NULL
                   THEN CASE WHEN OrderID % 2 = 1 THEN 'EMEA' ELSE 'APAC' END
                   ELSE Region          -- already normalised, leave alone
               END;
GO
