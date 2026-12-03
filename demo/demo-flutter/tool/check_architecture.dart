// Static architecture checks for the ADL (docs/architecture.adl.md).
//
// Plain Dart, no dependencies. Run from the project root:
//   dart run tool/check_architecture.dart
//
// Regex-based, not AST-based: it can be fooled (for example by a comment that
// contains `DateTime.now`). This is an accepted limitation; see the ADL.
// It is a static check, not a unit test.
import 'dart:io';

/// Static rules this script implements. A `static` ADL rule that is missing
/// here is reported, so rules cannot silently go unenforced.
const implementedStaticRules = {'ARCH-01', 'ARCH-02'};

final violations = <String>[];

void violation(String ruleOrArea, String message) =>
    violations.add('$ruleOrArea: $message');

void main() {
  final adl = File('docs/architecture.adl.md');
  if (!adl.existsSync()) {
    stderr.writeln(
      'Run from the project root (docs/architecture.adl.md not found).',
    );
    exit(2);
  }

  final rules = parseAdlRules(adl.readAsStringSync());

  checkArch01();
  checkArch02();
  checkStaticRulesAreImplemented(rules);
  checkBehaviouralRulesHaveTests(rules);
  checkTestsReferenceKnownRules(rules);
  checkScenarioTraceability(rules);
  checkRuleScenarioTraceability(rules);

  if (violations.isEmpty) {
    stdout.writeln(
      'Architecture checks passed '
      '(${rules.length} ADL rules, static rules checked: '
      '${implementedStaticRules.toList()..sort()}).',
    );
    return;
  }
  stderr.writeln('Architecture violations (${violations.length}):');
  for (final v in violations) {
    stderr.writeln('  - $v');
  }
  exit(1);
}

// ---------------------------------------------------------------- ADL parsing

/// Rule id -> tier, read from the ADL rules table.
Map<String, String> parseAdlRules(String markdown) {
  final rules = <String, String>{};
  final row = RegExp(r'^\|\s*([A-Z]+-\d+)\s*\|(.*)\|\s*$');
  for (final line in markdown.split('\n')) {
    final m = row.firstMatch(line);
    if (m == null) continue;
    final cells = m.group(2)!.split('|').map((c) => c.trim()).toList();
    // Columns after the id: scope, rule, tier, enforced by.
    final tier = cells.length >= 4 ? cells[2] : '';
    rules[m.group(1)!] = tier;
  }
  return rules;
}

// ------------------------------------------------------------ source helpers

Iterable<File> dartFiles(String dir) {
  final d = Directory(dir);
  if (!d.existsSync()) return const [];
  return d
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'));
}

String norm(String path) => path.replaceAll('\\', '/');

// ------------------------------------------------------------------- ARCH-01

/// Current time is read only in lib/main.dart.
void checkArch01() {
  for (final file in dartFiles('lib')) {
    if (norm(file.path) == 'lib/main.dart') continue;
    final lines = file.readAsLinesSync();
    for (var i = 0; i < lines.length; i++) {
      if (lines[i].contains('DateTime.now')) {
        violation(
          'ARCH-01',
          '${norm(file.path)}:${i + 1} uses DateTime.now outside lib/main.dart',
        );
      }
    }
  }
}

// ------------------------------------------------------------------- ARCH-02

/// lib/domain is pure Dart: no Flutter imports.
void checkArch02() {
  final flutterImport = RegExp(r'''import\s+['"]package:flutter/''');
  for (final file in dartFiles('lib/domain')) {
    final lines = file.readAsLinesSync();
    for (var i = 0; i < lines.length; i++) {
      if (flutterImport.hasMatch(lines[i])) {
        violation(
          'ARCH-02',
          '${norm(file.path)}:${i + 1} imports package:flutter in lib/domain',
        );
      }
    }
  }
}

// -------------------------------------------------------------- traceability

void checkStaticRulesAreImplemented(Map<String, String> rules) {
  rules.forEach((id, tier) {
    if (tier == 'static' && !implementedStaticRules.contains(id)) {
      violation(
        id,
        'ADL rule has tier "static" but this script does not check it',
      );
    }
  });
}

/// A test: its name and the file it is in.
class FeatureTest {
  FeatureTest(this.name, this.file);
  final String name;
  final String file;
}

List<FeatureTest> readFeatureTests() {
  // testWidgets('name', ...) or testWidgets("name", ...)
  final call = RegExp(r'''testWidgets\(\s*(['"])(.*?)\1''');
  final tests = <FeatureTest>[];
  for (final file in dartFiles('test/features')) {
    final source = file.readAsStringSync();
    for (final m in call.allMatches(source)) {
      tests.add(FeatureTest(m.group(2)!, norm(file.path)));
    }
  }
  return tests;
}

String allTestSource() =>
    dartFiles('test').map((f) => f.readAsStringSync()).join('\n');

/// A behavioural rule needs a test that references its id.
void checkBehaviouralRulesHaveTests(Map<String, String> rules) {
  final tests = readFeatureTests();
  rules.forEach((id, tier) {
    if (tier == 'behavioural' && !tests.any((t) => t.name.contains(id))) {
      violation(id, 'behavioural rule has no feature test referencing its id');
    }
  });
}

/// Ids mentioned in tests must exist in the ADL.
void checkTestsReferenceKnownRules(Map<String, String> rules) {
  final idPattern = RegExp(r'\b[A-Z]{3,5}-\d{2}\b');
  for (final id
      in idPattern
          .allMatches(allTestSource())
          .map((m) => m.group(0)!)
          .toSet()) {
    if (!rules.containsKey(id)) {
      violation(id, 'referenced in tests but not defined in the ADL');
    }
  }
}

/// Scenario headings of feature-level examples (`docs/DOMAIN/FEATURE/examples.md`).
List<String> readScenarioHeadings() {
  final headings = <String>[];
  final docs = Directory('docs');
  if (!docs.existsSync()) return headings;
  for (final f in docs.listSync(recursive: true).whereType<File>()) {
    final parts = norm(f.path).split('/');
    final isFeatureExamples = parts.length == 4 && parts.last == 'examples.md';
    if (!isFeatureExamples) continue;
    for (final line in f.readAsLinesSync()) {
      if (line.startsWith('## ')) headings.add(line.substring(3).trim());
    }
  }
  return headings;
}

/// Every scenario has exactly one test; every test belongs to a scenario or rule.
void checkScenarioTraceability(Map<String, String> rules) {
  final headings = readScenarioHeadings();
  final tests = readFeatureTests();

  for (final h in headings) {
    final matching = tests.where((t) => t.name.contains(h)).length;
    if (matching == 0) {
      violation('scenario', '"$h" has no feature test');
    } else if (matching > 1) {
      violation(
        'scenario',
        '"$h" has $matching feature tests (expected exactly one)',
      );
    }
  }

  for (final t in tests) {
    final belongsToScenario = headings.any((h) => t.name.contains(h));
    final belongsToRule = rules.keys.any((id) => t.name.contains(id));
    if (!belongsToScenario && !belongsToRule) {
      violation(
        'test',
        '"${t.name}" (${t.file}) matches no scenario or ADL rule',
      );
    }
  }
}

/// Every business rule (BR-nn) and edge case (EC-nn) in a feature's
/// `description.md` is cited by a scenario in its `examples.md`, and every
/// scenario cites at least one known id in its `Covers:` line.
void checkRuleScenarioTraceability(Map<String, String> rules) {
  final docs = Directory('docs');
  if (!docs.existsSync()) return;
  final definition = RegExp(
    r'^\s*[-*]\s+\*\*((?:BR|EC)-\d{2})\*\*\s*(\((?:open|no scenario:)[^)]*\))?',
  );
  final anyId = RegExp(r'\b[A-Z]{2,5}-\d{2}\b');

  for (final examples in docs.listSync(recursive: true).whereType<File>()) {
    final path = norm(examples.path);
    final parts = path.split('/');
    if (parts.length != 4 || parts.last != 'examples.md') continue;

    // id -> exempt from needing a scenario
    final defined = <String, bool>{};
    final description = File('${examples.parent.path}/description.md');
    final descriptionPath = norm(description.path);
    if (description.existsSync()) {
      for (final line in description.readAsLinesSync()) {
        final m = definition.firstMatch(line);
        if (m == null) continue;
        final id = m.group(1)!;
        if (defined.containsKey(id)) {
          violation(
            'rule',
            '$id is defined more than once in $descriptionPath',
          );
        }
        defined[id] = m.group(2) != null;
      }
    }

    final cited = <String>{};
    String? heading;
    var headingHasIds = true;
    void closeScenario() {
      if (heading != null && !headingHasIds) {
        violation(
          'scenario',
          '"$heading" has no Covers: line naming a rule or edge case',
        );
      }
    }

    for (final line in examples.readAsLinesSync()) {
      if (line.startsWith('## ')) {
        closeScenario();
        heading = line.substring(3).trim();
        headingHasIds = false;
      } else if (heading != null && line.startsWith('Covers:')) {
        for (final m in anyId.allMatches(line)) {
          final id = m.group(0)!;
          headingHasIds = true;
          cited.add(id);
          if (!defined.containsKey(id) && !rules.containsKey(id)) {
            violation(
              'scenario',
              '"$heading" cites $id, which is not defined in '
                  '$descriptionPath or the ADL',
            );
          }
        }
      }
    }
    closeScenario();

    defined.forEach((id, exempt) {
      if (!exempt && !cited.contains(id)) {
        violation(
          'rule',
          '$id in $descriptionPath has no scenario citing it (add one, or '
              'mark it (open) or (no scenario: reason))',
        );
      }
    });
  }
}
