using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using OrderOperations.Business.Services;
using OrderOperations.Common.DTOs;
using System.Security.Claims;

namespace OrderOperations.API.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class OrdersController : ControllerBase
{
    private readonly IOrderService _orderService;

    public OrdersController(IOrderService orderService) => _orderService = orderService;

    private int CurrentUserId => int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);
    private string CurrentRole => User.FindFirstValue(ClaimTypes.Role)!;
    private bool IsManager => CurrentRole is "Manager" or "Admin";

    [HttpGet]
    public async Task<IActionResult> GetOrders([FromQuery] int page = 1, [FromQuery] int pageSize = 20,
        [FromQuery] string? search = null, [FromQuery] string? status = null, [FromQuery] string? region = null,
        [FromQuery] int? priority = null, [FromQuery] int? objective = null, [FromQuery] int? visitType = null,
        [FromQuery] int? agentId = null)
    {
        int? agentFilter = IsManager ? agentId : CurrentUserId;
        var result = await _orderService.GetOrdersPagedAsync(page, pageSize, search, status, region, agentFilter, priority, objective, visitType);
        return Ok(result);
    }

    [HttpGet("my-orders")]
    public async Task<IActionResult> GetMyOrders()
    {
        var orders = await _orderService.GetAllOrdersForAgentAsync(CurrentUserId);
        return Ok(orders);
    }

    [HttpGet("{id:int}")]
    public async Task<IActionResult> GetOrder(int id)
    {
        int? agentFilter = IsManager ? null : CurrentUserId;
        var order = await _orderService.GetOrderByIdAsync(id, agentFilter);
        return order == null ? NotFound() : Ok(order);
    }

    [HttpPost]
    public async Task<IActionResult> CreateOrder([FromBody] CreateOrderRequest dto)
    {
        if (!ModelState.IsValid) return BadRequest(ModelState);
        var order = await _orderService.CreateOrderAsync(dto, CurrentUserId);
        return CreatedAtAction(nameof(GetOrder), new { id = order.OrderID }, order);
    }

    [HttpPut("{id:int}")]
    public async Task<IActionResult> UpdateOrder(int id, [FromBody] UpdateOrderRequest dto)
    {
        if (!ModelState.IsValid) return BadRequest(ModelState);
        dto.OrderID = id;
        var order = await _orderService.UpdateOrderAsync(dto, CurrentUserId, CurrentRole);
        return order == null ? NotFound() : Ok(order);
    }

    [HttpDelete("{id:int}")]
    public async Task<IActionResult> DeleteOrder(int id)
    {
        var deleted = await _orderService.DeleteOrderAsync(id, CurrentUserId, CurrentRole);
        return deleted ? NoContent() : NotFound();
    }

    [HttpPost("{id:int}/relaunch")]
    public async Task<IActionResult> RelaunchOrder(int id, [FromBody] RelaunchOrderRequest dto)
    {
        if (!ModelState.IsValid) return BadRequest(ModelState);
        var order = await _orderService.RelaunchOrderAsync(id, dto.Status, CurrentUserId, CurrentRole);
        return order == null ? NotFound() : Ok(order);
    }

    [HttpPost("{id:int}/hold")]
    public async Task<IActionResult> HoldOrder(int id, [FromBody] HoldOrderRequest dto)
    {
        if (!ModelState.IsValid) return BadRequest(ModelState);
        var order = await _orderService.HoldOrderAsync(id, dto.OnHoldDateTime, dto.HoldReasonID, CurrentUserId, CurrentRole);
        return order == null ? NotFound() : Ok(order);
    }

    [HttpPost("{id:int}/release")]
    public async Task<IActionResult> ReleaseOrder(int id, [FromBody] ReleaseOrderRequest dto)
    {
        if (!ModelState.IsValid) return BadRequest(ModelState);
        var order = await _orderService.ReleaseOrderAsync(id, dto.Status, dto.ReleaseDateTime, CurrentUserId, CurrentRole);
        return order == null ? NotFound() : Ok(order);
    }
}
