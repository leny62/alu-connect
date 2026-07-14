import 'dart:io';

import 'package:path_provider/path_provider.dart';

class StorageRepository {
  StorageRepository();

  Future<String> uploadUserAvatar(String uid, File file) {
    return _saveLocal('avatars/$uid.jpg', file);
  }

  Future<String> uploadOrgLogo(String orgId, File file) {
    return _saveLocal('org_logos/$orgId.jpg', file);
  }

  Future<String> _saveLocal(String relativePath, File file) async {
    final dir = await getApplicationDocumentsDirectory();
    final target = File('${dir.path}/$relativePath');
    await target.parent.create(recursive: true);
    await file.copy(target.path);
    return target.path;
  }
}
