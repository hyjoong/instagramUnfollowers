import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trackfollows/export_folder.dart';

FolderFile _file(String path, [int modified = 1]) =>
    FolderFile('id:$path', path, modified: modified);

List<FolderFile> _export(String root, int modified) => [
      _file('$root/connections/followers_and_following/followers_1.json',
          modified),
      _file(
          '$root/connections/followers_and_following/following.json', modified),
    ];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  List<String> paths(FolderSelection selection) =>
      selection.files.map((file) => file.path).toList();

  test('picks the lists and names the ZIP after the export folder', () {
    const root = 'instagram-me-2026-12-01-a';
    final selection = selectExportFiles(root, [
      _file('$root/personal_information/personal_information.json'),
      _file('$root/connections/followers_and_following/blocked_profiles.json'),
      ..._export(root, 1),
      _file('$root/your_instagram_activity/threads/followers.json'),
    ]);
    expect(selection.name, '$root.zip');
    expect(paths(selection), [
      '$root/connections/followers_and_following/followers_1.json',
      '$root/connections/followers_and_following/following.json',
      '$root/your_instagram_activity/threads/followers.json',
    ]);
    expect(selection.emptyPaths,
        ['$root/connections/followers_and_following/blocked_profiles.json']);
  });

  test('never mixes two exports: only the latest one is used', () {
    final older = _export('IG/instagram-me-2026-11-01-a', 100);
    final newer = _export('IG/instagram-me-2026-12-01-b', 200);
    for (final entries in [
      [...older, ...newer],
      [...newer, ...older]
    ]) {
      final selection = selectExportFiles('IG', entries);
      expect(selection.name, 'instagram-me-2026-12-01-b.zip');
      expect(paths(selection), newer.map((file) => file.path));
    }
  });

  test('accepts the followers_and_following folder itself', () {
    final selection = selectExportFiles('followers_and_following', [
      _file('followers_and_following/followers_1.html'),
      _file('followers_and_following/following.html'),
      _file('followers_and_following/following_hashtags.html'),
    ]);
    expect(selection.name, 'followers_and_following.zip');
    expect(selection.files, hasLength(2));
  });

  test('uses the latest ZIP when the folder only holds ZIP files', () {
    final selection = selectExportFiles('IG', [
      _file('IG/old.zip', 1),
      _file('IG/instagram-me.zip', 2),
      _file('IG/note.json', 3),
    ]);
    expect(selection.isZip, isTrue);
    expect(selection.name, 'instagram-me.zip');
    expect(paths(selection), ['IG/instagram-me.zip']);
  });

  test('returns an empty selection for an unrelated folder', () {
    final selection = selectExportFiles('Camera', [_file('Camera/a.json')]);
    expect(selection.name, 'Camera.zip');
    expect(selection.files, isEmpty);
    expect(selection.emptyPaths, ['no_lists.txt']);
  });

  test('only the folder marker from the web opens the folder picker', () {
    expect(ExportFolder.isFolderRequest([ExportFolder.acceptType]), isTrue);
    expect(ExportFolder.isFolderRequest(['.zip', '.json', '.html']), isFalse);
    expect(ExportFolder.isFolderRequest([]), isFalse);
  });

  test('sends the chosen files to Android and returns the ZIP', () async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    addTearDown(
        () => messenger.setMockMethodCallHandler(ExportFolder.channel, null));
    MethodCall? zipCall;
    messenger.setMockMethodCallHandler(ExportFolder.channel, (call) async {
      if (call.method == 'pick') {
        return {
          'tree': 'content://tree',
          'name': 'ig',
          'files': [
            {
              'id': '1',
              'path': 'ig/followers_and_following/followers_1.json',
              'modified': 5
            },
            {'id': '2', 'path': 'ig/start.html', 'modified': 5},
          ],
        };
      }
      zipCall = call;
      return '/cache/ig.zip';
    });
    expect((await ExportFolder.pick())?.path, '/cache/ig.zip');
    expect(zipCall?.arguments, {
      'tree': 'content://tree',
      'name': 'ig.zip',
      'files': [
        {'id': '1', 'path': 'ig/followers_and_following/followers_1.json'}
      ],
      'emptyPaths': <String>[],
      'copy': false,
    });

    messenger.setMockMethodCallHandler(
        ExportFolder.channel, (call) async => null);
    expect(await ExportFolder.pick(), isNull);
  });
}
