import 'package:flutter/material.dart';

import '../state/news_store.dart';
import '../theme.dart';
import '../widgets/article_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store});

  final NewsStore store;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Scaffold(
          appBar: AppBar(
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('نيوزي'),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0x26C9A24B)
                        : const Color(0x1FC9A24B),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Newsy',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                      color: goldColor(isDark),
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'الوضع الليلي / النهاري',
                onPressed: store.toggleTheme,
                icon: Icon(switch (store.themeMode) {
                  ThemeMode.system => Icons.brightness_auto,
                  ThemeMode.light => Icons.light_mode,
                  ThemeMode.dark => Icons.dark_mode,
                }),
              ),
              IconButton(
                tooltip: 'تحديث الأخبار',
                onPressed: () => store.load(),
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: TextField(
                  controller: _search,
                  onChanged: store.setQuery,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'ابحث في الأخبار…',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: cardColor(isDark),
                    contentPadding: EdgeInsets.zero,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: kGold, width: 1.4),
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    _chip(store, isDark, NewsFilter.all, 'الكل'),
                    const SizedBox(width: 8),
                    _chip(store, isDark, NewsFilter.arabic, 'عربي'),
                    const SizedBox(width: 8),
                    _chip(store, isDark, NewsFilter.english, 'English'),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Expanded(child: _buildBody(context, store)),
            ],
          ),
        );
      },
    );
  }

  Widget _chip(
    NewsStore store,
    bool isDark,
    NewsFilter value,
    String label,
  ) {
    final selected = store.filter == value;
    return ChoiceChip(
      selected: selected,
      showCheckmark: false,
      label: Text(label),
      labelStyle: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: selected
            ? const Color(0xFF1D1B16)
            : mutedColor(isDark),
      ),
      selectedColor: kGold,
      backgroundColor: cardColor(isDark),
      side: BorderSide(color: selected ? kGold : lineColor(isDark)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      onSelected: (_) => store.setFilter(value),
    );
  }

  Widget _buildBody(BuildContext context, NewsStore store) {
    switch (store.status) {
      case NewsStatus.loading:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(color: kGold),
              const SizedBox(height: 14),
              Text(
                'جارٍ جلب الأخبار…',
                style: TextStyle(
                  color: mutedColor(
                    Theme.of(context).brightness == Brightness.dark,
                  ),
                ),
              ),
            ],
          ),
        );
      case NewsStatus.error:
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.wifi_off, size: 52, color: mutedColor(isDark)),
                const SizedBox(height: 12),
                Text('تعذّر جلب الأخبار', style: headlineStyle(isDark)),
                const SizedBox(height: 6),
                Text(
                  'تحقّق من اتصالك بالإنترنت ثم أعد المحاولة.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: mutedColor(isDark)),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: () => store.load(),
                  icon: const Icon(Icons.refresh),
                  label: const Text('إعادة المحاولة'),
                ),
              ],
            ),
          ),
        );
      case NewsStatus.ready:
        final list = store.visibleArticles;
        if (list.isEmpty) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final message = store.hasQuery
              ? 'لا توجد نتائج مطابقة لبحثك.'
              : 'لا توجد أخبار لعرضها حالياً.';
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  store.hasQuery ? Icons.search_off : Icons.article_outlined,
                  size: 52,
                  color: mutedColor(isDark),
                ),
                const SizedBox(height: 12),
                Text(message, style: TextStyle(color: mutedColor(isDark))),
              ],
            ),
          );
        }
        return RefreshIndicator(
          color: kGold,
          onRefresh: () => store.load(),
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(top: 4, bottom: 24),
            itemCount: list.length,
            itemBuilder: (context, index) => ArticleCard(article: list[index]),
          ),
        );
    }
  }
}
