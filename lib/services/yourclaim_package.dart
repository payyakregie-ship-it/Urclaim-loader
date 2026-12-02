import 'dart:convert';

import 'package:archive/archive.dart';

class YourclaimPackage {
  const YourclaimPackage({
    required this.id,
    required this.name,
    required this.version,
    required this.files,
  });

  final String id;
  final String name;
  final String version;
  final List<String> files;

  static YourclaimPackage inspect(List<int> bytes) {
    final archive = ZipDecoder().decodeBytes(bytes, verify: true);
    final names = <String>[];

    for (final file in archive.files) {
      final path = file.name.replaceAll('\\\\', '/');
      if (path.startsWith('/') ||
          path.split('/').any((part) => part == '..') ||
          path.contains(':')) {
        throw const FormatException('Package contains an unsafe file path.');
      }
      if (file.isFile) names.add(path);
    }

    final manifestFile = archive.files.where(
      (file) => file.isFile && file.name.replaceAll('\\\\', '/') == 'manifest.json',
    ).firstOrNull;

    if (manifestFile == null) {
      throw const FormatException('Missing root manifest.json.');
    }

    final raw = utf8.decode(manifestFile.content as List<int>);
    final data = jsonDecode(raw);
    if (data is! Map<String, dynamic> ||
        data['format'] != 'yourclaim' ||
        data['formatVersion'] != 1) {
      throw const FormatException('Unsupported URCLAIM package format.');
    }

    String requiredText(String key) {
      final value = data[key];
      if (value is! String || value.trim().isEmpty) {
        throw FormatException('Invalid or missing manifest field: $key.');
      }
      return value.trim();
    }

    return YourclaimPackage(
      id: requiredText('id'),
      name: requiredText('name'),
      version: requiredText('version'),
      files: List.unmodifiable(names),
    );
  }
}
