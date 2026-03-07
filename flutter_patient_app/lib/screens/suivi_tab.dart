import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/health_indicator_model.dart';
import '../models/patient_model.dart';
import '../theme/app_theme.dart';

class SuiviTab extends StatefulWidget {
  final int patientId;

  const SuiviTab({super.key, required this.patientId});

  @override
  State<SuiviTab> createState() => _SuiviTabState();
}

class _SuiviTabState extends State<SuiviTab> {
  List<HealthIndicator> _indicators = [];
  PatientModel? _patient;
  bool _loading = true;
  String? _error;
  bool _submitting = false;
  final _tempController = TextEditingController(text: '37.0');
  int _painLevel = 3;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _tempController.dispose();
    super.dispose();
  }

  Future<void> _submitIndicator() async {
    final temp = double.tryParse(_tempController.text.replaceAll(',', '.'));
    if (temp == null || temp < 30 || temp > 45) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Température invalide (30–45°C)')));
      return;
    }
    setState(() => _submitting = true);
    try {
      await ApiService.createHealthIndicator(patientId: widget.patientId, painLevel: _painLevel, temperature: temp);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Indicateurs enregistrés')));
        _load();
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        ApiService.getHealthIndicators(widget.patientId),
        ApiService.getPatient(widget.patientId),
      ]);
      final list = results[0] as List<HealthIndicator>;
      final patient = results[1] as PatientModel;
      if (mounted) setState(() {
        _indicators = list;
        _patient = patient;
        _loading = false;
      });
    } catch (e) {
      if (mounted) setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  String _painLabel(int? p) {
    if (p == null) return '—';
    if (p <= 3) return 'Faible';
    if (p <= 6) return 'Modérée';
    return 'Sévère';
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _load,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Suivi post-opératoire', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primary)),
            const SizedBox(height: 8),
            const Text('Saisie et affichage température / douleur', style: TextStyle(color: AppTheme.textMuted)),
            const SizedBox(height: 16),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radius), side: const BorderSide(color: AppTheme.border)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Saisir mes indicateurs', style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _tempController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Température (°C)',
                        border: OutlineInputBorder(),
                        hintText: '37.0',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Text('Douleur (0–10): ', style: TextStyle(fontSize: 14)),
                        Expanded(
                          child: Slider(
                            value: _painLevel.toDouble(),
                            min: 0,
                            max: 10,
                            divisions: 10,
                            label: '$_painLevel',
                            onChanged: (v) => setState(() => _painLevel = v.round()),
                          ),
                        ),
                        Text('$_painLevel', style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      onPressed: _submitting ? null : _submitIndicator,
                      icon: _submitting ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.save_rounded),
                      label: Text(_submitting ? 'Enregistrement...' : 'Enregistrer'),
                      style: FilledButton.styleFrom(backgroundColor: AppTheme.primary),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (_patient != null) ...[
              Text('Observations du médecin', style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.primary)),
              const SizedBox(height: 6),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radius), side: const BorderSide(color: AppTheme.border)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    _patient!.doctorObservations?.trim().isNotEmpty == true
                        ? _patient!.doctorObservations!
                        : 'Aucune observation pour le moment. Vos indicateurs et rapports sont synchronisés avec le médecin.',
                    style: const TextStyle(fontSize: 14, height: 1.4),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
            const Text('Dernières données', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            if (_loading)
              const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))
            else if (_error != null)
              Card(elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radius)), color: Colors.red.shade50, child: Padding(padding: const EdgeInsets.all(16), child: Text(_error!, style: const TextStyle(color: Colors.red))))
            else if (_indicators.isEmpty)
              Card(elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radius), side: const BorderSide(color: AppTheme.border)), child: const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('Aucune donnée. Enregistrez des indicateurs ou une photo pansement.'))))
            else
              _buildIndicatorsContent(),
          ],
        ),
      ),
    );
  }

  Widget _buildIndicatorsContent() {
    final last = _indicators.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radius), side: const BorderSide(color: AppTheme.border)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _statChip(Icons.thermostat_rounded, 'Température', '${last.temperature ?? "—"} °C', last.temperature != null && last.temperature! > 38 ? Colors.red : AppTheme.secondary),
                    _statChip(Icons.favorite_rounded, 'Douleur', _painLabel(last.painLevel), AppTheme.primary),
                  ],
                ),
                const SizedBox(height: 12),
                Text('Dernière mise à jour : ${last.recordedAt}', style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text('Historique récent', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        ..._indicators.take(5).map((h) => Card(
          margin: const EdgeInsets.only(bottom: 8),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusSm), side: const BorderSide(color: AppTheme.border)),
          child: ListTile(
            leading: const Icon(Icons.record_voice_over_rounded, color: AppTheme.primary),
            title: Text('Douleur ${h.painLevel ?? "—"}/10 • ${h.temperature ?? "—"} °C'),
            subtitle: Text(h.recordedAt),
          ),
        )),
      ],
    );
  }

  Widget _statChip(IconData icon, String label, String value, Color color) {
    return Column(
      children: [
        Icon(icon, size: 32, color: color),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
        Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }
}
