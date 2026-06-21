using Dapper;
using OrderOperations.Business.Repositories;
using OrderOperations.Common.DTOs;
using OrderOperations.Common.Models;

namespace OrderOperations.Repository;

public class OrderRepository : IOrderRepository
{
    private readonly DapperContext _db;

    public OrderRepository(DapperContext db) => _db = db;

    public async Task<List<Order>> GetOrdersAsync(int? agentId)
    {
        using var conn = _db.CreateConnection();
        var sql = @"SELECT o.OrderID, o.OrderNumber, o.AgentID, u.FullName AS AgentName, o.ClientName, o.Location, o.Region, o.VisitType,
                      o.DueDate, o.ScheduledDate, o.Status, o.Priority, o.Notes, o.CreatedAt, o.UpdatedAt,
                      o.TIV, o.RelaunchedCount, o.Objective, o.OnHoldDateTime,
                      o.HoldReasonID, hr.Name AS HoldReasonName, hr.Description AS HoldReasonDescription,
                      o.FEId, fe.Name AS FEName,
                      ISNULL((SELECT SUM(DurationMinutes) FROM TimeEntries WHERE OrderID = o.OrderID), 0) AS TotalTimeMinutes
                   FROM Orders o
                   INNER JOIN Users u ON o.AgentID = u.UserID
                   LEFT JOIN FieldEngineers fe ON o.FEId = fe.FieldEngineerID
                   LEFT JOIN HoldReasons hr ON o.HoldReasonID = hr.HoldReasonID
                   WHERE (@AgentID IS NULL OR o.AgentID = @AgentID)
                   ORDER BY o.CreatedAt DESC";
        var result = await conn.QueryAsync<Order>(sql, new { AgentID = agentId });
        return result.ToList();
    }

    public async Task<List<Order>> GetAllOrdersForAgentAsync(int agentId)
    {
        using var conn = _db.CreateConnection();
        var result = await conn.QueryAsync<Order>(
            "SELECT OrderID, OrderNumber, ClientName, Status FROM Orders WHERE AgentID = @agentId AND Status NOT IN ('Cancelled') ORDER BY DueDate DESC",
            new { agentId });
        return result.ToList();
    }

    public async Task<Order?> GetOrderByIdAsync(int orderId, int? agentId)
    {
        using var conn = _db.CreateConnection();
        return await conn.QuerySingleOrDefaultAsync<Order>(
            @"SELECT o.OrderID, o.OrderNumber, o.AgentID, u.FullName AS AgentName, o.ClientName, o.Location, o.Region, o.VisitType,
                o.DueDate, o.ScheduledDate, o.Status, o.Priority, o.Notes, o.CreatedAt, o.UpdatedAt,
                o.TIV, o.RelaunchedCount, o.Objective, o.OnHoldDateTime,
                o.HoldReasonID, hr.Name AS HoldReasonName, hr.Description AS HoldReasonDescription,
                o.FEId, fe.Name AS FEName,
                ISNULL((SELECT SUM(DurationMinutes) FROM TimeEntries WHERE OrderID = o.OrderID), 0) AS TotalTimeMinutes
              FROM Orders o
              INNER JOIN Users u ON o.AgentID = u.UserID
              LEFT JOIN FieldEngineers fe ON o.FEId = fe.FieldEngineerID
              LEFT JOIN HoldReasons hr ON o.HoldReasonID = hr.HoldReasonID
              WHERE o.OrderID = @orderId AND (@AgentID IS NULL OR o.AgentID = @AgentID)",
            new { orderId, AgentID = agentId });
    }

    public async Task<int> GetOrderCountForYearAsync(int year)
    {
        using var conn = _db.CreateConnection();
        return await conn.ExecuteScalarAsync<int>(
            "SELECT COUNT(*) FROM Orders WHERE YEAR(CreatedAt) = @year", new { year });
    }

    public async Task<int> InsertOrderAsync(object parameters)
    {
        using var conn = _db.CreateConnection();
        var sql = @"INSERT INTO Orders 
                    (OrderNumber,AgentID,ClientName,Location,Region,VisitType,DueDate,ScheduledDate,Status,Priority,Notes,TIV,RelaunchedCount,Objective,FEId)
                    VALUES (@OrderNumber,@AgentID,@ClientName,@Location,@Region,@VisitType,@DueDate,@ScheduledDate,@Status,@Priority,@Notes,@TIV,@RelaunchedCount,@Objective,@FEId);
                    SELECT CAST(SCOPE_IDENTITY() AS INT);";
        return await conn.ExecuteScalarAsync<int>(sql, parameters);
    }

    public async Task UpdateOrderAsync(object parameters)
    {
        using var conn = _db.CreateConnection();
        await conn.ExecuteAsync(@"
            UPDATE Orders SET
                ClientName=@ClientName, Location=@Location, Region=@Region, VisitType=@VisitType,
                DueDate=@DueDate, ScheduledDate=@ScheduledDate, Status=@Status, Priority=@Priority,
                Notes=@Notes, TIV=@TIV, RelaunchedCount=@RelaunchedCount, Objective=@Objective, FEId=@FEId,
                UpdatedAt=GETUTCDATE()
            WHERE OrderID=@OrderID", parameters);
    }

    public async Task<bool> DeleteOrderAsync(int orderId)
    {
        using var conn = _db.CreateConnection();
        await conn.ExecuteAsync("DELETE FROM TimeEntries WHERE OrderID = @orderId", new { orderId });
        await conn.ExecuteAsync("DELETE FROM TimerSessions WHERE OrderID = @orderId", new { orderId });
        var rows = await conn.ExecuteAsync("DELETE FROM Orders WHERE OrderID = @orderId", new { orderId });
        return rows > 0;
    }

    public async Task RelaunchOrderAsync(int orderId, string newStatus)
    {
        using var conn = _db.CreateConnection();
        await conn.ExecuteAsync(
            "UPDATE Orders SET Status = @Status, RelaunchedCount = RelaunchedCount + 1, UpdatedAt = GETUTCDATE() WHERE OrderID = @OrderID",
            new { Status = newStatus, OrderID = orderId });
    }

    public async Task HoldOrderAsync(int orderId, DateTime onHoldDateTime, int? holdReasonId)
    {
        using var conn = _db.CreateConnection();
        await conn.ExecuteAsync(
            "UPDATE Orders SET Status = 'On Hold', OnHoldDateTime = @OnHoldDateTime, HoldReasonID = @HoldReasonID, UpdatedAt = GETUTCDATE() WHERE OrderID = @OrderID",
            new { OnHoldDateTime = onHoldDateTime, HoldReasonID = holdReasonId, OrderID = orderId });
    }

    public async Task<int?> GetHoldActivityIdAsync()
    {
        using var conn = _db.CreateConnection();
        return await conn.ExecuteScalarAsync<int?>(
            "SELECT ActivityID FROM Activities WHERE Name = 'Hold'");
    }

    public async Task InsertHoldTimeEntryAsync(object parameters)
    {
        using var conn = _db.CreateConnection();
        await conn.ExecuteAsync(@"
            INSERT INTO TimeEntries
                (OrderID, AgentID, ActivityID, EntryDate, StartTime, StopTime, DurationMinutes, WorkDescription, CreatedAt, UpdatedAt)
            VALUES
                (@OrderID, @AgentID, @ActivityID, CAST(@StartTime AS DATE), @StartTime, @StopTime, @DurationMinutes, 'Order on hold', GETUTCDATE(), GETUTCDATE())",
            parameters);
    }

    public async Task UpdateOrderStatusAsync(int orderId, string status)
    {
        using var conn = _db.CreateConnection();
        await conn.ExecuteAsync(
            "UPDATE Orders SET Status = @Status, UpdatedAt = GETUTCDATE() WHERE OrderID = @OrderID",
            new { Status = status, OrderID = orderId });
    }

    public async Task<PagedResult<Order>> GetOrdersPagedAsync(
        int page, int pageSize, string? search, string? status, string? region, int? agentId,
        int? priority, int? objective, int? visitType)
    {
        using var conn = _db.CreateConnection();
        var offset = (page - 1) * pageSize;

        var where = "WHERE 1=1";
        if (!string.IsNullOrWhiteSpace(search))
            where += " AND (o.OrderNumber LIKE @search OR o.ClientName LIKE @search OR o.Location LIKE @search)";
        if (!string.IsNullOrWhiteSpace(status))
            where += " AND o.Status = @status";
        if (!string.IsNullOrWhiteSpace(region))
            where += " AND o.Region = @region";
        if (agentId.HasValue)
            where += " AND o.AgentID = @agentId";
        if (priority.HasValue)
            where += " AND o.Priority = @priority";
        if (objective.HasValue)
            where += " AND o.Objective = @objective";
        if (visitType.HasValue)
            where += " AND o.VisitType = @visitType";

        var countSql = $"SELECT COUNT(*) FROM Orders o {where}";
        var dataSql = $@"SELECT o.OrderID, o.OrderNumber, o.AgentID, u.FullName AS AgentName, o.ClientName, o.Location, o.Region,
                         o.VisitType, o.DueDate, o.ScheduledDate, o.Status, o.Priority, o.Notes,
                         o.CreatedAt, o.UpdatedAt, o.TIV, o.RelaunchedCount, o.Objective, o.OnHoldDateTime,
                         o.HoldReasonID, hr.Name AS HoldReasonName, hr.Description AS HoldReasonDescription,
                         o.FEId, fe.Name AS FEName,
                         ISNULL((SELECT SUM(DurationMinutes) FROM TimeEntries WHERE OrderID = o.OrderID),0) AS TotalTimeMinutes
                         FROM Orders o
                         INNER JOIN Users u ON o.AgentID = u.UserID
                         LEFT JOIN FieldEngineers fe ON o.FEId = fe.FieldEngineerID
                         LEFT JOIN HoldReasons hr ON o.HoldReasonID = hr.HoldReasonID
                         {where}
                         ORDER BY o.CreatedAt DESC
                         OFFSET @offset ROWS FETCH NEXT @pageSize ROWS ONLY";

        var param = new { search = $"%{search}%", status, region, agentId, offset, pageSize, priority, objective, visitType };
        var total = await conn.ExecuteScalarAsync<int>(countSql, param);
        var items = await conn.QueryAsync<Order>(dataSql, param);

        return new PagedResult<Order>
        {
            Items = items.ToList(),
            TotalCount = total,
            Page = page,
            PageSize = pageSize
        };
    }
}
