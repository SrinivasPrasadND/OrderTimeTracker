using OrderOperations.Business.Repositories;
using OrderOperations.Common.DTOs;
using OrderOperations.Common.Models;

namespace OrderOperations.Business.Services;

public class AuthService : IAuthService
{
    private readonly IUserRepository _userRepo;
    private readonly IJwtHelper _jwtHelper;

    public AuthService(IUserRepository userRepo, IJwtHelper jwtHelper)
    {
        _userRepo = userRepo;
        _jwtHelper = jwtHelper;
    }

    public async Task<LoginResponse?> LoginAsync(LoginRequest request, string? ipAddress)
    {
        var user = await _userRepo.GetByEmailAsync(request.Email);

        if (user == null || !BCrypt.Net.BCrypt.Verify(request.Password, user.PasswordHash))
            return null;

        await _userRepo.UpdateLastLoginAsync(user.UserID, DateTime.UtcNow);

        var token = _jwtHelper.GenerateToken(user);

        return new LoginResponse(token, user.FullName, user.Email, user.Role, user.UserID, user.EmployeeID);
    }

    public Task<User?> GetUserByIdAsync(int userId) => _userRepo.GetByIdAsync(userId);
}
