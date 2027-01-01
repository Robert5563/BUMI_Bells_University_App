import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/event_model.dart';
import '../models/user_model.dart';
import '../services/firestore_service.dart';
import 'auth_provider.dart';

final upcomingEventsProvider = StreamProvider<List<EventModel>>((ref) {
  return ref.watch(firestoreServiceProvider).streamUpcomingEvents();
});

final allEventsProvider = StreamProvider<List<EventModel>>((ref) {
  return ref.watch(firestoreServiceProvider).streamAllEvents();
});

// ─── Event Notifier ───────────────────────────────────────────────────────────

class EventState {
  final bool isLoading;
  final String? error;
  const EventState({this.isLoading = false, this.error});
  EventState copyWith({bool? isLoading, String? error}) =>
      EventState(isLoading: isLoading ?? this.isLoading, error: error);
}

class EventNotifier extends StateNotifier<EventState> {
  final FirestoreService _firestore;
  final UserModel _user;

  EventNotifier(this._firestore, this._user) : super(const EventState());

  Future<bool> createEvent({
    required String title,
    required String description,
    required DateTime eventDate,
    String? location,
    required String category,
    List<String> departments = const [],
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final event = EventModel(
        id: '',
        title: title,
        description: description,
        eventDate: eventDate,
        location: location?.isEmpty == true ? null : location,
        category: category,
        departments: departments,
        createdBy: _user.name,
        createdAt: DateTime.now(),
      );
      await _firestore.createEvent(event);
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<void> deleteEvent(String id) async {
    await _firestore.deleteEvent(id);
  }
}

final eventNotifierProvider =
    StateNotifierProvider<EventNotifier, EventState>((ref) {
  final user = ref.watch(currentUserProvider).valueOrNull;
  return EventNotifier(
    ref.read(firestoreServiceProvider),
    user ?? UserModel(uid: '', name: '', loginId: '', role: UserRole.admin, createdAt: DateTime(2025)),
  );
});
