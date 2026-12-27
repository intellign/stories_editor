import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:stories_editor/src/domain/providers/notifiers/control_provider.dart';
import 'package:stories_editor/src/domain/providers/notifiers/draggable_widget_notifier.dart';
import 'package:stories_editor/src/domain/providers/notifiers/painting_notifier.dart';
import 'package:stories_editor/src/domain/sevices/save_as_image.dart';
import 'package:stories_editor/src/presentation/utils/modal_sheets.dart';
import 'package:stories_editor/src/presentation/widgets/editor_glass.dart';
import 'package:stories_editor/src/presentation/utils/constants/app_enums.dart';

class TopTools extends StatefulWidget {
  final GlobalKey contentKey;
  final BuildContext context;
  final bool? showSaveDraftOption;
  final String? giphyRating;
  final String? giphyLanguage;
  final Function(String draftPath)? saveDraftCallback;
  final Function(int? duration, bool doneCallbackBool, bool saveToGallery)?
      recordCallback;
  final Widget? addMediaTopWidget;

  const TopTools({
    Key? key,
    required this.contentKey,
    required this.context,
    this.showSaveDraftOption,
    this.saveDraftCallback,
    this.giphyRating,
    this.recordCallback,
    this.giphyLanguage,
    this.addMediaTopWidget,
  }) : super(key: key);

  @override
  _TopToolsState createState() => _TopToolsState();
}

class _TopToolsState extends State<TopTools> {
  Future<void> _close(PaintingNotifier paintingNotifier,
      DraggableWidgetNotifier itemNotifier) async {
    if (paintingNotifier.lines.isEmpty &&
        itemNotifier.draggableWidget.isEmpty) {
      Navigator.pop(context);
    } else {
      var res = await exitDialog(
        context: widget.context,
        contentKey: widget.contentKey,
        showSaveDraftOption: widget.showSaveDraftOption,
        saveDraftCallback: widget.saveDraftCallback,
        recordCallback: widget.recordCallback,
      );
      if (res && mounted) {
        Navigator.pop(context);
      }
    }
  }

  Future<void> _save(PaintingNotifier paintingNotifier,
      DraggableWidgetNotifier itemNotifier) async {
    if (paintingNotifier.lines.isNotEmpty ||
        itemNotifier.draggableWidget.isNotEmpty) {
      if (widget.recordCallback != null &&
          (itemNotifier.draggableWidget.indexWhere((element) =>
                  element.animationType != TextAnimationType.none ||
                  element.type == ItemType.gif ||
                  element.type == ItemType.video ||
                  element.type == ItemType.audio) >
              -1)) {
        widget.recordCallback!(null, false, true);
      } else {
        var response = await takePicture(
            contentKey: widget.contentKey,
            context: context,
            saveToGallery: true);

        if (response) {
          Fluttertoast.showToast(msg: 'Saved to your gallery');
        } else {
          Fluttertoast.showToast(msg: "Couldn't save. Try again.");
        }
      }
    } else {
      Fluttertoast.showToast(msg: 'Add something to your story first');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer3<ControlNotifier, PaintingNotifier,
        DraggableWidgetNotifier>(
      builder: (_, controlNotifier, paintingNotifier, itemNotifier, __) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(children: [
                  GlassToolButton(
                    key: const ValueKey('editor-close'),
                    icon: Icons.close_rounded,
                    label: null,
                    onTap: () => _close(paintingNotifier, itemNotifier),
                  ),
                  const Spacer(),
                  GlassToolButton(
                    key: const ValueKey('editor-save'),
                    icon: Icons.download_rounded,
                    onTap: () => _save(paintingNotifier, itemNotifier),
                  ),
                ]),
                const SizedBox(height: 14),
                Align(
                  alignment: Alignment.centerRight,
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    GlassToolButton(
                      key: const ValueKey('editor-text'),
                      icon: Icons.text_fields_rounded,
                      label: 'Text',
                      onTap: () => controlNotifier.isTextEditing =
                          !controlNotifier.isTextEditing,
                    ),
                    const SizedBox(height: 12),
                    GlassToolButton(
                      key: const ValueKey('editor-stickers'),
                      icon: Icons.emoji_emotions_rounded,
                      label: 'Stickers',
                      onTap: () => createGiphyItem(
                        context: context,
                        giphyKey: controlNotifier.giphyKey,
                        giphyRating: widget.giphyRating,
                        giphyLanguage: widget.giphyLanguage,
                        addMediaTopWidget: widget.addMediaTopWidget,
                      ),
                    ),
                    const SizedBox(height: 12),
                    GlassToolButton(
                      key: const ValueKey('editor-draw'),
                      icon: Icons.brush_rounded,
                      label: 'Draw',
                      onTap: () => controlNotifier.isPainting = true,
                    ),
                    if (controlNotifier.mediaPath.isEmpty) ...[
                      const SizedBox(height: 12),
                      _selectColor(
                          controlProvider: controlNotifier,
                          onLongPress: () {
                            HapticFeedback.heavyImpact();
                            setState(() {
                              controlNotifier.gradientIndex = 0;
                            });
                          },
                          onTap: () {
                            setState(() {
                              controlNotifier.gradientIndex = controlNotifier
                                          .gradientIndex >=
                                      controlNotifier.gradientColors!.length - 1
                                  ? 0
                                  : controlNotifier.gradientIndex + 1;
                            });
                          }),
                    ],
                  ]),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Background colour: a swatch of the current gradient; tap for the
  /// next one, hold to go back to the first.
  Widget _selectColor(
      {onTap, onLongPress, required ControlNotifier controlProvider}) {
    return GlassToolButton(
      key: const ValueKey('editor-background'),
      icon: Icons.palette_rounded,
      label: 'Colour',
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
          gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: controlProvider
                  .gradientColors![controlProvider.gradientIndex]),
        ),
      ),
    );
  }
}
