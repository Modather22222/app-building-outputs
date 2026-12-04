import 'package:flutter/material.dart';

import '../controller/wallet_controller.dart';
import 'add_transaction_sheet.dart';
import 'cards_section.dart';
import 'stats_screen.dart';
import 'wallet_scope.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final WalletController _controller = WalletController();
  int _tab = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openAddSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => AddTransactionSheet(controller: _controller),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WalletScope(
      controller: _controller,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Nova Wallet'),
          actions: [
            IconButton(
              tooltip: 'Add transaction',
              onPressed: _openAddSheet,
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          tooltip: 'Add transaction',
          onPressed: _openAddSheet,
          child: const Icon(Icons.add),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (index) => setState(() => _tab = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.wallet_outlined),
              selectedIcon: Icon(Icons.wallet),
              label: 'Wallet',
            ),
            NavigationDestination(
              icon: Icon(Icons.insights_outlined),
              selectedIcon: Icon(Icons.insights),
              label: 'Stats',
            ),
          ],
        ),
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: _tab == 0
              ? const CardsSection(key: ValueKey('wallet'))
              : const StatsScreen(key: ValueKey('stats')),
        ),
      ),
    );
  }
}
