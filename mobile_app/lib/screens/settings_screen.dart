import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../services/storage_service.dart';
import '../services/tts_service.dart';

class SettingsScreen extends StatefulWidget {
  final Function(String) onLanguageChange;
  const SettingsScreen({super.key, required this.onLanguageChange});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _selectedLanguage = 'en';
  bool _ttsEnabled = true;
  bool _demoMode = true;

  @override
  void initState() {
    super.initState();
    _selectedLanguage = StorageService.getLanguage();
    _ttsEnabled = StorageService.getTTSEnabled();
    _demoMode = StorageService.getDemoMode();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(l10n.settings, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 24),
        Card(
          child: ListTile(
            title: Text(l10n.language),
            subtitle: Text(_getLanguageName(_selectedLanguage)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => _showLanguageDialog(context),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: SwitchListTile(
            title: Text(l10n.tts), // Add this key to your ARB as "tts": "Voice Advisories (TTS)"
            subtitle: Text(l10n.ttsExplain), // As "ttsExplain": "Speak advisories aloud"
            value: _ttsEnabled,
            onChanged: (value) {
              setState(() => _ttsEnabled = value);
              StorageService.setTTSEnabled(value);
            },
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: SwitchListTile(
            title: Text(l10n.demoMode),
            subtitle: Text(l10n.demoHelp), // Add as "demoHelp": "Use demo data instead of real sensors"
            value: _demoMode,
            onChanged: (value) {
              setState(() => _demoMode = value);
              StorageService.setDemoMode(value);
            },
          ),
        ),
      ],
    );
  }

  String _getLanguageName(String code) {
    const names = {
      'en': 'English',
      'hi': 'हिन्दी (Hindi)',
      'te': 'తెలుగు (Telugu)',
      'ta': 'தமிழ் (Tamil)',
      'mr': 'मराठी (Marathi)',
      'bn': 'বাংলা (Bengali)',
    };
    return names[code] ?? code;
  }

  void _showLanguageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.language),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ['en', 'hi', 'te', 'ta', 'mr', 'bn']
              .map(
                (code) => RadioListTile<String>(
                  title: Text(_getLanguageName(code)),
                  value: code,
                  groupValue: _selectedLanguage,
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedLanguage = value);
                      widget.onLanguageChange(value);
                      TTSService.setLanguage(value);
                      Navigator.pop(context);
                    }
                  },
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}
