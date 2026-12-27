import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:stories_editor/src/domain/models/editable_items.dart';
import 'package:stories_editor/src/presentation/utils/constants/app_enums.dart';
import 'package:stories_editor/src/domain/providers/notifiers/control_provider.dart';
import 'package:stories_editor/src/domain/providers/notifiers/draggable_widget_notifier.dart';

class DeleteItem extends StatelessWidget {
  const DeleteItem(
      {Key? key,
      required EditableItem? activeItem,
      required this.isDeletePosition,
      required this.animationsDuration,
      required this.controlNotifier,
      required this.itemProvider,
      this.deletedItem})
      : _activeItem = activeItem,
        super(key: key);

  final EditableItem? _activeItem;
  final bool isDeletePosition;
  final Duration animationsDuration;
  final Widget? deletedItem;

  final ControlNotifier controlNotifier;
  final DraggableWidgetNotifier itemProvider;

  @override
  Widget build(BuildContext context) {
    final ScreenUtil screenUtil = ScreenUtil();

    return Positioned(
        bottom: 40.h,
        right: 0,
        left: 0,
        child: AnimatedScale(
          curve: Curves.easeIn,
          duration: const Duration(milliseconds: 200),
          scale: _activeItem != null &&
                  (!_activeItem!
                      .isStoriesBackground) //_activeItem!.type != ItemType.image
              ? 1.0
              : 0.0,
          child: SizedBox(
            width: screenUtil.screenWidth,
            child: Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 90.w,
                    height: 90.w,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                    ),
                    child: deletedItem == null
                        ? Transform.scale(
                            scale: 1,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(360),
                              child: deletedItem,
                            ),
                          )
                        : const SizedBox(),
                  ),
                  AnimatedContainer(
                    key: const ValueKey('editor-bin'),
                    alignment: Alignment.center,
                    duration: animationsDuration,
                    curve: Curves.easeOutBack,
                    height: isDeletePosition ? 64.0 : 48,
                    width: isDeletePosition ? 64.0 : 48,
                    decoration: BoxDecoration(
                      color: isDeletePosition
                          ? const Color(0xFFFF4D5E)
                          : Colors.black.withOpacity(0.45),
                      border: Border.all(
                          color: Colors.white
                              .withOpacity(isDeletePosition ? 0 : .22)),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                            color: (isDeletePosition
                                    ? const Color(0xFFFF4D5E)
                                    : Colors.black)
                                .withOpacity(.35),
                            blurRadius: 16,
                            offset: const Offset(0, 4)),
                      ],
                    ),
                    child: Icon(
                      isDeletePosition
                          ? Icons.delete_rounded
                          : Icons.delete_outline_rounded,
                      color: Colors.white,
                      size: isDeletePosition ? 28 : 23,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ));
  }
}
