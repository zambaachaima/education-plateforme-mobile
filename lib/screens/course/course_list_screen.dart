import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/course_provider.dart';
import '../../providers/purchase_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/course_card.dart';
import '../../widgets/empty_state_widget.dart';

class CourseListScreen extends StatefulWidget {
  const CourseListScreen({super.key});

  @override
  State<CourseListScreen> createState() => _CourseListScreenState();
}

class _CourseListScreenState extends State<CourseListScreen> {
  final PurchaseProvider _purchaseProvider = PurchaseProvider();
  List<String> _ownedCourseIds = [];

  @override
  void initState() {
    super.initState();
    _loadOwnedCourses();
  }

  void _loadOwnedCourses() {
    final user = context.read<AuthProvider>().user;
    if (user != null) {
      _purchaseProvider.getUserOwnedCourses(user.uid).listen((courseIds) {
        setState(() => _ownedCourseIds = courseIds);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final courseProvider = context.watch<CourseProvider>();
    final visibleCourses =
        courseProvider.courses.where((c) => c.isPublished).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Catalogue des cours'),
      ),
      body: visibleCourses.isEmpty
          ? const EmptyStateWidget(
              icon: Icons.school_outlined,
              message: 'Aucun cours disponible',
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 1,
                childAspectRatio: 1.2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: visibleCourses.length,
              itemBuilder: (context, index) {
                final course = visibleCourses[index];
                final isOwned = _ownedCourseIds.contains(course.id);
                
                return CourseCard(
                  course: course,
                  isOwned: isOwned,
                  onBuy: () => context.push('/payment?courseId=${course.id}'),
                  onLessons: () => context.push('/lesson/${course.id}'),
                  onQuizzes: () => context.push('/quizzes/${course.id}'),
                );
              },
            ),
    );
  }
}
