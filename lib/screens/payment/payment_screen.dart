// screens/payment/payment_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/course_provider.dart';
import '../../providers/purchase_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/payment_service.dart';
import '../../models/course_model.dart';
import '../../widgets/loading_widget.dart';

class PaymentScreen extends StatefulWidget {
  final String courseId;

  const PaymentScreen({super.key, required this.courseId});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final PaymentService _paymentService = PaymentService();
  final PurchaseProvider _purchaseProvider = PurchaseProvider();
  
  Course? _course;
  bool _isLoading = true;
  bool _isProcessing = false;
  String? _error;
  bool _owns = false;

  @override
  void initState() {
    super.initState();
    _loadCourse();
  }

  Future<void> _loadCourse() async {
    final user = context.read<AuthProvider>().user;
    if (user == null) {
      context.go('/');
      return;
    }

    if (widget.courseId.isEmpty) {
      setState(() {
        _error = 'ID du cours manquant';
        _isLoading = false;
      });
      return;
    }

    try {
      final course = await context.read<CourseProvider>().getCourse(widget.courseId);
      if (course == null) {
        setState(() {
          _error = 'Cours introuvable';
          _isLoading = false;
        });
        return;
      }

      final hasAccess = await _purchaseProvider.userOwnsCourse(user.uid, widget.courseId);

      setState(() {
        _course = course;
        _owns = hasAccess;
        _isLoading = false;
      });

      if (_owns) {
        // Redirect if already owned
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            context.go('/lesson/${widget.courseId}');
          }
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Erreur lors du chargement: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: LoadingWidget(message: 'Chargement...'),
      );
    }

    if (_error != null && _course == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Paiement')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(_error!),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.pop(),
                child: const Text('← Retour'),
              ),
            ],
          ),
        ),
      );
    }

    if (_owns) {
      return Scaffold(
        appBar: AppBar(title: const Text('Paiement')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle, size: 64, color: Colors.green),
              const SizedBox(height: 16),
              const Text(
                '✅ Vous possédez déjà ce cours !',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text('Redirection en cours...'),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirmer le paiement'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Récapitulatif',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const Divider(height: 32),
                    _buildRow('Cours:', _course!.title),
                    const SizedBox(height: 16),
                    _buildRow('Description:', _course!.description),
                    const Divider(height: 32),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Montant total:',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${_course!.price.toStringAsFixed(2)} TND',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2563EB),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            if (_error != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error, color: Colors.red),
                    const SizedBox(width: 12),
                    Expanded(child: Text(_error!)),
                  ],
                ),
              ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isProcessing ? null : _handlePayment,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isProcessing
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(width: 12),
                          Text('Redirection vers Paymee...'),
                        ],
                      )
                    : const Text(
                        '💳 Procéder au paiement',
                        style: TextStyle(fontSize: 16),
                      ),
              ),
            ),

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: _isProcessing ? null : () => context.pop(),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text(
                  'Annuler',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),

            const SizedBox(height: 24),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.security, color: Colors.blue),
                      SizedBox(width: 8),
                      Text(
                        '🔒 Paiement sécurisé',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Vous serez redirigé vers la plateforme de paiement '
                    'sécurisée Paymee pour finaliser votre achat.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: TextStyle(color: Colors.grey[600]),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }

  Future<void> _handlePayment() async {
    final user = context.read<AuthProvider>().user;
    if (user == null || _course == null) return;

    setState(() {
      _isProcessing = true;
      _error = null;
    });

    try {
      final response = await _paymentService.createPayment(
        amount: _course!.price,
        courseId: _course!.id,
        userId: user.uid,
      );

      debugPrint('💳 Payment response: $response');

      if (response['status'] == 'pending' && response['paymentUrl'] != null) {
        // Save payment info to shared preferences for callback
        // (In production, you'd use a more robust solution)
        
        final paymentUrl = response['paymentUrl'] as String;
        final uri = Uri.parse(paymentUrl);
        
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
          
          // Show message
          if (mounted) {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (context) => AlertDialog(
                title: const Text('Paiement en cours'),
                content: const Text(
                  'Vous avez été redirigé vers Paymee. '
                  'Complétez le paiement puis revenez à l\'application.',
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      context.go('/main');
                    },
                    child: const Text('OK'),
                  ),
                ],
              ),
            );
          }
        } else {
          throw Exception('Impossible d\'ouvrir le lien de paiement');
        }
      } else {
        throw Exception('Réponse de paiement invalide');
      }
    } catch (e) {
      debugPrint('❌ Payment error: $e');
      setState(() {
        _error = 'Erreur: $e';
        _isProcessing = false;
      });
    }
  }
}


