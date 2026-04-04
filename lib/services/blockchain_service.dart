import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'api_service.dart';

/// Service for handling blockchain-based document verification
class BlockchainService {
  static const String _baseUrl = ApiService.baseUrl;

  /// Stores the cryptographic hash of a document on the blockchain
  /// Returns a Map containing notarization details
  static Future<Map<String, dynamic>> storeHash(File file) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$_baseUrl/blockchain/store-hash'),
      );

      request.files.add(
        await http.MultipartFile.fromPath(
          'file',
          file.path,
          contentType: _getMediaType(file.path),
        ),
      );

      final streamedResponse = await request.send().timeout(const Duration(seconds: 45));
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw ApiException(
          'Blockchain Notarization Failed (${response.statusCode}): ${response.body}',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Network error during notarization: $e');
    }
  }

  /// Stores a Verified Application Package (VAP) on the blockchain
  /// Returns a Map containing notarization details including transaction ID
  static Future<Map<String, dynamic>> storeVerifiedPackage(Map<String, dynamic> package) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/blockchain/store-package'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(package),
      ).timeout(const Duration(seconds: 45));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw ApiException(
          'Application Notarization Failed (${response.statusCode}): ${response.body}',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Network error during application notarization: $e');
    }
  }

  /// Verifies a document against its stored blockchain hash
  static Future<Map<String, dynamic>> verifyDocument(File file, String txId) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$_baseUrl/blockchain/verify-doc?tx_id=$txId'),
      );

      request.files.add(
        await http.MultipartFile.fromPath(
          'file',
          file.path,
          contentType: _getMediaType(file.path),
        ),
      );

      final streamedResponse = await request.send().timeout(const Duration(seconds: 45));
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        throw ApiException(
          'Document Verification Failed (${response.statusCode}): ${response.body}',
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Network error during verification: $e');
    }
  }

  /// Helper to determine MediaType from file extension
  static MediaType _getMediaType(String path) {
    final extension = path.split('.').last.toLowerCase();
    switch (extension) {
      case 'pdf':
        return MediaType('application', 'pdf');
      case 'jpg':
      case 'jpeg':
        return MediaType('image', 'jpeg');
      case 'png':
        return MediaType('image', 'png');
      default:
        return MediaType('application', 'octet-stream');
    }
  }
}
