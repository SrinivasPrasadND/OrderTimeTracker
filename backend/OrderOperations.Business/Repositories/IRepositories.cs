using OrderOperations.Common.DTOs;
using OrderOperations.Common.Models;

namespace OrderOperations.Business.Repositories;

public interface IOrderRepository
{
    Task<List<Order>> GetOrdersAsync(int? agentId);
    Task<List<Order>> GetAllOrdersForAgentAsync(int agentId);
    Task<Order?> GetOrderByIdAsync(int orderId, int? agentId);
    Task<int> GetOrderCountForYearAsync(int year);
    Task<int> InsertOrderAsync(object parameters);
    Task UpdateOrderAsync(object parameters);
    Task<bool> DeleteOrderAsync(int orderId);
    Task RelaunchOrderAsync(int orderId, string newStatus);
    Task HoldOrderAsync(int orderId, DateTime onHoldDateTime, int? holdReasonId);
    Task<int?> GetHoldActivityIdAsync();
    Task InsertHoldTimeEntryAsync(object parameters);
    Task UpdateOrderStatusAsync(int orderId, string status);
    Task<PagedResult<Order>> GetOrdersPagedAsync(int page, int pageSize, string? search, string? status, string? region, int? agentId, int? priority, int? objective, int? visitType);
}

public interface ITimeEntryRepository
{
    Task<List<TimeEntry>> GetEntriesAsync(int? agentId, int? orderId, DateTime? from, DateTime? to);
    Task<int> InsertEntryAsync(object parameters);
    Task<TimeEntry?> GetEntryByIdRawAsync(int entryId, int? agentId);
    Task UpdateEntryAsync(object parameters);
    Task<bool> DeleteEntryAsync(int entryId, int? agentId);
}

public interface ITimerSessionRepository
{
    Task<List<TimerSession>> GetActiveTimersAsync(int agentId);
    Task<int> InsertSessionAsync(object parameters);
    Task<int> PauseSessionAsync(int sessionId, int agentId, DateTime now);
    Task<int> ResumeSessionAsync(int sessionId, int agentId);
    Task DeleteSessionAsync(int sessionId);
    Task<bool> DiscardSessionAsync(int sessionId, int agentId);
}

public interface IActivityRepository
{
    Task<List<Activity>> GetActiveActivitiesAsync();
    Task<List<Activity>> GetAllActivitiesAsync();
    Task<Activity> CreateActivityAsync(object parameters);
    Task<Activity?> UpdateActivityAsync(object parameters);
    Task<bool> ToggleActivityAsync(int activityId, bool isActive);
}

public interface ISubActivityRepository
{
    Task<List<SubActivity>> GetAllAsync();
    Task<List<SubActivity>> GetActiveAsync();
    Task<SubActivity> CreateAsync(object parameters);
    Task<SubActivity?> UpdateAsync(object parameters);
    Task<bool> ToggleAsync(int subActivityId, bool isActive);
    Task<bool> DeleteAsync(int subActivityId);
}

public interface IUserRepository
{
    Task<User?> GetByEmailAsync(string email);
    Task<User?> GetByIdAsync(int userId);
    Task UpdateLastLoginAsync(int userId, DateTime now);
    Task<List<User>> GetAllUsersAsync();
    Task<User> CreateUserAsync(object parameters);
    Task<User?> UpdateUserAsync(UpdateUserRequest dto);
    Task<bool> DeactivateUserAsync(int userId);
}

public interface IFieldEngineerRepository
{
    Task<List<FieldEngineer>> GetAllAsync();
    Task<List<FieldEngineer>> GetByUserIdAsync(int agentId);
    Task<FieldEngineer?> GetByIdAsync(int id);
    Task<int> CreateAsync(object parameters);
    Task<int> UpdateAsync(object parameters);
    Task<bool> ToggleAsync(int id, bool isActive);
    Task<bool> DeleteAsync(int id);
}

public interface IHoldReasonRepository
{
    Task<List<HoldReason>> GetAllAsync(bool includeInactive);
    Task<HoldReason?> GetByIdAsync(int id);
    Task<int> CreateAsync(object parameters);
    Task<int> UpdateAsync(int id, object parameters);
    Task<bool> ToggleAsync(int id, bool isActive);
    Task<bool> DeleteAsync(int id);
}

public interface IAnalyticsRepository
{
    Task<DashboardOverview> GetOverviewAsync(AnalyticsFilter filter);
    Task<List<ActivityTimeBreakdown>> GetTimeByActivityAsync(AnalyticsFilter filter);
    Task<List<OrderEffortSummary>> GetHighEffortOrdersAsync(AnalyticsFilter filter, int top);
    Task<List<AgentProductivity>> GetAgentProductivityAsync(AnalyticsFilter filter);
    Task<List<DailyTrend>> GetDailyTrendsAsync(AnalyticsFilter filter);
    Task<List<BottleneckActivity>> GetBottlenecksAsync(AnalyticsFilter filter);
}
