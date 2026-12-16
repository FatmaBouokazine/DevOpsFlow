import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:devopsflow/main.dart';
import 'package:devopsflow/core/services/preferences_service.dart';
import 'package:devopsflow/core/theme/theme_provider.dart';

void main() {
  testWidgets('DevOpsFlow initial smoke test', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefsService = await PreferencesService.init();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesServiceProvider.overrideWithValue(prefsService),
        ],
        child: const DevOpsFlowApp(),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    expect(find.byType(DevOpsFlowApp), findsOneWidget);
  });
}
