using Dapper;
using OrderOperations.Business.Repositories;
using OrderOperations.Common.DTOs;
using OrderOperations.Common.Models;

namespace OrderOperations.Repository;

public class UserRepository : IUserRepository
{
    private readonly DapperContext _db;

    public UserRepository(DapperContext db) => _db = db;

    public async Task<User?> GetByEmailAsync(string email)
    {
        using var conn = _db.CreateConnection();
        return await conn.QuerySingleOrDefaultAsync<User>(
            "SELECT * FROM Users WHERE Email = @Email AND IsActive = 1",
            new { Email = email.ToLowerInvariant() });
    }

    public async Task<User?> GetByIdAsync(int userId)
    {
        using var conn = _db.CreateConnection();
        return await conn.QuerySingleOrDefaultAsync<User>(
            "SELECT UserID, EmployeeID, FullName, Email, Role, Department, IsActive, CreatedAt, LastLoginAt FROM Users WHERE UserID = @userId",
            new { userId });
    }

    public async Task UpdateLastLoginAsync(int userId, DateTime now)
    {
        using var conn = _db.CreateConnection();
        await conn.ExecuteAsync(
            "UPDATE Users SET LastLoginAt = @Now WHERE UserID = @UserID",
            new { Now = now, UserID = userId });
    }

    public async Task<List<User>> GetAllUsersAsync()
    {
        using var conn = _db.CreateConnection();
        var result = await conn.QueryAsync<User>(
            "SELECT UserID,EmployeeID,FullName,Email,Role,Department,IsActive,CreatedAt,LastLoginAt FROM Users ORDER BY Role,FullName");
        return result.ToList();
    }

    public async Task<User> CreateUserAsync(object parameters)
    {
        using var conn = _db.CreateConnection();
        var sql = @"INSERT INTO Users (EmployeeID,FullName,Email,PasswordHash,Role,Department)
                    VALUES (@EmployeeID,@FullName,@Email,@PasswordHash,@Role,@Department);
                    SELECT CAST(SCOPE_IDENTITY() AS INT);";
        var id = await conn.ExecuteScalarAsync<int>(sql, parameters);
        return (await conn.QuerySingleAsync<User>(
            "SELECT UserID,EmployeeID,FullName,Email,Role,Department,IsActive,CreatedAt FROM Users WHERE UserID=@id",
            new { id }));
    }

    public async Task<User?> UpdateUserAsync(UpdateUserRequest dto)
    {
        using var conn = _db.CreateConnection();
        var rows = await conn.ExecuteAsync(@"
            UPDATE Users SET FullName=@FullName, Email=@Email, Role=@Role, Department=@Department, IsActive=@IsActive
            WHERE UserID=@UserID", dto);
        if (rows == 0) return null;
        return await conn.QuerySingleOrDefaultAsync<User>(
            "SELECT UserID,EmployeeID,FullName,Email,Role,Department,IsActive,CreatedAt FROM Users WHERE UserID=@UserID",
            new { dto.UserID });
    }

    public async Task<bool> DeactivateUserAsync(int userId)
    {
        using var conn = _db.CreateConnection();
        var rows = await conn.ExecuteAsync(
            "UPDATE Users SET IsActive=0 WHERE UserID=@userId AND Role != 'Admin'",
            new { userId });
        return rows > 0;
    }

}
