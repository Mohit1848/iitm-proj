import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../models/field.dart';
import '../models/advisory.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../services/tts_service.dart';
import '../services/translation_service.dart';
import '../widgets/advisory_card.dart';

class FieldDetailScreen extends StatefulWidget {
  final Field field;
  const FieldDetailScreen({super.key, required this.field});

  @override
  State<FieldDetailScreen> createState() => _FieldDetailScreenState();
}

class _FieldDetailScreenState extends State<FieldDetailScreen> {
  Advisory? _latestAdvisory;
  List<Advisory> _history = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadAdvisory();
    _loadHistory();
  }

  Future<void> _loadAdvisory() async {
    setState(() => _loading = true);
    try {
      final advisory = await ApiService.generateAdvisory(widget.field.fieldId);
      await StorageService.saveAdvisory(advisory);
      setState(() => _latestAdvisory = advisory);
    } catch (e) {
      print('Error loading advisory: $e');
      _loadHistory();
      if (_history.isNotEmpty) {
        setState(() => _latestAdvisory = _history.first);
      }
    } finally {
      setState(() => _loading = false);
    }
  }

  void _loadHistory() {
    final advisories = StorageService.getAdvisoriesForField(widget.field.fieldId);
    setState(() => _history = advisories);
  }

  Future<void> _speakAdvisory() async {
    if (_latestAdvisory == null) return;
    final lang = StorageService.getLanguage();
    final actions = _latestAdvisory!.actions.join('. ');
    String text = actions;
    if (lang != 'en') {
      text = await TranslationService.translate(actions, lang);
    }
    await TTSService.setLanguage(lang);
    await TTSService.speak(text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.field.name),
        actions: [
          if (_latestAdvisory != null)
            IconButton(
              icon: const Icon(Icons.volume_up),
              onPressed: _speakAdvisory,
              tooltip: l10n.speakAdvisory,
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadAdvisory,
        child: _loading && _latestAdvisory == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildFieldInfo(),
                  const SizedBox(height: 24),
                  if (_latestAdvisory != null) ...[
                    Text(
                      l10n.fieldHealth,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    AdvisoryCard(advisory: _latestAdvisory!),
                  ],
                ],
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _loadAdvisory,
        icon: const Icon(Icons.refresh),
        label: const Text('Refresh'),
      ),
    );
  }

  Widget _buildFieldInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.agriculture, size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.field.name,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text('${widget.field.crop} • ${widget.field.stage}'),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
