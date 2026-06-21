using OrderOperations.Business.Repositories;
using OrderOperations.Common.DTOs;

namespace OrderOperations.Business.Services;

public class AnalyticsService : IAnalyticsService
{
    private readonly IAnalyticsRepository _repo;

    public AnalyticsService(IAnalyticsRepository repo) => _repo = repo;

    public Task<DashboardOverview> GetOverviewAsync(AnalyticsFilter filter) => _repo.GetOverviewAsync(filter);
    public Task<List<ActivityTimeBreakdown>> GetTimeByActivityAsync(AnalyticsFilter filter) => _repo.GetTimeByActivityAsync(filter);
    public Task<List<OrderEffortSummary>> GetHighEffortOrdersAsync(AnalyticsFilter filter, int top = 10) => _repo.GetHighEffortOrdersAsync(filter, top);
    public Task<List<AgentProductivity>> GetAgentProductivityAsync(AnalyticsFilter filter) => _repo.GetAgentProductivityAsync(filter);
    public Task<List<DailyTrend>> GetDailyTrendsAsync(AnalyticsFilter filter) => _repo.GetDailyTrendsAsync(filter);
    public Task<List<BottleneckActivity>> GetBottlenecksAsync(AnalyticsFilter filter) => _repo.GetBottlenecksAsync(filter);
}
