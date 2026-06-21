using Dapper;
using OrderOperations.Business.Repositories;
using OrderOperations.Common.Models;

namespace OrderOperations.Repository;

public class ActivityRepository : IActivityRepository
{
    private readonly DapperContext _db;

    public ActivityRepository(DapperContext db) => _db = db;

    public async Task<List<Activity>> GetActiveActivitiesAsync()
    {
        using var conn = _db.CreateConnection();
        var activities = (await conn.QueryAsync<Activity>(
            "SELECT * FROM Activities WHERE IsActive=1 ORDER BY DisplayOrder")).ToList();
        return activities;
    }

    public async Task<List<Activity>> GetAllActivitiesAsync()
    {
        using var conn = _db.CreateConnection();
        var activities = (await conn.QueryAsync<Activity>("SELECT * FROM Activities ORDER BY DisplayOrder")).ToList();
        return activities;
    }

    public async Task<Activity> CreateActivityAsync(object parameters)
    {
        using var conn = _db.CreateConnection();
        var id = await conn.ExecuteScalarAsync<int>(
            "INSERT INTO Activities (Name,Description,DisplayOrder) VALUES (@Name,@Description,@DisplayOrder); SELECT CAST(SCOPE_IDENTITY() AS INT);",
            parameters);
        return (await conn.QuerySingleAsync<Activity>("SELECT * FROM Activities WHERE ActivityID=@id", new { id }));
    }

    public async Task<Activity?> UpdateActivityAsync(object parameters)
    {
        using var conn = _db.CreateConnection();
        var rows = await conn.ExecuteAsync(
            "UPDATE Activities SET Name=@Name, Description=@Description, DisplayOrder=@DisplayOrder WHERE ActivityID=@ActivityID",
            parameters);
        if (rows == 0) return null;
        return await conn.QuerySingleAsync<Activity>("SELECT * FROM Activities WHERE ActivityID=@ActivityID", parameters);
    }

    public async Task<bool> ToggleActivityAsync(int activityId, bool isActive)
    {
        using var conn = _db.CreateConnection();
        var rows = await conn.ExecuteAsync(
            "UPDATE Activities SET IsActive=@isActive WHERE ActivityID=@activityId",
            new { isActive, activityId });
        return rows > 0;
    }
}
