import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../app/apple_music_theme.dart';
import '../controller/player_controller.dart';
import 'widgets/artwork_image.dart';

/// Queue & Autoplay view inside Now Playing: supports tapping to jump,
/// swipe-left to remove upcoming tracks, drag-handle reordering, and clearing.
class QueueView extends StatelessWidget {
  final PlayerController player;

  const QueueView({super.key, required this.player});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: player,
      builder: (context, _) {
        final q = player.queue;
        final cur = player.currentIndex;
        final hasUpcoming = cur >= 0 && cur < q.length - 1;
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
              child: Row(
                children: [
                  const Text(
                    'A continuación',
                    style: TextStyle(
                      color: CupertinoColors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  if (hasUpcoming) ...[
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        player.clearUpcomingQueue();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0x22FFFFFF),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(0x28FFFFFF),
                            width: 0.5,
                          ),
                        ),
                        child: const Text(
                          'Limpiar',
                          style: TextStyle(
                            color: Color(0xEEFFFFFF),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  _PillIcon(
                    icon: CupertinoIcons.shuffle,
                    active: player.shuffle,
                    onTap: player.toggleShuffle,
                  ),
                  const SizedBox(width: 8),
                  _PillIcon(
                    icon: player.repeat.repeatsSong
                        ? CupertinoIcons.repeat_1
                        : CupertinoIcons.repeat,
                    active: player.repeat != PlaybackRepeatMode.off,
                    onTap: player.cycleRepeat,
                  ),
                  const SizedBox(width: 8),
                  _PillIcon(
                    icon: CupertinoIcons.infinite,
                    active: player.autoplayRadio,
                    onTap: player.toggleAutoplayRadio,
                  ),
                ],
              ),
            ),
            Expanded(
              child: q.isEmpty
                  ? const Center(
                      child: Text(
                        'La cola está vacía',
                        style: TextStyle(color: Color(0x99FFFFFF)),
                      ),
                    )
                  : ReorderableList(
                      padding: const EdgeInsets.only(bottom: 24),
                      itemCount: q.length,
                      onReorder: (oldIndex, newIndex) {
                        HapticFeedback.selectionClick();
                        player.moveQueueItem(oldIndex, newIndex);
                      },
                      proxyDecorator: (child, index, animation) => DecoratedBox(
                        decoration: BoxDecoration(
                          color: const Color(0xD8181226),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0x44FFFFFF),
                            width: 0.6,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x55000000),
                              blurRadius: 16,
                              offset: Offset(0, 6),
                            ),
                          ],
                        ),
                        child: child,
                      ),
                      itemBuilder: (context, i) {
                        final t = q[i];
                        final isCurrent = i == cur;
                        final row = GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => player.jumpToIndex(i),
                          child: Container(
                            color: isCurrent
                                ? const Color(0x26FFFFFF)
                                : CupertinoColors.transparent,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 8,
                            ),
                            child: Row(
                              children: [
                                ArtworkImage(
                                  thumbs: t.thumbs,
                                  size: 46,
                                  borderRadius: 6,
                                  cdnPx: 226,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        t.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: isCurrent
                                              ? AppleMusicTheme.accent
                                              : CupertinoColors.white,
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        t.artistLine,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Color(0x99FFFFFF),
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (isCurrent)
                                  const Icon(
                                    CupertinoIcons.waveform,
                                    color: AppleMusicTheme.accent,
                                    size: 18,
                                  )
                                else
                                  ReorderableDragStartListener(
                                    index: i,
                                    child: const Padding(
                                      padding: EdgeInsets.only(
                                        left: 10,
                                        top: 6,
                                        bottom: 6,
                                      ),
                                      child: Icon(
                                        CupertinoIcons.line_horizontal_3,
                                        color: Color(0x77FFFFFF),
                                        size: 18,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );

                        if (isCurrent) {
                          return KeyedSubtree(
                            key: ValueKey('queue_cur_${t.id}_$i'),
                            child: row,
                          );
                        }

                        return Dismissible(
                          key: ValueKey('queue_item_${t.id}_$i'),
                          direction: DismissDirection.endToStart,
                          onDismissed: (_) {
                            HapticFeedback.lightImpact();
                            player.removeFromQueueAt(i);
                          },
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 22),
                            color: const Color(0xAAFF3B30),
                            child: const Icon(
                              CupertinoIcons.trash_fill,
                              color: CupertinoColors.white,
                              size: 19,
                            ),
                          ),
                          child: row,
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _PillIcon extends StatelessWidget {
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _PillIcon({
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        width: 34,
        height: 30,
        decoration: BoxDecoration(
          gradient: active ? AppleMusicTheme.brandGradient : null,
          color: active ? null : const Color(0x22FFFFFF),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: active ? const Color(0x44FFFFFF) : const Color(0x22FFFFFF),
            width: 0.5,
          ),
        ),
        child: Icon(
          icon,
          size: 17,
          color: CupertinoColors.white,
        ),
      ),
    );
  }
}
