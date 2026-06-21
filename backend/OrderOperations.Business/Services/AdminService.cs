using OrderOperations.Business.Repositories;
using OrderOperations.Common.DTOs;
using OrderOperations.Common.Models;

namespace OrderOperations.Business.Services;

public class AdminService : IAdminService
{
    private readonly IUserRepository _userRepo;
    private readonly IActivityRepository _activityRepo;
    private readonly ISubActivityRepository _subActivityRepo;

    public AdminService(IUserRepository userRepo, IActivityRepository activityRepo, ISubActivityRepository subActivityRepo)
    {
        _userRepo = userRepo;
        _activityRepo = activityRepo;
        _subActivityRepo = subActivityRepo;
    }

    public Task<List<User>> GetUsersAsync() => _userRepo.GetAllUsersAsync();

    public async Task<User> CreateUserAsync(CreateUserRequest dto)
    {
        var hash = BCrypt.Net.BCrypt.HashPassword(dto.Password, 11);
        return await _userRepo.CreateUserAsync(new
        {
            dto.EmployeeID, dto.FullName,
            Email = dto.Email.ToLowerInvariant(),
            PasswordHash = hash, dto.Role, dto.Department
        });
    }

    public Task<User?> UpdateUserAsync(UpdateUserRequest dto) => _userRepo.UpdateUserAsync(dto);

    public Task<bool> DeleteUserAsync(int userId) => _userRepo.DeactivateUserAsync(userId);

    public Task<List<Activity>> GetActivitiesAsync() => _activityRepo.GetAllActivitiesAsync();

    public Task<Activity> CreateActivityAsync(CreateActivityRequest dto)
        => _activityRepo.CreateActivityAsync(new { dto.Name, dto.Description, dto.DisplayOrder });

    public Task<Activity?> UpdateActivityAsync(UpdateActivityRequest dto)
        => _activityRepo.UpdateActivityAsync(new { dto.ActivityID, dto.Name, dto.Description, dto.DisplayOrder });

    public Task<bool> ToggleActivityAsync(int activityId, bool isActive)
        => _activityRepo.ToggleActivityAsync(activityId, isActive);

    public Task<List<SubActivity>> GetSubActivitiesAsync() => _subActivityRepo.GetAllAsync();

    public Task<SubActivity> CreateSubActivityAsync(CreateSubActivityRequest dto)
        => _subActivityRepo.CreateAsync(new { dto.Name, dto.Description, dto.DisplayOrder });

    public Task<SubActivity?> UpdateSubActivityAsync(UpdateSubActivityRequest dto)
        => _subActivityRepo.UpdateAsync(new { dto.SubActivityID, dto.Name, dto.Description, dto.DisplayOrder });

    public Task<bool> ToggleSubActivityAsync(int subActivityId, bool isActive)
        => _subActivityRepo.ToggleAsync(subActivityId, isActive);

    public Task<bool> DeleteSubActivityAsync(int subActivityId)
        => _subActivityRepo.DeleteAsync(subActivityId);

}
