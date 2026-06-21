using Dapper;
using OrderOperations.Business.Repositories;
using OrderOperations.Common.Models;

namespace OrderOperations.Repository;

public class HoldReasonRepository : IHoldReasonRepository
{
    private readonly DapperContext _db;

    public HoldReasonRepository(DapperContext db) => _db = db;

    public async Task<List<HoldReason>> GetAllAsync(bool includeInactive)
    {
        using var conn = _db.CreateConnection();
        var sql = includeInactive
            ? "SELECT * FROM HoldReasons ORDER BY HoldReasonID"
            : "SELECT * FROM HoldReasons WHERE IsActive = 1 ORDER BY HoldReasonID";
        return (await conn.QueryAsync<HoldReason>(sql)).ToList();
    }

    public async Task<HoldReason?> GetByIdAsync(int id)
    {
        using var conn = _db.CreateConnection();
        return await conn.QuerySingleOrDefaultAsync<HoldReason>(
            "SELECT * FROM HoldReasons WHERE HoldReasonID = @id", new { id });
    }

    public async Task<int> CreateAsync(object parameters)
    {
        using var conn = _db.CreateConnection();
        return await conn.ExecuteScalarAsync<int>(
            @"INSERT INTO HoldReasons (Name, Description)
              VALUES (@Name, @Description);
              SELECT CAST(SCOPE_IDENTITY() AS INT);", parameters);
    }

    public async Task<int> UpdateAsync(int id, object parameters)
    {
        using var conn = _db.CreateConnection();
        return await conn.ExecuteAsync(
            "UPDATE HoldReasons SET Name = @Name, Description = @Description WHERE HoldReasonID = @id",
            parameters);
    }

    public async Task<bool> ToggleAsync(int id, bool isActive)
    {
        using var conn = _db.CreateConnection();
        var rows = await conn.ExecuteAsync(
            "UPDATE HoldReasons SET IsActive = @isActive WHERE HoldReasonID = @id",
            new { isActive, id });
        return rows > 0;
    }

    public async Task<bool> DeleteAsync(int id)
    {
        using var conn = _db.CreateConnection();
        var rows = await conn.ExecuteAsync(
            "DELETE FROM HoldReasons WHERE HoldReasonID = @id", new { id });
        return rows > 0;
    }
}
