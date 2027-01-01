import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/announcement_model.dart';
import '../models/user_model.dart';
import '../repositories/announcement_repository.dart';
import '../services/notification_api_service.dart';
import '../services/storage_service.dart';
import 'auth_provider.dart';

final storageServiceProvider =
    Provider<StorageService>((ref) => StorageService());

final announcementRepositoryProvider = Provider<AnnouncementRepository>((ref) {
  return AnnouncementRepository(
    firestoreService: ref.read(firestoreServiceProvider),
    storageService: ref.read(storageServiceProvider),
  );
});

/// Announcements stream scoped to the current user's role + department
final announcementsProvider = StreamProvider<List<AnnouncementModel>>((ref) {
  final userAsync = ref.watch(currentUserProvider);
  final repo = ref.read(announcementRepositoryProvider);

  return userAsync.when(
    data: (user) {
      if (user == null) return repo.streamPublicAnnouncements();

      if (user.isAdmin || user.isBusaPro) return repo.streamAllAnnouncements();

      if (user.isStudent && user.department != null && user.level != null) {
        return repo.streamStudentAnnouncements(
          department: user.department!,
          level: user.level!,
        );
      }

      if ((user.isStaff || user.isSecretary) && user.department != null) {
        return repo.streamStaffAnnouncements(user.department!);
      }

      return repo.streamPublicAnnouncements();
    },
    loading: () => const Stream.empty(),
    error: (_, __) => const Stream.empty(),
  );
});

/// State notifier for create / delete operations
enum AnnouncementOpStatus { idle, loading, success, error }

class AnnouncementOpState {
  final AnnouncementOpStatus status;
  final String? errorMessage;

  const AnnouncementOpState({
    this.status = AnnouncementOpStatus.idle,
    this.errorMessage,
  });

  AnnouncementOpState copyWith({
    AnnouncementOpStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AnnouncementOpState(
      status: status ?? this.status,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  bool get isLoading => status == AnnouncementOpStatus.loading;
  bool get hasError => status == AnnouncementOpStatus.error;
  bool get isSuccess => status == AnnouncementOpStatus.success;
}

class AnnouncementNotifier extends StateNotifier<AnnouncementOpState> {
  final AnnouncementRepository _repo;

  AnnouncementNotifier(this._repo) : super(const AnnouncementOpState());

  Future<void> create({
    required UserModel author,
    required String title,
    required String message,
    String? department,
    String? level,
    String? targetRole,
    List<LocalAttachment> attachments = const [],
  }) async {
    state = state.copyWith(status: AnnouncementOpStatus.loading, clearError: true);
    try {
      await _repo.createAnnouncement(
        author: author,
        title: title,
        message: message,
        department: department,
        level: level,
        targetRole: targetRole,
        attachments: attachments,
      );

      // Fire-and-forget push notification via Cloudflare Worker
      NotificationApiService.instance.notifyNewAnnouncement(
        title: title,
        content: message,
        department: department ?? 'all',
      );

      state = state.copyWith(status: AnnouncementOpStatus.success);
    } catch (e) {
      state = state.copyWith(
        status: AnnouncementOpStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> delete(String id) async {
    state = state.copyWith(status: AnnouncementOpStatus.loading, clearError: true);
    try {
      await _repo.deleteAnnouncement(id);
      state = state.copyWith(status: AnnouncementOpStatus.success);
    } catch (e) {
      state = state.copyWith(
        status: AnnouncementOpStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  void reset() => state = const AnnouncementOpState();
}

final announcementNotifierProvider =
    StateNotifierProvider<AnnouncementNotifier, AnnouncementOpState>((ref) {
  return AnnouncementNotifier(ref.read(announcementRepositoryProvider));
});
