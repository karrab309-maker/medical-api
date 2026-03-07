import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/report_model.dart';
import '../theme/app_theme.dart';

class AnalysesTab extends StatefulWidget {
  final int patientId;

  const AnalysesTab({super.key, required this.patientId});

  @override
  State<AnalysesTab> createState() => _AnalysesTabState();
}

class _AnalysesTabState extends State<AnalysesTab> {
  List<ReportModel> _reports = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await ApiService.getReports(widget.patientId);
      if (mounted) setState(() {
        _reports = list;
        _loading = false;
      });
    } catch (e) {
      if (mounted) setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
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
            Text('Mes analyses', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primary)),
            const SizedBox(height: 8),
            const Text('Rapports rédigés par le médecin. Tirez pour actualiser et voir les nouveaux rapports.', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _loading ? null : _load,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Actualiser'),
              style: OutlinedButton.styleFrom(foregroundColor: AppTheme.primary),
            ),
            const SizedBox(height: 20),
            if (_loading)
              const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))
            else if (_error != null)
              Card(elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radius)), color: Colors.red.shade50, child: Padding(padding: const EdgeInsets.all(16), child: Text(_error!, style: const TextStyle(color: Colors.red))))
            else if (_reports.isEmpty)
              Card(elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radius), side: const BorderSide(color: AppTheme.border)), child: const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('Aucun rapport pour le moment.'))))
            else
              ..._reports.map((r) => Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radius), side: const BorderSide(color: AppTheme.border)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.reportType, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      if (r.createdAt != null) Text(r.createdAt!, style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
                      if (r.content != null && r.content!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(r.content!, style: const TextStyle(fontSize: 14, height: 1.4)),
                      ],
                    ],
                  ),
                ),
              )),
          ],
        ),
      ),
    );
  }
}
