namespace OrderOperations.Common.Models;

/// <summary>
/// Maps to the Objective INT column in Orders.
/// Values A�F represent SLA/completion-target tiers.
/// </summary>
public enum OrderObjective
{
    /// <summary>80% of orders completed within due date + 90 days.</summary>
    A = 0,
    /// <summary>80% of SI / PDL / Warehouse / Manufacturing orders with TIV &gt; 250 M within due date + 30 days.</summary>
    B = 1,
    /// <summary>100% of SI / PDL / Warehouse / Manufacturing orders with TIV ? 250 M within due date + 60 days.</summary>
    C = 2,
    /// <summary>80% of baseline orders completed within due date.</summary>
    D = 3,
    /// <summary>100% of baseline orders completed within due date + 60 days.</summary>
    E = 4,
    /// <summary>100% of orders completed (no additional date buffer).</summary>
    F = 5,
}

/// <summary>Maps to the VisitType INT column in Orders.</summary>
public enum VisitType
{
    /// <summary>The visit where a loss occurred.</summary>
    Loss = 0,
    /// <summary>A new business visit.</summary>
    Prospect = 1,
    /// <summary>A predisposed location where high risk can be identified.</summary>
    PredisposedPDL = 2,
    /// <summary>The first visit to the insured location.</summary>
    Baseline = 3,
    /// <summary>A regular visit to the insured location.</summary>
    RecurringVisit = 4,
    /// <summary>A high-hazard visit.</summary>
    SpecialtyIndustryVisit = 5,
    /// <summary>Can be remote.</summary>
    RiskImprovement = 6,
    /// <summary>A visit requested by FE or AE (can be remote).</summary>
    Special = 7,
    /// <summary>Project-related visit.</summary>
    Project = 8,
}

/// <summary>Maps to the Priority INT column. 1=High, 2=Medium, 3=Low.</summary>
public enum OrderPriority
{
    High   = 1,
    Medium = 2,
    Low    = 3,
}

public class Order
{
    public int OrderID { get; set; }
    public string OrderNumber { get; set; } = string.Empty;
    public int AgentID { get; set; }
    public string AgentName { get; set; } = string.Empty;
    public string ClientName { get; set; } = string.Empty;
    public string? Location { get; set; }
    public string? Region { get; set; }
    public VisitType? VisitType { get; set; }
    public DateTime DueDate { get; set; }
    public DateTime? ScheduledDate { get; set; }
    public string Status { get; set; } = string.Empty;
    public OrderPriority? Priority { get; set; }
    public string? Notes { get; set; }
    public DateTime CreatedAt { get; set; }
    public DateTime UpdatedAt { get; set; }
    public decimal? TIV { get; set; }
    public int RelaunchedCount { get; set; }
    public OrderObjective? Objective { get; set; }
    public int TotalTimeMinutes { get; set; }
    public DateTime? OnHoldDateTime { get; set; }
    public int? HoldReasonID { get; set; }
    public string? HoldReasonName { get; set; }
    public string? HoldReasonDescription { get; set; }
    public int? FEId { get; set; }
    public string? FEName { get; set; }
}
