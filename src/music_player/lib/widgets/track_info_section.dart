import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/player_state.dart';
import '../theme/app_theme.dart';

class TrackInfoSection extends StatelessWidget {
  const TrackInfoSection({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<PlayerState>();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Track title
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Now playing',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.secondaryAccent,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                state.trackTitle,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),

        // Total duration
        if (state.fileName != null)
          Text(
            state.durationLabel,
            style: const TextStyle(
              fontSize: 13,
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
      ],
    );
  }
}
