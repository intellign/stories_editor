// Renders the text editor with a phone-sized keyboard inset, for review.
// Run: flutter test test/preview --update-goldens (Linux only).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:stories_editor/src/domain/providers/notifiers/control_provider.dart';
import 'package:stories_editor/src/domain/providers/notifiers/draggable_widget_notifier.dart';
import 'package:stories_editor/src/domain/providers/notifiers/painting_notifier.dart';
import 'package:stories_editor/src/domain/providers/notifiers/text_editing_notifier.dart';
import 'package:stories_editor/src/presentation/text_editor_view/TextEditor.dart';

Future<void> _font(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    final bytes = File(f).readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

void main() {
  setUpAll(() async {
    final root = Platform.environment['FLUTTER_ROOT'];
    final dir = '$root/bin/cache/artifacts/material_fonts';
    if (root != null && Directory(dir).existsSync()) {
      await _font('Roboto', ['$dir/Roboto-Regular.ttf', '$dir/Roboto-Bold.ttf']);
      await _font('MaterialIcons', ['$dir/MaterialIcons-Regular.otf']);
    }
  });

  for (final mode in ['color', 'font']) {
    testWidgets('text editor, $mode picker, keyboard open', (tester) async {
      tester.view.physicalSize = const Size(390 * 2, 844 * 2);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final editor = TextEditingNotifier();
      editor.isFontFamily = mode == 'font';
      await tester.pumpWidget(MediaQuery(
        data: const MediaQueryData(
          size: Size(390, 844),
          padding: EdgeInsets.only(top: 47),
          viewInsets: EdgeInsets.only(bottom: 336),
        ),
        child: MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => ControlNotifier()),
            ChangeNotifierProvider(create: (_) => DraggableWidgetNotifier()),
            ChangeNotifierProvider(create: (_) => PaintingNotifier()),
            ChangeNotifierProvider.value(value: editor),
          ],
          child: ScreenUtilInit(
            designSize: const Size(1080, 1920),
            builder: (context, _) => MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: ThemeData(fontFamily: 'Roboto'),
              home: Builder(builder: (context) => Stack(children: [
                const Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                    colors: [Color(0xFF1FAEEA), Color(0xFF1466C2)])))),
                Positioned(left: 0, right: 0, bottom: 0, height: 336,
                  child: Container(color: const Color(0xFFCFD5DE),
                    alignment: Alignment.center,
                    child: const Text('keyboard', style: TextStyle(color: Colors.black38, fontSize: 22)))),
                TextEditor(context: context),
              ])),
            ),
          ),
        ),
      ));
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull);
      await expectLater(find.byType(MaterialApp),
          matchesGoldenFile('goldens/text_editor_$mode.png'));
    }, skip: !Platform.isLinux);
  }
}
