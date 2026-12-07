import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const TipSplitterApp());

class TipSplitterApp extends StatelessWidget {
  const TipSplitterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tip Splitter Two',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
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
  static const double _maxTipPercent = 30;
  static const int _maxPeople = 20;

  final TextEditingController _billController = TextEditingController();
  double _tipPercent = 15;
  int _people = 1;

  @override
  void dispose() {
    _billController.dispose();
    super.dispose();
  }

  double get _bill => double.tryParse(_billController.text.trim()) ?? 0;
  double get _tip => _bill * _tipPercent / 100;
  double get _total => _bill + _tip;
  double get _perPerson => _total / _people;

  static String _money(double value) => '\$${value.toStringAsFixed(2)}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tip Splitter Two')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _billController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                ],
                decoration: const InputDecoration(
                  labelText: 'Bill amount',
                  hintText: '0.00',
                  prefixIcon: Icon(Icons.receipt_long_outlined),
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 24),
              Text(
                'Tip ${_tipPercent.round()}%',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Slider(
                key: const Key('tip_slider'),
                value: _tipPercent,
                min: 0,
                max: _maxTipPercent,
                divisions: _maxTipPercent.round(),
                label: '${_tipPercent.round()}%',
                onChanged: (value) => setState(() => _tipPercent = value),
              ),
              SegmentedButton<double>(
                segments: const [
                  ButtonSegment(value: 10, label: Text('10%')),
                  ButtonSegment(value: 15, label: Text('15%')),
                  ButtonSegment(value: 18, label: Text('18%')),
                  ButtonSegment(value: 20, label: Text('20%')),
                ],
                selected: {_tipPercent},
                onSelectionChanged: (selection) {
                  if (selection.isEmpty) return;
                  setState(() => _tipPercent = selection.first);
                },
              ),
              const SizedBox(height: 24),
              Text(
                'Split between $_people ${_people == 1 ? 'person' : 'people'}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    key: const Key('remove_person'),
                    onPressed:
                        _people > 1 ? () => setState(() => _people--) : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '$_people',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(width: 12),
                  IconButton(
                    key: const Key('add_person'),
                    onPressed: _people < _maxPeople
                        ? () => setState(() => _people++)
                        : null,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _resultRow(context, 'Tip', _money(_tip)),
                      _resultRow(context, 'Total', _money(_total)),
                      const Divider(),
                      _resultRow(context, 'Per person', _money(_perPerson),
                          highlight: true),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _resultRow(
    BuildContext context,
    String label,
    String value, {
    bool highlight = false,
  }) {
    final style = highlight
        ? Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            )
        : Theme.of(context).textTheme.bodyLarge;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(
            value,
            key: highlight ? const Key('per_person') : null,
            style: style,
          ),
        ],
      ),
    );
  }
}
