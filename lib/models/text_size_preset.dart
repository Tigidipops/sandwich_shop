import 'package:flutter/widgets.dart';

const String prefTextSize = 'user_text_size';

enum TextSizePreset {
  small('small', 'Small', 0.85),
  defaultSize('default', 'Default', 1.0),
  large('large', 'Large', 1.15);

  const TextSizePreset(this.storageValue, this.label, this.scaleFactor);

  final String storageValue;
  final String label;
  final double scaleFactor;

  static TextSizePreset fromStorageValue(String? value) {
    for (final TextSizePreset preset in values) {
      if (preset.storageValue == value) {
        return preset;
      }
    }
    return TextSizePreset.defaultSize;
  }

  TextScaler applyTo(TextScaler systemScaler) {
    return _PresetTextScaler(systemScaler, scaleFactor);
  }
}

class _PresetTextScaler extends TextScaler {
  const _PresetTextScaler(this._systemScaler, this._presetScaleFactor);

  final TextScaler _systemScaler;
  final double _presetScaleFactor;

  @override
  double scale(double fontSize) {
    return _systemScaler.scale(fontSize * _presetScaleFactor);
  }

  @override
  double get textScaleFactor {
    return _systemScaler.scale(14) / 14 * _presetScaleFactor;
  }

  @override
  bool operator ==(Object other) {
    return other is _PresetTextScaler &&
        other._systemScaler == _systemScaler &&
        other._presetScaleFactor == _presetScaleFactor;
  }

  @override
  int get hashCode => Object.hash(_systemScaler, _presetScaleFactor);
}
