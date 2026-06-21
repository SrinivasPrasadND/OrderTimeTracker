-- ─── Add HoldReasonID FK to Orders ──────────────────────────────────────────
ALTER TABLE Orders
    ADD HoldReasonID INT NULL;

ALTER TABLE Orders
    ADD CONSTRAINT FK_Orders_HoldReasons
        FOREIGN KEY (HoldReasonID) REFERENCES HoldReasons(HoldReasonID);
