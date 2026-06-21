using OrderOperations.Common.DTOs;
using OrderOperations.Common.Models;

namespace OrderOperations.Business.Services;

public interface IOrderService
{
    Task<List<Order>> GetOrdersAsync(int? agentId);
    Task<Order?> GetOrderByIdAsync(int orderId, int? agentId);
    Task<Order> CreateOrderAsync(CreateOrderRequest dto, int agentId);
    Task<Order?> UpdateOrderAsync(UpdateOrderRequest dto, int agentId, string role);
    Task<bool> DeleteOrderAsync(int orderId, int agentId, string role);
    Task<List<Order>> GetAllOrdersForAgentAsync(int agentId);
    Task<PagedResult<Order>> GetOrdersPagedAsync(int page, int pageSize, string? search, string? status, string? region, int? agentId, int? priority = null, int? objective = null, int? visitType = null);
    Task<Order?> RelaunchOrderAsync(int orderId, string newStatus, int agentId, string role);
    Task<Order?> HoldOrderAsync(int orderId, DateTime onHoldDateTime, int? holdReasonId, int agentId, string role);
    Task<Order?> ReleaseOrderAsync(int orderId, string newStatus, DateTime releaseDateTime, int agentId, string role);
}

public interface ITimeEntryService
{
    Task<List<TimeEntry>> GetEntriesAsync(int? agentId, int? orderId, DateTime? from, DateTime? to);
    Task<List<TimeEntry>> GetWeeklyEntriesAsync(int agentId, DateTime weekStart);
    Task<TimeEntry> CreateEntryAsync(CreateTimeEntryRequest dto, int agentId);
    Task<TimeEntry?> UpdateEntryAsync(UpdateTimeEntryRequest dto, int agentId, string role);
    Task<bool> DeleteEntryAsync(int entryId, int agentId, string role);
}

public interface ITimerSessionService
{
    Task<List<TimerSession>> GetActiveTimersAsync(int agentId);
    Task<TimerSession> StartTimerAsync(StartTimerRequest dto, int agentId);
    Task<TimerSession?> PauseTimerAsync(int sessionId, int agentId);
    Task<TimerSession?> ResumeTimerAsync(int sessionId, int agentId);
    Task<TimeEntry?> StopTimerAsync(int sessionId, int agentId, StopTimerRequest dto);
    Task<bool> DiscardTimerAsync(int sessionId, int agentId);
}

public interface IActivityService
{
    Task<List<Activity>> GetActivitiesAsync();
    Task<List<SubActivity>> GetActiveSubActivitiesAsync();
}

public interface IAnalyticsService
{
    Task<DashboardOverview> GetOverviewAsync(AnalyticsFilter filter);
    Task<List<ActivityTimeBreakdown>> GetTimeByActivityAsync(AnalyticsFilter filter);
    Task<List<OrderEffortSummary>> GetHighEffortOrdersAsync(AnalyticsFilter filter, int top = 10);
    Task<List<AgentProductivity>> GetAgentProductivityAsync(AnalyticsFilter filter);
    Task<List<DailyTrend>> GetDailyTrendsAsync(AnalyticsFilter filter);
    Task<List<BottleneckActivity>> GetBottlenecksAsync(AnalyticsFilter filter);
}

public interface IAdminService
{
    Task<List<User>> GetUsersAsync();
    Task<User> CreateUserAsync(CreateUserRequest dto);
    Task<User?> UpdateUserAsync(UpdateUserRequest dto);
    Task<bool> DeleteUserAsync(int userId);
    Task<List<Activity>> GetActivitiesAsync();
    Task<Activity> CreateActivityAsync(CreateActivityRequest dto);
    Task<Activity?> UpdateActivityAsync(UpdateActivityRequest dto);
    Task<bool> ToggleActivityAsync(int activityId, bool isActive);
    Task<List<SubActivity>> GetSubActivitiesAsync();
    Task<SubActivity> CreateSubActivityAsync(CreateSubActivityRequest dto);
    Task<SubActivity?> UpdateSubActivityAsync(UpdateSubActivityRequest dto);
    Task<bool> ToggleSubActivityAsync(int subActivityId, bool isActive);
    Task<bool> DeleteSubActivityAsync(int subActivityId);
}

public interface IAuthService
{
    Task<LoginResponse?> LoginAsync(LoginRequest request, string? ipAddress);
    Task<User?> GetUserByIdAsync(int userId);
}

public interface IFieldEngineerService
{
    Task<List<FieldEngineer>> GetAllAsync();
    Task<List<FieldEngineer>> GetByUserIdAsync(int agentId);
    Task<FieldEngineer?> GetByIdAsync(int id);
    Task<FieldEngineer> CreateAsync(CreateFieldEngineerRequest dto);
    Task<FieldEngineer?> UpdateAsync(UpdateFieldEngineerRequest dto);
    Task<bool> ToggleAsync(int id, bool isActive);
    Task<bool> DeleteAsync(int id);
}

public interface IHoldReasonService
{
    Task<List<HoldReason>> GetAllAsync(bool includeInactive = false);
    Task<HoldReason?> GetByIdAsync(int id);
    Task<HoldReason> CreateAsync(CreateHoldReasonRequest dto);
    Task<HoldReason?> UpdateAsync(int id, UpdateHoldReasonRequest dto);
    Task<bool> ToggleAsync(int id, bool isActive);
    Task<bool> DeleteAsync(int id);
}
