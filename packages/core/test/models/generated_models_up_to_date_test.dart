import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import '../../tool/generate_models.dart';

void main() {
  late Map<String, String> generated;
  late String outDir;

  setUpAll(() async {
    final String packageRoot = Directory.current.path;
    outDir = modelsDir(packageRoot);
    generated = await generateModelSources(packageRoot);
  });

  const String hint =
      'Run: dart run tool/generate_models.dart (in packages/core)';

  group('generated model parts', () {
    test('should match the committed files byte for byte', () {
      final List<String> stale = <String>[];
      generated.forEach((String name, String expected) {
        final File file = File(p.join(outDir, name));
        if (!file.existsSync()) {
          stale.add('$name is missing');
        } else if (file.readAsStringSync() != expected) {
          stale.add('$name differs');
        }
      });

      expect(stale, isEmpty, reason: '${stale.join(', ')}. $hint');
    });

    test('should leave no part behind that the generator no longer emits', () {
      final List<String> orphans = Directory(outDir)
          .listSync()
          .whereType<File>()
          .map((File f) => p.basename(f.path))
          .where(isModelPart)
          .where((String name) => !generated.containsKey(name))
          .toList();

      expect(orphans, isEmpty, reason: '${orphans.join(', ')}. $hint');
    });
  });
}
