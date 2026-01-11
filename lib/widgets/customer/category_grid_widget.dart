import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../l10n/app_localizations.dart';

class CategoryGridWidget extends StatelessWidget {
  const CategoryGridWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final categories = [
      {
        'icon': Icons.cut,
        'name': l10n.language == 'Language' ? 'Hair Care' : 'Juukseteenused',
        'color': const Color(0xFF8B5FBF),
        'route': '/category/hair-care'
      },
      {
        'icon': Icons.spa,
        'name': l10n.language == 'Language' ? 'Facial & Skin' : 'Nägu ja nahk',
        'color': const Color(0xFF051850),
        'route': '/category/facial'
      },
      {
        'icon': Icons.self_improvement,
        'name': l10n.language == 'Language' ? 'Massage' : 'Massaaž',
        'color': const Color(0xFFE91E63),
        'route': '/category/massage'
      },
      {
        'icon': Icons.palette,
        'name': l10n.language == 'Language' ? 'Makeup' : 'Meik',
        'color': const Color(0xFFFF9800),
        'route': '/category/makeup'
      },
      {
        'icon': Icons.volunteer_activism,
        'name': l10n.language == 'Language' ? 'Nails' : 'Küüned',
        'color': const Color(0xFF4CAF50),
        'route': '/category/nails'
      },
      {
        'icon': Icons.visibility,
        'name': l10n.language == 'Language' ? 'Eyebrows & Lashes' : 'Kulmud ja ripsmed',
        'color': const Color(0xFF9C27B0),
        'route': '/category/eyebrows-lashes'
      },
    ];

    return SizedBox(
      height: 200,
      child: GridView.builder(
        scrollDirection: Axis.horizontal,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 1.2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          return GestureDetector(
            onTap: () => context.go(category['route'] as String),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withValues(alpha: 0.1),
                    spreadRadius: 1,
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: (category['color'] as Color).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      category['icon'] as IconData,
                      color: category['color'] as Color,
                      size: 24,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    category['name'] as String,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}