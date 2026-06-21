using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using OrderOperations.Business.Services;
using OrderOperations.Common.DTOs;
using System.Security.Claims;

namespace OrderOperations.API.Controllers;

[ApiController]
[Route("api/time-entries")]
[Authorize]
public class TimeEntriesController : ControllerBase
{
    private readonly ITimeEntryService _timeEntryService;
    private readonly ITimerSessionService _timerService;
    private readonly IActivityService _activityService;

    public TimeEntriesController(
        ITimeEntryService timeEntryService,
        ITimerSessionService timerService,
        IActivityService activityService)
    {
        _timeEntryService = timeEntryService;
        _timerService = timerService;
        _activityService = activityService;
    }

    private int CurrentUserId => int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);
    private string CurrentRole => User.FindFirstValue(ClaimTypes.Role)!;
    private bool IsManager => CurrentRole is "Manager" or "Admin";

    // ─── Activities (taxonomy) ────────────────────────────────────────────────
    [HttpGet("activities")]
    public async Task<IActionResult> GetActivities()
        => Ok(await _activityService.GetActivitiesAsync());

    [HttpGet("subactivities")]
    public async Task<IActionResult> GetSubActivities()
        => Ok(await _activityService.GetActiveSubActivitiesAsync());

    // ─── Time entries ─────────────────────────────────────────────────────────
    [HttpGet]
    public async Task<IActionResult> GetEntries(
        [FromQuery] int? orderId, [FromQuery] DateTime? from, [FromQuery] DateTime? to)
    {
        int? agentFilter = IsManager ? null : CurrentUserId;
        var entries = await _timeEntryService.GetEntriesAsync(agentFilter, orderId, from, to);
        return Ok(entries);
    }

    [HttpGet("weekly")]
    public async Task<IActionResult> GetWeekly([FromQuery] DateTime? weekStart)
    {
        // Default to Monday of current week
        var start = weekStart ?? GetMondayOfWeek(DateTime.UtcNow);
        var entries = await _timeEntryService.GetWeeklyEntriesAsync(CurrentUserId, start);
        return Ok(new { weekStart = start.ToString("yyyy-MM-dd"), entries });
    }

    [HttpPost]
    public async Task<IActionResult> CreateEntry([FromBody] CreateTimeEntryRequest dto)
    {
        if (!ModelState.IsValid) return BadRequest(ModelState);
        var entry = await _timeEntryService.CreateEntryAsync(dto, CurrentUserId);
        return CreatedAtAction(null, entry);
    }

    [HttpPut("{id:int}")]
    public async Task<IActionResult> UpdateEntry(int id, [FromBody] UpdateTimeEntryRequest dto)
    {
        if (!ModelState.IsValid) return BadRequest(ModelState);
        dto.EntryID = id;
        var entry = await _timeEntryService.UpdateEntryAsync(dto, CurrentUserId, CurrentRole);
        return entry == null ? NotFound() : Ok(entry);
    }

    [HttpDelete("{id:int}")]
    public async Task<IActionResult> DeleteEntry(int id)
    {
        var deleted = await _timeEntryService.DeleteEntryAsync(id, CurrentUserId, CurrentRole);
        return deleted ? NoContent() : NotFound();
    }

    // ─── Timer ────────────────────────────────────────────────────────────────
    [HttpGet("timer/active")]
    public async Task<IActionResult> GetActiveTimers()
        => Ok(await _timerService.GetActiveTimersAsync(CurrentUserId));

    [HttpPost("timer/start")]
    public async Task<IActionResult> StartTimer([FromBody] StartTimerRequest dto)
    {
        if (!ModelState.IsValid) return BadRequest(ModelState);
        var session = await _timerService.StartTimerAsync(dto, CurrentUserId);
        return Ok(session);
    }

    [HttpPost("timer/{sessionId:int}/pause")]
    public async Task<IActionResult> PauseTimer(int sessionId)
    {
        var session = await _timerService.PauseTimerAsync(sessionId, CurrentUserId);
        return session == null ? NotFound(new { message = "No running timer found." }) : Ok(session);
    }

    [HttpPost("timer/{sessionId:int}/resume")]
    public async Task<IActionResult> ResumeTimer(int sessionId)
    {
        var session = await _timerService.ResumeTimerAsync(sessionId, CurrentUserId);
        return session == null ? NotFound(new { message = "No paused timer found." }) : Ok(session);
    }

    [HttpPost("timer/{sessionId:int}/stop")]
    public async Task<IActionResult> StopTimer(int sessionId, [FromBody] StopTimerRequest dto)
    {
        var entry = await _timerService.StopTimerAsync(sessionId, CurrentUserId, dto);
        return entry == null ? NotFound(new { message = "No active timer found." }) : Ok(entry);
    }

    [HttpDelete("timer/{sessionId:int}")]
    public async Task<IActionResult> DiscardTimer(int sessionId)
    {
        var deleted = await _timerService.DiscardTimerAsync(sessionId, CurrentUserId);
        return deleted ? NoContent() : NotFound();
    }

    private static DateTime GetMondayOfWeek(DateTime date)
    {
        int diff = (7 + (date.DayOfWeek - DayOfWeek.Monday)) % 7;
        return date.AddDays(-diff).Date;
    }
}
