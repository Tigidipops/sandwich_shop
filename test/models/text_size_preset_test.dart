import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sandwich_shop/models/text_size_preset.dart';

void main() {
  test('Text size presets compose with device text scaling', () {
    const TextScaler deviceScaler = TextScaler.linear(1.3);

    expect(
      TextSizePreset.small.applyTo(deviceScaler).scale(100),
      closeTo(110.5, 0.001),
    );
    expect(
      TextSizePreset.defaultSize.applyTo(deviceScaler).scale(100),
      closeTo(130, 0.001),
    );
    expect(
      TextSizePreset.large.applyTo(deviceScaler).scale(100),
      closeTo(149.5, 0.001),
    );
  });

  test('Unknown saved text size uses the default preset', () {
    expect(
      TextSizePreset.fromStorageValue('unexpected'),
      TextSizePreset.defaultSize,
    );
  });
}
