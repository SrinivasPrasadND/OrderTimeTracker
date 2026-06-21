using System.ComponentModel.DataAnnotations;
using OrderOperations.Common.Models;
using System.Text.Json.Serialization;

namespace OrderOperations.Common.DTOs;

// ??? Auth ???????????????????????????????????????????????????????????????????
public record LoginRequest(
    [Required] string Email,
    [Required] string Password
);

public record LoginResponse(
    string Token,
    string FullName,
    string Email,
    string Role,
    int UserID,
    string EmployeeID
);

// ??? Orders ?????????????????????????????????????????????????????????????????
public class CreateOrderRequest
{
    [Required] public string ClientName { get; set; } = string.Empty;
    public string? OrderNumber { get; set; }
    public string? Location { get; set; }
    public string? Region { get; set; }
    public VisitType? VisitType { get; set; }
    [Required] public DateTime DueDate { get; set; }
    public DateTime? ScheduledDate { get; set; }
    public string Status { get; set; } = "Active";
    public OrderPriority? Priority { get; set; }
    public string? Notes { get; set; }
    public decimal? TIV { get; set; }
    public int RelaunchedCount { get; set; } = 0;
    public OrderObjective? Objective { get; set; }
    public int? FEId { get; set; }
}

public class UpdateOrderRequest : CreateOrderRequest
{
    [Required] public int OrderID { get; set; }
}

public class RelaunchOrderRequest
{
    [Required] public string Status { get; set; } = string.Empty;
}

public class HoldOrderRequest
{
    [Required] public DateTime OnHoldDateTime { get; set; }
    public int? HoldReasonID { get; set; }
}

public class ReleaseOrderRequest
{
    [Required] public string Status { get; set; } = string.Empty;
    [Required] public DateTime ReleaseDateTime { get; set; }
}

// ??? Time Entries ????????????????????????????????????????????????????????????
public class CreateTimeEntryRequest
{
    [Required] public int OrderID { get; set; }
    [Required] public int ActivityID { get; set; }
    public int? SubActivityID { get; set; }
    public string? WorkDescription { get; set; }
    [Required] public DateTime EntryDate { get; set; }
    [Required] public DateTime StartTime { get; set; }
    public DateTime? StopTime { get; set; }
    public int? DurationMinutes { get; set; }
    public string? Notes { get; set; }
}

public class UpdateTimeEntryRequest : CreateTimeEntryRequest
{
    [Required] public int EntryID { get; set; }
    [Required] public string EditReason { get; set; } = string.Empty;
}

// ??? Timer ???????????????????????????????????????????????????????????????????
public class StartTimerRequest
{
    [Required] public int OrderID { get; set; }
    [Required] public int ActivityID { get; set; }
    public int? SubActivityID { get; set; }
}

public class StopTimerRequest
{
    public string? Notes { get; set; }
    public string? WorkDescription { get; set; }
}

// ??? Analytics ???????????????????????????????????????????????????????????????
public class AnalyticsFilter
{
    public DateTime? FromDate { get; set; }
    public DateTime? ToDate { get; set; }
    public int? AgentID { get; set; }
    public int? ActivityID { get; set; }
    public string? Region { get; set; }
    public int? VisitType { get; set; }
}

public class ActivityTimeBreakdown
{
    public string ActivityName { get; set; } = string.Empty;
    public int TotalMinutes { get; set; }
    public int EntryCount { get; set; }
    public double AvgMinutes { get; set; }
    public double Percentage { get; set; }
}

public class OrderEffortSummary
{
    public int OrderID { get; set; }
    public string OrderNumber { get; set; } = string.Empty;
    public string ClientName { get; set; } = string.Empty;
    public string AgentName { get; set; } = string.Empty;
    public string? Region { get; set; }
    public int? VisitType { get; set; }
    public int TotalMinutes { get; set; }
    public int EntryCount { get; set; }
    public string Status { get; set; } = string.Empty;
}

public class AgentProductivity
{
    public int AgentID { get; set; }
    public string AgentName { get; set; } = string.Empty;
    public int OrderCount { get; set; }
    public int TotalMinutes { get; set; }
    public int EntryCount { get; set; }
    public double AvgMinutesPerOrder { get; set; }
}

public class DailyTrend
{
    public string Date { get; set; } = string.Empty;
    public int TotalMinutes { get; set; }
    public int EntryCount { get; set; }
    public int OrderCount { get; set; }
}

public class BottleneckActivity
{
    public string ActivityName { get; set; } = string.Empty;
    public double MedianMinutes { get; set; }
    public double StdDevMinutes { get; set; }
    public int EntryCount { get; set; }
    public int MaxMinutes { get; set; }
}

public class DashboardOverview
{
    public int TotalOrders { get; set; }
    public int ActiveOrders { get; set; }
    public int CompletedOrders { get; set; }
    public int OnHoldOrders { get; set; }
    public int TotalAgents { get; set; }
    public int TotalTimeMinutes { get; set; }
    public int TotalEntries { get; set; }
    public double AvgTimePerOrderMinutes { get; set; }
}

// ??? Admin ???????????????????????????????????????????????????????????????????
public class CreateUserRequest
{
    [Required] public string FullName { get; set; } = string.Empty;
    [Required][EmailAddress] public string Email { get; set; } = string.Empty;
    [Required] public string EmployeeID { get; set; } = string.Empty;
    [Required] public string Password { get; set; } = string.Empty;
    [Required] public string Role { get; set; } = string.Empty;
    public string? Department { get; set; }
}

public class UpdateUserRequest
{
    [Required] public int UserID { get; set; }
    [Required] public string FullName { get; set; } = string.Empty;
    [Required][EmailAddress] public string Email { get; set; } = string.Empty;
    [Required] public string Role { get; set; } = string.Empty;
    public string? Department { get; set; }
    public bool IsActive { get; set; } = true;
}

public class CreateActivityRequest
{
    [Required] public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }
    public int DisplayOrder { get; set; }
}

public class UpdateActivityRequest
{
    [Required] public int ActivityID { get; set; }
    [Required] public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }
    public int DisplayOrder { get; set; }
}

// ─── Sub Activities (independent) ────────────────────────────────────────────
public class CreateSubActivityRequest
{
    [Required] public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }
    public int DisplayOrder { get; set; }
}

public class UpdateSubActivityRequest
{
    [Required] public int SubActivityID { get; set; }
    [Required] public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }
    public int DisplayOrder { get; set; }
}

// ??? Field Engineers ?????????????????????????????????????????????????????????
public class CreateHoldReasonRequest
{
    [Required] public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }
}

public class UpdateHoldReasonRequest : CreateHoldReasonRequest { }

public class CreateFieldEngineerRequest
{
    [Required] public string Name { get; set; } = string.Empty;
    [EmailAddress] public string? Email { get; set; }
    public string? Phone { get; set; }
    public string? Region { get; set; }
    public string? Notes { get; set; }

    public string? AgentName { get; set; }
}

public class UpdateFieldEngineerRequest : CreateFieldEngineerRequest
{
    [Required] public int FieldEngineerID { get; set; }
    public bool IsActive { get; set; } = true;
}

public class PagedResult<T>
{
    public List<T> Items { get; set; } = new();
    public int TotalCount { get; set; }
    public int Page { get; set; }
    public int PageSize { get; set; }
    public int TotalPages => (int)Math.Ceiling((double)TotalCount / PageSize);
}

// ─── AI Query Proxy ─────────────────────────────────────────────────────────
public class AiQueryRequest
{
    [Required] public string Question { get; set; } = string.Empty;
    public Dictionary<string, object>? Context { get; set; }
}

public class AiQueryResponse
{
    public string Question { get; set; } = string.Empty;
    public string Sql { get; set; } = string.Empty;
    public List<string> Columns { get; set; } = new();
    public List<List<object?>> Rows { get; set; } = new();
    [JsonPropertyName("row_count")]
    public int RowCount { get; set; }
    [JsonPropertyName("execution_ms")]
    public int ExecutionMs { get; set; }
    [JsonPropertyName("natural_language_response")]
    public string NaturalLanguageResponse { get; set; } = string.Empty;
}