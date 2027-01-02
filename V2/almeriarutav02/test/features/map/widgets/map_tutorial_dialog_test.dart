import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:almeriarutav02/features/map/widgets/map_tutorial_dialog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const launcherChannel = MethodChannel('plugins.flutter.io/url_launcher');

  testWidgets('opens the published privacy policy from help', (tester) async {
    MethodCall? launchCall;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(launcherChannel, (call) async {
          launchCall = call;
          return true;
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(launcherChannel, null),
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: MapTutorialDialog(isFirstTime: false, onComplete: _noop),
        ),
      ),
    );

    final policyLink = find.text('Política de privacidad');
    await tester.ensureVisible(policyLink);
    await tester.pumpAndSettle();
    await tester.tap(policyLink);
    await tester.pumpAndSettle();

    expect(launchCall?.method, 'launch');
    expect(
      (launchCall?.arguments as Map<Object?, Object?>?)?['url'],
      'https://fsp-1.github.io/privacidad-almeriaruta.html',
    );
  });
}

void _noop() {}
