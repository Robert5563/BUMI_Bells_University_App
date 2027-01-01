import 'dart:async';

import '../models/group_model.dart';
import '../models/user_model.dart';
import '../services/firestore_service.dart';

class GroupRepository {
  final FirestoreService _firestore;

  GroupRepository({required FirestoreService firestoreService})
      : _firestore = firestoreService;

  /// Returns the groups a user can see based on their role + dept broadcast channels.
  Stream<List<GroupModel>> streamGroupsForUser(UserModel user) {
    if (user.isStudent && user.department != null && user.level != null) {
      return _mergeStreams([
        _firestore.streamStudentGroups(user.department!, user.level!),
        _broadcastsForDept(user.department),
      ]);
    }

    if ((user.isStaff || user.isSecretary) && user.department != null) {
      final streams = [
        _firestore.streamStaffGroups(user.department!),
        _broadcastsForDept(user.department),
      ];
      if (user.hasLeadershipAccess) {
        streams.add(_firestore.streamLeadershipGroups());
      }
      return _mergeStreams(streams);
    }

    if (user.isAdmin) {
      return _firestore.streamAllGroups();
    }

    return const Stream.empty();
  }

  /// Broadcasts scoped to a department + global ('all') broadcasts.
  Stream<List<GroupModel>> _broadcastsForDept(String? department) {
    final deptKey = department?.toLowerCase();
    return _firestore.streamBroadcastGroups().map((groups) => groups
        .where((g) =>
            g.department == 'all' ||
            g.department.toLowerCase() == deptKey)
        .toList());
  }

  Stream<GroupModel?> streamGroup(String groupId) =>
      _firestore.streamGroup(groupId);

  Future<void> createGroup(GroupModel group) async {
    await _firestore.createGroup(group);
  }

  Future<void> deleteGroup(String groupId) =>
      _firestore.deleteGroup(groupId);

  /// Combines multiple streams, merging their latest values into one deduplicated list.
  Stream<List<GroupModel>> _mergeStreams(
      List<Stream<List<GroupModel>>> streams) {
    final controller = StreamController<List<GroupModel>>();
    final results = List<List<GroupModel>>.filled(streams.length, []);
    var closed = 0;

    void emit() {
      final merged = <String, GroupModel>{};
      for (final list in results) {
        for (final g in list) {
          merged[g.id] = g;
        }
      }
      if (!controller.isClosed) {
        controller.add(merged.values.toList());
      }
    }

    final subs = <StreamSubscription>[];
    for (var i = 0; i < streams.length; i++) {
      final idx = i;
      subs.add(streams[idx].listen(
        (list) {
          results[idx] = list;
          emit();
        },
        onError: controller.addError,
        onDone: () {
          if (++closed == streams.length) controller.close();
        },
      ));
    }

    controller.onCancel = () {
      for (final s in subs) {
        s.cancel();
      }
    };

    return controller.stream;
  }
}
