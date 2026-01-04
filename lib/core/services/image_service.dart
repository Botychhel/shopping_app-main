import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../shared/constants/app_constants.dart';

class ImageService {
  static final String baseUrl = 'http://10.0.2.2:5001/api'; // Android emulator
  // static final String baseUrl = 'http://localhost:5000/api'; // iOS simulator
  // static final String baseUrl = 'http://YOUR_LOCAL_IP:5000/api'; // Physical device

  static Future<List<Map<String, dynamic>>?> getProductImages(String productId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/images/product/$productId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data['data']);
      } else {
        print('Error getting images: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Error getting product images: $e');
      return [];
    }
  }

  static Future<String?> uploadProductImage(File image, String productId) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/images/upload'),
      );
      
      request.fields['productId'] = productId;
      request.fields['category'] = 'product';
      
      request.files.add(await http.MultipartFile.fromPath(
        'image',
        image.path,
        filename: 'product_${DateTime.now().millisecondsSinceEpoch}.jpg',
      ));

      final response = await request.send();
      final responseData = await response.stream.bytesToString();
      final data = json.decode(responseData);

      if (response.statusCode == 201 && data['success'] == true) {
        return data['data']['url'];
      } else {
        print('Upload failed: ${data['error']}');
        return null;
      }
    } catch (e) {
      print('Error uploading image: $e');
      return null;
    }
  }

  static Future<String?> uploadUserImage(File image, String userId) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/images/upload'),
      );
      
      request.fields['userId'] = userId;
      request.fields['category'] = 'profile';
      
      request.files.add(await http.MultipartFile.fromPath(
        'image',
        image.path,
        filename: 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg',
      ));

      final response = await request.send();
      final responseData = await response.stream.bytesToString();
      final data = json.decode(responseData);

      if (response.statusCode == 201 && data['success'] == true) {
        // Save to shared preferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.userImageKey, data['data']['url']);
        
        return data['data']['url'];
      }
      return null;
    } catch (e) {
      print('Error uploading user image: $e');
      return null;
    }
  }

  static Future<void> deleteProductImages(String productId) async {
    try {
      await http.delete(
        Uri.parse('$baseUrl/images/product/$productId'),
        headers: {'Content-Type': 'application/json'},
      );
    } catch (e) {
      print('Error deleting product images: $e');
    }
  }

  // Test connection to backend
  static Future<bool> testConnection() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/images/health'),
        headers: {'Content-Type': 'application/json'},
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Backend connection test failed: $e');
      return false;
    }
  }
}