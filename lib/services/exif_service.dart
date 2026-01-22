import 'dart:io';

import 'package:exif/exif.dart';
import 'package:flutter/foundation.dart';

/// Service for extracting EXIF metadata from images
class ExifService {
  /// Extract metadata from an image file
  /// Returns a map with 'takenAt', 'latitude', 'longitude' keys
  Future<Map<String, dynamic>> extractMetadata(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      // readExifFromBytes is async, so we need to await it before passing to compute
      final data = await readExifFromBytes(bytes);
      return _parseExifData(data);
    } catch (e) {
      debugPrint('Error extracting EXIF: $e');
      return {};
    }
  }

  /// Parse EXIF data (runs synchronously after data is fetched)
  static Map<String, dynamic> _parseExifData(Map<String, IfdTag> data) {
    final result = <String, dynamic>{};

    try {
      if (data.isEmpty) {
        return result;
      }

      // Extract date taken
      final dateTimeOriginal = data['EXIF DateTimeOriginal'];
      if (dateTimeOriginal != null) {
        final dateStr = dateTimeOriginal.toString();
        // EXIF format: "2023:12:25 14:30:00"
        final parsed = _parseExifDateTime(dateStr);
        if (parsed != null) {
          result['takenAt'] = parsed.toIso8601String();
        }
      }

      // Extract GPS coordinates
      final latRef = data['GPS GPSLatitudeRef']?.toString();
      final latValues = data['GPS GPSLatitude'];
      final lonRef = data['GPS GPSLongitudeRef']?.toString();
      final lonValues = data['GPS GPSLongitude'];

      if (latValues != null && lonValues != null) {
        final lat = _convertGpsToDecimal(latValues, latRef);
        final lon = _convertGpsToDecimal(lonValues, lonRef);

        if (lat != null && lon != null) {
          result['latitude'] = lat;
          result['longitude'] = lon;
        }
      }
    } catch (e) {
      // Silently fail - not all images have EXIF
    }

    return result;
  }

  /// Parse EXIF datetime format to DateTime
  static DateTime? _parseExifDateTime(String dateStr) {
    try {
      // Format: "2023:12:25 14:30:00"
      final parts = dateStr.split(' ');
      if (parts.length != 2) return null;

      final dateParts = parts[0].split(':');
      final timeParts = parts[1].split(':');

      if (dateParts.length != 3 || timeParts.length != 3) return null;

      return DateTime(
        int.parse(dateParts[0]),
        int.parse(dateParts[1]),
        int.parse(dateParts[2]),
        int.parse(timeParts[0]),
        int.parse(timeParts[1]),
        int.parse(timeParts[2]),
      );
    } catch (e) {
      return null;
    }
  }

  /// Convert GPS coordinates from EXIF format to decimal degrees
  static double? _convertGpsToDecimal(IfdTag? values, String? ref) {
    try {
      if (values == null) return null;

      final valuesList = values.values.toList();
      if (valuesList.length < 3) return null;

      final degrees = _ratioToDouble(valuesList[0]);
      final minutes = _ratioToDouble(valuesList[1]);
      final seconds = _ratioToDouble(valuesList[2]);

      if (degrees == null || minutes == null || seconds == null) return null;

      var decimal = degrees + (minutes / 60) + (seconds / 3600);

      // Apply direction (S and W are negative)
      if (ref == 'S' || ref == 'W') {
        decimal = -decimal;
      }

      return decimal;
    } catch (e) {
      return null;
    }
  }

  /// Convert EXIF ratio to double
  static double? _ratioToDouble(dynamic ratio) {
    try {
      if (ratio is Ratio) {
        return ratio.numerator / ratio.denominator;
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
