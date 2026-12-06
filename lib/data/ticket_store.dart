import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'ticket_data.dart';

/// Saves ticket data to `<appDocs>/tickets.json` and keeps copies of the
/// images, videos and icons in `<appDocs>/images/<serviceId>/`.
class TicketStore {
  TicketStore._();

  static final instance = TicketStore._();

  Future<Directory> _appDir() => getApplicationDocumentsDirectory();

  Future<File> _jsonFile() async =>
      File('${(await _appDir()).path}/tickets.json');

  Future<Directory> _imageDir(String serviceId) async => Directory(
    '${(await _appDir()).path}/images/$serviceId',
  ).create(recursive: true);

  Future<Map<String, dynamic>> _readAll() async {
    final file = await _jsonFile();
    if (!await file.exists()) return {};
    return jsonDecode(await file.readAsString()) as Map<String, dynamic>;
  }

  Future<TicketData> load(String serviceId) async {
    final json = (await _readAll())[serviceId];
    if (json == null) return const TicketData();
    return TicketData.fromJson(json as Map<String, dynamic>);
  }

  /// Copies new images, videos and icons into the app folder, deletes removed ones,
  /// and writes the JSON file.
  Future<void> save(String serviceId, TicketData data) async {
    final dir = await _imageDir(serviceId);
    final old = await load(serviceId);

    final imagePaths = await _copyIn(dir, data.imagePaths);
    final videoPaths = await _copyIn(dir, data.videoPaths);
    final iconPaths = await _copyIn(dir, data.iconPaths);

    final kept = {...imagePaths, ...videoPaths, ...iconPaths};
    for (final path in [
      ...old.imagePaths,
      ...old.videoPaths,
      ...old.iconPaths,
    ]) {
      if (path != null && !kept.contains(path)) {
        final file = File(path);
        if (await file.exists()) await file.delete();
      }
    }

    final all = await _readAll();
    all[serviceId] = TicketData(
      code: data.code,
      imagePaths: imagePaths,
      videoPaths: videoPaths,
      iconPaths: iconPaths,
      texts: data.texts,
      dates: data.dates,
    ).toJson();
    await (await _jsonFile()).writeAsString(jsonEncode(all));
  }

  /// Copies each file not yet in [dir] into it; returns the new paths.
  Future<List<String?>> _copyIn(Directory dir, List<String?> paths) async {
    return [
      for (final path in paths)
        if (path == null || path.startsWith(dir.path))
          path
        else
          (await File(path).copy(
            '${dir.path}/${DateTime.now().microsecondsSinceEpoch}_'
            '${path.split('/').last}',
          )).path,
    ];
  }
}
