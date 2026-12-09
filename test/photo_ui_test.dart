import 'dart:io';

import 'package:bulkup/data/photos.dart';
import 'package:bulkup/data/providers.dart';
import 'package:bulkup/features/progress/progress_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

class _FakePicker implements PhotoPicker {
  _FakePicker(this.path);
  final String path;
  PhotoSource? asked;
  @override
  Future<String?> pick(PhotoSource source, String name) async {
    asked = source;
    return path;
  }
}

void main() {
  testWidgets('check-in sheet: pick from the camera, save, and the photo is queued with a thumbnail', (tester) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final db = memoryDb();
    addTearDown(db.close);
    final tmp = Directory.systemTemp.createTempSync('ui');
    addTearDown(() => tmp.deleteSync(recursive: true));
    // A 1x1 PNG so Image.file can decode.
    final img = File('${tmp.path}/p.jpg')
      ..writeAsBytesSync(
        Uri.parse(
          'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
        ).data!.contentAsBytes(),
      );
    final picker = _FakePicker(img.path);
    final server = FakeServer()..on('POST /sync', (_) => {'mapped': {}, 'rejected': [], 'targets_changed': null});
    final container = ProviderContainer(
      overrides: [
        dbProvider.overrideWithValue(db),
        apiProvider.overrideWithValue(server.api()),
        photoPickerProvider.overrideWithValue(picker),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Builder(
            builder: (c) => TextButton(
              onPressed: () => showCheckinSheet(c, week: '2030-01-07'),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('checkin-kg')), '58.4');
    await tester.tap(find.text('Forearm veins'));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('photo-camera')));
    await tester.tap(find.byKey(const Key('photo-camera')));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump();
    expect(picker.asked, PhotoSource.camera);
    expect(find.byKey(const Key('photo-preview')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('save-checkin')));
    await tester.tap(find.byKey(const Key('save-checkin')));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await tester.pumpAndSettle();
    final row = (await tester.runAsync(() => db.select(db.checkins).getSingle()))!;
    expect([row.photoType, row.photoState, row.photoPath], ['vein_forearm', 'pending', img.path]);
  });
}
