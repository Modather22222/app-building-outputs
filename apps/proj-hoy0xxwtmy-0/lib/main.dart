import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'state/news_store.dart';
import 'theme.dart';

void main() {
  runApp(const NewsyApp());
}

class NewsyApp extends StatefulWidget {
  const NewsyApp({super.key, this.storeFactory});

  final NewsStore Function()? storeFactory;

  @override
  State<NewsyApp> createState() => _NewsyAppState();
}

class _NewsyAppState extends State<NewsyApp> {
  late final NewsStore _store;

  @override
  void initState() {
    super.initState();
    final factory = widget.storeFactory;
    _store = factory != null ? factory() : NewsStore();
    _store.load();
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) => MaterialApp(
        title: 'نيوزي Newsy',
        debugShowCheckedModeBanner: false,
        theme: buildNewsyTheme(Brightness.light),
        darkTheme: buildNewsyTheme(Brightness.dark),
        themeMode: _store.themeMode,
        builder: (context, child) => Directionality(
          textDirection: TextDirection.rtl,
          child: child!,
        ),
        home: HomeScreen(store: _store),
      ),
    );
  }
}
