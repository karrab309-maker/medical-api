import 'package:flutter/material.dart';
import '../models/patient_model.dart';
import '../services/api_service.dart';

class PatientDetailScreen extends StatefulWidget {
  final int patientId;

  const PatientDetailScreen({super.key, required this.patientId});

  @override
  State<PatientDetailScreen> createState() => _PatientDetailScreenState();
}

class _PatientDetailScreenState extends State<PatientDetailScreen> {
  PatientModel? _patient;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPatient();
  }

  Future<void> _loadPatient() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final p = await ApiService.getPatient(widget.patientId);
      if (!mounted) return;
      setState(() {
        _patient = p;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Erreur réseau';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null || _patient == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Détail patient')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_error ?? 'Patient non trouvé', style: TextStyle(color: Colors.red.shade700)),
              const SizedBox(height: 16),
              FilledButton(onPressed: _loadPatient, child: const Text('Réessayer')),
            ],
          ),
        ),
      );
    }

    final p = _patient!;
    return Scaffold(
      appBar: AppBar(title: Text(p.displayName)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const CircleAvatar(radius: 32, child: Icon(Icons.person, size: 32)),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.displayName,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text('${p.age} ans • ${p.gender}'),
                          if (p.user?.email != null) Text(p.user!.email),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (p.medicalHistory != null && p.medicalHistory!.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text('Antécédents', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(p.medicalHistory!),
                ),
              ),
            ],
            if (p.operations != null && p.operations!.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text('Opérations (${p.operations!.length})', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              ...(p.operations!.map<Widget>((o) {
                final op = o as Map<String, dynamic>;
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(op['operation_type']?.toString() ?? 'Opération'),
                    subtitle: Text(op['notes']?.toString() ?? ''),
                  ),
                );
              })),
            ],
            if (p.healthIndicators != null && p.healthIndicators!.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text('Indicateurs de santé (${p.healthIndicators!.length})', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              ...(p.healthIndicators!.map<Widget>((h) {
                final ind = h as Map<String, dynamic>;
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(ind['indicator_type']?.toString() ?? 'Indicateur'),
                    subtitle: Text('Valeur: ${ind['value']} • ${ind['recorded_at']}'),
                  ),
                );
              })),
            ],
            if (p.alerts != null && p.alerts!.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text('Alertes (${p.alerts!.length})', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              ...(p.alerts!.map<Widget>((a) {
                final alert = a as Map<String, dynamic>;
                return Card(
                  color: Colors.orange.shade50,
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(alert['alert_type']?.toString() ?? 'Alerte'),
                    subtitle: Text(alert['message']?.toString() ?? ''),
                  ),
                );
              })),
            ],
          ],
        ),
      ),
    );
  }
}
