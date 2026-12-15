import 'dart:io';

void main() {
  final file = File('pubspec.yaml');
  if (!file.existsSync()) {
    stderr.writeln('Error: No se encontro pubspec.yaml en la carpeta actual.');
    exit(1);
  }

  var content = file.readAsStringSync();
  final newline = content.contains('\r\n') ? '\r\n' : '\n';

  final requiredAssets = [
    'assets/catalogo_smart_energy.json',
    'assets/brand/',
  ];

  final missing =
      requiredAssets.where((asset) => !content.contains(asset)).toList();

  if (missing.isEmpty) {
    stdout.writeln('OK: pubspec.yaml ya tiene configurados todos los assets.');
    return;
  }

  final additions = missing.map((a) => '    - $a').join(newline);

  if (RegExp(r'^  assets:\s*$', multiLine: true).hasMatch(content)) {
    content = content.replaceFirst(
      RegExp(r'^  assets:\s*$', multiLine: true),
      '  assets:$newline$additions',
    );
  } else if (content.contains('uses-material-design: true')) {
    content = content.replaceFirst(
      'uses-material-design: true',
      'uses-material-design: true$newline${newline}  assets:$newline$additions',
    );
  } else {
    content =
        '$content$newline${newline}flutter:$newline  assets:$newline$additions$newline';
  }

  file.writeAsStringSync(content);
  stdout.writeln('OK: pubspec.yaml actualizado con: ${missing.join(", ")}');
}
