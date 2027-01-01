import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/announcement_model.dart';
import '../models/resource_model.dart';
import '../models/user_model.dart';
import '../repositories/resource_repository.dart';
import 'announcement_provider.dart' show storageServiceProvider;
import 'auth_provider.dart';

final resourceRepositoryProvider = Provider<ResourceRepository>((ref) {
  return ResourceRepository(
    firestoreService: ref.read(firestoreServiceProvider),
    storageService: ref.read(storageServiceProvider),
  );
});

final resourceCategoryFilterProvider = StateProvider<String?>((ref) => null);

final resourcesProvider = StreamProvider<List<ResourceModel>>((ref) {
  final userAsync = ref.watch(currentUserProvider);
  final category = ref.watch(resourceCategoryFilterProvider);
  final repo = ref.read(resourceRepositoryProvider);

  return userAsync.when(
    data: (user) {
      if (user == null) return const Stream.empty();
      return repo.streamResourcesForUser(user, category: category);
    },
    loading: () => const Stream.empty(),
    error: (_, __) => const Stream.empty(),
  );
});

// ─── Upload / delete notifier ─────────────────────────────────────────────────

enum ResourceOpStatus { idle, loading, success, error }

class ResourceOpState {
  final ResourceOpStatus status;
  final String? errorMessage;

  const ResourceOpState(
      {this.status = ResourceOpStatus.idle, this.errorMessage});

  ResourceOpState copyWith(
      {ResourceOpStatus? status, String? errorMessage, bool clearError = false}) {
    return ResourceOpState(
      status: status ?? this.status,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  bool get isLoading => status == ResourceOpStatus.loading;
  bool get isSuccess => status == ResourceOpStatus.success;
  bool get hasError => status == ResourceOpStatus.error;
}

class ResourceNotifier extends StateNotifier<ResourceOpState> {
  final ResourceRepository _repo;

  ResourceNotifier(this._repo) : super(const ResourceOpState());

  Future<void> upload({
    required UserModel uploader,
    required String title,
    required String description,
    required String category,
    String? level,
    required LocalAttachment file,
  }) async {
    state = state.copyWith(status: ResourceOpStatus.loading, clearError: true);
    try {
      await _repo.uploadResource(
        uploader: uploader,
        title: title,
        description: description,
        category: category,
        level: level,
        file: file,
      );
      state = state.copyWith(status: ResourceOpStatus.success);
    } catch (e) {
      state = state.copyWith(
          status: ResourceOpStatus.error, errorMessage: e.toString());
    }
  }

  Future<void> delete(String id) async {
    state = state.copyWith(status: ResourceOpStatus.loading, clearError: true);
    try {
      await _repo.deleteResource(id);
      state = state.copyWith(status: ResourceOpStatus.success);
    } catch (e) {
      state = state.copyWith(
          status: ResourceOpStatus.error, errorMessage: e.toString());
    }
  }

  Future<void> recordDownload(String id) => _repo.recordDownload(id);

  void reset() => state = const ResourceOpState();
}

final resourceNotifierProvider =
    StateNotifierProvider<ResourceNotifier, ResourceOpState>((ref) {
  return ResourceNotifier(ref.read(resourceRepositoryProvider));
});
