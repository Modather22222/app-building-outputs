import 'package:flutter/material.dart';

const List<List<Color>> kCardPalettes = [
  [Color(0xFF241B0F), Color(0xFFC9A227)],
  [Color(0xFF0F1720), Color(0xFF3E5C76)],
  [Color(0xFF1C1226), Color(0xFF7B4397)],
];

const expenseCategories = [
  'Food',
  'Transport',
  'Shopping',
  'Bills',
  'Fun',
  'Health',
  'Other',
];

const incomeCategories = ['Salary', 'Gift', 'Other'];

IconData categoryIcon(String category) {
  switch (category) {
    case 'Food':
      return Icons.restaurant;
    case 'Transport':
      return Icons.directions_car;
    case 'Shopping':
      return Icons.shopping_bag;
    case 'Bills':
      return Icons.receipt_long;
    case 'Fun':
      return Icons.movie;
    case 'Health':
      return Icons.favorite;
    case 'Salary':
      return Icons.work;
    case 'Gift':
      return Icons.card_giftcard;
    default:
      return Icons.category;
  }
}

String formatMoney(double amount, {bool withSign = false}) {
  final isNegative = amount < 0;
  final abs = amount.abs();
  final whole = abs.floor();
  final cents = ((abs - whole) * 100).round();
  final wholeStr = whole.toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (match) => ',',
      );
  final body = '$wholeStr.${cents.toString().padLeft(2, '0')}';
  final sign = isNegative ? '-' : (withSign ? '+' : '');
  return '$sign\$$body';
}
