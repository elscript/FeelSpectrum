class AuthResponse {
  final String token;
  final String userId;
  final String email;
  final String displayName;

  const AuthResponse({
    required this.token,
    required this.userId,
    required this.email,
    required this.displayName,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> j) => AuthResponse(
        token: j['token'],
        userId: j['userId'],
        email: j['email'],
        displayName: j['displayName'],
      );
}

class StartSessionResponse {
  final String sessionId;
  final String message;
  final List<String> options;

  const StartSessionResponse({
    required this.sessionId,
    required this.message,
    required this.options,
  });

  factory StartSessionResponse.fromJson(Map<String, dynamic> j) =>
      StartSessionResponse(
        sessionId: j['sessionId'],
        message: j['message'],
        options: List<String>.from(j['options'] ?? []),
      );
}

class SendMessageResponse {
  final String message;
  final List<String> options;
  final bool isFinished;
  final double confidence;
  final List<EmotionDto>? spectrum;
  final String? summary;

  const SendMessageResponse({
    required this.message,
    required this.options,
    required this.isFinished,
    required this.confidence,
    this.spectrum,
    this.summary,
  });

  factory SendMessageResponse.fromJson(Map<String, dynamic> j) =>
      SendMessageResponse(
        message: j['message'] ?? '',
        options: List<String>.from(j['options'] ?? []),
        isFinished: j['isFinished'] ?? false,
        confidence: (j['confidence'] ?? 0.0).toDouble(),
        spectrum: j['spectrum'] != null
            ? (j['spectrum'] as List).map((e) => EmotionDto.fromJson(e)).toList()
            : null,
        summary: j['summary'],
      );
}

class FinishSessionResponse {
  final String id;
  final String summary;
  final String weatherIcon;
  final List<EmotionDto> spectrum;
  final List<MessageDto> messages;
  final DateTime timestamp;

  const FinishSessionResponse({
    required this.id,
    required this.summary,
    required this.weatherIcon,
    required this.spectrum,
    required this.messages,
    required this.timestamp,
  });

  factory FinishSessionResponse.fromJson(Map<String, dynamic> j) =>
      FinishSessionResponse(
        id: j['id'],
        summary: j['summary'] ?? '',
        weatherIcon: j['weatherIcon'] ?? '🌤',
        spectrum: (j['spectrum'] as List? ?? [])
            .map((e) => EmotionDto.fromJson(e))
            .toList(),
        messages: (j['messages'] as List? ?? [])
            .map((e) => MessageDto.fromJson(e))
            .toList(),
        timestamp: DateTime.parse(j['timestamp']).toUtc(),
      );
}

class EmotionDto {
  final String emotion;
  final int percentage;
  final String color;

  const EmotionDto({
    required this.emotion,
    required this.percentage,
    required this.color,
  });

  factory EmotionDto.fromJson(Map<String, dynamic> j) => EmotionDto(
        emotion: j['emotion'] ?? '',
        percentage: j['percentage'] ?? 0,
        color: j['color'] ?? '#7C5CBF',
      );
}

class MessageDto {
  final String role;
  final String content;
  final List<String> options;
  final DateTime createdAt;

  const MessageDto({
    required this.role,
    required this.content,
    required this.options,
    required this.createdAt,
  });

  factory MessageDto.fromJson(Map<String, dynamic> j) => MessageDto(
        role: j['role'] ?? 'Bot',
        content: j['content'] ?? '',
        options: List<String>.from(j['options'] ?? []),
        createdAt: DateTime.parse(j['createdAt']).toUtc(),
      );
}

class SessionListItem {
  final String id;
  final String summary;
  final String weatherIcon;
  final List<EmotionDto> spectrum;
  final DateTime createdAt;

  const SessionListItem({
    required this.id,
    required this.summary,
    required this.weatherIcon,
    required this.spectrum,
    required this.createdAt,
  });

  factory SessionListItem.fromJson(Map<String, dynamic> j) => SessionListItem(
        id: j['id'],
        summary: j['summary'] ?? '',
        weatherIcon: j['weatherIcon'] ?? '🌤',
        spectrum: (j['spectrum'] as List? ?? [])
            .map((e) => EmotionDto.fromJson(e))
            .toList(),
        createdAt: DateTime.parse(j['createdAt']).toUtc(),
      );
}
