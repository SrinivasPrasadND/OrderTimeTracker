-- =============================================================
-- Migration 10: Multi-Timer Support
-- Removes the one-active-timer-per-agent constraint and adds
-- accumulated paused seconds tracking.
-- =============================================================
USE OrderOperationsDB;
GO

-- Drop unique constraint that prevented multiple timers per agent
IF EXISTS (SELECT 1 FROM sys.key_constraints WHERE name = 'UQ_AgentActiveTimer' AND parent_object_id = OBJECT_ID('TimerSessions'))
    ALTER TABLE TimerSessions DROP CONSTRAINT UQ_AgentActiveTimer;
GO

-- Add column to accumulate total paused seconds across pause/resume cycles
IF NOT EXISTS (SELECT 1 FROM sys.columns WHERE object_id = OBJECT_ID('TimerSessions') AND name = 'AccumulatedPausedSeconds')
    ALTER TABLE TimerSessions ADD AccumulatedPausedSeconds INT NOT NULL DEFAULT 0;
GO
