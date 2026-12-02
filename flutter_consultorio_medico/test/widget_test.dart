import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_consultorio_medico/main.dart';

void main() {
  testWidgets('a tela inicial exibe o nome do app', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ConsultorioApp());

    expect(find.text('Consultório Médico'), findsOneWidget);
  });
}
