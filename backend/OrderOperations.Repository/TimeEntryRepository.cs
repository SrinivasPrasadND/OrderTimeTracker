using Dapper;
using OrderOperations.Business.Repositories;
using OrderOperations.Common.Models;

namespace OrderOperations.Repository;

public class TimeEntryRepository : ITimeEntryRepository
{
    private readonly DapperContext _db;

    public TimeEntryRepository(DapperContext db) => _db = db;

    public async Task<List<TimeEntry>> GetEntriesAsync(int? agentId, int? orderId, DateTime? from, DateTime? to)
    {
        using var conn = _db.CreateConnection();
        const string sql = @"SELECT te.EntryID, te.OrderID, te.AgentID, te.ActivityID, te.SubActivityID,
                           te.WorkDescription, te.EntryDate, te.StartTime, te.StopTime,
                           COALESCE(te.DurationMinutes,
                               CASE WHEN te.StopTime IS NOT NULL
                                    THEN DATEDIFF(MINUTE, te.StartTime, te.StopTime)
                                    ELSE NULL END) AS DurationMinutes,
                           te.IsPaused, te.PauseReason, te.TotalPausedMins, te.Notes,
                           te.IsEdited, te.EditReason, te.CreatedAt, te.UpdatedAt,
                           o.OrderNumber, o.ClientName, u.FullName AS AgentName,
                           a.Name AS ActivityName, sa.Name AS SubActivityName
                    FROM TimeEntries te
                    INNER JOIN Orders o ON te.OrderID = o.OrderID
                    INNER JOIN Users u ON te.AgentID = u.UserID
                    INNER JOIN Activities a ON te.ActivityID = a.ActivityID
                    LEFT  JOIN SubActivities sa ON te.SubActivityID = sa.SubActivityID
                    WHERE (@AgentID IS NULL OR te.AgentID = @AgentID)
                      AND (@OrderID IS NULL OR te.OrderID = @OrderID)
                      AND (@From IS NULL OR te.EntryDate >= @From)
                      AND (@To IS NULL OR te.EntryDate <= @To)
                    ORDER BY te.EntryDate DESC, te.StartTime DESC";
        var result = await conn.QueryAsync<TimeEntry>(sql, new { AgentID = agentId, OrderID = orderId, From = from, To = to });
        return result.ToList();
    }

    public async Task<int> InsertEntryAsync(object parameters)
    {
        using var conn = _db.CreateConnection();
        const string sql = @"INSERT INTO TimeEntries 
                    (OrderID,AgentID,ActivityID,SubActivityID,WorkDescription,EntryDate,StartTime,StopTime,DurationMinutes,Notes)
                    VALUES (@OrderID,@AgentID,@ActivityID,@SubActivityID,@WorkDescription,@EntryDate,@StartTime,@StopTime,@DurationMinutes,@Notes);
                    SELECT CAST(SCOPE_IDENTITY() AS INT);";
        return await conn.ExecuteScalarAsync<int>(sql, parameters);
    }

    public async Task<TimeEntry?> GetEntryByIdRawAsync(int entryId, int? agentId)
    {
        using var conn = _db.CreateConnection();
        var sql = agentId.HasValue
            ? "SELECT * FROM TimeEntries WHERE EntryID=@entryId AND AgentID=@agentId"
            : "SELECT * FROM TimeEntries WHERE EntryID=@entryId";
        return await conn.QuerySingleOrDefaultAsync<TimeEntry>(sql, new { entryId, agentId });
    }

    public async Task UpdateEntryAsync(object parameters)
    {
        using var conn = _db.CreateConnection();
        await conn.ExecuteAsync(@"
            UPDATE TimeEntries SET
                OrderID=@OrderID, ActivityID=@ActivityID, SubActivityID=@SubActivityID,
                WorkDescription=@WorkDescription, EntryDate=@EntryDate, StartTime=@StartTime,
                StopTime=@StopTime, DurationMinutes=@DurationMinutes, Notes=@Notes,
                IsEdited=1, EditReason=@EditReason, UpdatedAt=GETUTCDATE()
            WHERE EntryID=@EntryID", parameters);
    }

    public async Task<bool> DeleteEntryAsync(int entryId, int? agentId)
    {
        using var conn = _db.CreateConnection();
        var sql = agentId.HasValue
            ? "DELETE FROM TimeEntries WHERE EntryID=@entryId AND AgentID=@agentId"
            : "DELETE FROM TimeEntries WHERE EntryID=@entryId";
        var rows = await conn.ExecuteAsync(sql, new { entryId, agentId });
        return rows > 0;
    }
}
