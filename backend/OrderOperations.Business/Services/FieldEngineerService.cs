using OrderOperations.Business.Repositories;
using OrderOperations.Common.DTOs;
using OrderOperations.Common.Models;

namespace OrderOperations.Business.Services;

public class FieldEngineerService : IFieldEngineerService
{
    private readonly IFieldEngineerRepository _repo;

    public FieldEngineerService(IFieldEngineerRepository repo) => _repo = repo;

    public Task<List<FieldEngineer>> GetAllAsync() => _repo.GetAllAsync();

    public Task<List<FieldEngineer>> GetByUserIdAsync(int agentId) => _repo.GetByUserIdAsync(agentId);

    public Task<FieldEngineer?> GetByIdAsync(int id) => _repo.GetByIdAsync(id);

    public async Task<FieldEngineer> CreateAsync(CreateFieldEngineerRequest dto)
    {
        var id = await _repo.CreateAsync(new { dto.Name, dto.Email, dto.Phone, dto.Region, dto.Notes, dto.AgentName });
        return (await _repo.GetByIdAsync(id))!;
    }

    public async Task<FieldEngineer?> UpdateAsync(UpdateFieldEngineerRequest dto)
    {
        var rows = await _repo.UpdateAsync(new { dto.Name, dto.Email, dto.Phone, dto.Region, dto.Notes, dto.IsActive, dto.FieldEngineerID, dto.AgentName });
        return rows == 0 ? null : await _repo.GetByIdAsync(dto.FieldEngineerID);
    }

    public Task<bool> DeleteAsync(int id) => _repo.DeleteAsync(id);

    public Task<bool> ToggleAsync(int id, bool isActive) => _repo.ToggleAsync(id, isActive);
}
