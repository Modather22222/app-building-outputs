import 'package:flutter/foundation.dart';

import '../models.dart';

class WalletController extends ChangeNotifier {
  WalletController() {
    _seed();
  }

  final List<WalletCardData> _cards = <WalletCardData>[];
  final List<Transaction> _transactions = <Transaction>[];
  int _activeCard = 0;
  int _nextId = 0;

  List<WalletCardData> get cards => List.unmodifiable(_cards);
  List<Transaction> get transactions => List.unmodifiable(_transactions);
  int get activeCardIndex => _activeCard;

  double get totalBalance =>
      _cards.fold(0.0, (sum, card) => sum + card.balance);

  double get monthIncome => _sumSince(TxType.income, _startOfMonth());
  double get monthExpense => _sumSince(TxType.expense, _startOfMonth());

  Map<String, double> get expensesByCategory {
    final totals = <String, double>{};
    for (final tx in _transactions) {
      if (tx.type == TxType.expense) {
        totals[tx.category] = (totals[tx.category] ?? 0.0) + tx.amount;
      }
    }
    return totals;
  }

  List<({String label, double total})> get last7Days {
    const labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return List.generate(7, (i) {
      final day = today.subtract(Duration(days: 6 - i));
      final total = _transactions
          .where((tx) => tx.type == TxType.expense && _isSameDay(tx.date, day))
          .fold(0.0, (sum, tx) => sum + tx.amount);
      return (label: labels[day.weekday - 1], total: total);
    });
  }

  void selectCard(int index) {
    final next = _clampIndex(index);
    if (next == _activeCard) return;
    _activeCard = next;
    notifyListeners();
  }

  bool addTransaction({
    required String title,
    required String category,
    required TxType type,
    required double amount,
  }) {
    final trimmed = title.trim();
    if (trimmed.isEmpty || amount <= 0) return false;
    final card = _cards[_clampIndex(_activeCard)];
    _transactions.insert(
      0,
      Transaction(
        id: 'tx-${_nextId++}',
        title: trimmed,
        category: category,
        type: type,
        amount: amount,
        date: DateTime.now(),
      ),
    );
    card.balance += type == TxType.income ? amount : -amount;
    notifyListeners();
    return true;
  }

  int _clampIndex(int index) {
    if (_cards.isEmpty) return 0;
    if (index < 0) return 0;
    if (index > _cards.length - 1) return _cards.length - 1;
    return index;
  }

  DateTime _startOfMonth() {
    final now = DateTime.now();
    return DateTime(now.year, now.month);
  }

  double _sumSince(TxType type, DateTime start) => _transactions
      .where((tx) => tx.type == type && !tx.date.isBefore(start))
      .fold(0.0, (sum, tx) => sum + tx.amount);

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  void _seed() {
    _cards.addAll([
      WalletCardData(
        id: 'nova-gold',
        label: 'Nova Gold',
        holder: 'ALEX MORGAN',
        maskedNumber: '•••• 4821',
        balance: 12480.55,
        paletteIndex: 0,
      ),
      WalletCardData(
        id: 'onyx-elite',
        label: 'Onyx Elite',
        holder: 'ALEX MORGAN',
        maskedNumber: '•••• 7350',
        balance: 8260.20,
        paletteIndex: 1,
      ),
      WalletCardData(
        id: 'violet-reserve',
        label: 'Violet Reserve',
        holder: 'ALEX MORGAN',
        maskedNumber: '•••• 1194',
        balance: 3975.00,
        paletteIndex: 2,
      ),
    ]);

    final now = DateTime.now();
    void add(
      String title,
      String category,
      TxType type,
      double amount,
      int daysAgo,
      int hour,
    ) {
      final day =
          DateTime(now.year, now.month, now.day).subtract(Duration(days: daysAgo));
      _transactions.add(Transaction(
        id: 'seed-${_nextId++}',
        title: title,
        category: category,
        type: type,
        amount: amount,
        date: day.add(Duration(hours: hour)),
      ));
    }

    add('Grocery Mart', 'Food', TxType.expense, 86.40, 0, 9);
    add('Ride home', 'Transport', TxType.expense, 14.75, 0, 7);
    add('Monthly salary', 'Salary', TxType.income, 4200.00, 2, 9);
    add('Cinema night', 'Fun', TxType.expense, 32.00, 1, 21);
    add('Electric bill', 'Bills', TxType.expense, 120.00, 1, 8);
    add('Sneakers', 'Shopping', TxType.expense, 149.99, 2, 15);
    add('Coffee bar', 'Food', TxType.expense, 6.50, 3, 7);
    add('Pharmacy', 'Health', TxType.expense, 23.10, 4, 12);
    add('Freelance gig', 'Gift', TxType.income, 650.00, 5, 14);
    add('Gym membership', 'Health', TxType.expense, 45.00, 6, 6);

    _transactions.sort((a, b) => b.date.compareTo(a.date));
  }
}
