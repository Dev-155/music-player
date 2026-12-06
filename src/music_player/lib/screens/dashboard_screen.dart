import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_constants.dart';
import '../models/track.dart';
import '../services/upload_service.dart';
import '../state/player_state.dart';
import '../state/session_state.dart';
import '../theme/app_theme.dart';
import '../widgets/controls_row.dart';
import '../widgets/progress_bar.dart';
import '../widgets/track_info_section.dart';
import '../widgets/waveform_art.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionState>();
    final user = session.user!;
    final pages = user.isArtist
        ? [
            _ArtistUploadPage(onUploaded: () => setState(() => _index = 1)),
            const _DiscoveryPage(),
          ]
        : const [_ListenerLibraryPage(), _DiscoveryPage()];

    return ChangeNotifierProvider(
      create: (_) => PlayerState(),
      child: Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(
          title: _AppBarTitle(
            pageTitle: user.isArtist ? 'Artist Dashboard' : 'Personal Library',
          ),
          actions: [
            TextButton.icon(
              onPressed: session.signOut,
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Log out'),
            ),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (value) => setState(() => _index = value),
          destinations: user.isArtist
              ? const [
                  NavigationDestination(
                    icon: Icon(Icons.upload_rounded),
                    label: 'Upload',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.public_rounded),
                    label: 'Discovery',
                  ),
                ]
              : const [
                  NavigationDestination(
                    icon: Icon(Icons.library_music_rounded),
                    label: 'Library',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.public_rounded),
                    label: 'Discovery',
                  ),
                ],
        ),
        body: pages[_index],
      ),
    );
  }
}

class _ListenerLibraryPage extends StatefulWidget {
  const _ListenerLibraryPage();

  @override
  State<_ListenerLibraryPage> createState() => _ListenerLibraryPageState();
}

class _ListenerLibraryPageState extends State<_ListenerLibraryPage> {
  List<Track> _tracks = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final user = context.read<SessionState>().user!;
    setState(() => _loading = true);
    final data =
        await UploadService.fetchTracks(scope: 'private', userId: user.id);
    if (!mounted) return;
    setState(() {
      _tracks = data.map(Track.fromJson).toList();
      _loading = false;
    });
  }

  Future<void> _uploadPrivate() async {
    final user = context.read<SessionState>().user!;
    final messenger = ScaffoldMessenger.of(context);
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;
    final file = result.files.single;
    if (!file.name.toLowerCase().endsWith('.mp3')) {
      messenger.showSnackBar(
          const SnackBar(content: Text('Only MP3 files are supported')));
      return;
    }
    if (file.size > maxUploadBytes) {
      messenger.showSnackBar(const SnackBar(content: Text('File too large')));
      return;
    }
    if (file.bytes == null) return;
    try {
      await UploadService.uploadTrack(
        file.bytes!,
        file.name,
        ownerId: user.id,
        visibility: 'private',
      );
      messenger.showSnackBar(
          const SnackBar(content: Text('Track uploaded successfully!')));
      _load();
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(_cleanError(error))));
    }
  }

  @override
  Widget build(BuildContext context) {
    return _PageShell(
      children: [
        const _PlayerPanel(),
        const SizedBox(height: 28),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Personal Library',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),
            FilledButton.icon(
              onPressed: _uploadPrivate,
              icon: const Icon(Icons.upload_file_rounded),
              label: const Text('Upload'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _TrackList(
          tracks: _tracks,
          loading: _loading,
          emptyText: 'No uploads yet',
          onRefresh: _load,
          canPlay: true,
        ),
      ],
    );
  }
}

class _ArtistUploadPage extends StatefulWidget {
  const _ArtistUploadPage({required this.onUploaded});

  final VoidCallback onUploaded;

  @override
  State<_ArtistUploadPage> createState() => _ArtistUploadPageState();
}

class _ArtistUploadPageState extends State<_ArtistUploadPage> {
  final _title = TextEditingController();
  final _genre = TextEditingController();
  PlatformFile? _file;
  String? _error;
  bool _loading = false;

  @override
  void dispose() {
    _title.dispose();
    _genre.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;
    final file = result.files.single;
    setState(() {
      _error = null;
      _file = file;
    });
    if (!file.name.toLowerCase().endsWith('.mp3')) {
      setState(() => _error = 'Only MP3 files are supported');
    } else if (file.size > maxUploadBytes) {
      setState(() => _error = 'File too large');
    }
  }

  Future<void> _submit() async {
    final user = context.read<SessionState>().user!;
    if (_title.text.trim().isEmpty ||
        _genre.text.trim().isEmpty ||
        _file == null) {
      setState(() => _error = 'Field cannot be empty');
      return;
    }
    if (RegExp(r'[<>]').hasMatch(_title.text) ||
        RegExp(r'[<>]').hasMatch(_genre.text)) {
      setState(() => _error = 'Invalid input detected');
      return;
    }
    if (_file!.bytes == null) return;
    setState(() => _loading = true);
    try {
      await UploadService.uploadTrack(
        _file!.bytes!,
        _file!.name,
        ownerId: user.id,
        visibility: 'public',
        title: _title.text.trim(),
        genre: _genre.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Track uploaded successfully!')),
      );
      setState(() {
        _title.clear();
        _genre.clear();
        _file = null;
        _error = null;
      });
      widget.onUploaded();
    } catch (error) {
      setState(() => _error = _cleanError(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _PageShell(
      children: [
        const _PlayerPanel(),
        const SizedBox(height: 28),
        const Text(
          'Public Track Upload',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 14),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child:
                Text(_error!, style: const TextStyle(color: AppTheme.danger)),
          ),
        TextField(
          controller: _title,
          maxLength: 50,
          decoration:
              const InputDecoration(labelText: 'Track Title', counterText: ''),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _genre,
          maxLength: 50,
          decoration:
              const InputDecoration(labelText: 'Genre', counterText: ''),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _pickFile,
          icon: const Icon(Icons.audio_file_rounded),
          label: Text(_file == null ? 'Choose MP3 file' : _file!.name),
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: _loading ? null : _submit,
          icon: const Icon(Icons.public_rounded),
          label: Text(_loading ? 'Uploading...' : 'Upload to Discovery'),
        ),
      ],
    );
  }
}

class _DiscoveryPage extends StatefulWidget {
  const _DiscoveryPage();

  @override
  State<_DiscoveryPage> createState() => _DiscoveryPageState();
}

class _DiscoveryPageState extends State<_DiscoveryPage> {
  List<Track> _tracks = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final data = await UploadService.fetchTracks(scope: 'public');
    if (!mounted) return;
    setState(() {
      _tracks = data.map(Track.fromJson).toList();
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return _PageShell(
      children: [
        const _PlayerPanel(),
        const SizedBox(height: 28),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Discovery',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),
            IconButton(
              onPressed: _load,
              icon: const Icon(Icons.refresh_rounded),
              tooltip: 'Refresh',
            ),
          ],
        ),
        const SizedBox(height: 14),
        _TrackList(
          tracks: _tracks,
          loading: _loading,
          emptyText: 'No music available for discovery',
          onRefresh: _load,
          canPlay: true,
          showDiscoveryFields: true,
        ),
      ],
    );
  }
}

class _PlayerPanel extends StatelessWidget {
  const _PlayerPanel();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Wordmark(),
        SizedBox(height: 24),
        WaveformArt(),
        SizedBox(height: 22),
        TrackInfoSection(),
        SizedBox(height: 16),
        ProgressBar(),
        SizedBox(height: 20),
        ControlsRow(),
      ],
    );
  }
}

class _TrackList extends StatelessWidget {
  const _TrackList({
    required this.tracks,
    required this.loading,
    required this.emptyText,
    required this.onRefresh,
    required this.canPlay,
    this.showDiscoveryFields = false,
  });

  final List<Track> tracks;
  final bool loading;
  final String emptyText;
  final Future<void> Function() onRefresh;
  final bool canPlay;
  final bool showDiscoveryFields;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const SizedBox(
          height: 160, child: Center(child: CircularProgressIndicator()));
    }
    if (tracks.isEmpty) {
      return Container(
        height: 160,
        alignment: Alignment.center,
        decoration: _panelDecoration(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.queue_music_rounded, color: AppTheme.textMuted),
            const SizedBox(height: 8),
            Text(emptyText, style: const TextStyle(color: AppTheme.textMuted)),
          ],
        ),
      );
    }
    return Container(
      decoration: _panelDecoration(),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: tracks.length,
        separatorBuilder: (_, __) =>
            const Divider(height: 1, color: AppTheme.border),
        itemBuilder: (context, index) {
          final track = tracks[index];
          final user = context.watch<SessionState>().user!;
          final canDelete = !showDiscoveryFields || track.ownerId == user.id;
          return ListTile(
            leading: Icon(
              track.isPublic ? Icons.public_rounded : Icons.lock_rounded,
              color: AppTheme.textMuted,
            ),
            title:
                Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(
              showDiscoveryFields
                  ? '${track.artistUsername ?? 'Unknown artist'} • ${track.genre ?? 'Unknown genre'}'
                  : '${track.fileName} • ${track.formattedDate}',
            ),
            onTap: canPlay
                ? () => context.read<PlayerState>().loadWebUrl(
                      '$backendBaseUrl/tracks/${track.id}/file',
                      track.fileName,
                    )
                : null,
            trailing: canDelete
                ? IconButton(
                    tooltip: 'Delete',
                    icon: const Icon(Icons.delete_outline_rounded,
                        color: AppTheme.danger),
                    onPressed: () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Delete track?'),
                          content: const Text(
                              'Are you sure you want to delete this track? This cannot be undone'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('Cancel'),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('Delete'),
                            ),
                          ],
                        ),
                      );
                      if (confirmed != true) return;
                      await UploadService.deleteTrack(track.id);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Track deleted')),
                      );
                      onRefresh();
                    },
                  )
                : null,
          );
        },
      ),
    );
  }
}

class _PageShell extends StatelessWidget {
  const _PageShell({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 24, 28, 36),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, children: children),
        ),
      ),
    );
  }
}

class _AppBarTitle extends StatelessWidget {
  const _AppBarTitle({required this.pageTitle});

  final String pageTitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppTheme.accent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Text(
            '67',
            style: TextStyle(
              color: Color(0xFF1A1110),
              fontSize: 13,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                AppConstants.appName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              ),
              Text(
                pageTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(color: AppTheme.border, width: 1.5),
            borderRadius: BorderRadius.circular(8),
            color: AppTheme.surfaceElevated,
          ),
          child: const Text(
            '67',
            style: TextStyle(
              color: AppTheme.secondaryAccent,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Text(
            AppConstants.appName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: AppTheme.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

BoxDecoration _panelDecoration() {
  return BoxDecoration(
    border: Border.all(color: AppTheme.border, width: 1.5),
    borderRadius: BorderRadius.circular(8),
    color: AppTheme.surface,
  );
}

String _cleanError(Object error) {
  return error.toString().replaceFirst('Exception: ', '');
}
