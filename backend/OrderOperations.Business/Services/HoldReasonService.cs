using OrderOperations.Business.Repositories;
using OrderOperations.Common.DTOs;
using OrderOperations.Common.Models;

namespace OrderOperations.Business.Services;

public class HoldReasonService : IHoldReasonService
{
    private readonly IHoldReasonRepository _repo;

    public HoldReasonService(IHoldReasonRepository repo) => _repo = repo;

    public Task<List<HoldReason>> GetAllAsync(bool includeInactive = false) => _repo.GetAllAsync(includeInactive);

    public Task<HoldReason?> GetByIdAsync(int id) => _repo.GetByIdAsync(id);

    public async Task<HoldReason> CreateAsync(CreateHoldReasonRequest dto)
    {
        var id = await _repo.CreateAsync(new { dto.Name, dto.Description });
        return (await _repo.GetByIdAsync(id))!;
    }

    public async Task<HoldReason?> UpdateAsync(int id, UpdateHoldReasonRequest dto)
    {
        var rows = await _repo.UpdateAsync(id, new { dto.Name, dto.Description, id });
        return rows == 0 ? null : await _repo.GetByIdAsync(id);
    }

    public Task<bool> ToggleAsync(int id, bool isActive) => _repo.ToggleAsync(id, isActive);

    public Task<bool> DeleteAsync(int id) => _repo.DeleteAsync(id);
}
