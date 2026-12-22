import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// 압축을 푼 인스타그램 폴더를 통째로 고르게 하고, 팔로워·팔로잉 파일만 담은 ZIP을 돌려줍니다.
///
/// 압축이 풀린 폴더에서는 맞는 파일을 찾기 어려워 엉뚱한 JSON·HTML을 고르기 쉽습니다.
/// 어떤 파일을 쓸지는 웹의 lib/export-folder.ts와 같은 규칙으로 여기서 정하고,
/// 폴더를 열고 읽는 일만 Android 쪽(MainActivity)에 맡깁니다.
class ExportFolder {
  static const channel = MethodChannel('trackfollows/export_folder');

  /// 웹이 폴더를 고르게 할 때 `<input accept>`에 넣는 값 (웹 utils/folder-picker.ts와 같음)
  static const acceptType = 'application/x-trackfollows-folder';

  static bool isFolderRequest(List<String> acceptTypes) =>
      acceptTypes.any((type) => type.trim().toLowerCase() == acceptType);

  /// 고르지 않고 닫으면 null을 돌려줍니다.
  static Future<File?> pick() async {
    final picked = await channel.invokeMapMethod<String, Object?>('pick');
    if (picked == null) return null;
    final entries = [
      for (final raw in (picked['files'] as List<Object?>? ?? const []))
        FolderFile.fromMap(raw as Map<Object?, Object?>),
    ];
    final selection =
        selectExportFiles(picked['name'] as String? ?? '', entries);
    final path = await channel.invokeMethod<String>('zip', {
      'tree': picked['tree'],
      'name': selection.name,
      'files': [
        for (final file in selection.files) {'id': file.id, 'path': file.path}
      ],
      'emptyPaths': selection.emptyPaths,
      'copy': selection.isZip,
    });
    return path == null ? null : File(path);
  }
}

@immutable
class FolderFile {
  const FolderFile(this.id, this.path, {this.modified = 0});

  factory FolderFile.fromMap(Map<Object?, Object?> map) => FolderFile(
        map['id'] as String,
        map['path'] as String,
        modified: (map['modified'] as num?)?.toInt() ?? 0,
      );

  final String id;

  /// 고른 폴더 이름부터 시작하는 경로. "instagram-me/connections/…/followers_1.json"
  final String path;
  final int modified;
}

@immutable
class FolderSelection {
  const FolderSelection(this.name, this.files,
      {this.emptyPaths = const [], this.isZip = false});

  /// 만들 ZIP의 이름. 폴더 이름에 든 내보낸 날짜를 웹이 비교 기록에 씁니다.
  final String name;
  final List<FolderFile> files;

  /// 웹이 "팔로워 파일만 없음"과 "목록이 통째로 없음"을 가릴 수 있게 이름만 넣는 파일
  final List<String> emptyPaths;

  /// 폴더 안에 있던 ZIP을 그대로 쓰는 경우
  final bool isZip;
}

final _listName = RegExp(r'^(followers|following)(_\d+)?\.(json|html)$',
    caseSensitive: false);
final _listFolder = RegExp(r'(^|/)(connections/)?followers_and_following$',
    caseSensitive: false);
const _threadsFolders = {'threads', 'your_threads_activity', 'text_post_app'};

FolderSelection selectExportFiles(String folderName, List<FolderFile> entries) {
  bool isThreads(FolderFile file) => file.path
      .toLowerCase()
      .split('/')
      .reversed
      .skip(1)
      .any(_threadsFolders.contains);
  String directory(String path) =>
      path.contains('/') ? path.substring(0, path.lastIndexOf('/')) : '';
  String rootOf(FolderFile file) =>
      directory(file.path).replaceFirst(_listFolder, '');

  final named =
      entries.where((file) => _listName.hasMatch(file.path.split('/').last));
  final lists = named.where((file) => !isThreads(file)).toList();
  final threads = named.where(isThreads).toList();

  if (lists.isEmpty && threads.isEmpty) {
    final zips = entries
        .where((file) => file.path.toLowerCase().endsWith('.zip'))
        .toList();
    if (zips.isNotEmpty) {
      final latest = zips.reduce((a, b) => b.modified > a.modified ? b : a);
      return FolderSelection(latest.path.split('/').last, [latest],
          isZip: true);
    }
  }

  // 내보내기를 여러 번 받아 한 폴더에 두었다면 명단이 섞이지 않게 가장 최근 것 하나만 씁니다.
  var root = '';
  if (lists.isNotEmpty) {
    root = rootOf(lists.reduce((a, b) => b.modified > a.modified ? b : a));
  }
  bool inside(FolderFile file) =>
      root.isEmpty || file.path.startsWith('$root/');

  final files = [
    ...lists.where((file) => rootOf(file) == root),
    ...threads.where(inside),
  ];
  final emptyPaths = [
    for (final file in entries)
      if (!lists.contains(file) &&
          !files.contains(file) &&
          inside(file) &&
          directory(file.path)
              .toLowerCase()
              .split('/')
              .last
              .contains('followers_and_following'))
        file.path
  ];
  // 빈 ZIP은 웹에서 "열 수 없는 ZIP"으로 읽히므로, 목록이 없으면 표시만 넣습니다.
  if (files.isEmpty && emptyPaths.isEmpty) emptyPaths.add('no_lists.txt');
  final name = root.isEmpty ? folderName : root.split('/').last;
  return FolderSelection('${name.isEmpty ? 'export' : name}.zip', files,
      emptyPaths: emptyPaths);
}
