import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/errors/failures.dart';
import '../../domain/models/calculation.dart';
import '../../domain/repositories/history_repository.dart';

// ═════════════════════════════════════════════════════════════════════════════
// Events
// ═════════════════════════════════════════════════════════════════════════════

/// Events that the [HistoryBloc] can process.
sealed class HistoryEvent extends Equatable {
  const HistoryEvent();

  @override
  List<Object?> get props => [];
}

/// Subscribes to the history stream (called once at initialization).
final class SubscribeToHistory extends HistoryEvent {
  const SubscribeToHistory();
}

/// Deletes a single entry by its [id].
final class DeleteHistoryEntry extends HistoryEvent {
  final int id;
  const DeleteHistoryEntry(this.id);

  @override
  List<Object?> get props => [id];
}

/// Clears the entire history.
final class ClearHistory extends HistoryEvent {
  const ClearHistory();
}

/// Forces a manual reload from the repository.
final class ReloadHistory extends HistoryEvent {
  const ReloadHistory();
}

// ═════════════════════════════════════════════════════════════════════════════
// States
// ═════════════════════════════════════════════════════════════════════════════

/// Possible states of the history panel.
sealed class HistoryState extends Equatable {
  const HistoryState();

  @override
  List<Object?> get props => [];
}

/// Initial state — no subscription yet.
final class HistoryInitial extends HistoryState {
  const HistoryInitial();
}

/// History is being loaded for the first time.
final class HistoryLoading extends HistoryState {
  const HistoryLoading();
}

/// History entries are available.
final class HistoryLoaded extends HistoryState {
  final List<Calculation> entries;

  const HistoryLoaded(this.entries);

  @override
  List<Object?> get props => [entries];
}

/// History encountered an error.
final class HistoryError extends HistoryState {
  final Failure failure;

  const HistoryError(this.failure);

  @override
  List<Object?> get props => [failure];
}

// ═════════════════════════════════════════════════════════════════════════════
// BLoC
// ═════════════════════════════════════════════════════════════════════════════

/// Manages the calculation history via reactive streaming from
/// [HistoryRepository.watchHistory].
///
/// ## Lifecycle
///
/// 1. The UI dispatches [SubscribeToHistory] once (typically in
///    `initState`).
/// 2. The bloc subscribes to the repository's hot stream and re-emits
///    [HistoryLoaded] on every change.
/// 3. Mutations ([DeleteHistoryEntry], [ClearHistory]) are dispatched
///    by the UI and forwarded to the repository.  The stream subscription
///    automatically picks up the new state.
class HistoryBloc extends Bloc<HistoryEvent, HistoryState> {
  final HistoryRepository _historyRepository;
  StreamSubscription<List<Calculation>>? _subscription;

  HistoryBloc({
    required HistoryRepository historyRepository,
  })  : _historyRepository = historyRepository,
        super(const HistoryInitial()) {
    on<SubscribeToHistory>(_onSubscribe);
    on<DeleteHistoryEntry>(_onDeleteEntry);
    on<ClearHistory>(_onClearHistory);
    on<ReloadHistory>(_onReloadHistory);
    on<_HistoryStreamUpdate>(_onStreamUpdate);
    on<_HistoryStreamError>(_onStreamError);
  }

  // ── Subscribe ──────────────────────────────────────

  Future<void> _onSubscribe(
    SubscribeToHistory event,
    Emitter<HistoryState> emit,
  ) async {
    // Cancel any previous subscription (safety for hot-reload / re-init).
    await _subscription?.cancel();

    emit(const HistoryLoading());

    try {
      _subscription = _historyRepository.watchHistory().listen(
        (entries) {
          // The stream listener runs outside the event loop, so we
          // must add an event rather than calling emit() directly.
          add(_HistoryStreamUpdate(entries));
        },
        onError: (Object e) {
          add(_HistoryStreamError(e));
        },
      );
    } catch (e) {
      emit(HistoryError(UnknownFailure('Failed to subscribe: $e')));
    }
  }

  // ── Delete Entry ───────────────────────────────────

  Future<void> _onDeleteEntry(
    DeleteHistoryEntry event,
    Emitter<HistoryState> emit,
  ) async {
    try {
      await _historyRepository.deleteCalculation(event.id);
      // The stream subscription will pick up the change automatically.
    } catch (e) {
      // If we have current entries, show them with an error overlay.
      if (state case HistoryLoaded(:final entries)) {
        emit(HistoryError(
          DatabaseFailure('delete', detail: 'Failed to delete entry: $e'),
        ));
        // Re-emit the loaded state to clear the error after a brief delay.
        emit(HistoryLoaded(entries));
      }
    }
  }

  // ── Clear History ──────────────────────────────────

  Future<void> _onClearHistory(
    ClearHistory event,
    Emitter<HistoryState> emit,
  ) async {
    try {
      await _historyRepository.clearAllHistory();
      // The stream subscription will pick up the change automatically.
    } catch (e) {
      if (state case HistoryLoaded(:final entries)) {
        emit(HistoryError(
          DatabaseFailure('clear', detail: 'Failed to clear history: $e'),
        ));
        emit(HistoryLoaded(entries));
      }
    }
  }

  // ── Reload ─────────────────────────────────────────

  Future<void> _onReloadHistory(
    ReloadHistory event,
    Emitter<HistoryState> emit,
  ) async {
    emit(const HistoryLoading());
    // Re-subscribe forces a fresh snapshot from the stream.
    add(const SubscribeToHistory());
  }

  // ── Internal events (not exposed to UI) ────────────

  void _onStreamUpdate(
    _HistoryStreamUpdate event,
    Emitter<HistoryState> emit,
  ) {
    emit(HistoryLoaded(event.entries));
  }

  void _onStreamError(
    _HistoryStreamError event,
    Emitter<HistoryState> emit,
  ) {
    emit(HistoryError(
      DatabaseFailure('watch', detail: 'Stream error: ${event.error}'),
    ));
  }

  // ── Lifecycle ──────────────────────────────────────

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// Internal Events (not part of the public API)
// ═════════════════════════════════════════════════════════════════════════════

/// Internal event emitted when the stream delivers a new list.
class _HistoryStreamUpdate extends HistoryEvent {
  final List<Calculation> entries;
  const _HistoryStreamUpdate(this.entries);

  @override
  List<Object?> get props => [entries];
}

/// Internal event emitted when the stream encounters an error.
class _HistoryStreamError extends HistoryEvent {
  final Object error;
  const _HistoryStreamError(this.error);

  @override
  List<Object?> get props => [error];
}
