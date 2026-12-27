// Renders the editor's top bar, bottom bar and paint tools on a phone-sized
// canvas, for review. Writes PNGs only when EDITOR_PNG_DIR is set.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:stories_editor/src/domain/providers/notifiers/control_provider.dart';
import 'package:stories_editor/src/domain/providers/notifiers/draggable_widget_notifier.dart';
import 'package:stories_editor/src/domain/providers/notifiers/gradient_notifier.dart';
import 'package:stories_editor/src/domain/providers/notifiers/painting_notifier.dart';
import 'package:stories_editor/src/domain/providers/notifiers/scroll_notifier.dart';
import 'package:stories_editor/src/domain/providers/notifiers/text_editing_notifier.dart';
import 'package:stories_editor/src/domain/models/editable_items.dart';
import 'package:stories_editor/src/presentation/bar_tools/bottom_tools.dart';
import 'package:stories_editor/src/presentation/bar_tools/top_tools.dart';
import 'package:stories_editor/src/presentation/painting_view/widgets/top_painting_tools.dart';
import 'package:stories_editor/src/presentation/text_editor_view/TextEditor.dart';

Future<void> _font(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    loader
        .addFont(Future.value(ByteData.view(File(f).readAsBytesSync().buffer)));
  }
  await loader.load();
}

void main() {
  final out = Platform.environment['EDITOR_PNG_DIR'];
  setUpAll(() async {
    final root = Platform.environment['FLUTTER_ROOT'];
    final dir = '$root/bin/cache/artifacts/material_fonts';
    if (root != null && Directory(dir).existsSync()) {
      await _font('Roboto', [
        '$dir/Roboto-Regular.ttf',
        '$dir/Roboto-Medium.ttf',
        '$dir/Roboto-Bold.ttf'
      ]);
      await _font('MaterialIcons', ['$dir/MaterialIcons-Regular.otf']);
    }
  });

  for (final mode in ['main', 'paint', 'exit', 'text']) {
    testWidgets('editor chrome, $mode', (tester) async {
      tester.view.physicalSize = const Size(390 * 2, 844 * 2);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final control = ControlNotifier()..isPainting = mode == 'paint';
      final items = DraggableWidgetNotifier();
      if (mode == 'exit') items.draggableWidget.add(EditableItem());
      control.middleBottomWidget = Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: .58),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.white.withValues(alpha: .12)),
        ),
        child: const Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 18),
        ]),
      );
      final key = GlobalKey();
      final shot = GlobalKey();
      await tester.pumpWidget(RepaintBoundary(
        key: shot,
        child: MediaQuery(
          data: MediaQueryData(
              size: const Size(390, 844),
              padding: const EdgeInsets.only(top: 47, bottom: 34),
              viewInsets: EdgeInsets.only(bottom: mode == 'text' ? 300 : 0)),
          child: MultiProvider(
            providers: [
              ChangeNotifierProvider.value(value: control),
              ChangeNotifierProvider(create: (_) => ScrollNotifier()),
              ChangeNotifierProvider.value(value: items),
              ChangeNotifierProvider(create: (_) => GradientNotifier()),
              ChangeNotifierProvider(create: (_) => PaintingNotifier()),
              ChangeNotifierProvider(create: (_) => TextEditingNotifier()),
            ],
            child: ScreenUtilInit(
              designSize: const Size(1080, 1920),
              builder: (context, _) => MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: ThemeData(fontFamily: 'Roboto'),
                home: Scaffold(
                  backgroundColor: Colors.black,
                  resizeToAvoidBottomInset: false,
                  body: Builder(
                      builder: (context) => Stack(children: [
                            Offstage(
                              child: PageView(
                                controller: Provider.of<ScrollNotifier>(context,
                                        listen: false)
                                    .pageController,
                                children: const [SizedBox(), SizedBox()],
                              ),
                            ),
                            Positioned.fill(
                              child: Container(
                                key: key,
                                margin: const EdgeInsets.only(bottom: 90),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(22),
                                  gradient: const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Color(0xFFFFB36B),
                                        Color(0xFFFF6F91),
                                        Color(0xFF6A5BFF)
                                      ]),
                                ),
                              ),
                            ),
                            if (mode == 'text') ...[
                              TextEditor(context: context),
                              Positioned(
                                  left: 0,
                                  right: 0,
                                  bottom: 0,
                                  height: 300,
                                  child: Container(
                                      color: const Color(0xFF2B2C31))),
                            ] else if (mode != 'paint')
                              Align(
                                  alignment: Alignment.topCenter,
                                  child: TopTools(
                                      contentKey: key, context: context))
                            else
                              const Align(
                                  alignment: Alignment.topCenter,
                                  child: SafeArea(child: TopPaintingTools())),
                            if (mode != 'text')
                              Positioned(
                                left: 0,
                                right: 0,
                                bottom: 20,
                                child: BottomTools(
                                    contentKey: key,
                                    onDone: (_) {},
                                    showAddMoreMediaF: () {}),
                              ),
                          ])),
                ),
              ),
            ),
          ),
        ),
      ));
      await tester.pump(const Duration(milliseconds: 400));
      if (mode == 'exit') {
        await tester.tap(find.byKey(const ValueKey('editor-close')));
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text('Discard this story?'), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('exit-keep')));
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text('Discard this story?'), findsNothing);
        await tester.tap(find.byKey(const ValueKey('editor-close')));
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text('Discard this story?'), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
      // The test renderer doesn't draw the dialog's blurred backdrop, so
      // the exit case only checks behaviour.
      if (out != null && mode != 'exit') {
        // The empty gallery thumbnail has no file in a test; ignore that.
        final previous = FlutterError.onError;
        FlutterError.onError = (d) {
          if (d.library != 'image resource service') previous?.call(d);
        };
        addTearDown(() => FlutterError.onError = previous);
        await tester.runAsync(() async {
          final b =
              shot.currentContext!.findRenderObject() as RenderRepaintBoundary;
          final img = await b.toImage(pixelRatio: 1);
          final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
          File('$out/editor_$mode.png')
              .writeAsBytesSync(bytes!.buffer.asUint8List());
        });
      }
    });
  }
}
