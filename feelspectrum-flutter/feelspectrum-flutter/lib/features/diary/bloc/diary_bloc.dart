import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/api/api_client.dart';
import '../../../core/models/models.dart';

abstract class DiaryEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class DiaryLoaded extends DiaryEvent {}

class DiaryState extends Equatable {
  final List<SessionListItem> sessions;
  final bool isLoading;
  final String? error;

  const DiaryState(
      {this.sessions = const [], this.isLoading = false, this.error});

  DiaryState copyWith(
          {List<SessionListItem>? sessions,
          bool? isLoading,
          String? error}) =>
      DiaryState(
        sessions: sessions ?? this.sessions,
        isLoading: isLoading ?? this.isLoading,
        error: error,
      );

  @override
  List<Object?> get props => [sessions, isLoading, error];
}

class DiaryBloc extends Bloc<DiaryEvent, DiaryState> {
  final ApiClient _api;

  DiaryBloc(this._api) : super(const DiaryState(isLoading: true)) {
    on<DiaryLoaded>(_onLoad);
  }

  Future<void> _onLoad(DiaryLoaded e, Emitter<DiaryState> emit) async {
    emit(state.copyWith(isLoading: true));
    try {
      final sessions = await _api.getDiary();
      emit(state.copyWith(sessions: sessions, isLoading: false));
    } catch (err) {
      emit(state.copyWith(isLoading: false, error: err.toString()));
    }
  }
}
