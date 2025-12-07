import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../services/payment_service.dart';
import '../../providers/purchase_provider.dart';

class PaymentCallbackScreen extends StatefulWidget {
  const PaymentCallbackScreen({super.key, required token});

  @override
  State<PaymentCallbackScreen> createState() => _PaymentCallbackScreenState();
}

class _PaymentCallbackScreenState extends State<PaymentCallbackScreen> {
  final PaymentService _paymentService = PaymentService();
  final PurchaseProvider _purchaseProvider = PurchaseProvider();
  
  String _status = 'processing';
  String _message = 'Vérification du paiement en cours...';

  @override
  void initState() {
    super.initState();
    _verifyPayment();
  }

  Future<void> _verifyPayment() async {
    try {
      // Get token from URL query parameters
      final uri = GoRouterState.of(context).uri;
      final token = uri.queryParameters['token'] ?? 
                   uri.queryParameters['payment_token'];

      debugPrint('🔍 Verifying payment with token: $token');

      if (token == null || token.isEmpty) {
        setState(() {
          _status = 'error';
          _message = '❌ Token de paiement manquant.';
        });
        return;
      }

      // Wait a bit for webhook to process
      await Future.delayed(const Duration(seconds: 2));

      // Verify payment
      final result = await _paymentService.verifyPayment(token);
      
      debugPrint('📊 Verification result: $result');

      if (result['success'] == true) {
        // Add purchase
        await _purchaseProvider.addPurchase(
          result['userId'] as String,
          result['courseId'] as String,
        );

        setState(() {
          _status = 'success';
          _message = '✅ Paiement réussi ! Vous avez maintenant accès au cours.';
        });

        // Redirect after 3 seconds
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) {
            context.go('/main');
          }
        });
      } else {
        setState(() {
          _status = 'error';
          _message = '❌ Le paiement a échoué. ${result['error'] ?? 'Veuillez réessayer.'}';
        });
      }
    } catch (e) {
      debugPrint('❌ Payment verification error: $e');
      setState(() {
        _status = 'error';
        _message = '❌ Erreur lors de la vérification : $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF667EEA).withOpacity(0.1),
              const Color(0xFF764BA2).withOpacity(0.1),
            ],
          ),
        ),
        child: Center(
          child: Card(
            margin: const EdgeInsets.all(24),
            child: Padding(
              padding: const EdgeInsets.all(48),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_status == 'processing') ...[
                    const SizedBox(
                      width: 80,
                      height: 80,
                      child: CircularProgressIndicator(strokeWidth: 6),
                    ),
                    const SizedBox(height: 32),
                    Text(
                      _message,
                      style: Theme.of(context).textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    const Text('Veuillez patienter...'),
                  ] else if (_status == 'success') ...[
                    Container(
                      width: 80,
                      height: 80,
                      decoration: const BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 48,
                      ),
                    ),
                    const SizedBox(height: 32),
                    Text(
                      _message,
                      style: Theme.of(context).textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    const Text('Redirection vers le tableau de bord...'),
                  ] else ...[
                    Container(
                      width: 80,
                      height: 80,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 48,
                      ),
                    ),
                    const SizedBox(height: 32),
                    Text(
                      _message,
                      style: Theme.of(context).textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: () => context.go('/main'),
                      child: const Text('Retour au tableau de bord'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
