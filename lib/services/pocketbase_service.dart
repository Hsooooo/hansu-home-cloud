import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:pocketbase/pocketbase.dart';

import '../core/config.dart';
import '../models/photo.dart';
import 'exif_service.dart';

/// Service for interacting with PocketBase backend
class PocketBaseService {
  late final PocketBase _pb;
  final ExifService _exifService = ExifService();

  PocketBaseService() {
    _pb = PocketBase(AppConfig.pocketbaseUrl);
  }

  /// Get the PocketBase instance
  PocketBase get pb => _pb;

  /// Check if user is authenticated
  bool get isAuthenticated => _pb.authStore.isValid;

  /// Get current user
  RecordModel? get currentUser =>
      _pb.authStore.record;

  /// Login with email and password
  Future<RecordAuth> login(String email, String password) async {
    return await _pb.collection('users').authWithPassword(email, password);
  }

  /// Register a new user
  Future<RecordModel> register({
    required String email,
    required String password,
    required String name,
  }) async {
    final body = {
      'email': email,
      'password': password,
      'passwordConfirm': password,
      'name': name,
    };
    return await _pb.collection('users').create(body: body);
  }

  /// Logout
  void logout() {
    _pb.authStore.clear();
  }

  /// Upload a photo with metadata extraction
  Future<Photo> uploadPhoto(File imageFile) async {
    // Extract EXIF metadata
    final metadata = await _exifService.extractMetadata(imageFile);

    // Prepare the file for upload
    final fileName = imageFile.path.split('/').last;
    final bytes = await imageFile.readAsBytes();

    final files = [
      http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename: fileName,
      ),
    ];

    // Prepare body with metadata
    final body = <String, dynamic>{};

    if (metadata['takenAt'] != null) {
      body['taken_at'] = metadata['takenAt'];
    }
    if (metadata['latitude'] != null) {
      body['latitude'] = metadata['latitude'];
    }
    if (metadata['longitude'] != null) {
      body['longitude'] = metadata['longitude'];
    }

    // Create record in PocketBase
    final record = await _pb.collection(AppConfig.photosCollection).create(
          body: body,
          files: files,
        );

    return Photo.fromJson(record.toJson());
  }

  /// Fetch all photos, sorted by date taken (newest first)
  Future<List<Photo>> fetchPhotos({
    int page = 1,
    int perPage = 50,
    String? filter,
  }) async {
    final result = await _pb.collection(AppConfig.photosCollection).getList(
          page: page,
          perPage: perPage,
          sort: '-taken_at,-created',
          filter: filter,
        );

    return result.items.map((record) => Photo.fromJson(record.toJson())).toList();
  }

  /// Fetch photos by date range
  Future<List<Photo>> fetchPhotosByDateRange(
    DateTime start,
    DateTime end, {
    int page = 1,
    int perPage = 50,
  }) async {
    final startStr = start.toIso8601String();
    final endStr = end.toIso8601String();
    final filter = 'taken_at >= "$startStr" && taken_at <= "$endStr"';

    return fetchPhotos(page: page, perPage: perPage, filter: filter);
  }

  /// Delete a photo
  Future<void> deletePhoto(String id) async {
    await _pb.collection(AppConfig.photosCollection).delete(id);
  }

  /// Get the full file URL
  String getFileUrl(Photo photo) {
    return photo.getFileUrl(AppConfig.pocketbaseUrl);
  }

  /// Get the thumbnail URL
  String getThumbnailUrl(Photo photo) {
    return photo.getThumbnailUrl(AppConfig.pocketbaseUrl);
  }
}
