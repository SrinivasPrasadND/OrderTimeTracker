using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using OrderOperations.API.Services;
using OrderOperations.Common.DTOs;

namespace OrderOperations.API.Controllers;

[ApiController]
[Route("api/ai")]
[Authorize(Policy = "ManagerOrAdmin")]
public class AiController : ControllerBase
{
    private readonly IAiQueryService _service;

    public AiController(IAiQueryService service)
    {
        _service = service;
    }

    [HttpPost("query")]
    public async Task<IActionResult> Query([FromBody] AiQueryRequest request, CancellationToken cancellationToken)
    {
        if (!ModelState.IsValid)
        {
            return ValidationProblem(ModelState);
        }

        try
        {
            var result = await _service.QueryAsync(request, cancellationToken);
            return Ok(result);
        }
        catch (AiQueryServiceException ex) when (ex.StatusCode >= 400 && ex.StatusCode <= 599)
        {
            return StatusCode(ex.StatusCode, new { message = ex.Message });
        }
        catch (AiQueryServiceException ex)
        {
            return StatusCode(502, new { message = ex.Message });
        }
    }
}