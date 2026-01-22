/// Photo model representing a photo record from PocketBase
class Photo {
  final String id;
  final String collectionId;
  final String collectionName;
  final String file; // Original file name
  final String? thumbnail; // Thumbnail file name (optional)
  final DateTime? takenAt; // When the photo was taken (from EXIF)
  final double? latitude;
  final double? longitude;
  final String? locationName; // Reverse geocoded location name
  final DateTime created;
  final DateTime updated;

  Photo({
    required this.id,
    required this.collectionId,
    required this.collectionName,
    required this.file,
    this.thumbnail,
    this.takenAt,
    this.latitude,
    this.longitude,
    this.locationName,
    required this.created,
    required this.updated,
  });

  /// Creates a Photo from PocketBase record JSON
  factory Photo.fromJson(Map<String, dynamic> json) {
    return Photo(
      id: json['id'] as String,
      collectionId: json['collectionId'] as String,
      collectionName: json['collectionName'] as String,
      file: json['file'] as String,
      thumbnail: json['thumbnail'] as String?,
      takenAt: json['taken_at'] != null
          ? DateTime.tryParse(json['taken_at'] as String)
          : null,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      locationName: json['location_name'] as String?,
      created: DateTime.parse(json['created'] as String),
      updated: DateTime.parse(json['updated'] as String),
    );
  }

  /// Converts Photo to JSON for PocketBase
  Map<String, dynamic> toJson() {
    return {
      'file': file,
      'thumbnail': thumbnail,
      'taken_at': takenAt?.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'location_name': locationName,
    };
  }

  /// Get the full URL for the original image file
  String getFileUrl(String baseUrl) {
    return '$baseUrl/api/files/$collectionId/$id/$file';
  }

  /// Get the full URL for the thumbnail (or original if no thumbnail)
  String getThumbnailUrl(String baseUrl) {
    final fileName = thumbnail ?? file;
    return '$baseUrl/api/files/$collectionId/$id/$fileName';
  }
}
