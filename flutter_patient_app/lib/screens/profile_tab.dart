import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';
import '../models/user_model.dart';
import '../theme/app_theme.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  bool _loading = true;
  String? _error;
  String? _message;
  UserModel? _user;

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
      final u = await ApiService.me();
      if (mounted) setState(() {
        _user = u;
        _loading = false;
      });
    } catch (e) {
      if (mounted) setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _pickAndUploadPhoto() async {
    final picker = ImagePicker();
    final XFile? x = await picker.pickImage(source: ImageSource.gallery, maxWidth: 800, imageQuality: 85);
    if (x == null) return;
    setState(() {
      _message = null;
      _error = null;
    });
    try {
      final u = await ApiService.uploadProfilePhoto(File(x.path));
      if (mounted) setState(() {
        _user = u;
        _message = 'Photo de profil enregistrée. Visible par votre médecin.';
      });
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 16),
              FilledButton(onPressed: _load, child: const Text('Réessayer')),
            ],
          ),
        ),
      );
    }
    final u = _user;
    if (u == null) return const SizedBox.shrink();

    final profilePhotoUrl = u.profilePhotoUrl;
    final name = u.name.isNotEmpty ? u.name : u.username;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Text('Mon profil', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.primary)),
          const SizedBox(height: 8),
          const Text('Votre photo de profil est visible par votre médecin.', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
          const SizedBox(height: 24),
          GestureDetector(
            onTap: _pickAndUploadPhoto,
            child: Stack(
              alignment: Alignment.bottomRight,
              children: [
                CircleAvatar(
                  radius: 56,
                  backgroundColor: AppTheme.primaryLight,
                  backgroundImage: profilePhotoUrl != null ? NetworkImage(profilePhotoUrl) : null,
                  child: profilePhotoUrl == null
                      ? Text(name.isNotEmpty ? name[0].toUpperCase() : '?', style: const TextStyle(fontSize: 48, color: AppTheme.primary))
                      : null,
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: AppTheme.primary, shape: BoxShape.circle, boxShadow: [BoxShadow(color: AppTheme.primary.withOpacity(0.3), blurRadius: 8)]),
                  child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 24),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppTheme.text)),
          Text(u.email, style: const TextStyle(color: AppTheme.textMuted)),
          const SizedBox(height: 24),
          if (_message != null)
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusSm)),
              color: Colors.green.shade50,
              child: Padding(padding: const EdgeInsets.all(14), child: Text(_message!, style: TextStyle(color: Colors.green.shade800))),
            ),
        ],
      ),
    );
  }
}
