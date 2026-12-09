import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import 'api.dart';
import 'providers.dart';

/// Where a check-in photo comes from.
enum PhotoSource { camera, gallery }

/// Picks a photo and returns the path of a copy the app owns (the picker's own file is a temp one).
abstract class PhotoPicker {
  Future<String?> pick(PhotoSource source, String name);
}

class DevicePhotoPicker implements PhotoPicker {
  @override
  Future<String?> pick(PhotoSource source, String name) async {
    final shot = await ImagePicker().pickImage(
      source: source == PhotoSource.camera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 82,
    );
    if (shot == null) return null;
    final dir = Directory('${(await getApplicationDocumentsDirectory()).path}/checkin_photos');
    await dir.create(recursive: true);
    final dest = '${dir.path}/$name.jpg';
    await File(shot.path).copy(dest);
    return dest;
  }
}

/// Sends the bytes to a signed URL. Returns the HTTP status; throws [ApiException] (status 0) offline.
typedef PutBytes = Future<int> Function(Uri url, Map<String, String> headers, List<int> bytes);

Future<int> httpPutBytes(Uri url, Map<String, String> headers, List<int> bytes) async {
  try {
    final res = await http.put(url, headers: headers, body: bytes).timeout(const Duration(seconds: 60));
    return res.statusCode;
  } on SocketException catch (e) {
    throw ApiException(0, 'offline (${e.message})');
  } on http.ClientException catch (e) {
    throw ApiException(0, e.message);
  } on Exception {
    throw const ApiException(0, 'upload failed');
  }
}

final photoPickerProvider = Provider<PhotoPicker>((ref) => DevicePhotoPicker());

/// A short-lived link to view an uploaded photo (null if it cannot be fetched).
final photoUrlProvider = FutureProvider.family<String?, String>((ref, key) async {
  try {
    final res = await ref.watch(apiProvider).get('/photos/url', {'key': key}) as Map<String, dynamic>;
    return res['url'] as String?;
  } on ApiException {
    return null;
  }
});
