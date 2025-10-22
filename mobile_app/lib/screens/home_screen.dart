import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../models/field.dart';
import '../services/storage_service.dart';
import '../services/api_service.dart';
import '../widgets/field_card.dart';
import 'alerts_screen.dart';
import 'settings_screen.dart';
import 'field_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final Function(String) onLanguageChange;
  const HomeScreen({super.key, required this.onLanguageChange});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  List<Field> _fields = [];
  bool _loading = false;
  bool _isOnline = true;

  @override
  void initState() {
    super.initState();
    _loadFields();
  }

  Future<void> _loadFields() async {
    setState(() => _loading = true);
    try {
      final fields = await ApiService.fetchFields();
      for (final field in fields) {
        await StorageService.saveField(field);
      }
      setState(() {
        _fields = fields;
        _isOnline = true;
      });
    } catch (e) {
      print('Using offline data: $e');
      setState(() {
        _fields = StorageService.getAllFields();
        _isOnline = false;
      });
    } finally {
      setState(() => _loading = false);
    }
  }

  Widget _buildFieldsTab() {
    final l10n = AppLocalizations.of(context)!;
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_fields.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.agriculture, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(l10n.noFields, style: const TextStyle(fontSize: 18)),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _loadFields,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _fields.length,
        itemBuilder: (context, index) {
          return FieldCard(
            field: _fields[index],
            onTap: () => _navigateToFieldDetail(_fields[index]),
          );
        },
      ),
    );
  }

  void _navigateToFieldDetail(Field field) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FieldDetailScreen(field: field),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final screens = [
      _buildFieldsTab(),
      const AlertsScreen(),
      SettingsScreen(onLanguageChange: widget.onLanguageChange),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          Chip(
            avatar: Icon(_isOnline ? Icons.cloud : Icons.cloud_off, size: 16),
            label: Text(_isOnline ? l10n.online : l10n.offline),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: [
          NavigationDestination(icon: const Icon(Icons.agriculture), label: l10n.fields),
          NavigationDestination(icon: const Icon(Icons.notifications), label: l10n.alerts),
          NavigationDestination(icon: const Icon(Icons.settings), label: l10n.settings),
        ],
      ),
    );
  }
}
