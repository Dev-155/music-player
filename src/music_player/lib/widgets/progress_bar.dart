import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/player_state.dart';
import '../theme/app_theme.dart';

class ProgressBar extends StatelessWidget {
  const ProgressBar({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<PlayerState>();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Slider(
          value: state.progressFraction,
          onChanged: state.fileName != null
              ? (value) => state.seek(value)
              : null,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                state.positionLabel,
                style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
              ),
              Text(
                state.durationLabel,
                style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
