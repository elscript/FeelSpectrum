namespace FeelSpectrum.Core.Entities;

public class Session
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public string UserId { get; set; } = string.Empty;
    public string BodyZone { get; set; } = string.Empty;
    public string Sensations { get; set; } = string.Empty;  // JSON array
    public string BodyDescription { get; set; } = string.Empty;
    public string Context { get; set; } = string.Empty;
    public string Summary { get; set; } = string.Empty;
    public string WeatherIcon { get; set; } = string.Empty;
    public SessionStatus Status { get; set; } = SessionStatus.InProgress;
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    public DateTime? FinishedAt { get; set; }

    public ICollection<Message> Messages { get; set; } = new List<Message>();
    public ICollection<EmotionEntry> Spectrum { get; set; } = new List<EmotionEntry>();
}

public enum SessionStatus
{
    InProgress,
    Finished,
    Abandoned
}

public class Message
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid SessionId { get; set; }
    public Session Session { get; set; } = null!;
    public MessageRole Role { get; set; }
    public string Content { get; set; } = string.Empty;
    public string Options { get; set; } = string.Empty;  // JSON array
    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}

public enum MessageRole { Bot, User }

public class EmotionEntry
{
    public Guid Id { get; set; } = Guid.NewGuid();
    public Guid SessionId { get; set; }
    public Session Session { get; set; } = null!;
    public string Emotion { get; set; } = string.Empty;
    public int Percentage { get; set; }
    public string Color { get; set; } = string.Empty;
}
