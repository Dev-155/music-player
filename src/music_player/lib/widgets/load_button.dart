// ignore_for_file: use_build_context_synchronously

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/upload_service.dart';
import '../state/player_state.dart';
import '../state/session_state.dart';
import '../theme/app_theme.dart';

class FileManagementSection extends StatefulWidget {
  const FileManagementSection({super.key});

  @override
  State<FileManagementSection> createState() => _FileManagementSectionState();
}

class _FileManagementSectionState extends State<FileManagementSection> {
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
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pickLocalFile(BuildContext context) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3'],
      withData: true,
    );

    if (result == null || result.files.isEmpty) {
      return;
    }

    final file = result.files.single;
    if (file.bytes == null) {
      return;
    }

    final messenger = ScaffoldMessenger.of(context);

    if (!file.name.toLowerCase().endsWith('.mp3')) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Error: Please select a valid MP3 file.')),
      );
      return;
    }

    final state = context.read<PlayerState>();

    try {
      await state.loadLocalFile(file.name, file.bytes!);
      messenger.showSnackBar(
        SnackBar(content: Text('Loaded ${state.trackTitle}')),
      );
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text('Could not load file: ${error.toString()}')),
      );
    }
  }

  Future<void> _uploadFile(BuildContext context) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3'],
      withData: true,
    );

    if (result == null || result.files.isEmpty) return;
    final file = result.files.single;
    if (file.bytes == null) return;

    final messenger = ScaffoldMessenger.of(context);
    if (!file.name.toLowerCase().endsWith('.mp3')) {
      messenger.showSnackBar(const SnackBar(
          content: Text('Error: Please select a valid MP3 file.')));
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
      messenger.showSnackBar(
          const SnackBar(content: Text('Track uploaded successfully!')));
      _loadTracks();
    } catch (error) {
      setState(() => _loading = false);
      messenger.showSnackBar(SnackBar(content: Text('Upload failed: $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pickLocalFile(context),
                icon: const Icon(Icons.computer_rounded, size: 18),
                label: const Text('Select Local File'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.textSecondary,
                  side: const BorderSide(color: AppTheme.border, width: 1.5),
                  backgroundColor: AppTheme.surface,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                  textStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.border, width: 1.5),
              ),
              child: IconButton(
                onPressed: () => _uploadFile(context),
                icon: const Icon(Icons.add_rounded),
                color: AppTheme.textSecondary,
                padding: const EdgeInsets.all(14),
                tooltip: 'Upload new track',
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        const Text(
          'Uploaded Tracks',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          height: 180,
          decoration: BoxDecoration(
            border: Border.all(color: AppTheme.border, width: 1.5),
            borderRadius: BorderRadius.circular(8),
            color: AppTheme.surface,
          ),
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _tracks.isEmpty
                  ? const Center(
                      child: Text(
                        'No uploaded tracks yet.',
                        style: TextStyle(color: AppTheme.textMuted),
                      ),
                    )
                  : ListView.separated(
                      itemCount: _tracks.length,
                      separatorBuilder: (_, __) =>
                          const Divider(height: 1.5, color: AppTheme.border),
                      itemBuilder: (context, index) {
                        final track = _tracks[index];
                        return ListTile(
                          leading: const Icon(Icons.audiotrack_rounded,
                              color: AppTheme.textMuted),
                          title: Text(
                            track['title'] ?? 'Unknown',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontWeight: FontWeight.w500, fontSize: 14),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline_rounded,
                                color: AppTheme.danger, size: 20),
                            onPressed: () async {
                              await UploadService.deleteTrack(track['id']);
                              _loadTracks();
                            },
                            tooltip: 'Delete Track',
                          ),
                          onTap: () {
                            final state = context.read<PlayerState>();
                            final url =
                                '$backendBaseUrl/tracks/${track['id']}/file';
                            state.loadWebUrl(url, track['file_name']);
                          },
                        );
                      },
                    ),
        ),
      ],
    );
  }
}
