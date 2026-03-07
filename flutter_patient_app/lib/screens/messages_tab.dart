import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/api_service.dart';
import '../models/message_model.dart';
import '../theme/app_theme.dart';

class MessagesTab extends StatefulWidget {
  final int patientId;

  const MessagesTab({super.key, required this.patientId});

  @override
  State<MessagesTab> createState() => _MessagesTabState();
}

class _MessagesTabState extends State<MessagesTab> {
  List<MessageModel> _messages = [];
  bool _loading = true;
  String? _error;
  int? _currentUserId;
  final _textController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUser();
    _load();
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _loadUser() async {
    try {
      final u = await ApiService.me();
      if (mounted) setState(() => _currentUserId = u.id);
    } catch (_) {}
  }

  int? _doctorId;

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      // Charger d'abord tout pour déduire le médecin, puis conversation triée (sync API)
      List<MessageModel> list = await ApiService.getMessages();
      int? doctorId;
      for (final m in list) {
        final other = m.senderId == _currentUserId ? m.receiverId : m.senderId;
        if (other != null && other != _currentUserId) {
          doctorId = other;
          break;
        }
      }
      if (doctorId != null) {
        list = await ApiService.getMessages(withUserId: doctorId);
        _doctorId = doctorId;
      }
      if (mounted) setState(() {
        _messages = list..sort((a, b) => (a.createdAt ?? '').compareTo(b.createdAt ?? ''));
        _loading = false;
      });
    } catch (e) {
      if (mounted) setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _send() async {
    final text = _textController.text.trim();
    final receiverId = _doctorId;
    if (text.isEmpty && _pendingAttachment == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saisissez un message ou joignez un fichier.')));
      return;
    }
    if (receiverId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Un médecin doit vous avoir écrit pour pouvoir répondre.')));
      return;
    }
    _textController.clear();
    final file = _pendingAttachment;
    _pendingAttachment = null;
    if (mounted) setState(() {});
    try {
      await ApiService.sendMessage(receiverId, text, attachment: file);
      _load();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  File? _pendingAttachment;

  Future<void> _pickAttachment() async {
    final picker = ImagePicker();
    final XFile? x = await picker.pickImage(source: ImageSource.gallery, maxWidth: 1920, imageQuality: 85);
    if (x != null) {
      setState(() => _pendingAttachment = File(x.path));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: _load,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Messagerie', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primary)),
                  const SizedBox(height: 8),
                  const Text('Échangez avec votre médecin.', style: TextStyle(color: AppTheme.textMuted)),
                  const SizedBox(height: 20),
                  if (_loading)
                    const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))
                  else if (_error != null)
                    Card(color: Colors.red.shade50, child: Padding(padding: const EdgeInsets.all(16), child: Text(_error!, style: const TextStyle(color: Colors.red))))
                  else if (_messages.isEmpty)
                    const Card(child: Padding(padding: EdgeInsets.all(24), child: Center(child: Text('Aucun message. Votre médecin pourra vous envoyer un message ici.'))))
                  else
                    ..._messages.map((m) {
                      final isMe = m.senderId == _currentUserId;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Align(
                          alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                          child: Container(
                            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: isMe ? AppTheme.primary : AppTheme.border,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (m.attachmentUrl != null)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 6),
                                    child: InkWell(
                                      onTap: () async {
                                        try {
                                          await launchUrl(Uri.parse(m.attachmentUrl!), mode: LaunchMode.externalApplication);
                                        } catch (_) {}
                                      },
                                      child: Text('📎 Fichier joint', style: TextStyle(fontSize: 13, color: isMe ? Colors.white70 : AppTheme.primary, decoration: TextDecoration.underline)),
                                    ),
                                  ),
                                Text(m.content, style: TextStyle(color: isMe ? Colors.white : Colors.black87, fontSize: 15)),
                                const SizedBox(height: 4),
                                Text(m.createdAt ?? '', style: TextStyle(fontSize: 11, color: isMe ? Colors.white70 : AppTheme.textMuted)),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(12),
          color: AppTheme.surface,
          child: SafeArea(
            child: Row(
              children: [
                IconButton(
                  onPressed: _pickAttachment,
                  icon: const Icon(Icons.attach_file),
                  color: AppTheme.primary,
                ),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_pendingAttachment != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            children: [
                              Text('Fichier: ${_pendingAttachment!.path.split(RegExp(r'[/\\]')).last}', style: const TextStyle(fontSize: 12, color: AppTheme.primary)),
                              IconButton(
                                icon: const Icon(Icons.close, size: 18),
                                onPressed: () => setState(() => _pendingAttachment = null),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                              ),
                            ],
                          ),
                        ),
                      TextField(
                        controller: _textController,
                        decoration: InputDecoration(
                          hintText: 'Écrire un message...',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        ),
                        maxLines: 1,
                        onSubmitted: (_) => _send(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _send,
                  icon: const Icon(Icons.send),
                  style: IconButton.styleFrom(backgroundColor: AppTheme.primary),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
