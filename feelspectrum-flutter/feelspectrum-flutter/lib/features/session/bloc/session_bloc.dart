import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/api/api_client.dart';
import '../../../core/models/models.dart';

// ─── Events ──────────────────────────────────────────────────────────────────

abstract class SessionEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class SessionBodySelected extends SessionEvent {
  final String zone;
  final List<String> sensations;
  final String description;
  SessionBodySelected(this.zone, this.sensations, this.description);
  @override
  List<Object?> get props => [zone, sensations, description];
}

class SessionContextSubmitted extends SessionEvent {
  final String context;
  SessionContextSubmitted(this.context);
  @override
  List<Object?> get props => [context];
}

class SessionChatStarted extends SessionEvent {}

class SessionMessageSent extends SessionEvent {
  final String text;
  SessionMessageSent(this.text);
  @override
  List<Object?> get props => [text];
}

class SessionFinishForced extends SessionEvent {}

class SessionReset extends SessionEvent {}

// ─── State ───────────────────────────────────────────────────────────────────

enum SessionStep { body, context, chat, result }

class SessionState extends Equatable {
  final SessionStep step;
  final String bodyZone;
  final List<String> sensations;
  final String bodyDescription;
  final String context;
  final String? sessionId;
  final List<ChatMessage> chatMessages;
  final List<String> currentOptions;
  final bool isLoading;
  final String? error;
  final FinishSessionResponse? result;

  const SessionState({
    this.step = SessionStep.body,
    this.bodyZone = '',
    this.sensations = const [],
    this.bodyDescription = '',
    this.context = '',
    this.sessionId,
    this.chatMessages = const [],
    this.currentOptions = const [],
    this.isLoading = false,
    this.error,
    this.result,
  });

  SessionState copyWith({
    SessionStep? step,
    String? bodyZone,
    List<String>? sensations,
    String? bodyDescription,
    String? context,
    String? sessionId,
    List<ChatMessage>? chatMessages,
    List<String>? currentOptions,
    bool? isLoading,
    String? error,
    FinishSessionResponse? result,
  }) =>
      SessionState(
        step: step ?? this.step,
        bodyZone: bodyZone ?? this.bodyZone,
        sensations: sensations ?? this.sensations,
        bodyDescription: bodyDescription ?? this.bodyDescription,
        context: context ?? this.context,
        sessionId: sessionId ?? this.sessionId,
        chatMessages: chatMessages ?? this.chatMessages,
        currentOptions: currentOptions ?? this.currentOptions,
        isLoading: isLoading ?? this.isLoading,
        error: error,
        result: result ?? this.result,
      );

  @override
  List<Object?> get props => [
        step, bodyZone, sensations, bodyDescription, context,
        sessionId, chatMessages, currentOptions, isLoading, error, result,
      ];
}

class ChatMessage extends Equatable {
  final bool isBot;
  final String text;
  final DateTime time;

  const ChatMessage({required this.isBot, required this.text, required this.time});

  @override
  List<Object?> get props => [isBot, text, time];
}

// ─── BLoC ─────────────────────────────────────────────────────────────────────

class SessionBloc extends Bloc<SessionEvent, SessionState> {
  final ApiClient _api;

  SessionBloc(this._api) : super(const SessionState()) {
    on<SessionBodySelected>(_onBodySelected);
    on<SessionContextSubmitted>(_onContextSubmitted);
    on<SessionChatStarted>(_onChatStarted);
    on<SessionMessageSent>(_onMessageSent);
    on<SessionFinishForced>(_onForceFinish);
    on<SessionReset>(_onReset);
  }

  void _onBodySelected(SessionBodySelected e, Emitter<SessionState> emit) {
    emit(state.copyWith(
      bodyZone: e.zone,
      sensations: e.sensations,
      bodyDescription: e.description,
      step: SessionStep.context,
    ));
  }

  void _onContextSubmitted(SessionContextSubmitted e, Emitter<SessionState> emit) {
    emit(state.copyWith(context: e.context));
    add(SessionChatStarted());
  }

  Future<void> _onChatStarted(SessionChatStarted e, Emitter<SessionState> emit) async {
    emit(state.copyWith(step: SessionStep.chat, isLoading: true));

    try {
      final userId = await _api.getSavedUserId() ?? 'guest';
      final resp = await _api.startSession(
        userId: userId,
        bodyZone: state.bodyZone,
        sensations: state.sensations,
        bodyDescription: state.bodyDescription,
        context: state.context,
      );

      emit(state.copyWith(
        sessionId: resp.sessionId,
        chatMessages: [
          ChatMessage(isBot: true, text: resp.message, time: DateTime.now())
        ],
        currentOptions: resp.options,
        isLoading: false,
      ));
    } catch (err) {
      emit(state.copyWith(isLoading: false, error: err.toString()));
    }
  }

  Future<void> _onMessageSent(SessionMessageSent e, Emitter<SessionState> emit) async {
    if (state.sessionId == null) return;

    final userMsg = ChatMessage(isBot: false, text: e.text, time: DateTime.now());
    emit(state.copyWith(
      chatMessages: [...state.chatMessages, userMsg],
      currentOptions: [],
      isLoading: true,
    ));

    try {
      final resp = await _api.sendMessage(state.sessionId!, e.text);
      final botMsg = ChatMessage(isBot: true, text: resp.message, time: DateTime.now());

      emit(state.copyWith(
        chatMessages: [...state.chatMessages, botMsg],
        currentOptions: resp.options,
        isLoading: false,
      ));

      if (resp.isFinished) {
        await _loadResult(emit);
      }
    } catch (err) {
      emit(state.copyWith(isLoading: false, error: err.toString()));
    }
  }

  Future<void> _onForceFinish(SessionFinishForced e, Emitter<SessionState> emit) async {
    if (state.sessionId == null) return;
    emit(state.copyWith(isLoading: true));
    await _loadResult(emit);
  }

  Future<void> _loadResult(Emitter<SessionState> emit) async {
    try {
      final result = await _api.finishSession(state.sessionId!);
      emit(state.copyWith(
        step: SessionStep.result,
        result: result,
        isLoading: false,
      ));
    } catch (err) {
      emit(state.copyWith(isLoading: false, error: err.toString()));
    }
  }

  void _onReset(SessionReset e, Emitter<SessionState> emit) {
    emit(const SessionState());
  }
}
