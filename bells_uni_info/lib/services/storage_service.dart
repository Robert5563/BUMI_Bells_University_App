import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/announcement_model.dart';

class StorageService {
  static const _cloudName = 'dsob3n1sa';
  static const _uploadPreset = 'bells_uni_app';
  static const _baseUrl =
      'https://api.cloudinary.com/v1_1/$_cloudName/auto/upload';

  Future<String> _upload(LocalAttachment local, String folder) async {
    final request = http.MultipartRequest('POST', Uri.parse(_baseUrl));
    request.fields['upload_preset'] = _uploadPreset;
    request.fields['folder'] = folder;
    request.files.add(await http.MultipartFile.fromPath(
      'file',
      local.path,
      filename: local.name,
    ));

    final response = await request.send();
    if (response.statusCode != 200) {
      final body = await response.stream.bytesToString();
      throw Exception('Upload failed (${response.statusCode}): $body');
    }

    final body = await response.stream.bytesToString();
    final json = jsonDecode(body) as Map<String, dynamic>;
    return json['secure_url'] as String;
  }

  Future<AnnouncementAttachment> uploadAttachment(LocalAttachment local) async {
    final url = await _upload(local, 'bumi/announcements');
    return AnnouncementAttachment(
      url: url,
      name: local.name,
      type: local.type,
      sizeBytes: local.sizeBytes,
    );
  }

  Future<List<AnnouncementAttachment>> uploadAll(
      List<LocalAttachment> locals) async {
    return Future.wait(locals.map(uploadAttachment));
  }

  Future<String> uploadResourceFile(
      LocalAttachment local, String folder) async {
    return _upload(local, 'bumi/$folder');
  }

  Future<String> uploadChatAttachment(
      LocalAttachment local, String groupId) async {
    return _upload(local, 'bumi/chat/$groupId');
  }
}
