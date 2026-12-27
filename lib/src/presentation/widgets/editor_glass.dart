// Shared look for the editor's controls: round glass buttons with an
// optional small label, a gradient "Next" pill, and the brand colours.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const Color editorBlue = Color(0xFF3D7BFF);
const Color editorViolet = Color(0xFF7C5CFF);
const LinearGradient editorGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [editorBlue, editorViolet],
);

/// A round glass button. With [label] it shows a small caption under the
/// icon (used for the tool rail on the right).
class GlassToolButton extends StatelessWidget {
  const GlassToolButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.label,
    this.onLongPress,
    this.selected = false,
    this.size = 44,
    this.child,
  });

  final IconData icon;
  final String? label;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool selected;
  final double size;

  /// Shown in place of the icon, e.g. a colour swatch.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final button = Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        onLongPress: onLongPress == null
            ? null
            : () {
                HapticFeedback.mediumImpact();
                onLongPress!();
              },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: selected ? editorGradient : null,
            color: selected ? null : Colors.black.withValues(alpha: .34),
            border: Border.all(
                color: Colors.white.withValues(alpha: selected ? .0 : .16)),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: .18),
                  blurRadius: 10,
                  offset: const Offset(0, 3)),
            ],
          ),
          alignment: Alignment.center,
          child: child ?? Icon(icon, color: Colors.white, size: size * .48),
        ),
      ),
    );
    if (label == null) return button;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      button,
      const SizedBox(height: 4),
      Text(
        label!,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          shadows: [Shadow(color: Colors.black54, blurRadius: 6)],
        ),
      ),
    ]);
  }
}

/// The gradient pill that finishes the story.
class EditorNextPill extends StatelessWidget {
  const EditorNextPill({super.key, this.label = 'Next', this.busy = false});

  final String label;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      padding: const EdgeInsets.only(left: 20, right: 8),
      decoration: BoxDecoration(
        gradient: editorGradient,
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
              color: editorBlue.withValues(alpha: .35),
              blurRadius: 16,
              offset: const Offset(0, 6)),
        ],
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Text(label,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700)),
        const SizedBox(width: 10),
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .22),
              shape: BoxShape.circle),
          alignment: Alignment.center,
          child: busy
              ? const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white))
              : const Icon(Icons.arrow_forward_rounded,
                  color: Colors.white, size: 18),
        ),
      ]),
    );
  }
}
