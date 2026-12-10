import 'package:flutter/material.dart';

import '../models/article.dart';
import '../screens/article_details_screen.dart';
import '../theme.dart';

class ArticleCard extends StatelessWidget {
  const ArticleCard({super.key, required this.article});

  final Article article;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      color: cardColor(isDark),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: lineColor(isDark)),
      ),
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ArticleDetailsScreen(article: article),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: article.heroTag,
              child: _buildImage(),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0x26C9A24B)
                              : const Color(0x1FC9A24B),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          article.source,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: goldColor(isDark),
                          ),
                        ),
                      ),
                      if (article.timeAgo.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Text(
                          '• ${article.timeAgo}',
                          style: TextStyle(
                            fontSize: 12,
                            color: mutedColor(isDark),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    article.title,
                    style: headlineStyle(isDark),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (article.description.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      article.description,
                      style: TextStyle(
                        fontSize: 13.5,
                        height: 1.5,
                        color: mutedColor(isDark),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImage() {
    final image = article.imageUrl;
    if (image == null || image.isEmpty) {
      return Container(
        height: 130,
        width: double.infinity,
        decoration: _placeholderDecoration(),
        alignment: Alignment.center,
        child: const Icon(
          Icons.article_outlined,
          size: 42,
          color: kGold,
        ),
      );
    }
    return SizedBox(
      height: 190,
      width: double.infinity,
      child: Image.network(
        image,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return Container(
            decoration: _placeholderDecoration(),
            alignment: Alignment.center,
            child: const CircularProgressIndicator(
              strokeWidth: 2,
              color: kGold,
            ),
          );
        },
        errorBuilder: (_, __, ___) => Container(
          decoration: _placeholderDecoration(),
          alignment: Alignment.center,
          child: const Icon(
            Icons.article_outlined,
            size: 42,
            color: kGold,
          ),
        ),
      ),
    );
  }

  BoxDecoration _placeholderDecoration() => const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2E3140), Color(0xFF171923)],
        ),
      );
}
