import '../models/announcement_model.dart';
import '../models/resource_model.dart';
import '../models/user_model.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';

class ResourceRepository {
  final FirestoreService _firestore;
  final StorageService _storage;

  ResourceRepository({
    required FirestoreService firestoreService,
    required StorageService storageService,
  })  : _firestore = firestoreService,
        _storage = storageService;

  Stream<List<ResourceModel>> streamResourcesForUser(
    UserModel user, {
    String? category,
  }) {
    Stream<List<ResourceModel>> base;

    if (user.isAdmin) {
      base = _firestore.streamAllResources();
    } else {
      final dept = user.department;
      if (dept != null) {
        base = _firestore.streamResourcesByDepartment(dept);
      } else {
        base = const Stream.empty();
      }
    }

    if (category != null) {
      return base
          .map((list) => list.where((r) => r.category == category).toList());
    }
    return base;
  }

  Future<void> uploadResource({
    required UserModel uploader,
    required String title,
    required String description,
    required String category,
    String? level,
    required LocalAttachment file,
  }) async {
    final url = await _storage.uploadResourceFile(
      file,
      'resources/${uploader.department ?? 'general'}',
    );

    final resource = ResourceModel(
      id: '',
      title: title.trim(),
      description: description.trim(),
      department: uploader.department ?? 'all',
      level: level,
      category: category,
      fileUrl: url,
      fileType: file.type,
      fileName: file.name,
      uploadedBy: uploader.name,
      uploaderRole: uploader.role.name,
      uploadedAt: DateTime.now(),
      sizeBytes: file.sizeBytes,
    );

    await _firestore.createResource(resource);
  }

  Future<void> deleteResource(String id) => _firestore.deleteResource(id);

  Future<void> recordDownload(String id) =>
      _firestore.incrementDownloadCount(id);
}
