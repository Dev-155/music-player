// ignore_for_file: use_build_context_synchronously

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/upload_service.dart';
import '../state/session_state.dart';
import '../theme/app_theme.dart';

class UploadedTracksDialog extends StatefulWidget {
  const UploadedTracksDialog({super.key});

  @override
  State<UploadedTracksDialog> createState() => _UploadedTracksDialogState();
}

class _UploadedTracksDialogState extends State<UploadedTracksDialog> {
  List<Map<String, dynamic>> _tracks = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadTracks();
  }

  Future<void> _loadTracks() async {
    setState(() => _loading = true);
    try {
      final user = context.read<SessionState>().user;
      final tracks = await UploadService.fetchTracks(
        scope: user == null ? null : 'private',
        userId: user?.id,
      );
      if (mounted) {
        setState(() {
          _tracks = tracks;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load tracks: $e')),
        );
      }
    }
  }

  Future<void> _deleteTrack(int id) async {
    try {
      await UploadService.deleteTrack(id);
      _loadTracks();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete track: $e')),
        );
      }
    }
  }

  Future<void> _uploadMore() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3'],
      withData: true,
    );

    if (result == null || result.files.isEmpty) return;
    final file = result.files.single;
    if (file.bytes == null) return;

    if (!file.name.toLowerCase().endsWith('.mp3')) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Error: Please select a valid MP3 file.')),
        );
      }
      return;
    }

    setState(() => _loading = true);
    try {
      final user = context.read<SessionState>().user;
      if (user == null) return;
      await UploadService.uploadTrack(
        file.bytes!,
        file.name,
        ownerId: user.id,
        visibility: 'private',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Track uploaded successfully!')),
        );
      }
      _loadTracks();
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: AppTheme.border),
      ),
      child: Container(
        width: 450,
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Manage Uploads',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                )
              ],
            ),
            const Divider(),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(32.0),
                child: CircularProgressIndicator(),
              )
            else if (_tracks.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32.0),
                child: Text('No uploaded tracks found.'),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _tracks.length,
                  itemBuilder: (context, index) {
                    final track = _tracks[index];
                    return ListTile(
                      title: Text(
                        track['title'] ?? 'Unknown',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                      subtitle: Text(
                        track['file_name'] ?? '',
                        style: const TextStyle(color: AppTheme.textSecondary),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: AppTheme.danger),
                        onPressed: () => _deleteTrack(track['id']),
                        tooltip: 'Delete Track',
                      ),
                    );
                  },
                ),
              ),
            const Divider(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _loading ? null : _uploadMore,
                icon: const Icon(Icons.cloud_upload_outlined),
                label: const Text('Upload Another Track'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
