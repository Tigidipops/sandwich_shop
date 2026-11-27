import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sandwich_shop/screens/orders_screen.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sandwich_shop/screens/menu_screen.dart';
import 'package:sandwich_shop/constants.dart';
import 'package:sandwich_shop/screens/basket_screen.dart';
import 'package:sandwich_shop/screens/settings_screen.dart';
import 'package:sandwich_shop/models/text_size_preset.dart';

bool isSupportedPlatform() {
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.windows) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  if (kIsWeb) {
    return false;
  }
  if (defaultTargetPlatform == TargetPlatform.android) {
    return true;
  }
  if (defaultTargetPlatform == TargetPlatform.windows) {
    return false;
  }
  return false;
}

void main() {
  if (isSupportedPlatform()) {
    runApp(const App());
  } else {
    runApp(const UnsupportedPlatformApp());
  }
}

class UnsupportedPlatformApp extends StatelessWidget {
  const UnsupportedPlatformApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24.0),
            child: Text(
              'This app saves orders with SQLite and is set up to run on '
              'Android only. Stop the app and run it on an Android emulator '
              'or device instead.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() {
    return _AppState();
  }
}

class _AppState extends State<App> {
  TextSizePreset _textSizePreset = TextSizePreset.defaultSize;
  String? _textSizeLoadError;

  @override
  void initState() {
    super.initState();
    _loadTextSizePreference();
  }

  Future<void> _loadTextSizePreference() async {
    try {
      final SharedPreferencesAsync prefs = SharedPreferencesAsync();
      final String? savedTextSize = await prefs.getString(prefTextSize);
      if (!mounted) {
        return;
      }
      final TextSizePreset preset =
          TextSizePreset.fromStorageValue(savedTextSize);
      if (preset != _textSizePreset) {
        setState(() {
          _textSizePreset = preset;
        });
      }
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _textSizeLoadError = '$error';
      });
    }
  }

  void _saveTextSizePreference(TextSizePreset preset) {
    if (preset == _textSizePreset) {
      return;
    }
    setState(() {
      _textSizePreset = preset;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appTitle,
      initialRoute: '/',
      routes: {
        '/': (BuildContext context) => const MenuScreen(),
        '/basket': (BuildContext context) => const BasketScreen(),
        '/settings': (BuildContext context) => SettingsScreen(
              onTextSizeSaved: _saveTextSizePreference,
            ),
        '/orders': (BuildContext context) => const OrdersScreen(),
      },
      debugShowCheckedModeBanner: false,
      builder: (BuildContext context, Widget? child) {
        if (_textSizeLoadError != null) {
          return Scaffold(
            body: Center(
              child: Text(
                'Could not load text size preference: $_textSizeLoadError',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        final MediaQueryData mediaQuery = MediaQuery.of(context);
        return MediaQuery(
          data: mediaQuery.copyWith(
            textScaler: _textSizePreset.applyTo(mediaQuery.textScaler),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: shopBrand,
          primary: shopBrand,
        ),
        scaffoldBackgroundColor: shopBackground,
        appBarTheme: const AppBarTheme(
          backgroundColor: shopBrand,
          foregroundColor: shopWhite,
          elevation: 0,
        ),
      ),
    );
  }
}
