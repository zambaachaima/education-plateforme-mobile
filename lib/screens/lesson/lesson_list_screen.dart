// screens/lesson/lesson_list_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/lesson_provider.dart';
import '../../providers/purchase_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/lesson_model.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/empty_state_widget.dart';

class LessonListScreen extends StatefulWidget {
  final String courseId;

  const LessonListScreen({super.key, required this.courseId});

  @override
  State<LessonListScreen> createState() => _LessonListScreenState();
}

class _LessonListScreenState extends State<LessonListScreen> {
  final PurchaseProvider _purchaseProvider = PurchaseProvider();
  bool _owns = false;
  bool _isLoading = true;
  Lesson? _selectedLesson;
  VideoPlayerController? _videoController;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _checkOwnership();
    context.read<LessonProvider>().listenToLessons(widget.courseId);
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  Future<void> _checkOwnership() async {
    final user = context.read<AuthProvider>().user;
    if (user == null) {
      context.go('/');
      return;
    }

    final hasAccess =
        await _purchaseProvider.userOwnsCourse(user.uid, widget.courseId);
    setState(() {
      _owns = hasAccess;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: LoadingWidget(message: 'Chargement...'),
      );
    }

    final lessonProvider = context.watch<LessonProvider>();
    final visibleLessons = lessonProvider.lessons
        .where((l) => _owns || l.preview)
        .where((l) => l.title.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Leçons du cours'),
      ),
      body: Stack(
        children: [
          Column(
            children: [
              // Warning if not owned
              if (!_owns)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  color: Colors.orange[100],
                  child: Row(
                    children: [
                      const Icon(Icons.warning, color: Colors.orange),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          '⚠️ Vous n\'avez pas accès à ce cours. '
                          'Seules les leçons en aperçu sont disponibles.',
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () =>
                            context.push('/payment?courseId=${widget.courseId}'),
                        child: const Text('🛒 Acheter'),
                      ),
                    ],
                  ),
                ),

              // Search
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Rechercher une leçon...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onChanged: (value) => setState(() => _searchQuery = value),
                ),
              ),

              // Info
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  '${visibleLessons.length} leçon${visibleLessons.length > 1 ? 's' : ''} disponible${visibleLessons.length > 1 ? 's' : ''}',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ),

              const SizedBox(height: 16),

              // List
              Expanded(
                child: visibleLessons.isEmpty
                    ? const EmptyStateWidget(
                        icon: Icons.menu_book_outlined,
                        message: 'Aucune leçon disponible',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: visibleLessons.length,
                        itemBuilder: (context, index) {
                          final lesson = visibleLessons[index];
                          final canAccess = lesson.preview || _owns;

                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              leading: Icon(
                                lesson.type == 'video'
                                    ? Icons.video_library
                                    : Icons.description,
                                color: canAccess
                                    ? Theme.of(context).primaryColor
                                    : Colors.grey,
                                size: 32,
                              ),
                              title: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      lesson.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  if (!canAccess)
                                    const Icon(Icons.lock, color: Colors.red, size: 20)
                                  else if (lesson.preview)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.orange[100],
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Text(
                                        '👁️ Aperçu',
                                        style: TextStyle(fontSize: 12),
                                      ),
                                    ),
                                ],
                              ),
                              subtitle: Text('Type: ${lesson.type}'),
                              onTap: canAccess
                                  ? () => _handleLessonTap(lesson)
                                  : () => _showBuyDialog(),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),

          // Video Modal
          if (_selectedLesson != null)
            Positioned.fill(
              child: GestureDetector(
                onTap: _closeModal,
                child: Container(
                  color: Colors.black87,
                  child: Center(
                    child: GestureDetector(
                      onTap: () {}, // Prevent closing when tapping video
                      child: Container(
                        margin: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Header
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      _selectedLesson!.title,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.close),
                                    onPressed: _closeModal,
                                  ),
                                ],
                              ),
                            ),
                            // Content
                            if (_selectedLesson!.type == 'video' &&
                                _videoController != null)
                              AspectRatio(
                                aspectRatio: _videoController!.value.aspectRatio,
                                child: VideoPlayer(_videoController!),
                              ),
                            // Controls
                            if (_videoController != null)
                              VideoProgressIndicator(
                                _videoController!,
                                allowScrubbing: true,
                              ),
                            if (_videoController != null)
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  IconButton(
                                    icon: Icon(
                                      _videoController!.value.isPlaying
                                          ? Icons.pause
                                          : Icons.play_arrow,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _videoController!.value.isPlaying
                                            ? _videoController!.pause()
                                            : _videoController!.play();
                                      });
                                    },
                                  ),
                                ],
                              ),
                            if (_selectedLesson!.type == 'doc' &&
                                _selectedLesson!.fileUrl != null)
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: ElevatedButton.icon(
                                  onPressed: () => _openDocument(
                                      _selectedLesson!.fileUrl!),
                                  icon: const Icon(Icons.download),
                                  label: const Text('Ouvrir le document'),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _handleLessonTap(Lesson lesson) async {
    if (lesson.type == 'video' && lesson.fileUrl != null) {
      _videoController?.dispose();
      _videoController = VideoPlayerController.network(lesson.fileUrl!);
      await _videoController!.initialize();
      setState(() {
        _selectedLesson = lesson;
      });
      _videoController!.play();
    } else if (lesson.type == 'doc' && lesson.fileUrl != null) {
      setState(() {
        _selectedLesson = lesson;
      });
    }
  }

  void _closeModal() {
    _videoController?.dispose();
    _videoController = null;
    setState(() {
      _selectedLesson = null;
    });
  }

  Future<void> _openDocument(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible d\'ouvrir le document')),
        );
      }
    }
  }

  void _showBuyDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Contenu verrouillé'),
        content: const Text(
          'Ce contenu nécessite l\'achat du cours. '
          'Voulez-vous procéder au paiement ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.push('/payment?courseId=${widget.courseId}');
            },
            child: const Text('Acheter'),
          ),
        ],
      ),
    );
  }
}