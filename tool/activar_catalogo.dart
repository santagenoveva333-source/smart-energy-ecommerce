import 'dart:io';

void main() {
  final file = File('pubspec.yaml');
  if (!file.existsSync()) {
    stderr.writeln('Error: No se encontro pubspec.yaml en la carpeta actual.');
    exit(1);
  }

  var content = file.readAsStringSync();
  const assetPath = 'assets/catalogo_smart_energy.json';

  if (content.contains(assetPath)) {
    stdout.writeln('OK: pubspec.yaml ya tiene configurado $assetPath');
    return;
  }

  final newline = content.contains('\r\n') ? '\r\n' : '\n';

  if (RegExp(r'^  assets:\s*$', multiLine: true).hasMatch(content)) {
    content = content.replaceFirst(
      RegExp(r'^  assets:\s*$', multiLine: true),
      '  assets:$newline    - $assetPath',
    );
  } else if (content.contains('uses-material-design: true')) {
    content = content.replaceFirst(
      'uses-material-design: true',
      'uses-material-design: true$newline$newline  assets:$newline    - $assetPath',
    );
  } else {
    content = '$content$newline${newline}flutter:$newline  assets:$newline    - $assetPath$newline';
  }

  file.writeAsStringSync(content);
  stdout.writeln('OK: pubspec.yaml actualizado con $assetPath');
}
