using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using OrderOperations.Business.Services;
using OrderOperations.Common.DTOs;

namespace OrderOperations.API.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize(Policy = "ManagerOrAdmin")]
public class AnalyticsController : ControllerBase
{
    private readonly IAnalyticsService _service;

    public AnalyticsController(IAnalyticsService service) => _service = service;

    [HttpGet("overview")]
    public async Task<IActionResult> GetOverview([FromQuery] AnalyticsFilter filter)
        => Ok(await _service.GetOverviewAsync(filter));

    [HttpGet("time-by-activity")]
    public async Task<IActionResult> GetTimeByActivity([FromQuery] AnalyticsFilter filter)
        => Ok(await _service.GetTimeByActivityAsync(filter));

    [HttpGet("high-effort-orders")]
    public async Task<IActionResult> GetHighEffortOrders([FromQuery] AnalyticsFilter filter, [FromQuery] int top = 10)
        => Ok(await _service.GetHighEffortOrdersAsync(filter, top));

    [HttpGet("agent-productivity")]
    public async Task<IActionResult> GetAgentProductivity([FromQuery] AnalyticsFilter filter)
        => Ok(await _service.GetAgentProductivityAsync(filter));

    [HttpGet("daily-trends")]
    public async Task<IActionResult> GetDailyTrends([FromQuery] AnalyticsFilter filter)
        => Ok(await _service.GetDailyTrendsAsync(filter));

    [HttpGet("bottlenecks")]
    public async Task<IActionResult> GetBottlenecks([FromQuery] AnalyticsFilter filter)
        => Ok(await _service.GetBottlenecksAsync(filter));
}
