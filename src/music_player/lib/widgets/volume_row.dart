import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/player_state.dart';
import '../theme/app_theme.dart';

class VolumeRow extends StatelessWidget {
  const VolumeRow({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<PlayerState>();

    return Row(
      children: [
        // Mute Button
        _MuteButton(isMuted: state.isMuted, onTap: state.toggleMute),
        const SizedBox(width: 12),

        // Volume slider
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
            ),
            child: Slider(
              value: state.isMuted ? 0.0 : state.volume,
              onChanged: state.setVolume,
              min: 0.0,
              max: 1.0,
            ),
          ),
        ),
        const SizedBox(width: 4),
        SizedBox(
          width: 36,
          child: Text(
            '${(state.effectiveVolume * 100).round()}%',
            style: const TextStyle(
              fontSize: 11,
              color: AppTheme.textMuted,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}

class _MuteButton extends StatelessWidget {
  final bool isMuted;
  final VoidCallback onTap;

  const _MuteButton({required this.isMuted, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: isMuted ? AppTheme.accentLight : AppTheme.surfaceElevated,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
          size: 18,
          color: isMuted ? AppTheme.accent : AppTheme.textSecondary,
        ),
      ),
    );
  }
}
