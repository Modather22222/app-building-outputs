import 'package:flutter/material.dart';

import 'game_screen.dart';
import 'levels.dart';
import 'progress.dart';

void main() {
  runApp(const PixelJumperApp());
}

class PixelJumperApp extends StatefulWidget {
  const PixelJumperApp({super.key});

  @override
  State<PixelJumperApp> createState() => _PixelJumperAppState();
}

class _PixelJumperAppState extends State<PixelJumperApp> {
  final Progress _progress = Progress();

  @override
  void initState() {
    super.initState();
    _progress.load();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pixel Jumper',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: LevelSelectScreen(progress: _progress),
    );
  }
}

class LevelSelectScreen extends StatelessWidget {
  const LevelSelectScreen({super.key, required this.progress});

  final Progress progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pixel Jumper'),
        centerTitle: true,
      ),
      body: ListenableBuilder(
        listenable: progress,
        builder: (context, _) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.monetization_on,
                        color: Color(0xFFF9A825)),
                    const SizedBox(width: 6),
                    Text(
                      '${progress.totalCoins} coins',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(width: 16),
                    const Icon(Icons.flag, color: Colors.green),
                    const SizedBox(width: 6),
                    Text(
                      '${progress.completedCount} / ${kLevels.length} cleared',
                      style: theme.textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
              Text(
                'Stomp enemies, dodge spikes, grab coins, reach the flag!',
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 180,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.9,
                  ),
                  itemCount: kLevels.length,
                  itemBuilder: (context, index) {
                    final unlocked = progress.isUnlocked(index);
                    final best = progress.bestCoins[index];
                    return _LevelCard(
                      index: index,
                      name: kLevels[index].name,
                      unlocked: unlocked,
                      bestCoins: best,
                      onTap: unlocked
                          ? () {
                              Navigator.of(context)
                                  .push(MaterialPageRoute<void>(
                                builder: (_) => GameScreen(
                                  levelIndex: index,
                                  progress: progress,
                                ),
                              ));
                            }
                          : null,
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({
    required this.index,
    required this.name,
    required this.unlocked,
    required this.bestCoins,
    required this.onTap,
  });

  final int index;
  final String name;
  final bool unlocked;
  final int bestCoins;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (unlocked)
                Text(
                  '${index + 1}',
                  style: theme.textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                )
              else
                Icon(Icons.lock, size: 40, color: colors.onSurfaceVariant),
              const SizedBox(height: 6),
              Text(
                unlocked ? name : 'Locked',
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.monetization_on,
                      size: 16, color: Color(0xFFF9A825)),
                  const SizedBox(width: 4),
                  Text('$bestCoins', style: theme.textTheme.bodySmall),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
