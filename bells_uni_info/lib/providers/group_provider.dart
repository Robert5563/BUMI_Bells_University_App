import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/group_model.dart';
import '../repositories/group_repository.dart';
import 'auth_provider.dart';

final groupRepositoryProvider = Provider<GroupRepository>((ref) {
  return GroupRepository(firestoreService: ref.read(firestoreServiceProvider));
});

/// Live stream of a single group document — used by ChatScreen for up-to-date chatMode.
final liveGroupProvider =
    StreamProvider.autoDispose.family<GroupModel?, String>((ref, groupId) {
  return ref.watch(groupRepositoryProvider).streamGroup(groupId);
});

/// Groups visible to the current user
final groupsProvider = StreamProvider<List<GroupModel>>((ref) {
  final userAsync = ref.watch(currentUserProvider);
  final repo = ref.read(groupRepositoryProvider);

  return userAsync.when(
    data: (user) {
      if (user == null) return const Stream.empty();
      return repo.streamGroupsForUser(user);
    },
    loading: () => const Stream.empty(),
    error: (_, __) => const Stream.empty(),
  );
});
