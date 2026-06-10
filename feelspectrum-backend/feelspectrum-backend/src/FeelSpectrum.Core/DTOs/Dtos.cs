namespace FeelSpectrum.Core.DTOs;

// ─── Auth ───────────────────────────────────────────────────────────────────

public record RegisterRequest(string Email, string Password, string DisplayName);
public record LoginRequest(string Email, string Password);
public record AuthResponse(string Token, string UserId, string Email, string DisplayName);

// ─── Sessions ───────────────────────────────────────────────────────────────

public record StartSessionRequest(
    string UserId,
    string BodyZone,
    List<string> Sensations,
    string BodyDescription,
    string Context
);

public record StartSessionResponse(
    Guid SessionId,
    string Message,
    List<string> Options
);

public record SendMessageRequest(string Text);

public record SendMessageResponse(
    string Message,
    List<string> Options,
    bool IsFinished,
    double Confidence,
    List<EmotionDto>? Spectrum,
    string? Summary
);

public record FinishSessionResponse(
    Guid Id,
    string Summary,
    string WeatherIcon,
    List<EmotionDto> Spectrum,
    List<MessageDto> Messages,
    DateTime Timestamp
);

public record EmotionDto(string Emotion, int Percentage, string Color);

public record MessageDto(string Role, string Content, List<string> Options, DateTime CreatedAt);

// ─── Diary ──────────────────────────────────────────────────────────────────

public record SessionListItem(
    Guid Id,
    string Summary,
    string WeatherIcon,
    List<EmotionDto> Spectrum,
    DateTime CreatedAt
);
