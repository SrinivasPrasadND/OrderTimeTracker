using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using OrderOperations.Business.Services;
using OrderOperations.Common.DTOs;
using System.Security.Claims;

namespace OrderOperations.API.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class FieldEngineersController : ControllerBase
{
    private readonly IFieldEngineerService _svc;
    private int CurrentUserId => int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);
    public FieldEngineersController(IFieldEngineerService svc) => _svc = svc;

    [HttpGet]
    public async Task<IActionResult> GetAll() =>
        Ok(await _svc.GetAllAsync());

    [HttpGet]
    [Route("GetByUserIdAsync")]
    public async Task<IActionResult> GetByUserIdAsync() =>
        Ok(await _svc.GetByUserIdAsync(CurrentUserId));

    [HttpGet("{id:int}")]
    public async Task<IActionResult> GetById(int id)
    {
        var fe = await _svc.GetByIdAsync(id);
        return fe == null ? NotFound() : Ok(fe);
    }

    [HttpPost]
    [Authorize(Policy = "AdminOnly")]
    public async Task<IActionResult> Create([FromBody] CreateFieldEngineerRequest dto)
    {
        if (!ModelState.IsValid) return BadRequest(ModelState);
        var fe = await _svc.CreateAsync(dto);
        return CreatedAtAction(nameof(GetById), new { id = fe.FieldEngineerID }, fe);
    }

    [HttpPut("{id:int}")]
    [Authorize(Policy = "AdminOnly")]
    public async Task<IActionResult> Update(int id, [FromBody] UpdateFieldEngineerRequest dto)
    {
        if (!ModelState.IsValid) return BadRequest(ModelState);
        dto.FieldEngineerID = id;
        var fe = await _svc.UpdateAsync(dto);
        return fe == null ? NotFound() : Ok(fe);
    }

    [HttpDelete("{id:int}")]
    [Authorize(Policy = "AdminOnly")]
    public async Task<IActionResult> Delete(int id)
    {
        var ok = await _svc.DeleteAsync(id);
        return ok ? NoContent() : NotFound();
    }

    [HttpPatch("{id:int}/toggle")]
    [Authorize(Policy = "AdminOnly")]
    public async Task<IActionResult> Toggle(int id, [FromQuery] bool isActive)
    {
        var ok = await _svc.ToggleAsync(id, isActive);
        return ok ? Ok() : NotFound();
    }
}
