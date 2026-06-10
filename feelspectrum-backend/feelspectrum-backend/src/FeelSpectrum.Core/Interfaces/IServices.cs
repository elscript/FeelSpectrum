using FeelSpectrum.Core.DTOs;
using FeelSpectrum.Core.Entities;

namespace FeelSpectrum.Core.Interfaces;

public interface ISessionRepository
{
    Task<Session?> GetByIdAsync(Guid id);
    Task<List<Session>> GetByUserIdAsync(string userId);
    Task<Session> CreateAsync(Session session);
    Task UpdateAsync(Session session);
    Task<List<Message>> GetMessagesAsync(Guid sessionId);
    Task AddMessageAsync(Message message);
    Task AddEmotionsAsync(List<EmotionEntry> emotions);
}

public interface ILlmService
{
    Task<SendMessageResponse> SendMessageAsync(Guid sessionId, string userText, string systemContext);
    Task<SendMessageResponse> StartSessionAsync(string bodyInfo, string context);
    Task<FinishSessionResponse?> ForceFinishAsync(Guid sessionId, string bodyInfo, string context, List<MessageDto> history);
}

public interface ISessionService
{
    Task<StartSessionResponse> StartAsync(StartSessionRequest request);
    Task<SendMessageResponse> SendMessageAsync(Guid sessionId, string userText);
    Task<FinishSessionResponse> FinishAsync(Guid sessionId);
    Task<List<SessionListItem>> GetUserSessionsAsync(string userId);
    Task<FinishSessionResponse?> GetSessionResultAsync(Guid sessionId);
}

public interface IAuthService
{
    Task<AuthResponse> RegisterAsync(RegisterRequest request);
    Task<AuthResponse> LoginAsync(LoginRequest request);
}
