import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class PaymentService {
  final String baseUrl;

  PaymentService({this.baseUrl = 'http://localhost:5000'});

  Future<Map<String, dynamic>> createPayment({
    required double amount,
    required String courseId,
    required String userId,
  }) async {
    try {
      debugPrint('🔵 Creating payment: amount=$amount, courseId=$courseId, userId=$userId');
      
      final response = await http.post(
        Uri.parse('$baseUrl/api/payments/create'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'amount': amount,
          'courseId': courseId,
          'userId': userId,
        }),
      );

      debugPrint('🔵 Response status: ${response.statusCode}');
      debugPrint('🔵 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data;
      } else {
        throw Exception('Erreur serveur: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Payment creation error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> verifyPayment(String token) async {
    try {
      debugPrint('🔍 Verifying payment with token: $token');
      
      final response = await http.get(
        Uri.parse('$baseUrl/api/payments/$token'),
      );

      debugPrint('🔍 Verification response: ${response.statusCode}');
      debugPrint('🔍 Response body: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Erreur de vérification: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Payment verification error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> checkPaymentStatus(String transactionId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/payments/status/$transactionId'),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Erreur de vérification du statut');
      }
    } catch (e) {
      rethrow;
    }
  }
}