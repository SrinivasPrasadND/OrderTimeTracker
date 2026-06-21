using OrderOperations.Business.Repositories;
using OrderOperations.Common.DTOs;
using OrderOperations.Common.Models;

namespace OrderOperations.Business.Services;

public class TimeEntryService : ITimeEntryService
{
    private readonly ITimeEntryRepository _repo;

    public TimeEntryService(ITimeEntryRepository repo) => _repo = repo;

    public Task<List<TimeEntry>> GetEntriesAsync(int? agentId, int? orderId, DateTime? from, DateTime? to)
        => _repo.GetEntriesAsync(agentId, orderId, from, to);

    public async Task<List<TimeEntry>> GetWeeklyEntriesAsync(int agentId, DateTime weekStart)
    {
        var weekEnd = weekStart.AddDays(6);
        return await _repo.GetEntriesAsync(agentId, null, weekStart, weekEnd);
    }

    public async Task<TimeEntry> CreateEntryAsync(CreateTimeEntryRequest dto, int agentId)
    {
        int? duration = dto.StopTime.HasValue
            ? (int)(dto.StopTime.Value - dto.StartTime).TotalMinutes
            : dto.DurationMinutes;

        var id = await _repo.InsertEntryAsync(new
        {
            dto.OrderID, AgentID = agentId, dto.ActivityID, dto.SubActivityID,
            dto.WorkDescription, dto.EntryDate, dto.StartTime, dto.StopTime,
            DurationMinutes = duration, dto.Notes
        });

        var entries = await _repo.GetEntriesAsync(null, null, null, null);
        return entries.First(e => e.EntryID == id);
    }

    public async Task<TimeEntry?> UpdateEntryAsync(UpdateTimeEntryRequest dto, int agentId, string role)
    {
        int? agentFilter = role == "Agent" ? agentId : null;
        var existing = await _repo.GetEntryByIdRawAsync(dto.EntryID, agentFilter);
        if (existing == null) return null;

        int? duration = dto.StopTime.HasValue
            ? (int)(dto.StopTime.Value - dto.StartTime).TotalMinutes
            : dto.DurationMinutes;

        await _repo.UpdateEntryAsync(new
        {
            dto.OrderID, dto.ActivityID, dto.SubActivityID, dto.WorkDescription,
            dto.EntryDate, dto.StartTime, dto.StopTime, DurationMinutes = duration,
            dto.Notes, dto.EditReason, dto.EntryID
        });

        var entries = await _repo.GetEntriesAsync(null, null, null, null);
        return entries.FirstOrDefault(e => e.EntryID == dto.EntryID);
    }

    public Task<bool> DeleteEntryAsync(int entryId, int agentId, string role)
    {
        int? agentFilter = role == "Agent" ? agentId : null;
        return _repo.DeleteEntryAsync(entryId, agentFilter);
    }
}
