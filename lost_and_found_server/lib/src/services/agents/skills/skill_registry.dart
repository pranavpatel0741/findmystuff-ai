import 'dart:io';

import 'package:yaml/yaml.dart';

import '../../categories.dart';
import '../../challenge.dart';

/// A short, versioned instruction pack for one agent, chosen per call by
/// rule (a category tap, a question kind), never by the model.
///
/// Stored as a folder holding `SKILL.md` in the open Agent Skills format
/// (agentskills.io): YAML frontmatter with `name` and `description`, then a
/// Markdown body. Our own fields sit under `metadata`, so the files stay
/// valid for other tools that read the format.
class Skill {
  Skill({
    required this.name,
    required this.description,
    required this.agent,
    required this.version,
    required this.appliesTo,
    required this.body,
  });

  final String name;
  final String description;

  /// The agent that may use it, e.g. `intake-vision`.
  final String agent;
  final String version;

  /// The category taps or question kinds it is chosen for.
  final List<String> appliesTo;

  /// What goes into the prompt.
  final String body;

  /// Stored with every result, so an output can be traced to the exact
  /// instructions that produced it.
  String get id => '$name@$version';
}

/// Why the skills could not be loaded. Raised at start-up: a broken skill
/// stops the server rather than silently changing a prompt.
class SkillProblem implements Exception {
  SkillProblem(this.problems);

  final List<String> problems;

  @override
  String toString() => 'SkillProblem:\n${problems.join('\n')}';
}

/// Every skill the server ships, checked once at start-up.
class SkillRegistry {
  SkillRegistry(Iterable<Skill> skills) : skills = List.unmodifiable(skills);

  final List<Skill> skills;

  /// The longest body a skill may have. A skill is a checklist and an
  /// example or two; anything longer belongs in the base prompt or is
  /// doing too much.
  static const maxBodyLength = 1200;

  static final _name = RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$');

  static SkillRegistry? _shipped;

  /// The skills under `skills/`, with every category and question kind
  /// covered. Loaded on first use; the server touches it at start-up so a
  /// problem shows immediately.
  static SkillRegistry get shipped => _shipped ??= SkillRegistry.load(
    Directory('skills'),
  )..requireCoverage();

  /// Loads every `<dir>/<name>/SKILL.md`, collecting all problems before
  /// failing.
  factory SkillRegistry.load(Directory directory) {
    final problems = <String>[];
    final skills = <Skill>[];
    if (!directory.existsSync()) {
      throw SkillProblem(['No skills folder at ${directory.path}']);
    }
    final folders = directory.listSync().whereType<Directory>().toList()
      ..sort((a, b) => a.path.compareTo(b.path));
    for (final folder in folders) {
      final folderName = folder.uri.pathSegments.lastWhere((s) => s.isNotEmpty);
      final file = File('${folder.path}/SKILL.md');
      if (!file.existsSync()) {
        problems.add('$folderName: no SKILL.md');
        continue;
      }
      try {
        skills.add(_parse(folderName, file.readAsStringSync()));
      } on FormatException catch (e) {
        problems.add('$folderName: ${e.message}');
      }
    }
    if (problems.isNotEmpty) throw SkillProblem(problems);
    return SkillRegistry(skills);
  }

  static Skill _parse(String folderName, String text) {
    final match = RegExp(
      r'^---\r?\n(.*?)\r?\n---\r?\n(.*)$',
      dotAll: true,
    ).firstMatch(text);
    if (match == null) throw const FormatException('no YAML frontmatter');
    final yaml = loadYaml(match.group(1)!);
    if (yaml is! YamlMap) {
      throw const FormatException('frontmatter is not a map');
    }

    String field(Object? value, String what) {
      if (value is! String || value.trim().isEmpty) {
        throw FormatException('missing $what');
      }
      return value.trim();
    }

    final name = field(yaml['name'], 'name');
    if (name != folderName) {
      throw FormatException('name "$name" does not match its folder');
    }
    if (name.length > 64 || !_name.hasMatch(name)) {
      throw FormatException(
        'name "$name" must be lowercase letters, digits and single hyphens',
      );
    }
    final description = field(yaml['description'], 'description');
    if (description.length > 1024) {
      throw const FormatException('description longer than 1024 characters');
    }
    final metadata = yaml['metadata'];
    if (metadata is! YamlMap) throw const FormatException('missing metadata');
    final body = match.group(2)!.trim();
    if (body.isEmpty) throw const FormatException('empty body');
    if (body.length > maxBodyLength) {
      throw FormatException(
        'body is ${body.length} characters; the limit is $maxBodyLength',
      );
    }
    return Skill(
      name: name,
      description: description,
      agent: field(metadata['agent'], 'metadata.agent'),
      version: field('${metadata['version'] ?? ''}', 'metadata.version'),
      appliesTo: [
        for (final key in field(
          metadata['applies-to'],
          'metadata.applies-to',
        ).split(','))
          if (key.trim().isNotEmpty) key.trim(),
      ],
      body: body,
    );
  }

  /// The one skill of [agent] chosen for [key].
  Skill skillFor(String agent, String key) {
    final matches = [
      for (final s in skills)
        if (s.agent == agent && s.appliesTo.contains(key)) s,
    ];
    if (matches.length != 1) {
      throw StateError(
        '${matches.length} $agent skills apply to "$key"; expected one',
      );
    }
    return matches.single;
  }

  /// Every category tap and question kind has exactly one skill, so no
  /// call goes out without one.
  void requireCoverage() {
    final problems = <String>[];
    void cover(String agent, Iterable<String> keys) {
      for (final key in keys) {
        final n = skills
            .where((s) => s.agent == agent && s.appliesTo.contains(key))
            .length;
        if (n != 1) problems.add('$agent: $n skills for "$key"');
      }
    }

    cover(intakeVisionAgent, foundCategories);
    cover(gradeAgent, [for (final k in QuestionKind.values) k.name]);
    if (problems.isNotEmpty) throw SkillProblem(problems);
  }

  static const intakeVisionAgent = 'intake-vision';
  static const gradeAgent = 'grade';
}
