import 'package:flutter_test/flutter_test.dart';
import 'package:stress_stress036/main.dart';

void main() {
  testWidgets('renders the notes list screen with seeded notes', (tester) async {
    await tester.pumpWidget(const NotesApp());

    expect(find.text('Stress stress036'), findsOneWidget);
    expect(find.text('Welcome'), findsOneWidget);
    expect(find.byTooltip('Add note'), findsOneWidget);
  });
}
