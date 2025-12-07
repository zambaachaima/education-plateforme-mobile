import 'package:flutter/material.dart';
import '../models/course_model.dart';

class CourseCard extends StatelessWidget {
  final Course course;
  final bool isOwned;
  final bool isAdmin;
  final VoidCallback? onTap;
  final VoidCallback? onBuy;
  final VoidCallback? onLessons;
  final VoidCallback? onQuizzes;

  const CourseCard({
    super.key,
    required this.course,
    this.isOwned = false,
    this.isAdmin = false,
    this.onTap,
    this.onBuy,
    this.onLessons,
    this.onQuizzes,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Expanded(
                    child: Text(
                      course.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (!course.isPublished)
                    _buildBadge('Brouillon', Colors.grey)
                  else if (isOwned && !isAdmin)
                    _buildBadge('✓ Acheté', Colors.green)
                  else if (!isAdmin)
                    _buildBadge('🔒', Colors.red),
                ],
              ),
              const SizedBox(height: 12),

              // Description
              Text(
                course.description,
                style: TextStyle(color: Colors.grey[600]),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const Spacer(),

              // Price
              Text(
                '${course.price.toStringAsFixed(2)} TND',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF10B981),
                ),
              ),
              const SizedBox(height: 12),

              // Actions
              if (isAdmin)
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: onLessons,
                        icon: const Icon(Icons.menu_book, size: 16),
                        label: const Text('Leçons'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey[600],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: onQuizzes,
                        icon: const Icon(Icons.quiz, size: 16),
                        label: const Text('Quiz'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey[600],
                        ),
                      ),
                    ),
                  ],
                )
              else if (isOwned)
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: onLessons,
                        icon: const Icon(Icons.menu_book, size: 16),
                        label: const Text('Leçons'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: onQuizzes,
                        icon: const Icon(Icons.quiz, size: 16),
                        label: const Text('Quiz'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF59E0B),
                        ),
                      ),
                    ),
                  ],
                )
              else
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onBuy,
                    icon: const Icon(Icons.shopping_cart),
                    label: const Text('Acheter ce cours'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
