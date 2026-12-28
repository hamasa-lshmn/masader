// Architecture gate: run with `dart tools/check_arch.dart` (CI runs it).
//  * no lib file over [maxLines]
//  * lib/domain must be pure Dart: no flutter / dart:ui / dart:io imports
//  * lib/domain and lib/data must not import lib/ui
import 'dart:io';

const maxLines = 600;

void main() {
  final problems = <String>[];
  for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
    if (!f.path.endsWith('.dart')) continue;
    final path = f.path.replaceAll('\\', '/');
    final lines = f.readAsLinesSync();
    if (lines.length > maxLines) {
      problems.add('$path: ${lines.length} lines (max $maxLines)');
    }
    final imports = lines.where((l) => l.startsWith('import ') || l.startsWith('export '));
    if (path.startsWith('lib/domain/')) {
      for (final i in imports) {
        if (i.contains('package:flutter') || i.contains('dart:ui') || i.contains('dart:io')) {
          problems.add('$path: domain must be pure Dart -> $i');
        }
      }
    }
    if (path.startsWith('lib/domain/') || path.startsWith('lib/data/')) {
      for (final i in imports) {
        if (i.contains('/ui/')) problems.add('$path: lower layer imports ui -> $i');
      }
    }
  }
  if (problems.isEmpty) {
    stdout.writeln('architecture OK');
  } else {
    problems.forEach(stderr.writeln);
    exit(1);
  }
}
