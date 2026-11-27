import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sandwich_shop/constants.dart';
import 'package:sandwich_shop/models/text_size_preset.dart';
import 'package:sandwich_shop/models/user_settings.dart';
import 'package:sandwich_shop/widgets/basket_button.dart';
import 'package:sandwich_shop/widgets/primary_button.dart';

const String prefName = 'user_name';
const String prefAddress = 'user_address';
const String prefEmail = 'user_email';
const String prefNewsletter = 'user_newsletter';

class SettingsScreen extends StatefulWidget {
  final ValueChanged<TextSizePreset>? onTextSizeSaved;

  const SettingsScreen({super.key, this.onTextSizeSaved});

  @override
  State<SettingsScreen> createState() {
    return _SettingsScreenState();
  }
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _nameController;
  late TextEditingController _addressController;
  late TextEditingController _emailController;
  bool _receiveNewsletter = false;
  TextSizePreset _selectedTextSize = TextSizePreset.defaultSize;
  String _confirmationMessage = '';

  Future<void> _loadSettings() async {
    final SharedPreferencesAsync prefs = SharedPreferencesAsync();
    final String? savedName;
    final String? savedAddress;
    final String? savedEmail;
    final bool? savedNewsletter;
    final String? savedTextSize;
    try {
      savedName = await prefs.getString(prefName);
      savedAddress = await prefs.getString(prefAddress);
      savedEmail = await prefs.getString(prefEmail);
      savedNewsletter = await prefs.getBool(prefNewsletter);
      savedTextSize = await prefs.getString(prefTextSize);
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _confirmationMessage = 'Could not load settings: $error';
      });
      return;
    }

    String name = '';
    if (savedName != null) {
      name = savedName;
    }

    String address = '';
    if (savedAddress != null) {
      address = savedAddress;
    }

    String email = '';
    if (savedEmail != null) {
      email = savedEmail;
    }

    bool newsletter = false;
    if (savedNewsletter != null) {
      newsletter = savedNewsletter;
    }

    if (!mounted) {
      return;
    }
    setState(() {
      _nameController.text = name;
      _addressController.text = address;
      _emailController.text = email;
      _receiveNewsletter = newsletter;
      _selectedTextSize = TextSizePreset.fromStorageValue(savedTextSize);
    });
  }

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _addressController = TextEditingController();
    _emailController = TextEditingController();
    _loadSettings();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _saveSettings() async {
    final String name = _nameController.text.trim();
    final String address = _addressController.text.trim();
    final String email = _emailController.text.trim();
    final SharedPreferencesAsync prefs = SharedPreferencesAsync();
    try {
      await prefs.setString(prefName, name);
      await prefs.setString(prefAddress, address);
      await prefs.setString(prefEmail, email);
      await prefs.setBool(prefNewsletter, _receiveNewsletter);
      await prefs.setString(prefTextSize, _selectedTextSize.storageValue);
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _confirmationMessage = 'Could not save settings: $error';
      });
      return;
    }

    final UserSettings settings = UserSettings(
      name: name,
      address: address,
      email: email,
      receiveNewsletter: _receiveNewsletter,
    );

    if (!mounted) {
      return;
    }
    widget.onTextSizeSaved?.call(_selectedTextSize);
    setState(() {
      _confirmationMessage = 'Settings saved for ${settings.name}';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: const Text(appTitle, style: shopHeaderStyle),
          actions: const [BasketButton()],
        ),
        body: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text(
                'Customer Profile',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Full name',
                  hintText: 'Enter your name',
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _addressController,
                maxLines: 3,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Delivery address',
                  hintText: 'Enter delivery address',
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Email address',
                  hintText: 'Enter your email',
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Expanded(
                    child: Text('Receive newsletter and offers'),
                  ),
                  Switch(
                    value: _receiveNewsletter,
                    onChanged: (bool value) {
                      setState(() {
                        _receiveNewsletter = value;
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Text size',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              RadioGroup<TextSizePreset>(
                groupValue: _selectedTextSize,
                onChanged: (TextSizePreset? value) {
                  if (value == null) {
                    return;
                  }
                  setState(() {
                    _selectedTextSize = value;
                  });
                },
                child: Column(
                  children: TextSizePreset.values.map((TextSizePreset option) {
                    return RadioListTile<TextSizePreset>(
                      key: ValueKey<String>(
                        'text-size-${option.storageValue}',
                      ),
                      contentPadding: EdgeInsets.zero,
                      title: Text(option.label),
                      value: option,
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: PrimaryButton(
                  label: 'Save Settings',
                  onPressed: _saveSettings,
                ),
              ),
              if (_confirmationMessage.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  _confirmationMessage,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ])));
  }
}
