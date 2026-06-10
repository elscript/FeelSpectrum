using System.Security.Claims;
using FeelSpectrum.Core.DTOs;
using FeelSpectrum.Core.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace FeelSpectrum.API.Controllers;

[ApiController]
[Route("api/sessions")]
[Authorize]
public class SessionsController : ControllerBase
{
    private readonly ISessionService _sessions;

    public SessionsController(ISessionService sessions) => _sessions = sessions;

    private string UserId => User.FindFirstValue(ClaimTypes.NameIdentifier)!;

    /// <summary>Start a new emotion navigation session</summary>
    [HttpPost("start")]
    public async Task<ActionResult<StartSessionResponse>> Start([FromBody] StartSessionRequest req)
    {
        var request = req with { UserId = UserId };
        var result = await _sessions.StartAsync(request);
        return Ok(result);
    }

    /// <summary>Send a user message and get navigator response</summary>
    [HttpPost("{sessionId:guid}/message")]
    public async Task<ActionResult<SendMessageResponse>> Message(
        Guid sessionId, [FromBody] SendMessageRequest req)
    {
        try
        {
            var result = await _sessions.SendMessageAsync(sessionId, req.Text);
            return Ok(result);
        }
        catch (KeyNotFoundException ex)
        {
            return NotFound(new { error = ex.Message });
        }
        catch (InvalidOperationException ex)
        {
            return BadRequest(new { error = ex.Message });
        }
    }

    /// <summary>Force-finish session and get final spectrum</summary>
    [HttpPost("{sessionId:guid}/finish")]
    public async Task<ActionResult<FinishSessionResponse>> Finish(Guid sessionId)
    {
        try
        {
            var result = await _sessions.FinishAsync(sessionId);
            return Ok(result);
        }
        catch (KeyNotFoundException ex)
        {
            return NotFound(new { error = ex.Message });
        }
    }

    /// <summary>Get result for a finished session</summary>
    [HttpGet("{sessionId:guid}/result")]
    public async Task<ActionResult<FinishSessionResponse>> GetResult(Guid sessionId)
    {
        var result = await _sessions.GetSessionResultAsync(sessionId);
        if (result == null) return NotFound();
        return Ok(result);
    }

    /// <summary>Get diary — all finished sessions for current user</summary>
    [HttpGet("diary")]
    public async Task<ActionResult<List<SessionListItem>>> Diary()
    {
        var result = await _sessions.GetUserSessionsAsync(UserId);
        return Ok(result);
    }
}
