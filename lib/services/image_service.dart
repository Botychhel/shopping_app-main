import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class ImageService {
  // For Android Emulator
  static const String baseUrl = 'http://10.0.2.2:5001/api';

  // For testing connection
  static Future<bool> testConnection() async {
    try {
      var response = await http.get(Uri.parse('$baseUrl/images/debug-upload'));
      print('Connection test: ${response.statusCode}');
      return true;
    } catch (e) {
      print('Connection test failed: $e');
      return false;
    }
  }

  // Upload single image
  static Future<Map<String, dynamic>?> uploadImage({
    required XFile image,
    String? productId,
    String? userId,
    String category = 'product',
    String? description,
  }) async {
    try {
      print('🚀 Starting image upload...');

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/images/upload'),
      );

      // Add image file
      request.files.add(
        await http.MultipartFile.fromPath(
          'image',
          image.path,
          filename: image.name,
        ),
      );

      // Add additional data
      if (productId != null) request.fields['productId'] = productId;
      if (userId != null) request.fields['userId'] = userId;
      request.fields['category'] = category;
      if (description != null) request.fields['description'] = description;

      print('📤 Sending request...');
      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      var jsonResponse = jsonDecode(responseData);

      print('📥 Response status: ${response.statusCode}');
      print('📄 Response body: $jsonResponse');

      if (jsonResponse['success']) {
        print('✅ Upload successful!');
        return jsonResponse['data'];
      } else {
        print('❌ Upload failed: ${jsonResponse['error']}');
        return null;
      }
    } catch (e) {
      print('💥 Upload error: $e');
      return null;
    }
  }

  // Test debug endpoint
  static Future<void> testDebugEndpoint(XFile image) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/images/debug-upload'),
      );

      request.files.add(
        await http.MultipartFile.fromPath(
          'image',
          image.path,
          filename: image.name,
        ),
      );

      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      print('🔍 Debug response: $responseData');
    } catch (e) {
      print('Debug test error: $e');
    }
  }

  // Separate method for debug testing
  static Future<void> _testDebugEndpoint(
    XFile image,
    String? productId,
    String? userId,
    String category,
    String? description,
  ) async {
    try {
      var debugRequest = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/images/debug-upload'),
      );

      // Create separate multipart file for debug
      debugRequest.files.add(
        await http.MultipartFile.fromPath(
          'image',
          image.path,
          filename: image.name,
        ),
      );

      // Add fields
      if (productId != null) debugRequest.fields['productId'] = productId;
      if (userId != null) debugRequest.fields['userId'] = userId;
      debugRequest.fields['category'] = category;
      if (description != null) debugRequest.fields['description'] = description;

      var debugResponse = await debugRequest.send();
      var debugResponseData = await debugResponse.stream.bytesToString();
      print('🔍 Debug response: $debugResponseData');
    } catch (debugError) {
      print('⚠️ Debug test failed: $debugError');
    }
  }

  // Upload multiple images
  static Future<List<Map<String, dynamic>>?> uploadMultipleImages({
    required List<XFile> images,
    String? productId,
    String? userId,
    String category = 'product',
  }) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/images/upload-multiple'),
      );

      // Add all image files
      for (var image in images) {
        request.files.add(
          await http.MultipartFile.fromPath('images', image.path),
        );
      }

      // Add additional data
      if (productId != null) {
        request.fields['productId'] = productId;
      }
      if (userId != null) {
        request.fields['userId'] = userId;
      }
      request.fields['category'] = category;

      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      var jsonResponse = jsonDecode(responseData);

      if (jsonResponse['success']) {
        return List<Map<String, dynamic>>.from(jsonResponse['data']);
      } else {
        print('Multiple upload failed: ${jsonResponse['error']}');
        return null;
      }
    } catch (e) {
      print('Multiple image upload error: $e');
      return null;
    }
  }

  // Get images by product ID
  static Future<List<Map<String, dynamic>>?> getProductImages(
    String productId,
  ) async {
    try {
      var response = await http.get(
        Uri.parse('$baseUrl/images/product/$productId'),
      );

      var jsonResponse = jsonDecode(response.body);

      if (jsonResponse['success']) {
        return List<Map<String, dynamic>>.from(jsonResponse['data']);
      } else {
        print('Get images failed: ${jsonResponse['error']}');
        return null;
      }
    } catch (e) {
      print('Get product images error: $e');
      return null;
    }
  }

  // Delete image
  static Future<bool> deleteImage(String imageId) async {
    try {
      var response = await http.delete(Uri.parse('$baseUrl/images/$imageId'));

      var jsonResponse = jsonDecode(response.body);
      return jsonResponse['success'];
    } catch (e) {
      print('Image delete error: $e');
      return false;
    }
  }

  // Get image URL (for displaying in Image.network)
  static String getImageUrl(String imageId) {
    return '$baseUrl/images/$imageId';
  }

  // Get image info
  static Future<Map<String, dynamic>?> getImageInfo(String imageId) async {
    try {
      var response = await http.get(Uri.parse('$baseUrl/images/$imageId/info'));

      var jsonResponse = jsonDecode(response.body);

      if (jsonResponse['success']) {
        return jsonResponse['data'];
      } else {
        return null;
      }
    } catch (e) {
      print('Get image info error: $e');
      return null;
    }
  }

  static Future<void> debugProductImages(String productId) async {
  try {
    print('🔍 Debugging images for product: $productId');
    var response = await http.get(
      Uri.parse('$baseUrl/images/product/$productId')
    );
    
    print('Response status: ${response.statusCode}');
    print('Response body: ${response.body}');
    
    var jsonResponse = jsonDecode(response.body);
    if (jsonResponse['success']) {
      print('📸 Images found: ${jsonResponse['data']}');
    } else {
      print('❌ Error: ${jsonResponse['error']}');
    }
  } catch (e) {
    print('💥 Debug error: $e');
  }
}
}
