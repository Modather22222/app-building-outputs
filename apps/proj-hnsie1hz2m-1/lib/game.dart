import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'levels.dart';

const double kTile = 44.0;
const double kPlayerW = 30.0;
const double kPlayerH = 40.0;
const double kEnemyW = 34.0;
const double kEnemyH = 30.0;
const double kMoveSpeed = 230.0;
const double kGravity = 2100.0;
const double kJumpVelocity = 760.0;
const double kMaxFall = 900.0;
const double kEnemySpeed = 60.0;
const double kStompBounce = 430.0;

class InputState {
  bool left = false;
  bool right = false;
  bool jump = false;
}

class GameCoin {
  GameCoin(this.cx, this.cy);
  final double cx;
  final double cy;
  bool collected = false;
}

class GameEnemy {
  GameEnemy(this.x, this.bottom);
  final double bottom;
  double x;
  double vx = kEnemySpeed;
  bool alive = true;
  double get y => bottom - kEnemyH;
}

class GameEngine extends ChangeNotifier {
  GameEngine(this.def, this.input) {
    _build();
  }

  final LevelDef def;
  final InputState input;

  late final int cols;
  late final int rows;
  late final List<List<int>> grid;
  late final List<GameCoin> coins;
  late final List<GameEnemy> enemies;
  late final double spawnX;
  late final double spawnY;
  late final double flagCx;
  late final double flagBottom;

  double px = 0;
  double py = 0;
  double pvx = 0;
  double pvy = 0;
  bool onGround = false;
  bool facingRight = true;
  bool dead = false;
  bool finished = false;
  int coinsCollected = 0;
  double deathTimer = 0;
  double elapsed = 0;
  double camX = 0;
  double camY = 0;
  bool _prevJump = false;
  double _deathFlash = 0;

  double get levelWidth => cols * kTile;
  double get levelHeight => rows * kTile;
  double get deathFlash => _deathFlash;
  int get totalCoins => coins.length;

  void _build() {
    rows = def.rows.length;
    cols = def.rows.map((r) => r.length).reduce(math.max);
    grid = List.generate(rows, (r) {
      final row = List<int>.filled(cols, 0);
      final src = def.rows[r];
      for (var c = 0; c < src.length; c++) {
        row[c] = switch (src[c]) {
          '#' => 1,
          '^' => 2,
          _ => 0,
        };
      }
      return row;
    });
    coins = <GameCoin>[];
    enemies = <GameEnemy>[];
    for (var r = 0; r < rows; r++) {
      final src = def.rows[r];
      for (var c = 0; c < src.length; c++) {
        switch (src[c]) {
          case 'C':
            coins.add(GameCoin(c * kTile + kTile / 2, r * kTile + kTile / 2));
          case 'E':
            enemies.add(GameEnemy(c * kTile + (kTile - kEnemyW) / 2,
                (r + 1) * kTile));
          case 'P':
            spawnX = c * kTile + (kTile - kPlayerW) / 2;
            spawnY = (r + 1) * kTile - kPlayerH;
          case 'F':
            flagCx = c * kTile + kTile / 2;
            flagBottom = (r + 1) * kTile;
          default:
            break;
        }
      }
    }
    reset();
  }

  void reset() {
    px = spawnX;
    py = spawnY;
    pvx = 0;
    pvy = 0;
    onGround = false;
    facingRight = true;
    dead = false;
    finished = false;
    deathTimer = 0;
    coinsCollected = 0;
    _deathFlash = 0;
    for (final coin in coins) {
      coin.collected = false;
    }
    for (final enemy in enemies) {
      enemy.alive = true;
      enemy.vx = kEnemySpeed;
    }
    notifyListeners();
  }

  bool _solid(int cx, int cy) {
    if (cx < 0 || cx >= cols) return true;
    if (cy < 0 || cy >= rows) return false;
    return grid[cy][cx] == 1;
  }

  bool _blocking(int cx, int cy) {
    if (cx < 0 || cx >= cols) return true;
    if (cy < 0 || cy >= rows) return false;
    return grid[cy][cx] != 0;
  }

  void _moveX(double dx) {
    px += dx;
    final y0 = ((py + 1) / kTile).floor();
    final y1 = ((py + kPlayerH - 1) / kTile).floor();
    if (dx > 0) {
      final cx = ((px + kPlayerW) / kTile).floor();
      for (var cy = y0; cy <= y1; cy++) {
        if (_solid(cx, cy)) {
          px = cx * kTile - kPlayerW;
          pvx = 0;
          break;
        }
      }
    } else if (dx < 0) {
      final cx = (px / kTile).floor();
      for (var cy = y0; cy <= y1; cy++) {
        if (_solid(cx, cy)) {
          px = (cx + 1) * kTile;
          pvx = 0;
          break;
        }
      }
    }
    if (px < 0) px = 0;
    if (px + kPlayerW > levelWidth) px = levelWidth - kPlayerW;
  }

  void _moveY(double dy) {
    py += dy;
    onGround = false;
    final x0 = ((px + 1) / kTile).floor();
    final x1 = ((px + kPlayerW - 1) / kTile).floor();
    if (dy > 0) {
      final cy = ((py + kPlayerH) / kTile).floor();
      for (var cx = x0; cx <= x1; cx++) {
        if (_solid(cx, cy)) {
          py = cy * kTile - kPlayerH;
          pvy = 0;
          onGround = true;
          break;
        }
      }
    } else if (dy < 0) {
      final cy = (py / kTile).floor();
      for (var cx = x0; cx <= x1; cx++) {
        if (_solid(cx, cy)) {
          py = (cy + 1) * kTile;
          pvy = 0;
          break;
        }
      }
    }
  }

  bool _overlapsSpike() {
    final x0 = ((px + 4) / kTile).floor();
    final x1 = ((px + kPlayerW - 4) / kTile).floor();
    final y0 = ((py + kPlayerH * 0.45) / kTile).floor();
    final y1 = ((py + kPlayerH) / kTile).floor();
    for (var cy = y0; cy <= y1; cy++) {
      for (var cx = x0; cx <= x1; cx++) {
        if (cx < 0 || cx >= cols || cy < 0 || cy >= rows) continue;
        if (grid[cy][cx] == 2) {
          final top = cy * kTile + kTile * 0.45;
          if (py + kPlayerH > top) return true;
        }
      }
    }
    return false;
  }

  void _updateEnemy(GameEnemy e, double dt) {
    e.x += e.vx * dt;
    final dir = e.vx > 0 ? 1 : -1;
    final frontX = dir > 0 ? e.x + kEnemyW + 1 : e.x - 1;
    final fcol = (frontX / kTile).floor();
    final midRow = ((e.y + kEnemyH / 2) / kTile).floor();
    final footRow = ((e.bottom + 2) / kTile).floor();
    final frontBlocked = _blocking(fcol, midRow) ||
        (footRow < rows && !_solid(fcol, footRow));
    if (frontBlocked) {
      if (_solid(fcol, midRow)) {
        e.x = dir > 0 ? fcol * kTile - kEnemyW : (fcol + 1) * kTile;
      }
      e.vx = -e.vx;
    }
    if (e.x < 0) {
      e.x = 0;
      e.vx = kEnemySpeed;
    }
    if (e.x + kEnemyW > levelWidth) {
      e.x = levelWidth - kEnemyW;
      e.vx = -kEnemySpeed;
    }
  }

  void update(double dt, double viewW, double viewH) {
    dt = math.min(dt, 1 / 30);
    elapsed += dt;
    _deathFlash = math.max(0, _deathFlash - dt * 2);

    if (finished) {
      _updateCamera(viewW, viewH);
      notifyListeners();
      return;
    }

    if (dead) {
      deathTimer -= dt;
      if (deathTimer <= 0) {
        reset();
        return;
      }
      notifyListeners();
      return;
    }

    final dir = (input.right ? 1 : 0) - (input.left ? 1 : 0);
    pvx = dir * kMoveSpeed;
    if (dir > 0) facingRight = true;
    if (dir < 0) facingRight = false;

    if (input.jump && !_prevJump && onGround) {
      pvy = -kJumpVelocity;
      onGround = false;
    }
    _prevJump = input.jump;

    pvy = math.min(pvy + kGravity * dt, kMaxFall);
    _moveX(pvx * dt);
    _moveY(pvy * dt);

    final pLeft = px + 2;
    final pRight = px + kPlayerW - 2;
    final pTop = py + 2;
    final pBottom = py + kPlayerH;

    for (final coin in coins) {
      if (coin.collected) continue;
      if ((coin.cx - (px + kPlayerW / 2)).abs() < kTile * 0.55 &&
          (coin.cy - (py + kPlayerH / 2)).abs() < kTile * 0.55) {
        coin.collected = true;
        coinsCollected++;
      }
    }

    for (final enemy in enemies) {
      if (!enemy.alive) continue;
      _updateEnemy(enemy, dt);
      if (pLeft < enemy.x + kEnemyW &&
          pRight > enemy.x &&
          pTop < enemy.y + kEnemyH &&
          pBottom > enemy.y) {
        if (pvy > 0 && pBottom - enemy.y <= 28) {
          enemy.alive = false;
          pvy = -kStompBounce;
        } else {
          _kill();
          break;
        }
      }
    }

    if (!dead && _overlapsSpike()) _kill();
    if (!dead && py > levelHeight + 120) _kill();

    if (!dead &&
        !finished &&
        (px + kPlayerW / 2 - flagCx).abs() < kTile * 0.6 &&
        pBottom > flagBottom - kTile * 2.2 &&
        py < flagBottom) {
      finished = true;
    }

    _updateCamera(viewW, viewH);
    notifyListeners();
  }

  void _kill() {
    dead = true;
    deathTimer = 0.65;
    _deathFlash = 1;
  }

  void _updateCamera(double viewW, double viewH) {
    if (levelWidth <= viewW) {
      camX = (levelWidth - viewW) / 2;
    } else {
      camX = (px + kPlayerW / 2 - viewW / 2)
          .clamp(0.0, levelWidth - viewW);
    }
    if (levelHeight <= viewH) {
      camY = (levelHeight - viewH) / 2;
    } else {
      camY = (py + kPlayerH / 2 - viewH / 2)
          .clamp(0.0, levelHeight - viewH);
    }
  }
}
