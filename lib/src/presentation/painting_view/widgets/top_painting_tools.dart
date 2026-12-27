import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:stories_editor/src/domain/providers/notifiers/control_provider.dart';
import 'package:stories_editor/src/domain/providers/notifiers/painting_notifier.dart';
import 'package:stories_editor/src/presentation/utils/constants/app_enums.dart';
import 'package:stories_editor/src/presentation/widgets/editor_glass.dart';

class TopPaintingTools extends StatefulWidget {
  const TopPaintingTools({Key? key}) : super(key: key);

  @override
  _TopPaintingToolsState createState() => _TopPaintingToolsState();
}

class _TopPaintingToolsState extends State<TopPaintingTools> {
  @override
  Widget build(BuildContext context) {
    return Consumer2<ControlNotifier, PaintingNotifier>(
      builder: (context, controlNotifier, paintingNotifier, child) {
        Widget brush(PaintingType type, IconData icon, String label) {
          final on = paintingNotifier.paintingType == type;
          return GestureDetector(
            key: ValueKey('paint-${type.name}'),
            behavior: HitTestBehavior.opaque,
            onTap: () => paintingNotifier.paintingType = type,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                gradient: on ? editorGradient : null,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(icon, size: 18, color: Colors.white),
                if (on) ...[
                  const SizedBox(width: 6),
                  Text(label,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700)),
                ],
              ]),
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
          child: Row(
            children: [
              /// undo the last line; hold to clear everything
              AnimatedOpacity(
                duration: const Duration(milliseconds: 160),
                opacity: paintingNotifier.lines.isEmpty ? .35 : 1,
                child: GlassToolButton(
                  key: const ValueKey('paint-undo'),
                  icon: Icons.undo_rounded,
                  onTap: paintingNotifier.removeLast,
                  onLongPress: paintingNotifier.clearAll,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: .34),
                  borderRadius: BorderRadius.circular(999),
                  border:
                      Border.all(color: Colors.white.withValues(alpha: .16)),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  brush(PaintingType.pen, Icons.edit_rounded, 'Pen'),
                  brush(PaintingType.marker, Icons.border_color_rounded,
                      'Marker'),
                  brush(PaintingType.neon, Icons.auto_awesome_rounded, 'Neon'),
                ]),
              ),
              const Spacer(),
              GestureDetector(
                key: const ValueKey('paint-done'),
                onTap: () {
                  controlNotifier.isPainting = !controlNotifier.isPainting;
                  paintingNotifier.resetDefaults();
                },
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text('Done',
                      style: TextStyle(
                          color: Colors.black,
                          fontSize: 14,
                          fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
