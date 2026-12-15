class Note {
  const Note({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.updatedAt,
    this.pinned = false,
  });

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool pinned;

  bool get hasBody => body.trim().isNotEmpty;

  String get preview => body.replaceAll(RegExp(r'\s+'), ' ').trim();

  Note copyWith({
    String? title,
    String? body,
    DateTime? updatedAt,
    bool? pinned,
  }) {
    return Note(
      id: id,
      title: title ?? this.title,
      body: body ?? this.body,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      pinned: pinned ?? this.pinned,
    );
  }
}
