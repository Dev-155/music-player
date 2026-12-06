import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/player_state.dart';
import '../theme/app_theme.dart';

class ControlsRow extends StatelessWidget {
  const ControlsRow({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<PlayerState>();

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Empty space on the left to keep the play button centered
        const Expanded(child: SizedBox()),

        // Play / Pause button
        _PlayPauseButton(
          isPlaying: state.isPlaying,
          enabled: state.fileName != null,
          onTap: state.togglePlayPause,
        ),

        // Volume Controls on the right
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                tooltip: state.isMuted || state.volume == 0 ? 'Unmute' : 'Mute',
                icon: Icon(
                  state.isMuted || state.volume == 0
                      ? Icons.volume_off_rounded
                      : Icons.volume_up_rounded,
                  color: AppTheme.textSecondary,
                ),
                onPressed: state.fileName != null ? state.toggleMute : null,
              ),
              SizedBox(
                width: 100,
                child: Slider(
                  value: state.volume,
                  onChanged: state.fileName != null ? state.setVolume : null,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PlayPauseButton extends StatefulWidget {
  final bool isPlaying;
  final bool enabled;
  final VoidCallback onTap;

  const _PlayPauseButton({
    required this.isPlaying,
    required this.enabled,
    required this.onTap,
  });

  @override
  State<_PlayPauseButton> createState() => _PlayPauseButtonState();
}

class _PlayPauseButtonState extends State<_PlayPauseButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      lowerBound: 0.90,
      upperBound: 1.0,
      value: 1.0,
    );
    _scale = _controller;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) => _controller.reverse();
  void _onTapUp(TapUpDetails details) {
    _controller.forward();
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: widget.enabled ? _onTapDown : null,
      onTapUp: widget.enabled ? _onTapUp : null,
      onTapCancel: () => _controller.forward(),
      child: AnimatedBuilder(
        animation: _scale,
        builder: (_, child) => Transform.scale(
          scale: _scale.value,
          child: child,
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: widget.enabled ? AppTheme.accent : AppTheme.textMuted,
            shape: BoxShape.circle,
            boxShadow: widget.enabled
                ? [
                    BoxShadow(
                      color: AppTheme.accent.withValues(alpha: 0.24),
                      blurRadius: 24,
                      offset: const Offset(0, 4),
                    )
                  ]
                : [],
          ),
          child: Icon(
            widget.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
            color: Colors.black,
            size: 34,
          ),
        ),
      ),
    );
  }
}
