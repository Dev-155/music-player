import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_constants.dart';
import '../state/player_state.dart';
import '../theme/app_theme.dart';
import '../widgets/waveform_art.dart';
import '../widgets/track_info_section.dart';
import '../widgets/progress_bar.dart';
import '../widgets/controls_row.dart';
import '../widgets/load_button.dart';

class PlayerScreen extends StatelessWidget {
  const PlayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PlayerState(),
      child: const _PlayerView(),
    );
  }
}

class _PlayerView extends StatelessWidget {
  const _PlayerView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  //  App wordmark
                  _AppWordmark(),
                  const SizedBox(height: 40),

                  //  Album art / waveform placeholder
                  const WaveformArt(),
                  const SizedBox(height: 32),

                  //  Track title + duration
                  const TrackInfoSection(),
                  const SizedBox(height: 24),

                  //  Progress bar
                  const ProgressBar(),
                  const SizedBox(height: 28),

                  //  Play/Pause + Volume controls
                  const ControlsRow(),
                  const SizedBox(height: 36),

                  //  File management
                  const FileManagementSection(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AppWordmark extends StatelessWidget {
  const _AppWordmark();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppTheme.accent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Text(
            '67',
            style: TextStyle(
              color: Color(0xFF1A1110),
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
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: AppTheme.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
