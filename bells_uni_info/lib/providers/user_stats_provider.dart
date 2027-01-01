import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import 'auth_provider.dart';

final allUsersProvider = StreamProvider<List<UserModel>>((ref) {
  return ref.watch(firestoreServiceProvider).streamAllUsers();
});

// ─── Derived stats ────────────────────────────────────────────────────────────

class UserStats {
  final List<UserModel> all;

  const UserStats(this.all);

  List<UserModel> get students =>
      all.where((u) => u.role == UserRole.student).toList();

  List<UserModel> get staff => all
      .where((u) =>
          u.role == UserRole.staff ||
          u.role == UserRole.secretary)
      .toList();

  List<UserModel> get admins =>
      all.where((u) => u.role == UserRole.admin).toList();

  // Students grouped by department → level → list
  Map<String, Map<String, List<UserModel>>> get studentsByDeptAndLevel {
    final map = <String, Map<String, List<UserModel>>>{};
    for (final u in students) {
      final dept = u.department ?? 'Unknown';
      final level = _formatLevel(u.level);
      map.putIfAbsent(dept, () => {});
      map[dept]!.putIfAbsent(level, () => []);
      map[dept]![level]!.add(u);
    }
    return map;
  }

  // Staff grouped by department
  Map<String, List<UserModel>> get staffByDept {
    final map = <String, List<UserModel>>{};
    for (final u in staff) {
      final dept = u.department ?? 'Unknown';
      map.putIfAbsent(dept, () => []);
      map[dept]!.add(u);
    }
    return map;
  }

  static String _formatLevel(String? raw) {
    if (raw == null) return 'Unknown';
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return raw;
    return '${digits}L';
  }
}

final userStatsProvider = Provider<AsyncValue<UserStats>>((ref) {
  final usersAsync = ref.watch(allUsersProvider);
  return usersAsync.whenData(UserStats.new);
});
