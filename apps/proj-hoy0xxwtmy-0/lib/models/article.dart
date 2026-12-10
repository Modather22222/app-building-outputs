class Article {
  const Article({
    required this.title,
    required this.link,
    required this.source,
    required this.language,
    this.description = '',
    this.imageUrl,
    this.publishedAt,
  });

  final String title;
  final String description;
  final String link;
  final String? imageUrl;
  final String source;
  final String language;
  final DateTime? publishedAt;

  bool get isArabic => language == 'ar';

  String get heroTag => 'newsy-hero-${link.isEmpty ? title : link}';

  String get timeAgo {
    final published = publishedAt;
    if (published == null) return '';
    final diff = DateTime.now().difference(published);
    if (diff.inSeconds < 60) return 'الآن';
    final minutes = diff.inMinutes;
    if (minutes < 60) {
      return 'قبل ${_plural(minutes, 'دقيقة', 'دقيقتين', 'دقائق')}';
    }
    final hours = diff.inHours;
    if (hours < 24) {
      return 'قبل ${_plural(hours, 'ساعة', 'ساعتين', 'ساعات')}';
    }
    final days = diff.inDays;
    return 'قبل ${_plural(days, 'يوم', 'يومين', 'أيام')}';
  }

  static String _plural(int n, String one, String two, String many) {
    if (n == 1) return one;
    if (n == 2) return two;
    if (n >= 3 && n <= 10) return '$n $many';
    return '$n $one';
  }
}
