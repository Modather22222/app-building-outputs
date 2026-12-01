import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'game.dart';
import 'levels.dart';
import 'progress.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.levelIndex,
    required this.progress,
  });

  final int levelIndex;
  final Progress progress;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late final InputState _input;
  late final GameEngine _engine;
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  Size _view = const Size(400, 700);
  bool _completed = false;

  LevelDef get _level => kLevels[widget.levelIndex];

  @override
  void initState() {
    super.initState();
    _input = InputState();
    _engine = GameEngine(_level, _input);
    _ticker = createTicker(_tick)..start();
  }

  void _tick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    _engine.update(dt, _view.width, _view.height);
    if (_engine.finished && !_completed) {
      _completed = true;
      widget.progress
          .completeLevel(widget.levelIndex, _engine.coinsCollected);
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _engine.dispose();
    super.dispose();
  }

  void _restart() {
    setState(() {
      _completed = false;
      _engine.reset();
      _last = Duration.zero;
    });
  }

  void _goNext() {
    final next = widget.levelIndex + 1;
    if (next < kLevels.length) {
      Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
        builder: (_) => GameScreen(
          levelIndex: next,
          progress: widget.progress,
        ),
      ));
    } else {
      Navigator.of(context).popUntil((r) => r.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    _view = size;
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFF87CEEB),
      body: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: GamePainter(_engine)),
          ),
          SafeArea(
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back),
                      color: Colors.white,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    Expanded(
                      child: Text(
                        'Level ${widget.levelIndex + 1}: ${_level.name}',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          shadows: const [
                            Shadow(blurRadius: 4, color: Colors.black38),
                          ],
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh),
                      color: Colors.white,
                      onPressed: _restart,
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.monetization_on,
                        color: Color(0xFFFFD54F)),
                    const SizedBox(width: 6),
                    Text(
                      '${_engine.coinsCollected} / ${_engine.totalCoins}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (_engine.deathFlash > 0)
            IgnorePointer(
              child: ColoredBox(
                color: Colors.red.withValues(
                    alpha: 0.35 * _engine.deathFlash),
                child: const SizedBox.expand(),
              ),
            ),
          if (_engine.dead && !_completed)
            const Center(
              child: Text(
                'Ouch!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  shadows: [Shadow(blurRadius: 8, color: Colors.black45)],
                ),
              ),
            ),
          if (_completed)
            Center(
              child: Card(
                elevation: 8,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.levelIndex + 1 < kLevels.length
                            ? 'Level Complete!'
                            : 'All Levels Clear!',
                        style: theme.textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.monetization_on,
                              color: Color(0xFFF9A825)),
                          const SizedBox(width: 6),
                          Text(
                              '${_engine.coinsCollected} / ${_engine.totalCoins} coins'),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          OutlinedButton(
                            onPressed: _restart,
                            child: const Text('Replay'),
                          ),
                          const SizedBox(width: 12),
                          OutlinedButton(
                            onPressed: () => Navigator.of(context)
                                .popUntil((r) => r.isFirst),
                            child: const Text('Levels'),
                          ),
                          const SizedBox(width: 12),
                          FilledButton(
                            onPressed: _goNext,
                            child: Text(
                                widget.levelIndex + 1 < kLevels.length
                                    ? 'Next'
                                    : 'Done'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        _HoldButton(
                          icon: Icons.arrow_back_ios_new,
                          onChange: (v) => _input.left = v,
                        ),
                        const SizedBox(width: 16),
                        _HoldButton(
                          icon: Icons.arrow_forward_ios,
                          onChange: (v) => _input.right = v,
                        ),
                      ],
                    ),
                    _HoldButton(
                      icon: Icons.arrow_upward,
                      size: 88,
                      onChange: (v) => _input.jump = v,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HoldButton extends StatelessWidget {
  const _HoldButton({
    required this.icon,
    required this.onChange,
    this.size = 72,
  });

  final IconData icon;
  final ValueChanged<bool> onChange;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => onChange(true),
      onPointerUp: (_) => onChange(false),
      onPointerCancel: (_) => onChange(false),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.35),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: size * 0.45),
      ),
    );
  }
}

class GamePainter extends CustomPainter {
  GamePainter(this.engine) : super(repaint: engine);

  final GameEngine engine;

  static const Color _skyTop = Color(0xFF6BB6E8);
  static const Color _skyBottom = Color(0xFFB7E3F7);
  static const Color _dirt = Color(0xFF8D5A2B);
  static const Color _dirtDark = Color(0xFF6B431E);
  static const Color _grass = Color(0xFF58B85C);

  @override
  void paint(Canvas canvas, Size size) {
    final sky = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas.drawRect(
      sky,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_skyTop, _skyBottom],
        ).createShader(sky),
    );

    canvas.save();
    canvas.translate(-engine.camX, -engine.camY);

    final t = kTile;
    final c0 = math.max(0, (engine.camX / t).floor() - 1);
    final c1 = math.min(engine.cols - 1,
        ((engine.camX + size.width) / t).ceil() + 1);
    final r0 = math.max(0, (engine.camY / t).floor() - 1);
    final r1 = math.min(engine.rows - 1,
        ((engine.camY + size.height) / t).ceil() + 1);

    final tilePaint = Paint();
    final grassPaint = Paint()..color = _grass;
    for (var r = r0; r <= r1; r++) {
      for (var c = c0; c <= c1; c++) {
        final cell = engine.grid[r][c];
        final x = c * t;
        final y = r * t;
        if (cell == 1) {
          tilePaint.color =
              (c + r).isEven ? _dirt : _dirtDark;
          canvas.drawRect(
              Rect.fromLTWH(x, y, t, t), tilePaint);
          final topExposed =
              r == 0 || engine.grid[r - 1][c] != 1;
          if (topExposed) {
            canvas.drawRect(
                Rect.fromLTWH(x, y, t, t * 0.28), grassPaint);
          }
        } else if (cell == 2) {
          final spike = Path()
            ..moveTo(x + 2, y + t)
            ..lineTo(x + t / 2, y + t * 0.35)
            ..lineTo(x + t - 2, y + t)
            ..close();
          canvas.drawPath(spike, Paint()..color = const Color(0xFF9E9E9E));
          canvas.drawPath(
              spike,
              Paint()
                ..color = const Color(0xFF616161)
                ..style = PaintingStyle.stroke
                ..strokeWidth = 2);
        }
      }
    }

    _drawFlag(canvas);
    for (final coin in engine.coins) {
      if (coin.collected) continue;
      final bob =
          math.sin(engine.elapsed * 4 + coin.cx * 0.08) * 3;
      final center = Offset(coin.cx, coin.cy + bob);
      canvas.drawCircle(center, t * 0.28,
          Paint()..color = const Color(0xFFF9A825));
      canvas.drawCircle(center, t * 0.28,
          Paint()
            ..color = const Color(0xFFFDD835)
            ..style = PaintingStyle.stroke
            ..strokeWidth = t * 0.1);
    }
    for (final enemy in engine.enemies) {
      if (!enemy.alive) continue;
      _drawEnemy(canvas, enemy.x, enemy.y);
    }
    if (!engine.dead) {
      _drawPlayer(canvas);
    }
    canvas.restore();
  }

  void _drawFlag(Canvas canvas) {
    final t = kTile;
    final baseX = engine.flagCx;
    final baseY = engine.flagBottom;
    final poleTop = baseY - t * 2.2;
    canvas.drawRect(
      Rect.fromLTWH(baseX - 3, poleTop, 6, t * 2.2),
      Paint()..color = const Color(0xFF757575),
    );
    final flag = Path()
      ..moveTo(baseX + 3, poleTop)
      ..lineTo(baseX + t * 0.9, poleTop + t * 0.35)
      ..lineTo(baseX + 3, poleTop + t * 0.7)
      ..close();
    canvas.drawPath(flag, Paint()..color = const Color(0xFF43A047));
    canvas.drawCircle(
        Offset(baseX, poleTop), 5, Paint()..color = const Color(0xFFFDD835));
  }

  void _drawEnemy(Canvas canvas, double x, double y) {
    final rect = Rect.fromLTWH(x, y, kEnemyW, kEnemyH);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(10)),
      Paint()..color = const Color(0xFFE53935),
    );
    final eyeY = y + kEnemyH * 0.35;
    for (final dx in [0.3, 0.7]) {
      final cx = x + kEnemyW * dx;
      canvas.drawCircle(Offset(cx, eyeY), 5,
          Paint()..color = Colors.white);
      canvas.drawCircle(Offset(cx, eyeY), 2.5,
          Paint()..color = Colors.black87);
    }
  }

  void _drawPlayer(Canvas canvas) {
    final rect = Rect.fromLTWH(
        engine.px, engine.py, kPlayerW, kPlayerH);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(8)),
      Paint()..color = const Color(0xFF1E88E5),
    );
    final eyeY = engine.py + kPlayerH * 0.3;
    final dir = engine.facingRight ? 1.0 : -1.0;
    final mid = engine.px + kPlayerW / 2;
    canvas.drawCircle(
        Offset(mid + dir * 3, eyeY), 4.5, Paint()..color = Colors.white);
    canvas.drawCircle(
        Offset(mid + dir * 11, eyeY), 4.5, Paint()..color = Colors.white);
    canvas.drawCircle(
        Offset(mid + dir * 4.5, eyeY), 2.2, Paint()..color = Colors.black87);
    canvas.drawCircle(
        Offset(mid + dir * 12.5, eyeY), 2.2, Paint()..color = Colors.black87);
  }

  @override
  bool shouldRepaint(covariant GamePainter oldDelegate) => false;
}
