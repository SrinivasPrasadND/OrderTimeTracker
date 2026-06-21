using OrderOperations.Business.Repositories;
using OrderOperations.Common.DTOs;
using OrderOperations.Common.Models;

namespace OrderOperations.Business.Services;

public class TimerSessionService : ITimerSessionService
{
    private readonly ITimerSessionRepository _timerRepo;
    private readonly ITimeEntryRepository _timeEntryRepo;

    public TimerSessionService(ITimerSessionRepository timerRepo, ITimeEntryRepository timeEntryRepo)
    {
        _timerRepo = timerRepo;
        _timeEntryRepo = timeEntryRepo;
    }

    public Task<List<TimerSession>> GetActiveTimersAsync(int agentId)
        => _timerRepo.GetActiveTimersAsync(agentId);

    public async Task<TimerSession> StartTimerAsync(StartTimerRequest dto, int agentId)
    {
        var id = await _timerRepo.InsertSessionAsync(new
        {
            AgentID = agentId, dto.OrderID, dto.ActivityID, dto.SubActivityID, StartedAt = DateTime.UtcNow
        });

        var timers = await _timerRepo.GetActiveTimersAsync(agentId);
        return timers.First(t => t.SessionID == id);
    }

    public async Task<TimerSession?> PauseTimerAsync(int sessionId, int agentId)
    {
        var rows = await _timerRepo.PauseSessionAsync(sessionId, agentId, DateTime.UtcNow);
        if (rows == 0) return null;

        var timers = await _timerRepo.GetActiveTimersAsync(agentId);
        return timers.FirstOrDefault(t => t.SessionID == sessionId);
    }

    public async Task<TimerSession?> ResumeTimerAsync(int sessionId, int agentId)
    {
        var rows = await _timerRepo.ResumeSessionAsync(sessionId, agentId);
        if (rows == 0) return null;

        var timers = await _timerRepo.GetActiveTimersAsync(agentId);
        return timers.FirstOrDefault(t => t.SessionID == sessionId);
    }

    public async Task<TimeEntry?> StopTimerAsync(int sessionId, int agentId, StopTimerRequest dto)
    {
        var timers = await _timerRepo.GetActiveTimersAsync(agentId);
        var session = timers.FirstOrDefault(t => t.SessionID == sessionId);
        if (session == null) return null;

        var stopTime = DateTime.UtcNow;
        int totalPausedSecs = session.AccumulatedPausedSeconds;
        if (session.Status == "Paused" && session.PausedAt.HasValue)
            totalPausedSecs += (int)(stopTime - session.PausedAt.Value).TotalSeconds;

        var durationSecs = (int)(stopTime - session.StartedAt).TotalSeconds - totalPausedSecs;
        var durationMinutes = Math.Max(0, (durationSecs + 59) / 60);

        var id = await _timeEntryRepo.InsertEntryAsync(new
        {
            session.OrderID, AgentID = agentId, session.ActivityID, session.SubActivityID,
            WorkDescription = dto.WorkDescription,
            EntryDate = session.StartedAt.Date,
            StartTime = session.StartedAt,
            StopTime = stopTime,
            DurationMinutes = durationMinutes,
            Notes = dto.Notes
        });

        await _timerRepo.DeleteSessionAsync(sessionId);

        var entries = await _timeEntryRepo.GetEntriesAsync(agentId, null, null, null);
        return entries.FirstOrDefault(e => e.EntryID == id);
    }

    public Task<bool> DiscardTimerAsync(int sessionId, int agentId)
        => _timerRepo.DiscardSessionAsync(sessionId, agentId);
}
