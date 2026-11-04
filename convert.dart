import 'dart:io';

void main() {
  final file = File('documentación/temas_de_gramatica.md');
  final content = file.readAsStringSync();
  final lines = content.split('\n');
  final result = <String>[];
  
  for (final line in lines) {
    // Lines starting with optional spaces then a number followed by period
    if (RegExp(r'^(\s{0,4})\d+\.\s').hasMatch(line)) {
      result.add('- [ ] $line');
    }
    // Lines starting with 4+ spaces then a dash (sub-items)
    else if (RegExp(r'^(\s{4,})-\s').hasMatch(line)) {
      result.add(line.replaceAll(RegExp(r'^(\s{4,})-\s'), r'$1- [ ] '));
    }
    else {
      result.add(line);
    }
  }
  
  file.writeAsStringSync(result.join('\n'));
  print('Converted ${lines.length} lines to checkboxes.');
}
