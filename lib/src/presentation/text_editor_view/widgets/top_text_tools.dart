import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:stories_editor/src/domain/providers/notifiers/text_editing_notifier.dart';
import 'package:stories_editor/src/presentation/widgets/editor_glass.dart';
import 'package:stories_editor/src/domain/providers/notifiers/control_provider.dart';

class TopTextTools extends StatelessWidget {
  final void Function() onDone;
  const TopTextTools({Key? key, required this.onDone}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer2<TextEditingNotifier, ControlNotifier>(
      builder: (context, editorNotifier, controlProvider, child) {
        Widget tool(String key, IconData icon, VoidCallback onTap,
                {bool selected = false, String? tip}) =>
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Tooltip(
                message: tip ?? '',
                child: GlassToolButton(
                  key: ValueKey('text-$key'),
                  icon: icon,
                  size: 40,
                  selected: selected,
                  onTap: onTap,
                ),
              ),
            );

        // One centred row of tools, docked above the keyboard by TextEditor.
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: .30),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: Colors.white.withValues(alpha: .10)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                /// font family / font color: shows what a tap switches to
                tool(
                    'font',
                    editorNotifier.isFontFamily
                        ? Icons.palette_rounded
                        : Icons.font_download_rounded, () {
                  editorNotifier.isFontFamily = !editorNotifier.isFontFamily;
                  editorNotifier.isTextAnimation = false;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (editorNotifier.fontFamilyController.hasClients) {
                      editorNotifier.fontFamilyController.animateToPage(
                          editorNotifier.fontFamilyIndex,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeIn);
                    }
                  });
                }, tip: editorNotifier.isFontFamily ? 'Colours' : 'Fonts'),

                /// text align
                tool(
                    'align',
                    editorNotifier.textAlign == TextAlign.center
                        ? Icons.format_align_center_rounded
                        : editorNotifier.textAlign == TextAlign.right
                            ? Icons.format_align_right_rounded
                            : Icons.format_align_left_rounded,
                    editorNotifier.onAlignmentChange,
                    tip: 'Align'),

                /// background behind the text
                tool('background', Icons.format_color_fill_rounded,
                    editorNotifier.onBackGroundChange,
                    tip: 'Background'),

                /// animation
                tool('animation', Icons.animation_rounded, () {
                  editorNotifier.isTextAnimation =
                      !editorNotifier.isTextAnimation;

                  /// animate to selected animation page
                  if (editorNotifier.isTextAnimation) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (editorNotifier.textAnimationController.hasClients) {
                        editorNotifier.textAnimationController.animateToPage(
                            editorNotifier.fontAnimationIndex,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeIn);
                      }
                    });
                  } else {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (editorNotifier.fontFamilyController.hasClients) {
                        editorNotifier.fontFamilyController.animateToPage(
                            editorNotifier.fontFamilyIndex,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeIn);
                      }
                    });
                  }
                }, selected: editorNotifier.isTextAnimation, tip: 'Animate'),

                /// text shadow
                tool('shadow', Icons.wb_shade_rounded, () {
                  controlProvider.isTextShadow = !controlProvider.isTextShadow;
                }, selected: controlProvider.isTextShadow, tip: 'Shadow'),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// "Done" for the text editor: closes it and places the text.
class TextEditorDoneButton extends StatelessWidget {
  final void Function() onDone;
  const TextEditorDoneButton({Key? key, required this.onDone})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Done',
      child: Material(
        color: Colors.white,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onDone,
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 9, horizontal: 18),
            child: Text(
              'Done',
              style: TextStyle(
                color: Colors.black,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
