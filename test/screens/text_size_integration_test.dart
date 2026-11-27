import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sandwich_shop/main.dart';
import 'package:sandwich_shop/models/sandwich.dart';
import 'package:sandwich_shop/models/text_size_preset.dart';
import 'package:sandwich_shop/screens/basket_screen.dart';
import 'package:sandwich_shop/screens/menu_screen.dart';
import 'package:sandwich_shop/screens/order_screen.dart';
import 'package:sandwich_shop/screens/orders_screen.dart';
import 'package:sandwich_shop/screens/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('Saving large text applies across all pages without overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();

    _expectTextScale(
        tester, find.byType(MenuScreen), TextSizePreset.defaultSize);

    final NavigatorState navigator =
        tester.state<NavigatorState>(find.byType(Navigator));
    await _pushNamed(tester, navigator, '/settings');

    await tester.ensureVisible(find.text('Large'));
    await tester.tap(find.text('Large'));
    await tester.pump();
    await tester.ensureVisible(find.text('Save Settings'));
    await tester.tap(find.text('Save Settings'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final SharedPreferencesAsync prefs = SharedPreferencesAsync();
    expect(
      await prefs.getString(prefTextSize),
      TextSizePreset.large.storageValue,
    );
    _expectTextScale(tester, find.byType(SettingsScreen), TextSizePreset.large);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const App());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    _expectTextScale(tester, find.byType(MenuScreen), TextSizePreset.large);
    expect(tester.takeException(), isNull);

    final NavigatorState reopenedNavigator =
        tester.state<NavigatorState>(find.byType(Navigator));
    await _pushNamed(tester, reopenedNavigator, '/basket');
    _expectTextScale(tester, find.byType(BasketScreen), TextSizePreset.large);
    expect(tester.takeException(), isNull);

    await _pushNamed(tester, reopenedNavigator, '/orders');
    _expectTextScale(tester, find.byType(OrdersScreen), TextSizePreset.large);
    expect(tester.takeException(), isNull);

    await _pushNamed(tester, reopenedNavigator, '/settings');
    _expectTextScale(tester, find.byType(SettingsScreen), TextSizePreset.large);
    expect(tester.takeException(), isNull);

    unawaited(
      reopenedNavigator
          .push<void>(
            MaterialPageRoute<void>(
              builder: (BuildContext context) => const OrderScreen(
                sandwich: Sandwich(
                  id: 'scale-test',
                  name: 'Test sandwich',
                  description: 'A sandwich for text scaling tests.',
                  price: 5,
                  imagePath: '',
                ),
              ),
            ),
          )
          .then<void>((_) {}),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    _expectTextScale(tester, find.byType(OrderScreen), TextSizePreset.large);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pushNamed(
  WidgetTester tester,
  NavigatorState navigator,
  String route,
) async {
  unawaited(navigator.pushNamed<void>(route).then<void>((_) {}));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void _expectTextScale(
  WidgetTester tester,
  Finder finder,
  TextSizePreset preset,
) {
  final BuildContext context = tester.element(finder);
  final TextScaler textScaler = MediaQuery.textScalerOf(context);
  expect(
    textScaler.scale(100),
    closeTo(100 * preset.scaleFactor, 0.001),
  );
}
