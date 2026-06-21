using ClosedXML.Excel;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using OrderOperations.Business.Services;
using OrderOperations.Common.DTOs;

namespace OrderOperations.API.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize(Policy = "ManagerOrAdmin")]
public class AdminController : ControllerBase
{
    private readonly IAdminService _service;
    private readonly IOrderService _orderService;

    public AdminController(IAdminService service, IOrderService orderService)
    {
        _service = service;
        _orderService = orderService;
    }

    // ─── Users ────────────────────────────────────────────────────────────────
    [HttpGet("users")]
    public async Task<IActionResult> GetUsers() => Ok(await _service.GetUsersAsync());

    [HttpPost("users")]
    [Authorize(Policy = "AdminOnly")]
    public async Task<IActionResult> CreateUser([FromBody] CreateUserRequest dto)
    {
        if (!ModelState.IsValid) return BadRequest(ModelState);
        var user = await _service.CreateUserAsync(dto);
        return Ok(user);
    }

    [HttpPut("users/{id:int}")]
    [Authorize(Policy = "AdminOnly")]
    public async Task<IActionResult> UpdateUser(int id, [FromBody] UpdateUserRequest dto)
    {
        dto.UserID = id;
        var user = await _service.UpdateUserAsync(dto);
        return user == null ? NotFound() : Ok(user);
    }

    [HttpDelete("users/{id:int}")]
    [Authorize(Policy = "AdminOnly")]
    public async Task<IActionResult> DeleteUser(int id)
    {
        var deleted = await _service.DeleteUserAsync(id);
        return deleted ? NoContent() : NotFound(new { message = "User not found or cannot delete admin." });
    }

    // ─── Activities ───────────────────────────────────────────────────────────
    [HttpGet("activities")]
    [Authorize(Policy = "AdminOnly")]
    public async Task<IActionResult> GetActivities() => Ok(await _service.GetActivitiesAsync());

    [HttpPost("activities")]
    [Authorize(Policy = "AdminOnly")]
    public async Task<IActionResult> CreateActivity([FromBody] CreateActivityRequest dto)
    {
        if (!ModelState.IsValid) return BadRequest(ModelState);
        var activity = await _service.CreateActivityAsync(dto);
        return Ok(activity);
    }

    [HttpPut("activities/{id:int}")]
    [Authorize(Policy = "AdminOnly")]
    public async Task<IActionResult> UpdateActivity(int id, [FromBody] UpdateActivityRequest dto)
    {
        dto.ActivityID = id;
        var activity = await _service.UpdateActivityAsync(dto);
        return activity == null ? NotFound() : Ok(activity);
    }

    [HttpPatch("activities/{id:int}/toggle")]
    [Authorize(Policy = "AdminOnly")]
    public async Task<IActionResult> ToggleActivity(int id, [FromQuery] bool isActive)
    {
        var result = await _service.ToggleActivityAsync(id, isActive);
        return result ? Ok() : NotFound();
    }

    // ─── Sub Activities ───────────────────────────────────────────────────────
    [HttpGet("subactivities")]
    [Authorize(Policy = "AdminOnly")]
    public async Task<IActionResult> GetSubActivities() => Ok(await _service.GetSubActivitiesAsync());

    [HttpPost("subactivities")]
    [Authorize(Policy = "AdminOnly")]
    public async Task<IActionResult> CreateSubActivity([FromBody] CreateSubActivityRequest dto)
    {
        if (!ModelState.IsValid) return BadRequest(ModelState);
        var sa = await _service.CreateSubActivityAsync(dto);
        return Ok(sa);
    }

    [HttpPut("subactivities/{id:int}")]
    [Authorize(Policy = "AdminOnly")]
    public async Task<IActionResult> UpdateSubActivity(int id, [FromBody] UpdateSubActivityRequest dto)
    {
        dto.SubActivityID = id;
        var sa = await _service.UpdateSubActivityAsync(dto);
        return sa == null ? NotFound() : Ok(sa);
    }

    [HttpPatch("subactivities/{id:int}/toggle")]
    [Authorize(Policy = "AdminOnly")]
    public async Task<IActionResult> ToggleSubActivity(int id, [FromQuery] bool isActive)
    {
        var result = await _service.ToggleSubActivityAsync(id, isActive);
        return result ? Ok() : NotFound();
    }

    [HttpDelete("subactivities/{id:int}")]
    [Authorize(Policy = "AdminOnly")]
    public async Task<IActionResult> DeleteSubActivity(int id)
    {
        var result = await _service.DeleteSubActivityAsync(id);
        return result ? NoContent() : NotFound();
    }

    // ─── Export to Excel ──────────────────────────────────────────────────────
    [HttpGet("export/orders")]
    public async Task<IActionResult> ExportOrders([FromQuery] string? status, [FromQuery] string? region)
    {
        var result = await _orderService.GetOrdersPagedAsync(1, 10000, null, status, region, null);
        var orders = result.Items;

        using var wb = new XLWorkbook();
        var ws = wb.Worksheets.Add("Orders");
        // Header row
        var headers = new[] { "Order Number", "Client", "Agent", "Location", "Region", "Visit Type", "Due Date", "Status", "Priority", "Total Hours", "Objective", "TIV", "Field Engineer" };
        for (int i = 0; i < headers.Length; i++)
        {
            ws.Cell(1, i + 1).Value = headers[i];
            ws.Cell(1, i + 1).Style.Font.Bold = true;
        }
        // Data rows
        for (int row = 0; row < orders.Count; row++)
        {
            var o = orders[row];
            ws.Cell(row + 2, 1).Value = o.OrderNumber;
            ws.Cell(row + 2, 2).Value = o.ClientName;
            ws.Cell(row + 2, 3).Value = o.AgentName;
            ws.Cell(row + 2, 4).Value = o.Location;
            ws.Cell(row + 2, 5).Value = o.Region;
            ws.Cell(row + 2, 6).Value = o.VisitType.HasValue ? o.VisitType.Value switch {
                OrderOperations.Common.Models.VisitType.Loss => "Loss",
                OrderOperations.Common.Models.VisitType.Prospect => "Prospect",
                OrderOperations.Common.Models.VisitType.PredisposedPDL => "Predisposed (PDL)",
                OrderOperations.Common.Models.VisitType.Baseline => "Baseline",
                OrderOperations.Common.Models.VisitType.RecurringVisit => "Recurring Visit",
                OrderOperations.Common.Models.VisitType.SpecialtyIndustryVisit => "Specialty Industry Visit",
                OrderOperations.Common.Models.VisitType.RiskImprovement => "Risk Improvement",
                OrderOperations.Common.Models.VisitType.Special => "Special",
                OrderOperations.Common.Models.VisitType.Project => "Project",
                _ => o.VisitType.Value.ToString()
            } : string.Empty;
            ws.Cell(row + 2, 7).Value = o.DueDate.ToString("yyyy-MM-dd");
            ws.Cell(row + 2, 8).Value = o.Status;
            ws.Cell(row + 2, 9).Value = o.Priority.ToString();
            ws.Cell(row + 2, 10).Value = Math.Round(o.TotalTimeMinutes / 60.0, 2);
            ws.Cell(row + 2, 11).Value = o.Objective.ToString();
            ws.Cell(row + 2, 12).Value = o.TIV.ToString();
            ws.Cell(row + 2, 13).Value = o.FEName ?? string.Empty;
        }
        ws.Columns().AdjustToContents();

        using var ms = new MemoryStream();
        wb.SaveAs(ms);
        ms.Seek(0, SeekOrigin.Begin);
        return File(ms.ToArray(), "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
            $"orders-export-{DateTime.UtcNow:yyyyMMdd}.xlsx");
    }
}
