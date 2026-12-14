String exerciseEmoji(String name) {
  final normalized = name.toLowerCase();
  if (normalized.contains('squat') ||
      normalized.contains('leg') ||
      normalized.contains('lunge')) {
    return '🦵';
  }
  if (normalized.contains('deadlift') ||
      normalized.contains('row') ||
      normalized.contains('back')) {
    return '💪';
  }
  if (normalized.contains('run') ||
      normalized.contains('cardio') ||
      normalized.contains('bike')) {
    return '🏃';
  }
  if (normalized.contains('pull') || normalized.contains('chin')) {
    return '🧗';
  }
  if (normalized.contains('curl') || normalized.contains('arm')) {
    return '💪';
  }
  if (normalized.contains('plank') ||
      normalized.contains('core') ||
      normalized.contains('crunch')) {
    return '🧘';
  }
  if (normalized.contains('bench') ||
      normalized.contains('press') ||
      normalized.contains('chest')) {
    return '🏋️';
  }
  return '🏋️';
}

String formatWeight(double value) {
  if (value == value.roundToDouble()) {
    return value.toStringAsFixed(0);
  }
  return value.toStringAsFixed(1);
}
