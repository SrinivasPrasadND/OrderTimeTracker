namespace OrderOperations.Common.Models;

public class User
{
    public int UserID { get; set; }
    public string EmployeeID { get; set; } = string.Empty;
    public string FullName { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public string PasswordHash { get; set; } = string.Empty;
    public string Role { get; set; } = string.Empty;
    public string? Department { get; set; }
    public bool IsActive { get; set; } = true;
    public DateTime CreatedAt { get; set; }
    public DateTime? LastLoginAt { get; set; }
}

public class FieldEngineer
{
    public int FieldEngineerID { get; set; }
    public string Name { get; set; } = string.Empty;
    public string? Email { get; set; }
    public string? Phone { get; set; }
    public string? Region { get; set; }
    public string? Notes { get; set; }
    public bool IsActive { get; set; } = true;
    public DateTime CreatedAt { get; set; }
    public int AgentId { get; set; }
    public string? AgentName { get; set; }
}

public class HoldReason
{
    public int HoldReasonID { get; set; }
    public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }
    public bool IsActive { get; set; } = true;
    public DateTime CreatedAt { get; set; }
}

public class Activity
{
    public int ActivityID { get; set; }
    public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }
    public bool IsActive { get; set; } = true;
    public int DisplayOrder { get; set; }
}

public class SubActivity
{
    public int SubActivityID { get; set; }
    public int? ActivityID { get; set; }   // nullable – no longer required
    public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }
    public bool IsActive { get; set; } = true;
    public int DisplayOrder { get; set; }
}

public class TimeEntry
{
    public int EntryID { get; set; }
    public int OrderID { get; set; }
    public string OrderNumber { get; set; } = string.Empty;
    public int AgentID { get; set; }
    public string AgentName { get; set; } = string.Empty;
    public int ActivityID { get; set; }
    public string ActivityName { get; set; } = string.Empty;
    public int? SubActivityID { get; set; }
    public string? SubActivityName { get; set; }
    public string? WorkDescription { get; set; }
    public DateTime EntryDate { get; set; }
    public DateTime StartTime { get; set; }
    public DateTime? StopTime { get; set; }
    public int? DurationMinutes { get; set; }
    public bool IsPaused { get; set; }
    public string? PauseReason { get; set; }
    public int TotalPausedMins { get; set; }
    public string? Notes { get; set; }
    public bool IsEdited { get; set; }
    public string? EditReason { get; set; }
    public DateTime CreatedAt { get; set; }
    public DateTime UpdatedAt { get; set; }
    public string ClientName { get; set; } = string.Empty;
}

public class TimerSession
{
    public int SessionID { get; set; }
    public int AgentID { get; set; }
    public int OrderID { get; set; }
    public string OrderNumber { get; set; } = string.Empty;
    public int ActivityID { get; set; }
    public string ActivityName { get; set; } = string.Empty;
    public int? SubActivityID { get; set; }
    public string? SubActivityName { get; set; }
    public DateTime StartedAt { get; set; }
    public DateTime? PausedAt { get; set; }
    public string Status { get; set; } = "Running";
    public string? PauseReason { get; set; }
    public int AccumulatedPausedSeconds { get; set; }
}

