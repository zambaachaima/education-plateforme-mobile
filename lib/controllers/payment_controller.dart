import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class PaymentController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String backendUrl = 'http://localhost:5000'; // Remplacez par votre URL

  Future<Map<String, dynamic>> startPayment(
    double amount,
    String courseId,
    String userId,
  ) async {
    final response = await http.post(
      Uri.parse('$backendUrl/api/payments/create'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'amount': amount,
        'courseId': courseId,
        'userId': userId,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Erreur lors de la création du paiement');
    }

    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> verifyPayment(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$backendUrl/api/payments/$token'),
      );

      if (response.statusCode != 200) {
        return {'success': false, 'error': 'Payment verification failed'};
      }

      final data = jsonDecode(response.body);
      
      // Mettre à jour le statut dans Firestore
      final querySnapshot = await _firestore
          .collection('payments')
          .where('transactionId', isEqualTo: token)
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) {
        return {'success': false, 'error': 'Payment not found'};
      }

      final paymentDoc = querySnapshot.docs.first;
      final paymentData = paymentDoc.data();
      
      final paymeeStatus = data['payment_status'] ?? data['data']?['status'] ?? 'unknown';
      final isSuccess = paymeeStatus == 'paid' || paymeeStatus == 'success';

      await paymentDoc.reference.update({
        'status': isSuccess ? 'paid' : 'failed',
        'paymeeStatus': paymeeStatus,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return {
        'success': isSuccess,
        'userId': paymentData['userId'],
        'courseId': paymentData['courseId'],
        'status': paymeeStatus,
      };
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }
}
