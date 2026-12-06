import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/player_state.dart';
import '../theme/app_theme.dart';

class WaveformArt extends StatefulWidget {
  const WaveformArt({super.key});

  @override
  State<WaveformArt> createState() => _WaveformArtState();
}

class _WaveformArtState extends State<WaveformArt>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<double> _barHeights = List.generate(
    40,
    (i) => 0.15 + Random().nextDouble() * 0.85,
  );

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<PlayerState>();

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Container(
          height: 120,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppTheme.surfaceElevated,
                AppTheme.surfaceWarm,
              ],
            ),
            border: Border.all(color: AppTheme.border, width: 1.5),
            borderRadius: BorderRadius.circular(8),
            boxShadow: const [
              BoxShadow(
                color: AppTheme.shadow,
                blurRadius: 24,
                offset: Offset(0, 14),
              ),
            ],
          ),
          clipBehavior: Clip.hardEdge,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: List.generate(_barHeights.length, (i) {
                final phase = (i / _barHeights.length) * pi;
                final animated = state.isPlaying
                    ? _barHeights[i] *
                        (0.4 +
                            0.6 *
                                (0.5 +
                                    0.5 *
                                        sin(_controller.value * pi * 2 +
                                            phase)))
                    : _barHeights[i] * 0.3;

                final filled = i / _barHeights.length <= state.progressFraction;

                return Container(
                  width: 4,
                  height: 88 * animated,
                  decoration: BoxDecoration(
                    color: filled
                        ? Color.lerp(
                            AppTheme.accent,
                            AppTheme.secondaryAccent,
                            i / _barHeights.length,
                          )
                        : AppTheme.textMuted.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(2),
                  ),
                );
              }),
            ),
          ),
        );
      },
    );
  }
}
