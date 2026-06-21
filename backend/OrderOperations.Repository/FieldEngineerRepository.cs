using Dapper;
using OrderOperations.Business.Repositories;
using OrderOperations.Common.Models;

namespace OrderOperations.Repository;

public class FieldEngineerRepository : IFieldEngineerRepository
{
    private readonly DapperContext _db;

    public FieldEngineerRepository(DapperContext db) => _db = db;

    public async Task<List<FieldEngineer>> GetAllAsync()
    {
        using var conn = _db.CreateConnection();
        var result = await conn.QueryAsync<FieldEngineer>(
            "SELECT * FROM FieldEngineers ORDER BY Name");
        return result.ToList();
    }

    public async Task<List<FieldEngineer>> GetByUserIdAsync(int agentId)
    {
        using var conn = _db.CreateConnection();
        var result = await conn.QueryAsync<FieldEngineer>(
            "SELECT * FROM FieldEngineers where AgentId = @agentId ORDER BY Name", new { agentId });
        return result.ToList();
    }

    public async Task<FieldEngineer?> GetByIdAsync(int id)
    {
        using var conn = _db.CreateConnection();
        return await conn.QueryFirstOrDefaultAsync<FieldEngineer>(
            "SELECT * FROM FieldEngineers WHERE FieldEngineerID = @id", new { id });
    }

    public async Task<int> CreateAsync(object parameters)
    {
        using var conn = _db.CreateConnection();
        return await conn.ExecuteScalarAsync<int>(@"
            INSERT INTO FieldEngineers (Name, Email, Phone, Region, Notes, AgentName)
            VALUES (@Name, @Email, @Phone, @Region, @Notes, @AgentName);
            SELECT CAST(SCOPE_IDENTITY() AS INT);", parameters);
    }

    public async Task<int> UpdateAsync(object parameters)
    {
        using var conn = _db.CreateConnection();
        return await conn.ExecuteAsync(@"
            UPDATE FieldEngineers
            SET Name = @Name, Email = @Email, Phone = @Phone,
                Region = @Region, Notes = @Notes, IsActive = @IsActive, AgentName = @AgentName
            WHERE FieldEngineerID = @FieldEngineerID", parameters);
    }

    public async Task<bool> DeleteAsync(int id)
    {
        using var conn = _db.CreateConnection();
        var rows = await conn.ExecuteAsync(
            "DELETE FROM FieldEngineers WHERE FieldEngineerID = @id", new { id });
        return rows > 0;
    }

    public async Task<bool> ToggleAsync(int id, bool isActive)
    {
        using var conn = _db.CreateConnection();
        var rows = await conn.ExecuteAsync(
            "UPDATE FieldEngineers SET IsActive=@isActive WHERE FieldEngineerID=@id",
            new { isActive, id });
        return rows > 0;
    }
}
