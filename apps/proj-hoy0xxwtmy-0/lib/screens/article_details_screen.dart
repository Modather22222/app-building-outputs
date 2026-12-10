import 'package:flutter/material.dart';

import '../models/article.dart';
import '../theme.dart';

class ArticleDetailsScreen extends StatelessWidget {
  const ArticleDetailsScreen({super.key, required this.article});

  final Article article;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: Text(article.source)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Hero(
              tag: article.heroTag,
              child: _header(isDark),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _sourceChip(isDark),
                      if (article.timeAgo.isNotEmpty)
                        Text(
                          '• ${article.timeAgo}',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: mutedColor(isDark),
                          ),
                        ),
                      _languageChip(isDark),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    article.title,
                    style: headlineStyle(isDark, size: 24, height: 1.4),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    height: 2,
                    width: 56,
                    color: kGold,
                  ),
                  const SizedBox(height: 16),
                  if (article.description.isNotEmpty)
                    SelectableText(
                      article.description,
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.8,
                        color: fgColor(isDark),
                      ),
                    )
                  else
                    Text(
                      'هذا الخبر ورد دون ملخّص نصي في المصدر.',
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.7,
                        color: mutedColor(isDark),
                      ),
                    ),
                  if (article.link.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    _linkBox(isDark),
                  ],
                  const SizedBox(height: 28),
                  Center(
                    child: Text(
                      'نيوزي • Newsy',
                      style: TextStyle(
                        fontSize: 12,
                        letterSpacing: 1.2,
                        color: mutedColor(isDark),
                      ),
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

  Widget _header(bool isDark) {
    final image = article.imageUrl;
    if (image == null || image.isEmpty) {
      return Container(
        height: 170,
        width: double.infinity,
        decoration: _placeholderDecoration(),
        alignment: Alignment.center,
        child: const Icon(Icons.article_outlined, size: 64, color: kGold),
      );
    }
    return Image.network(
      image,
      height: 260,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        height: 170,
        width: double.infinity,
        decoration: _placeholderDecoration(),
        alignment: Alignment.center,
        child: const Icon(Icons.article_outlined, size: 64, color: kGold),
      ),
    );
  }

  Widget _sourceChip(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0x26C9A24B) : const Color(0x1FC9A24B),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        article.source,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: goldColor(isDark),
        ),
      ),
    );
  }

  Widget _languageChip(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: lineColor(isDark)),
      ),
      child: Text(
        article.isArabic ? 'عربي' : 'English',
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: mutedColor(isDark),
        ),
      ),
    );
  }

  Widget _linkBox(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardColor(isDark),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: lineColor(isDark)),
      ),
      child: Row(
        children: [
          Icon(Icons.link, size: 18, color: goldColor(isDark)),
          const SizedBox(width: 8),
          Expanded(
            child: SelectableText(
              article.link,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.4,
                color: mutedColor(isDark),
              ),
            ),
          ),
        ],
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
