using Dapper;
using OrderOperations.Business.Repositories;
using OrderOperations.Common.DTOs;

namespace OrderOperations.Repository;

public class AnalyticsRepository : IAnalyticsRepository
{
    private readonly DapperContext _db;

    public AnalyticsRepository(DapperContext db) => _db = db;

    private static string BuildOrdersWhereClause(AnalyticsFilter f)
    {
        var clauses = new List<string> { "1=1" };
        if (f.FromDate.HasValue)                clauses.Add("CAST(CreatedAt AS DATE) >= @FromDate");
        if (f.ToDate.HasValue)                  clauses.Add("CAST(CreatedAt AS DATE) <= @ToDate");
        if (f.AgentID.HasValue)                 clauses.Add("AgentID = @AgentID");
        if (!string.IsNullOrEmpty(f.Region))    clauses.Add("Region = @Region");
        if (f.VisitType.HasValue)               clauses.Add("VisitType = @VisitType");
        return "WHERE " + string.Join(" AND ", clauses);
    }

    private static string BuildWhereClause(AnalyticsFilter f, string teAlias = "te", string oAlias = "o")
    {
        var clauses = new List<string> { "1=1" };
        if (f.FromDate.HasValue)    clauses.Add($"CAST({oAlias}.CreatedAt AS DATE) >= @FromDate");
        if (f.ToDate.HasValue)      clauses.Add($"CAST({oAlias}.CreatedAt AS DATE) <= @ToDate");
        if (f.AgentID.HasValue)     clauses.Add($"{teAlias}.AgentID = @AgentID");
        if (f.ActivityID.HasValue)  clauses.Add($"{teAlias}.ActivityID = @ActivityID");
        if (!string.IsNullOrEmpty(f.Region))    clauses.Add($"{oAlias}.Region = @Region");
        if (f.VisitType.HasValue)               clauses.Add($"{oAlias}.VisitType = @VisitType");
        return "WHERE " + string.Join(" AND ", clauses);
    }

    public async Task<DashboardOverview> GetOverviewAsync(AnalyticsFilter filter)
    {
        using var conn = _db.CreateConnection();
        var where = BuildWhereClause(filter);
        var ordersWhere = BuildOrdersWhereClause(filter);

        var totalOrders = await conn.ExecuteScalarAsync<int>(
            $"SELECT COUNT(*) FROM Orders {ordersWhere}", filter);
        var activeOrders = await conn.ExecuteScalarAsync<int>(
            $"SELECT COUNT(*) FROM Orders {ordersWhere} AND Status NOT IN ('Completed','On Hold','Cancelled')", filter);
        var completedOrders = await conn.ExecuteScalarAsync<int>(
            $"SELECT COUNT(*) FROM Orders {ordersWhere} AND Status='Completed'", filter);
        var onHoldOrders = await conn.ExecuteScalarAsync<int>(
            $"SELECT COUNT(*) FROM Orders {ordersWhere} AND Status='On Hold'", filter);
        var totalAgents = await conn.ExecuteScalarAsync<int>(
            "SELECT COUNT(*) FROM Users WHERE Role='Agent' AND IsActive=1");
        var totalTime = await conn.ExecuteScalarAsync<int>(
            $"SELECT ISNULL(SUM(te.DurationMinutes),0) FROM TimeEntries te INNER JOIN Orders o ON te.OrderID=o.OrderID {where}", filter);
        var totalEntries = await conn.ExecuteScalarAsync<int>(
            $"SELECT COUNT(*) FROM TimeEntries te INNER JOIN Orders o ON te.OrderID=o.OrderID {where}", filter);

        return new DashboardOverview
        {
            TotalOrders = totalOrders,
            ActiveOrders = activeOrders,
            CompletedOrders = completedOrders,
            OnHoldOrders = onHoldOrders,
            TotalAgents = totalAgents,
            TotalTimeMinutes = totalTime,
            TotalEntries = totalEntries,
            AvgTimePerOrderMinutes = totalOrders > 0 ? Math.Round((double)totalTime / totalOrders, 1) : 0
        };
    }

    public async Task<List<ActivityTimeBreakdown>> GetTimeByActivityAsync(AnalyticsFilter filter)
    {
        using var conn = _db.CreateConnection();
        var where = BuildWhereClause(filter);
        var sql = $@"SELECT a.Name AS ActivityName,
                            SUM(te.DurationMinutes) AS TotalMinutes,
                            COUNT(*) AS EntryCount,
                            AVG(CAST(te.DurationMinutes AS FLOAT)) AS AvgMinutes
                     FROM TimeEntries te
                     INNER JOIN Orders o ON te.OrderID = o.OrderID
                     INNER JOIN Activities a ON te.ActivityID = a.ActivityID
                     {where}
                     GROUP BY a.ActivityID, a.Name
                     ORDER BY TotalMinutes DESC";

        var items = (await conn.QueryAsync<ActivityTimeBreakdown>(sql, filter)).ToList();
        var total = items.Sum(i => i.TotalMinutes);
        foreach (var item in items)
            item.Percentage = total > 0 ? Math.Round((double)item.TotalMinutes / total * 100, 1) : 0;
        return items;
    }

    public async Task<List<OrderEffortSummary>> GetHighEffortOrdersAsync(AnalyticsFilter filter, int top)
    {
        using var conn = _db.CreateConnection();
        var simpleWhere = "WHERE 1=1";
        if (filter.FromDate.HasValue)                simpleWhere += " AND CAST(o.CreatedAt AS DATE) >= @FromDate";
        if (filter.ToDate.HasValue)                  simpleWhere += " AND CAST(o.CreatedAt AS DATE) <= @ToDate";
        if (filter.AgentID.HasValue)                 simpleWhere += " AND o.AgentID = @AgentID";
        if (!string.IsNullOrEmpty(filter.Region))    simpleWhere += " AND o.Region = @Region";
        if (filter.VisitType.HasValue)               simpleWhere += " AND o.VisitType = @VisitType";

        var sql = $@"SELECT TOP (@top) o.OrderID, o.OrderNumber, o.ClientName, u.FullName AS AgentName,
                             o.Region, o.VisitType, o.Status,
                             ISNULL(SUM(te.DurationMinutes),0) AS TotalMinutes,
                             COUNT(te.EntryID) AS EntryCount
                      FROM Orders o
                      INNER JOIN Users u ON o.AgentID = u.UserID
                      LEFT JOIN TimeEntries te ON o.OrderID = te.OrderID
                      {simpleWhere}
                      GROUP BY o.OrderID, o.OrderNumber, o.ClientName, u.FullName, o.Region, o.VisitType, o.Status
                      ORDER BY TotalMinutes DESC";

        var result = await conn.QueryAsync<OrderEffortSummary>(sql,
            new { top, filter.FromDate, filter.ToDate, filter.AgentID, filter.Region, filter.VisitType });
        return result.ToList();
    }

    public async Task<List<AgentProductivity>> GetAgentProductivityAsync(AnalyticsFilter filter)
    {
        using var conn = _db.CreateConnection();
        var sql = @"SELECT u.UserID AS AgentID, u.FullName AS AgentName,
                           COUNT(DISTINCT te.OrderID) AS OrderCount,
                           ISNULL(SUM(te.DurationMinutes),0) AS TotalMinutes,
                           COUNT(te.EntryID) AS EntryCount,
                           CASE WHEN COUNT(DISTINCT te.OrderID) > 0
                                THEN CAST(SUM(te.DurationMinutes) AS FLOAT) / COUNT(DISTINCT te.OrderID)
                                ELSE 0 END AS AvgMinutesPerOrder
                    FROM Users u
                    LEFT JOIN (
                        SELECT te.AgentID, te.DurationMinutes, te.OrderID, te.EntryID
                        FROM TimeEntries te
                        INNER JOIN Orders o ON te.OrderID = o.OrderID
                        WHERE (@FromDate IS NULL OR CAST(o.CreatedAt AS DATE) >= @FromDate)
                          AND (@ToDate   IS NULL OR CAST(o.CreatedAt AS DATE) <= @ToDate)
                    ) te ON u.UserID = te.AgentID
                    WHERE u.Role = 'Agent' AND u.IsActive = 1
                      AND (@AgentID IS NULL OR u.UserID = @AgentID)
                    GROUP BY u.UserID, u.FullName
                    ORDER BY TotalMinutes DESC";

        var result = await conn.QueryAsync<AgentProductivity>(sql,
            new { filter.FromDate, filter.ToDate, filter.AgentID });
        return result.ToList();
    }

    public async Task<List<DailyTrend>> GetDailyTrendsAsync(AnalyticsFilter filter)
    {
        using var conn = _db.CreateConnection();
        var sql = @"SELECT CONVERT(NVARCHAR(10), te.EntryDate, 120) AS Date,
                           ISNULL(SUM(te.DurationMinutes),0) AS TotalMinutes,
                           COUNT(*) AS EntryCount,
                           COUNT(DISTINCT te.OrderID) AS OrderCount
                    FROM TimeEntries te
                    INNER JOIN Orders o ON te.OrderID = o.OrderID
                    WHERE (@FromDate IS NULL OR CAST(o.CreatedAt AS DATE) >= @FromDate)
                      AND (@ToDate   IS NULL OR CAST(o.CreatedAt AS DATE) <= @ToDate)
                      AND (@AgentID  IS NULL OR te.AgentID = @AgentID)
                    GROUP BY te.EntryDate
                    ORDER BY te.EntryDate";
        var result = await conn.QueryAsync<DailyTrend>(sql,
            new { filter.FromDate, filter.ToDate, filter.AgentID });
        return result.ToList();
    }

    public async Task<List<BottleneckActivity>> GetBottlenecksAsync(AnalyticsFilter filter)
    {
        using var conn = _db.CreateConnection();
        var sql = @"SELECT a.Name AS ActivityName,
                            COUNT(*) AS EntryCount,
                            MAX(te.DurationMinutes) AS MaxMinutes,
                            AVG(CAST(te.DurationMinutes AS FLOAT)) AS MedianMinutes,
                            ISNULL(STDEV(CAST(te.DurationMinutes AS FLOAT)),0) AS StdDevMinutes
                     FROM TimeEntries te
                     INNER JOIN Activities a ON te.ActivityID = a.ActivityID
                     INNER JOIN Orders o ON te.OrderID = o.OrderID
                     WHERE te.DurationMinutes IS NOT NULL
                       AND (@FromDate IS NULL OR CAST(o.CreatedAt AS DATE) >= @FromDate)
                       AND (@ToDate   IS NULL OR CAST(o.CreatedAt AS DATE) <= @ToDate)
                       AND (@AgentID  IS NULL OR te.AgentID = @AgentID)
                     GROUP BY te.ActivityID, a.Name
                     ORDER BY MedianMinutes DESC";

        var result = await conn.QueryAsync<BottleneckActivity>(sql,
            new { filter.FromDate, filter.ToDate, filter.AgentID });
        return result.ToList();
    }
}
