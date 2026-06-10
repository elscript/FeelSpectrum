using System.Text.Json;
using FeelSpectrum.Core.DTOs;
using FeelSpectrum.Core.Entities;
using FeelSpectrum.Core.Interfaces;
using Microsoft.Extensions.Logging;

namespace FeelSpectrum.Infrastructure.Services;

public class SessionService : ISessionService
{
    private readonly ISessionRepository _repo;
    private readonly ILlmService _llm;
    private readonly ILogger<SessionService> _log;

    public SessionService(ISessionRepository repo, ILlmService llm, ILogger<SessionService> log)
    {
        _repo = repo;
        _llm = llm;
        _log = log;
    }

    public async Task<StartSessionResponse> StartAsync(StartSessionRequest request)
    {
        // Create session entity
        var session = new Session
        {
            UserId = request.UserId,
            BodyZone = request.BodyZone,
            Sensations = JsonSerializer.Serialize(request.Sensations),
            BodyDescription = request.BodyDescription,
            Context = request.Context
        };
        await _repo.CreateAsync(session);

        // Build body info string for LLM prompt
        var bodyInfo = BuildBodyInfo(request.BodyZone, request.Sensations, request.BodyDescription);

        // Get first LLM message
        var llmResp = await _llm.StartSessionAsync(bodyInfo, request.Context);

        // Save bot message
        await _repo.AddMessageAsync(new Message
        {
            SessionId = session.Id,
            Role = MessageRole.Bot,
            Content = llmResp.Message,
            Options = JsonSerializer.Serialize(llmResp.Options)
        });

        return new StartSessionResponse(session.Id, llmResp.Message, llmResp.Options);
    }

    public async Task<SendMessageResponse> SendMessageAsync(Guid sessionId, string userText)
    {
        var session = await _repo.GetByIdAsync(sessionId)
            ?? throw new KeyNotFoundException($"Session {sessionId} not found");

        if (session.Status == SessionStatus.Finished)
            throw new InvalidOperationException("Session is already finished");

        // Save user message
        await _repo.AddMessageAsync(new Message
        {
            SessionId = sessionId,
            Role = MessageRole.User,
            Content = userText,
            Options = "[]"
        });

        // Build history for LLM context
        var messages = await _repo.GetMessagesAsync(sessionId);
        var historyJson = JsonSerializer.Serialize(messages.Select(m => new
        {
            role = m.Role == MessageRole.Bot ? "assistant" : "user",
            content = m.Content
        }));

        // Call LLM
        var bodyInfo = BuildBodyInfo(session.BodyZone,
            JsonSerializer.Deserialize<List<string>>(session.Sensations) ?? [],
            session.BodyDescription);
        var llmResp = await _llm.SendMessageAsync(sessionId, userText, historyJson);

        // Save bot response
        await _repo.AddMessageAsync(new Message
        {
            SessionId = sessionId,
            Role = MessageRole.Bot,
            Content = llmResp.Message,
            Options = JsonSerializer.Serialize(llmResp.Options)
        });

        // Auto-finish if LLM says so
        if (llmResp.IsFinished && llmResp.Spectrum != null)
        {
            await PersistFinishAsync(session, llmResp.Spectrum, llmResp.Summary ?? "");
        }

        return llmResp;
    }

    public async Task<FinishSessionResponse> FinishAsync(Guid sessionId)
    {
        var session = await _repo.GetByIdAsync(sessionId)
            ?? throw new KeyNotFoundException($"Session {sessionId} not found");

        if (session.Status == SessionStatus.Finished)
            return await BuildFinishResponseAsync(session);

        var messages = await _repo.GetMessagesAsync(sessionId);
        var history = messages.Select(m => new MessageDto(
            m.Role == MessageRole.Bot ? "Bot" : "User",
            m.Content,
            JsonSerializer.Deserialize<List<string>>(m.Options) ?? [],
            m.CreatedAt
        )).ToList();

        var bodyInfo = BuildBodyInfo(session.BodyZone,
            JsonSerializer.Deserialize<List<string>>(session.Sensations) ?? [],
            session.BodyDescription);

        var result = await _llm.ForceFinishAsync(sessionId, bodyInfo, session.Context, history);

        if (result == null)
        {
            // Fallback spectrum
            var fallbackSpectrum = new List<EmotionDto>
            {
                new("Смешанные чувства", 100, "#7c5cbf")
            };
            await PersistFinishAsync(session, fallbackSpectrum, "Сессия завершена.");
            return await BuildFinishResponseAsync(session);
        }

        await PersistFinishAsync(session, result.Spectrum, result.Summary);
        return await BuildFinishResponseAsync(session);
    }

    public async Task<List<SessionListItem>> GetUserSessionsAsync(string userId)
    {
        var sessions = await _repo.GetByUserIdAsync(userId);
        return sessions.Select(s => new SessionListItem(
            s.Id,
            s.Summary,
            s.WeatherIcon,
            s.Spectrum.Select(e => new EmotionDto(e.Emotion, e.Percentage, e.Color)).ToList(),
            s.CreatedAt
        )).ToList();
    }

    public async Task<FinishSessionResponse?> GetSessionResultAsync(Guid sessionId)
    {
        var session = await _repo.GetByIdAsync(sessionId);
        if (session == null || session.Status != SessionStatus.Finished) return null;
        return await BuildFinishResponseAsync(session);
    }

    // ─── Helpers ─────────────────────────────────────────────────────────────

    private async Task PersistFinishAsync(Session session, List<EmotionDto> spectrum, string summary)
    {
        session.Status = SessionStatus.Finished;
        session.FinishedAt = DateTime.UtcNow;
        session.Summary = summary;
        session.WeatherIcon = DetermineWeather(spectrum);
        await _repo.UpdateAsync(session);

        var emotions = spectrum.Select(e => new EmotionEntry
        {
            SessionId = session.Id,
            Emotion = e.Emotion,
            Percentage = e.Percentage,
            Color = e.Color
        }).ToList();

        await _repo.AddEmotionsAsync(emotions);
    }

    private async Task<FinishSessionResponse> BuildFinishResponseAsync(Session session)
    {
        var messages = await _repo.GetMessagesAsync(session.Id);
        return new FinishSessionResponse(
            session.Id,
            session.Summary,
            session.WeatherIcon,
            session.Spectrum.Select(e => new EmotionDto(e.Emotion, e.Percentage, e.Color)).ToList(),
            messages.Select(m => new MessageDto(
                m.Role == MessageRole.Bot ? "Bot" : "User",
                m.Content,
                JsonSerializer.Deserialize<List<string>>(m.Options) ?? [],
                m.CreatedAt
            )).ToList(),
            session.CreatedAt
        );
    }

    private static string BuildBodyInfo(string zone, List<string> sensations, string desc)
    {
        var parts = new List<string>();
        if (!string.IsNullOrEmpty(zone)) parts.Add($"Зона: {zone}");
        if (sensations.Any()) parts.Add($"Ощущения: {string.Join(", ", sensations)}");
        if (!string.IsNullOrEmpty(desc)) parts.Add($"Описание: {desc}");
        return parts.Any() ? string.Join(". ", parts) : "не указано";
    }

    private static string DetermineWeather(List<EmotionDto> spectrum)
    {
        if (!spectrum.Any()) return "🌤";
        var top = spectrum.OrderByDescending(e => e.Percentage).First().Emotion.ToLower();
        return top switch
        {
            var e when e.Contains("рад") => "☀️",
            var e when e.Contains("спок") => "🌤",
            var e when e.Contains("трев") || e.Contains("страх") => "⛅",
            var e when e.Contains("печ") || e.Contains("гру") || e.Contains("один") => "🌧",
            var e when e.Contains("зло") || e.Contains("гнев") || e.Contains("обид") => "⛈",
            _ => "🌤"
        };
    }
}
