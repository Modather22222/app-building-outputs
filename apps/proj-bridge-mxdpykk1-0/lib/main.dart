import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const TipSplitterBridgeApp());
}

class TipSplitterBridgeApp extends StatelessWidget {
  const TipSplitterBridgeApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seedColor = Color(0xFF00897B);
    return MaterialApp(
      title: 'Tip Splitter Bridge',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seedColor),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: const TipSplitterScreen(),
    );
  }
}

class TipSplitterScreen extends StatefulWidget {
  const TipSplitterScreen({super.key});

  @override
  State<TipSplitterScreen> createState() => _TipSplitterScreenState();
}

class _TipSplitterScreenState extends State<TipSplitterScreen> {
  static const double _maxTipPercent = 50;
  static const int _maxPeople = 20;

  final TextEditingController _billController = TextEditingController();
  double _tipPercent = 15;
  int _people = 2;

  @override
  void dispose() {
    _billController.dispose();
    super.dispose();
  }

  double get _billAmount {
    final text = _billController.text.trim().replaceAll(',', '.');
    final value = double.tryParse(text);
    return value == null || value < 0 ? 0 : value;
  }

  double get _tipAmount => _billAmount * _tipPercent / 100;
  double get _totalAmount => _billAmount + _tipAmount;
  double get _perPerson => _totalAmount / _people;

  String _money(double value) => '\$${value.toStringAsFixed(2)}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tip Splitter Bridge'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  controller: _billController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d*[.,]?\d{0,2}'),
                    ),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Bill amount',
                    prefixIcon: Icon(Icons.receipt_long),
                    prefixText: '\$ ',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Tip', style: theme.textTheme.titleMedium),
                            Text(
                              '${_tipPercent.toStringAsFixed(0)}%',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: colorScheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Slider(
                          value: _tipPercent,
                          min: 0,
                          max: _maxTipPercent,
                          divisions: _maxTipPercent.toInt(),
                          label: '${_tipPercent.toStringAsFixed(0)}%',
                          onChanged: (value) =>
                              setState(() => _tipPercent = value),
                        ),
                      ],
                    ),
                  ),
                ),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Split between',
                                style: theme.textTheme.titleMedium),
                            Text(
                              '$_people ${_people == 1 ? 'person' : 'people'}',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: colorScheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Slider(
                          value: _people.toDouble(),
                          min: 1,
                          max: _maxPeople.toDouble(),
                          divisions: _maxPeople - 1,
                          label:
                              '$_people ${_people == 1 ? 'person' : 'people'}',
                          onChanged: (value) =>
                              setState(() => _people = value.round()),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  color: colorScheme.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _resultRow(theme, 'Tip', _money(_tipAmount)),
                        _resultRow(theme, 'Total', _money(_totalAmount)),
                        const Divider(height: 24),
                        Text(
                          'Each person pays',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _money(_perPerson),
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _resultRow(ThemeData theme, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: theme.textTheme.bodyLarge),
          Text(value, style: theme.textTheme.bodyLarge),
        ],
      ),
    );
  }
}
