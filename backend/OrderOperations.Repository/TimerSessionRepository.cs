using Dapper;
using OrderOperations.Business.Repositories;
using OrderOperations.Common.Models;

namespace OrderOperations.Repository;

public class TimerSessionRepository : ITimerSessionRepository
{
    private readonly DapperContext _db;

    public TimerSessionRepository(DapperContext db) => _db = db;

    public async Task<List<TimerSession>> GetActiveTimersAsync(int agentId)
    {
        using var conn = _db.CreateConnection();
        var result = await conn.QueryAsync<TimerSession>(
            @"SELECT ts.*, o.OrderNumber, a.Name AS ActivityName, sa.Name AS SubActivityName
              FROM TimerSessions ts
              INNER JOIN Orders o ON ts.OrderID = o.OrderID
              INNER JOIN Activities a ON ts.ActivityID = a.ActivityID
              LEFT JOIN SubActivities sa ON ts.SubActivityID = sa.SubActivityID
              WHERE ts.AgentID = @agentId",
            new { agentId });
        return result.ToList();
    }

    public async Task<int> InsertSessionAsync(object parameters)
    {
        using var conn = _db.CreateConnection();
        return await conn.ExecuteScalarAsync<int>(
            @"INSERT INTO TimerSessions (AgentID,OrderID,ActivityID,SubActivityID,StartedAt,Status,AccumulatedPausedSeconds)
              VALUES (@AgentID,@OrderID,@ActivityID,@SubActivityID,@StartedAt,'Running',0);
              SELECT CAST(SCOPE_IDENTITY() AS INT);", parameters);
    }

    public async Task<int> PauseSessionAsync(int sessionId, int agentId, DateTime now)
    {
        using var conn = _db.CreateConnection();
        return await conn.ExecuteAsync(
            "UPDATE TimerSessions SET Status='Paused', PausedAt=@Now WHERE SessionID=@sessionId AND AgentID=@agentId AND Status='Running'",
            new { Now = now, sessionId, agentId });
    }

    public async Task<int> ResumeSessionAsync(int sessionId, int agentId)
    {
        using var conn = _db.CreateConnection();
        return await conn.ExecuteAsync(
            @"UPDATE TimerSessions
              SET Status='Running',
                  AccumulatedPausedSeconds = AccumulatedPausedSeconds + DATEDIFF(SECOND, PausedAt, GETUTCDATE()),
                  PausedAt = NULL
              WHERE SessionID=@sessionId AND AgentID=@agentId AND Status='Paused'",
            new { sessionId, agentId });
    }

    public async Task DeleteSessionAsync(int sessionId)
    {
        using var conn = _db.CreateConnection();
        await conn.ExecuteAsync("DELETE FROM TimerSessions WHERE SessionID = @sessionId", new { sessionId });
    }

    public async Task<bool> DiscardSessionAsync(int sessionId, int agentId)
    {
        using var conn = _db.CreateConnection();
        var rows = await conn.ExecuteAsync(
            "DELETE FROM TimerSessions WHERE SessionID = @sessionId AND AgentID = @agentId",
            new { sessionId, agentId });
        return rows > 0;
    }
}
