enum TxType { income, expense }

class WalletCardData {
  WalletCardData({
    required this.id,
    required this.label,
    required this.holder,
    required this.maskedNumber,
    required this.balance,
    required this.paletteIndex,
  });

  final String id;
  final String label;
  final String holder;
  final String maskedNumber;
  final int paletteIndex;
  double balance;
}

class Transaction {
  const Transaction({
    required this.id,
    required this.title,
    required this.category,
    required this.type,
    required this.amount,
    required this.date,
  });

  final String id;
  final String title;
  final String category;
  final TxType type;
  final double amount;
  final DateTime date;
}
