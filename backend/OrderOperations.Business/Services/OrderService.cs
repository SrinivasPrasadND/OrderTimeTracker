using OrderOperations.Business.Repositories;
using OrderOperations.Common.DTOs;
using OrderOperations.Common.Models;

namespace OrderOperations.Business.Services;

public class OrderService : IOrderService
{
    private readonly IOrderRepository _repo;

    public OrderService(IOrderRepository repo) => _repo = repo;

    public Task<List<Order>> GetOrdersAsync(int? agentId) => _repo.GetOrdersAsync(agentId);

    public Task<List<Order>> GetAllOrdersForAgentAsync(int agentId) => _repo.GetAllOrdersForAgentAsync(agentId);

    public Task<Order?> GetOrderByIdAsync(int orderId, int? agentId) => _repo.GetOrderByIdAsync(orderId, agentId);

    public async Task<Order> CreateOrderAsync(CreateOrderRequest dto, int agentId)
    {
        var year = DateTime.UtcNow.Year;
        string orderNumber;
        if (!string.IsNullOrWhiteSpace(dto.OrderNumber))
        {
            orderNumber = dto.OrderNumber.Trim();
        }
        else
        {
            var count = await _repo.GetOrderCountForYearAsync(year);
            orderNumber = $"ORD-{year}-{(count + 1):D4}";
        }

        var id = await _repo.InsertOrderAsync(new
        {
            OrderNumber = orderNumber,
            AgentID = agentId,
            dto.ClientName, dto.Location, dto.Region,
            VisitType = dto.VisitType.HasValue ? (int?)dto.VisitType.Value : null,
            dto.DueDate, dto.ScheduledDate, dto.Status, dto.Priority,
            dto.Notes,
            dto.TIV, dto.RelaunchedCount,
            Objective = dto.Objective.HasValue ? (int?)dto.Objective.Value : null,
            FEId = dto.FEId
        });

        return (await _repo.GetOrderByIdAsync(id, null))!;
    }

    public async Task<Order?> UpdateOrderAsync(UpdateOrderRequest dto, int agentId, string role)
    {
        var existing = role == "Agent"
            ? await _repo.GetOrderByIdAsync(dto.OrderID, agentId)
            : await _repo.GetOrderByIdAsync(dto.OrderID, null);

        if (existing == null) return null;

        await _repo.UpdateOrderAsync(new
        {
            dto.OrderID, dto.ClientName, dto.Location, dto.Region,
            VisitType = dto.VisitType.HasValue ? (int?)dto.VisitType.Value : null,
            dto.DueDate, dto.ScheduledDate, dto.Status, dto.Priority,
            dto.Notes,
            dto.TIV, dto.RelaunchedCount,
            Objective = dto.Objective.HasValue ? (int?)dto.Objective.Value : null,
            FEId = dto.FEId
        });

        return await _repo.GetOrderByIdAsync(dto.OrderID, null);
    }

    public async Task<bool> DeleteOrderAsync(int orderId, int agentId, string role)
    {
        var existing = role == "Agent"
            ? await _repo.GetOrderByIdAsync(orderId, agentId)
            : await _repo.GetOrderByIdAsync(orderId, null);

        if (existing == null) return false;

        return await _repo.DeleteOrderAsync(orderId);
    }

    public async Task<Order?> RelaunchOrderAsync(int orderId, string newStatus, int agentId, string role)
    {
        int? agentFilter = role == "Agent" ? agentId : null;
        var existing = await _repo.GetOrderByIdAsync(orderId, agentFilter);
        if (existing == null) return null;

        await _repo.RelaunchOrderAsync(orderId, newStatus);
        return await _repo.GetOrderByIdAsync(orderId, null);
    }

    public async Task<Order?> HoldOrderAsync(int orderId, DateTime onHoldDateTime, int? holdReasonId, int agentId, string role)
    {
        int? agentFilter = role == "Agent" ? agentId : null;
        var existing = await _repo.GetOrderByIdAsync(orderId, agentFilter);
        if (existing == null) return null;

        await _repo.HoldOrderAsync(orderId, onHoldDateTime, holdReasonId);
        return await _repo.GetOrderByIdAsync(orderId, null);
    }

    public async Task<Order?> ReleaseOrderAsync(int orderId, string newStatus, DateTime releaseDateTime, int agentId, string role)
    {
        int? agentFilter = role == "Agent" ? agentId : null;
        var existing = await _repo.GetOrderByIdAsync(orderId, agentFilter);
        if (existing == null) return null;

        var holdActivityId = await _repo.GetHoldActivityIdAsync();

        if (existing.OnHoldDateTime.HasValue && holdActivityId.HasValue)
        {
            var startTime = existing.OnHoldDateTime.Value;
            var durationMinutes = (int)Math.Round((releaseDateTime - startTime).TotalMinutes);
            if (durationMinutes < 0) durationMinutes = 0;

            await _repo.InsertHoldTimeEntryAsync(new
            {
                OrderID = orderId,
                AgentID = existing.AgentID,
                ActivityID = holdActivityId.Value,
                StartTime = startTime,
                StopTime = releaseDateTime,
                DurationMinutes = durationMinutes
            });
        }

        await _repo.UpdateOrderStatusAsync(orderId, newStatus);
        return await _repo.GetOrderByIdAsync(orderId, null);
    }

    public Task<PagedResult<Order>> GetOrdersPagedAsync(
        int page, int pageSize, string? search, string? status, string? region, int? agentId,
        int? priority = null, int? objective = null, int? visitType = null)
        => _repo.GetOrdersPagedAsync(page, pageSize, search, status, region, agentId, priority, objective, visitType);
}
