// lib/services/qr_service.dart
import 'dart:convert';
import 'package:crypto/crypto.dart';

class QrService {
  // Generate a QR code for event registration
  Future<String> generateQRCode(int eventId, int userId) async {
    // Create a unique code with event ID, user ID and timestamp
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final data = {
      'eventId': eventId,
      'userId': userId,
      'timestamp': timestamp,
    };
    
    // Add a signature to prevent tampering
    final signature = _generateSignature(data);
    data['signature'] = signature as int;
    
    // Convert to JSON string
    return json.encode(data);
  }
  
  // Decode and validate QR code
  Future<Map<String, dynamic>?> decodeQRCode(String qrCode) async {
    try {
      // Parse JSON
      final data = json.decode(qrCode) as Map<String, dynamic>;
      
      // Verify signature
      final signature = data['signature'];
      data.remove('signature');
      final calculatedSignature = _generateSignature(data);
      
      if (calculatedSignature != signature) {
        return null; // Invalid signature
      }
      
      return {
        'eventId': int.parse(data['eventId'].toString()),
        'userId': int.parse(data['userId'].toString()),
        'timestamp': data['timestamp'],
      };
    } catch (e) {
      return null; // Invalid QR code format
    }
  }
  
  // Generate a signature for data validation
  String _generateSignature(Map<String, dynamic> data) {
    // Use a secret key that would be stored securely in a real app
    const secretKey = 'campus_community_secret_key';
    
    // Sort keys to ensure consistent order
    final keys = data.keys.toList()..sort();
    final sortedData = {
      for (var key in keys) key: data[key]
    };
    
    // Convert to string and hash
    final dataString = json.encode(sortedData);
    final key = utf8.encode(secretKey);
    final bytes = utf8.encode(dataString);
    final hmacSha256 = Hmac(sha256, key);
    final digest = hmacSha256.convert(bytes);
    
    return digest.toString();
  }
}