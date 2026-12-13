import 'package:flutter/foundation.dart';

@immutable
class PasswordNote {
  const PasswordNote({
    required this.id,
    required this.title,
    required this.username,
    required this.password,
    this.note = '',
  });

  final String id;
  final String title;
  final String username;
  final String password;
  final String note;

  PasswordNote copyWith({
    String? title,
    String? username,
    String? password,
    String? note,
  }) {
    return PasswordNote(
      id: id,
      title: title ?? this.title,
      username: username ?? this.username,
      password: password ?? this.password,
      note: note ?? this.note,
    );
  }
}
