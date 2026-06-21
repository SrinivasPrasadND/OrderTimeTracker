using OrderOperations.Business.Repositories;
using OrderOperations.Common.Models;

namespace OrderOperations.Business.Services;

public class ActivityService : IActivityService
{
    private readonly IActivityRepository _repo;
    private readonly ISubActivityRepository _subRepo;

    public ActivityService(IActivityRepository repo, ISubActivityRepository subRepo)
    {
        _repo = repo;
        _subRepo = subRepo;
    }

    public Task<List<Activity>> GetActivitiesAsync() => _repo.GetActiveActivitiesAsync();
    public Task<List<SubActivity>> GetActiveSubActivitiesAsync() => _subRepo.GetActiveAsync();
}
