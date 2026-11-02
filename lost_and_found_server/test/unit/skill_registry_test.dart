import 'dart:io';

import 'package:lost_and_found_server/src/services/agents/skills/skill_registry.dart';
import 'package:lost_and_found_server/src/services/categories.dart';
import 'package:lost_and_found_server/src/services/challenge.dart';
import 'package:test/test.dart';

void main() {
  group('the shipped skills', () {
    final skills = SkillRegistry.shipped;

    test('load, and cover every category tap and question kind once', () {
      for (final category in foundCategories) {
        expect(skills.skillFor('intake-vision', category).body, isNotEmpty);
      }
      for (final kind in QuestionKind.values) {
        expect(skills.skillFor('grade', kind.name).body, isNotEmpty);
      }
    });

    test('carry a name@version id for provenance', () {
      expect(
        skills.skillFor('intake-vision', 'Keys').id,
        matches(RegExp(r'^intake-vision-keys@\d+$')),
      );
    });

    test('the app offers exactly the categories intake accepts', () {
      final page = File(
        '../lost_and_found_flutter/lib/screens/report_found_item_page.dart',
      ).readAsStringSync();
      final list = RegExp(
        r'_categories = \[(.*?)\];',
        dotAll: true,
      ).firstMatch(page)!.group(1)!;
      final appCategories = [
        for (final m in RegExp(r"'([^']+)'").allMatches(list)) m.group(1),
      ];
      expect(appCategories, foundCategories);
    });
  });

  group('loading refuses a bad skill', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('skills'));
    tearDown(() => dir.deleteSync(recursive: true));

    void write(String folder, String text) {
      Directory('${dir.path}/$folder').createSync();
      File('${dir.path}/$folder/SKILL.md').writeAsStringSync(text);
    }

    String skill({
      String name = 'grade-damage',
      String description = 'How to grade damage.',
      String body = 'Damage: the location matters.',
      String metadata =
          'metadata:\n  agent: grade\n  version: "1"\n'
          '  applies-to: "damage"',
    }) =>
        '---\nname: $name\ndescription: $description\n$metadata\n---\n$body\n';

    List<String> problems() {
      try {
        SkillRegistry.load(dir);
        return [];
      } on SkillProblem catch (e) {
        return e.problems;
      }
    }

    test('a good one loads', () {
      write('grade-damage', skill());
      expect(problems(), isEmpty);
      final loaded = SkillRegistry.load(dir).skillFor('grade', 'damage');
      expect(loaded.id, 'grade-damage@1');
      expect(loaded.appliesTo, ['damage']);
    });

    test('and every problem is reported, not just the first', () {
      write('grade-damage', skill(name: 'grade-wear'));
      write('no-frontmatter', 'Just text.');
      write('long-body', skill(name: 'long-body', body: 'x' * 1201));
      write('Bad-Name', skill(name: 'Bad-Name'));
      write('no-metadata', skill(name: 'no-metadata', metadata: ''));
      write(
        'long-description',
        skill(
          name: 'long-description',
          description: 'd' * 1025,
        ),
      );
      Directory('${dir.path}/empty-folder').createSync();

      final found = problems().join('\n');
      expect(found, contains('does not match its folder'));
      expect(found, contains('no YAML frontmatter'));
      expect(found, contains('the limit is 1200'));
      expect(found, contains('lowercase letters'));
      expect(found, contains('missing metadata'));
      expect(found, contains('longer than 1024'));
      expect(found, contains('no SKILL.md'));
    });

    test('two skills for one key is an error, not a coin toss', () {
      write('grade-damage', skill());
      write('grade-damage-two', skill(name: 'grade-damage-two'));
      expect(
        () => SkillRegistry.load(dir).skillFor('grade', 'damage'),
        throwsStateError,
      );
    });

    test('a missing category or kind fails the coverage check', () {
      write('grade-damage', skill());
      expect(
        () => SkillRegistry.load(dir).requireCoverage(),
        throwsA(
          isA<SkillProblem>().having(
            (e) => e.problems.join('\n'),
            'problems',
            allOf(contains('intake-vision'), contains('"brand"')),
          ),
        ),
      );
    });
  });
}
