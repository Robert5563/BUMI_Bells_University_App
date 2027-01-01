import '../services/firestore_service.dart';
import '../models/user_model.dart';

class UserRepository {
  final FirestoreService _firestoreService;

  UserRepository({required FirestoreService firestoreService})
      : _firestoreService = firestoreService;

  Future<UserModel?> getUser(String uid) =>
      _firestoreService.getUser(uid);

  Stream<UserModel?> streamUser(String uid) =>
      _firestoreService.streamUser(uid);

  Future<void> updateProfileImage(String uid, String imageUrl) =>
      _firestoreService.updateProfileImage(uid, imageUrl);
}
