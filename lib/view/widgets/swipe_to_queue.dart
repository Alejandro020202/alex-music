import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../../app/apple_music_theme.dart';
import '../../controller/player_controller.dart';
import '../../dto/track_dto.dart';
import 'alex_toast.dart';

/// Spotify-style swipe-right gesture on a song row to add it to the playback queue.
class SwipeToQueue extends StatelessWidget {
  final TrackDto track;
  final PlayerController player;
  final Widget child;
  final String keyPrefix;

  const SwipeToQueue({
    super.key,
    required this.track,
    required this.player,
    required this.child,
    this.keyPrefix = 'stq',
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey('${keyPrefix}_${identityHashCode(track)}_${track.id}'),
      direction: DismissDirection.startToEnd,
      dismissThresholds: const {DismissDirection.startToEnd: 0.24},
      confirmDismiss: (_) async {
        HapticFeedback.mediumImpact();
        final startedPlaying = player.currentTrack == null;
        player.addToQueue(track);
        AlexToast.show(
          context,
          startedPlaying
              ? 'Reproduciendo · ${track.title}'
              : 'Agregada a la cola · ${track.title}',
          icon: startedPlaying
              ? CupertinoIcons.play_fill
              : CupertinoIcons.text_append,
        );
        return false;
      },
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              AppleMusicTheme.accentViolet.withValues(alpha: 0.85),
              AppleMusicTheme.accentMagenta.withValues(alpha: 0.65),
              AppleMusicTheme.accent.withValues(alpha: 0.12),
            ],
          ),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              CupertinoIcons.text_append,
              color: CupertinoColors.white,
              size: 20,
            ),
            SizedBox(width: 8),
            Text(
              'A la cola',
              style: TextStyle(
                color: CupertinoColors.white,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.2,
              ),
            ),
          ],
        ),
      ),
      child: child,
    );
  }
}
