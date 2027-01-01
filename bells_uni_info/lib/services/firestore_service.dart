import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/authorized_user_model.dart';
import '../models/user_model.dart';
import '../models/announcement_model.dart';
import '../models/event_model.dart';
import '../models/group_model.dart';
import '../models/message_model.dart';
import '../models/resource_model.dart';
import '../core/constants/app_strings.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ─── References ──────────────────────────────────────────────────────────
  CollectionReference get _authorizedUsers =>
      _db.collection(AppStrings.colAuthorizedUsers);
  CollectionReference get _users => _db.collection(AppStrings.colUsers);
  CollectionReference get _announcements =>
      _db.collection(AppStrings.colAnnouncements);
  CollectionReference get _groups => _db.collection(AppStrings.colGroups);

  // ─── Authorized Users ─────────────────────────────────────────────────────

  /// Looks up an authorized user by their login ID.
  ///
  /// Queries the correct Firestore field based on ID format:
  ///   contains "/"       → matricNumber  (student: "2021/10414")
  ///   starts with "STF"  → staffId       (staff:   "STF013")
  ///   starts with "ADMIN"→ adminId       (admin:   "ADMIN001")
  ///   otherwise          → verificationId (generic fallback)
  Future<AuthorizedUserModel?> getAuthorizedUser(String loginId) async {
    final id = loginId.trim();

    final String primaryField;
    if (id.contains('/')) {
      primaryField = 'matricNumber';
    } else if (id.toUpperCase().startsWith('STF')) {
      primaryField = 'staffId';
    } else if (id.toUpperCase().startsWith('ADMIN')) {
      primaryField = 'adminId';
    } else {
      primaryField = 'verificationId';
    }

    debugPrint('[FIRESTORE] getAuthorizedUser: querying $primaryField = $id');

    var snap = await _authorizedUsers
        .where(primaryField, isEqualTo: id)
        .limit(1)
        .get();

    // Fallback to verificationId for legacy documents
    if (snap.docs.isEmpty && primaryField != 'verificationId') {
      debugPrint('[FIRESTORE] Fallback: querying verificationId = $id');
      snap = await _authorizedUsers
          .where('verificationId', isEqualTo: id)
          .limit(1)
          .get();
    }

    if (snap.docs.isEmpty) {
      debugPrint('[FIRESTORE] No authorized user found for: $id');
      return null;
    }

    debugPrint('[FIRESTORE] Found authorized user doc: ${snap.docs.first.id}');
    return AuthorizedUserModel.fromFirestore(snap.docs.first);
  }

  Future<void> markVerificationIdUsed(String docId) async {
    await _authorizedUsers.doc(docId).update({'used': true});
  }

  // ─── Users ────────────────────────────────────────────────────────────────

  Future<void> createUser(UserModel user) async {
    await _users.doc(user.uid).set(user.toFirestore());
  }

  Future<UserModel?> getUser(String uid) async {
    final doc = await _users.doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromFirestore(doc);
  }

  /// Looks up a registered user by their login ID (matric / staff / admin ID).
  /// Used during login to retrieve role before deriving the synthetic email.
  Future<UserModel?> getUserByLoginId(String loginId) async {
    final snap = await _users
        .where('loginId', isEqualTo: loginId.trim())
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return UserModel.fromFirestore(snap.docs.first);
  }

  Stream<UserModel?> streamUser(String uid) {
    return _users.doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc);
    });
  }

  Stream<List<UserModel>> streamAllUsers() {
    return _users
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => UserModel.fromFirestore(d)).toList());
  }

  Future<void> updateStudentRole(String uid, StudentRole? role) async {
    await _users.doc(uid).update({'studentRole': role?.name});
  }

  Future<void> updateStaffPosition(String uid, StaffPosition position) async {
    await _users.doc(uid).update({'position': position.name});
  }

  Future<void> updateProfileImage(String uid, String imageUrl) async {
    await _users.doc(uid).update({'profileImage': imageUrl});
  }

  // ─── Announcements ────────────────────────────────────────────────────────

  Stream<List<AnnouncementModel>> streamPublicAnnouncements() {
    return _announcements
        .where('department', isNull: true)
        .orderBy('timestamp', descending: true)
        .limit(20)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => AnnouncementModel.fromFirestore(d))
            .toList());
  }

  Stream<List<AnnouncementModel>> streamDepartmentalAnnouncements(
      String department, {String? level}) {
    Query query = _announcements
        .where('department', isEqualTo: department)
        .orderBy('timestamp', descending: true)
        .limit(20);
    return query.snapshots().map((snap) =>
        snap.docs.map((d) => AnnouncementModel.fromFirestore(d)).toList());
  }

  Stream<List<AnnouncementModel>> streamAllAnnouncements() {
    return _announcements
        .orderBy('timestamp', descending: true)
        .limit(50)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => AnnouncementModel.fromFirestore(d)).toList());
  }

  Future<void> createAnnouncement(AnnouncementModel announcement) async {
    await _announcements.add(announcement.toFirestore());
  }

  Future<void> deleteAnnouncement(String id) async {
    await _announcements.doc(id).delete();
  }

  // ─── Groups ───────────────────────────────────────────────────────────────

  /// Normalises a level string so '200', '200L', '200l' all become '200l'.
  static String _normLevel(String level) {
    final digits = level.replaceAll(RegExp(r'[^0-9]'), '');
    return '${digits}l';
  }

  Stream<List<GroupModel>> streamStudentGroups(
      String department, String level) {
    final deptKey = department.toLowerCase();
    final levelKey = _normLevel(level);
    return _groups
        .where('type', isEqualTo: 'student')
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => GroupModel.fromFirestore(d))
            .where((g) =>
                g.department.toLowerCase() == deptKey &&
                g.level != null &&
                _normLevel(g.level!) == levelKey)
            .toList());
  }

  Stream<GroupModel?> streamGroup(String groupId) {
    return _groups.doc(groupId).snapshots().map(
        (doc) => doc.exists ? GroupModel.fromFirestore(doc) : null);
  }

  Future<void> deleteGroup(String groupId) async {
    await _groups.doc(groupId).delete();
  }

  Stream<List<GroupModel>> streamStaffGroups(String department) {
    final deptKey = department.toLowerCase();
    return _groups
        .where('type', isEqualTo: 'staff')
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => GroupModel.fromFirestore(d))
            .where((g) => g.department.toLowerCase() == deptKey)
            .toList());
  }

  Stream<List<GroupModel>> streamLeadershipGroups() {
    return _groups
        .where('type', isEqualTo: 'leadership')
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => GroupModel.fromFirestore(d)).toList());
  }

  Stream<List<GroupModel>> streamAllGroups() {
    return _groups
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => GroupModel.fromFirestore(d)).toList());
  }

  Stream<List<GroupModel>> streamBroadcastGroups() {
    return _groups
        .where('type', isEqualTo: 'broadcast')
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => GroupModel.fromFirestore(d)).toList());
  }

  Future<void> createGroup(GroupModel group) async {
    await _groups.add(group.toFirestore());
  }

  // ─── Messages ─────────────────────────────────────────────────────────────

  Stream<List<MessageModel>> streamMessages(String groupId) {
    return _db
        .collection(AppStrings.colMessages)
        .doc(groupId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => MessageModel.fromFirestore(d)).toList());
  }

  Future<void> sendMessage(String groupId, MessageModel message) async {
    await _db
        .collection(AppStrings.colMessages)
        .doc(groupId)
        .collection('messages')
        .add(message.toFirestore());
  }

  Future<void> pinMessage(
      String groupId, String messageId, bool pinned) async {
    await _db
        .collection(AppStrings.colMessages)
        .doc(groupId)
        .collection('messages')
        .doc(messageId)
        .update({'pinned': pinned});
  }

  Future<void> softDeleteMessage(String groupId, String messageId) async {
    await _db
        .collection(AppStrings.colMessages)
        .doc(groupId)
        .collection('messages')
        .doc(messageId)
        .update({'deleted': true, 'pinned': false});
  }

  // ─── Resources ───────────────────────────────────────────────────────────

  CollectionReference get _resources =>
      _db.collection(AppStrings.colResources);

  /// Streams resources for a specific department AND global ('all') resources.
  Stream<List<ResourceModel>> streamResourcesByDepartment(String department) {
    return _resources
        .where('department', whereIn: [department, 'all'])
        .limit(60)
        .snapshots()
        .map((snap) {
          final list = snap.docs
              .map((d) => ResourceModel.fromFirestore(d))
              .toList()
            ..sort((a, b) => b.uploadedAt.compareTo(a.uploadedAt));
          return list;
        });
  }

  Stream<List<ResourceModel>> streamAllResources() {
    return _resources
        .orderBy('uploadedAt', descending: true)
        .limit(100)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => ResourceModel.fromFirestore(d)).toList());
  }

  Future<void> createResource(ResourceModel resource) async {
    await _resources.add(resource.toFirestore());
  }

  Future<void> deleteResource(String id) async {
    await _resources.doc(id).delete();
  }

  Future<void> incrementDownloadCount(String id) async {
    await _resources
        .doc(id)
        .update({'downloadCount': FieldValue.increment(1)});
  }

  // ─── Events ──────────────────────────────────────────────────────────────

  CollectionReference get _events => _db.collection(AppStrings.colEvents);

  Stream<List<EventModel>> streamUpcomingEvents() {
    return _events
        .where('eventDate', isGreaterThanOrEqualTo: Timestamp.fromDate(
            DateTime.now().subtract(const Duration(days: 1))))
        .orderBy('eventDate')
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => EventModel.fromFirestore(d)).toList());
  }

  Stream<List<EventModel>> streamAllEvents() {
    return _events
        .orderBy('eventDate', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => EventModel.fromFirestore(d)).toList());
  }

  Future<void> createEvent(EventModel event) async {
    await _events.add(event.toFirestore());
  }

  Future<void> deleteEvent(String id) async {
    await _events.doc(id).delete();
  }
}
