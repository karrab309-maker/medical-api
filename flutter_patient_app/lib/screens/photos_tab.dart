import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class PhotosTab extends StatefulWidget {
  final int patientId;

  const PhotosTab({super.key, required this.patientId});

  @override
  State<PhotosTab> createState() => _PhotosTabState();
}

class _PhotosTabState extends State<PhotosTab> {
  bool _uploading = false;
  String? _message;
  String? _error;

  Future<void> _pickAndUpload() async {
    final picker = ImagePicker();
    final XFile? file = await picker.pickImage(source: ImageSource.camera, maxWidth: 1024, imageQuality: 85);
    if (file == null) return;

    setState(() {
      _uploading = true;
      _error = null;
      _message = null;
    });
    try {
      await ApiService.uploadDressingPhoto(widget.patientId, File(file.path));
      if (mounted) setState(() {
        _uploading = false;
        _message = 'Photo enregistrée avec succès.';
      });
    } catch (e) {
      if (mounted) setState(() {
        _uploading = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Photo de la plaie postopératoire', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primary)),
          const SizedBox(height: 8),
          const Text('Téléversez une photo du pansement pour le suivi. Votre médecin la verra en temps réel sur son tableau de bord.', style: TextStyle(color: AppTheme.textMuted)),
          const SizedBox(height: 24),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radius), side: const BorderSide(color: AppTheme.border)),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(Icons.camera_alt_rounded, size: 64, color: AppTheme.primary.withOpacity(0.8)),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _uploading ? null : _pickAndUpload,
                    icon: _uploading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.camera_alt_rounded),
                    label: Text(_uploading ? 'Envoi...' : 'Prendre une photo'),
                    style: FilledButton.styleFrom(backgroundColor: AppTheme.primary, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14)),
                  ),
                ],
              ),
            ),
          ),
          if (_message != null) Padding(padding: const EdgeInsets.only(top: 16), child: Card(elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusSm)), color: Colors.green.shade50, child: Padding(padding: const EdgeInsets.all(14), child: Text(_message!, style: TextStyle(color: Colors.green.shade800))))),
          if (_error != null) Padding(padding: const EdgeInsets.only(top: 16), child: Card(elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusSm)), color: Colors.red.shade50, child: Padding(padding: const EdgeInsets.all(14), child: Text(_error!, style: const TextStyle(color: Colors.red))))),
        ],
      ),
    );
  }
}
