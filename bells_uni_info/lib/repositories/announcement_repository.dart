import 'dart:async';

import '../models/announcement_model.dart';
import '../models/user_model.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';

class AnnouncementRepository {
  final FirestoreService _firestore;
  final StorageService _storage;

  AnnouncementRepository({
    required FirestoreService firestoreService,
    required StorageService storageService,
  })  : _firestore = firestoreService,
        _storage = storageService;

  // ─── Public (no login required) ──────────────────────────────────────────

  Stream<List<AnnouncementModel>> streamPublicAnnouncements() {
    return _firestore.streamPublicAnnouncements();
  }

  // ─── Student ──────────────────────────────────────────────────────────────

  /// Combines global + departmental, filtered to student-relevant posts only.
  Stream<List<AnnouncementModel>> streamStudentAnnouncements({
    required String department,
    required String level,
  }) {
    return _combineStreams(
      _firestore.streamPublicAnnouncements(),
      _firestore.streamDepartmentalAnnouncements(department),
    ).map((list) => list.where((a) {
          final roleOk = a.targetRole == null || a.targetRole == 'student';
          final levelOk = a.level == null || a.level == level;
          return roleOk && levelOk;
        }).toList());
  }

  // ─── Staff / Secretary ────────────────────────────────────────────────────

  /// Combines global + departmental, filtered to staff-relevant posts only.
  Stream<List<AnnouncementModel>> streamStaffAnnouncements(
      String department) {
    return _combineStreams(
      _firestore.streamPublicAnnouncements(),
      _firestore.streamDepartmentalAnnouncements(department),
    ).map((list) => list
        .where((a) => a.targetRole == null || a.targetRole == 'staff')
        .toList());
  }

  // ─── Admin ────────────────────────────────────────────────────────────────

  Stream<List<AnnouncementModel>> streamAllAnnouncements() {
    return _firestore.streamAllAnnouncements();
  }

  // ─── Create / Delete ─────────────────────────────────────────────────────

  Future<void> createAnnouncement({
    required UserModel author,
    required String title,
    required String message,
    String? department,
    String? level,
    String? targetRole,
    List<LocalAttachment> attachments = const [],
  }) async {
    if (author.isSecretary &&
        department != null &&
        department != author.department) {
      throw Exception('Secretaries can only post to their own department.');
    }

    final uploaded = attachments.isNotEmpty
        ? await _storage.uploadAll(attachments)
        : <AnnouncementAttachment>[];

    final announcement = AnnouncementModel(
      id: '',
      title: title.trim(),
      message: message.trim(),
      department: department,
      level: level,
      targetRole: targetRole,
      createdBy: author.name,
      createdByRole: author.role.name,
      timestamp: DateTime.now(),
      attachments: uploaded,
    );

    await _firestore.createAnnouncement(announcement);
  }

  Future<void> deleteAnnouncement(String id) async {
    await _firestore.deleteAnnouncement(id);
  }

  // ─── Stream combiner ─────────────────────────────────────────────────────

  /// Merges two announcement streams, deduplicates by ID, sorts by timestamp.
  Stream<List<AnnouncementModel>> _combineStreams(
    Stream<List<AnnouncementModel>> a,
    Stream<List<AnnouncementModel>> b,
  ) {
    final controller = StreamController<List<AnnouncementModel>>();
    var resultsA = <AnnouncementModel>[];
    var resultsB = <AnnouncementModel>[];
    var closed = 0;

    void emit() {
      if (controller.isClosed) return;
      final merged = <String, AnnouncementModel>{};
      for (final x in [...resultsA, ...resultsB]) {
        merged[x.id] = x;
      }
      final sorted = merged.values.toList()
        ..sort((x, y) => y.timestamp.compareTo(x.timestamp));
      controller.add(sorted);
    }

    final subA = a.listen(
      (list) { resultsA = list; emit(); },
      onError: controller.addError,
      onDone: () { if (++closed == 2) controller.close(); },
    );
    final subB = b.listen(
      (list) { resultsB = list; emit(); },
      onError: controller.addError,
      onDone: () { if (++closed == 2) controller.close(); },
    );

    controller.onCancel = () {
      subA.cancel();
      subB.cancel();
    };

    return controller.stream;
  }
}
