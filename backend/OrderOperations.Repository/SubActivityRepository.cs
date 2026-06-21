using Dapper;
using OrderOperations.Business.Repositories;
using OrderOperations.Common.Models;

namespace OrderOperations.Repository;

public class SubActivityRepository : ISubActivityRepository
{
    private readonly DapperContext _db;

    public SubActivityRepository(DapperContext db) => _db = db;

    public async Task<List<SubActivity>> GetAllAsync()
    {
        using var conn = _db.CreateConnection();
        var result = await conn.QueryAsync<SubActivity>(
            "SELECT * FROM SubActivities ORDER BY DisplayOrder, Name");
        return result.ToList();
    }

    public async Task<List<SubActivity>> GetActiveAsync()
    {
        using var conn = _db.CreateConnection();
        var result = await conn.QueryAsync<SubActivity>(
            "SELECT * FROM SubActivities WHERE IsActive=1 ORDER BY DisplayOrder, Name");
        return result.ToList();
    }

    public async Task<SubActivity> CreateAsync(object parameters)
    {
        using var conn = _db.CreateConnection();
        var id = await conn.ExecuteScalarAsync<int>(
            @"INSERT INTO SubActivities (Name, Description, DisplayOrder, IsActive)
              VALUES (@Name, @Description, @DisplayOrder, 1);
              SELECT CAST(SCOPE_IDENTITY() AS INT);",
            parameters);
        return await conn.QuerySingleAsync<SubActivity>(
            "SELECT * FROM SubActivities WHERE SubActivityID=@id", new { id });
    }

    public async Task<SubActivity?> UpdateAsync(object parameters)
    {
        using var conn = _db.CreateConnection();
        var rows = await conn.ExecuteAsync(
            @"UPDATE SubActivities
              SET Name=@Name, Description=@Description, DisplayOrder=@DisplayOrder
              WHERE SubActivityID=@SubActivityID",
            parameters);
        if (rows == 0) return null;
        return await conn.QuerySingleOrDefaultAsync<SubActivity>(
            "SELECT * FROM SubActivities WHERE SubActivityID=@SubActivityID", parameters);
    }

    public async Task<bool> ToggleAsync(int subActivityId, bool isActive)
    {
        using var conn = _db.CreateConnection();
        var rows = await conn.ExecuteAsync(
            "UPDATE SubActivities SET IsActive=@isActive WHERE SubActivityID=@subActivityId",
            new { isActive, subActivityId });
        return rows > 0;
    }

    public async Task<bool> DeleteAsync(int subActivityId)
    {
        using var conn = _db.CreateConnection();
        var rows = await conn.ExecuteAsync(
            "DELETE FROM SubActivities WHERE SubActivityID=@subActivityId",
            new { subActivityId });
        return rows > 0;
    }
}
