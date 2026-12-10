import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../config/theme.dart';
import '../widgets/ai_tag.dart';
import '../widgets/footer.dart';
import '../widgets/landing_shell.dart';
import '../widgets/responsive.dart';

/// How the AI works: the eight agents and what each must never do, the two
/// flows they run in, what stays sealed, and the assistants people can
/// connect. Public, for anyone deciding whether to trust it.
class HowTheAiWorksPage extends StatelessWidget {
  const HowTheAiWorksPage({super.key});

  @override
  Widget build(BuildContext context) => LandingShell(
    childrenBuilder: (context, scrollController, isMobile) => [
      _Hero(isMobile: isMobile),
      // The moving background shows only faintly behind this much text.
      ColoredBox(
        color: AppTheme.backgroundColor.withValues(alpha: 0.9),
        child: const HowTheAiWorks(),
      ),
      const LandingFooter(),
    ],
  );
}

class _Hero extends StatelessWidget {
  const _Hero({required this.isMobile});

  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? AppTheme.spaceMD : AppTheme.space3XL,
        vertical: isMobile ? AppTheme.space3XL : AppTheme.space3XL * 1.5,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: AppTheme.getMaxContentWidth(context),
          ),
          child: Column(
            children: [
              Text(
                'How the AI Works',
                style: (isMobile ? text.displaySmall : text.displayMedium)
                    ?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spaceLG),
              Text(
                'Eight agents, each with one job and a list of things it must '
                'never do. A person at the desk makes every decision to hand '
                'an item back.',
                style: text.headlineSmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.95),
                  fontWeight: FontWeight.w400,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The page's content, without the landing shell around it.
class HowTheAiWorks extends StatelessWidget {
  const HowTheAiWorks({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = AppTheme.isMobile(context);
    return Padding(
      padding: AppTheme.pagePadding(context).copyWith(
        top: isMobile ? AppTheme.space2XL : AppTheme.space3XL,
        bottom: isMobile ? AppTheme.space2XL : AppTheme.space3XL,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _Heading(
            'The eight agents',
            'Four use Gemini and four are rules in code. The AI agents follow '
                'short, versioned skills, one per item category for reading '
                'photos and one per question kind for grading, and every '
                'result records which model, prompt and skill produced it.',
          ),
          const _StageLabel('When a desk logs a found item'),
          // Each big section on its own layer: the page is several screens
          // tall, and scrolling then repaints none of it.
          RepaintBoundary(child: _AgentGrid(agents: _atIntake)),
          const SizedBox(height: AppTheme.spaceLG),
          const _StageLabel('When an owner searches and claims'),
          RepaintBoundary(child: _AgentGrid(agents: _atClaim)),
          const _Gap(),
          const _Heading(
            'Handing in an item',
            'The desk logs an item and moves on. Everything after that runs in '
                'the background.',
          ),
          const _Legend(),
          const SizedBox(height: AppTheme.spaceMD),
          Align(
            alignment: Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: const RepaintBoundary(child: _Flow(steps: _handIn)),
            ),
          ),
          const _Gap(),
          const _Heading(
            'Finding and claiming',
            'Server steps send back lists and verdicts, never scores. The two '
                'steps where an item changes hands are both done by a person.',
          ),
          const _Legend(),
          const SizedBox(height: AppTheme.spaceMD),
          const TwoPane(
            start: [RepaintBoundary(child: _Flow(steps: _claim))],
            end: [
              SizedBox(height: AppTheme.spaceLG),
              _Tiers(),
              _MatchNotes(),
            ],
          ),
          const _Gap(),
          const _Heading(
            'What stays sealed',
            'The seal is the only code that reads item records, and a test '
                'fails if any other code does. The desk holding an item also '
                'sees its sharp photos and each claim\'s evidence; no other '
                'desk does.',
          ),
          const RepaintBoundary(
            child: TwoPane(start: [_Sealed()], end: [_Leaves()]),
          ),
          const SizedBox(height: AppTheme.spaceLG),
          RepaintBoundary(
            child: CardGrid(children: [for (final p in _promises) _Promise(p)]),
          ),
          const _Gap(),
          const _Heading(
            'AI assistants from outside',
            'People can connect their own AI assistant with a token they make '
                'in the app: it lasts 1, 7 or 30 days, stops after 14 days '
                'unused and can be revoked at once. The assistant gets the '
                'same rules as the person, and every change it makes is '
                'recorded as theirs.',
          ),
          const TwoPane(
            start: [_Assistant(_staffAssistant)],
            end: [
              SizedBox(height: AppTheme.spaceMD),
              _Assistant(_campusAgent),
            ],
          ),
          const _Gap(),
          const _Heading(
            'Where it runs',
            'On Azure: the app, the API, Redis and the assistant adapters as '
                'Container Apps, PostgreSQL for records, Blob Storage for '
                'photos and Key Vault for secrets. Each person\'s inbox '
                'updates live, within a second of a notice. The demo sends no '
                'email: its accounts are made ahead of time.',
          ),
          const _Releases(),
          const SizedBox(height: AppTheme.space2XL),
          Center(
            child: OutlinedButton.icon(
              onPressed: () => context.go('/how-it-works'),
              icon: const Icon(Icons.arrow_back),
              label: const Text('How it works for owners and finders'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Gap extends StatelessWidget {
  const _Gap();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: AppTheme.isMobile(context) ? AppTheme.space2XL : AppTheme.space3XL,
  );
}

class _Heading extends StatelessWidget {
  const _Heading(this.title, this.lead);

  final String title;
  final String lead;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final isMobile = AppTheme.isMobile(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spaceLG),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: (isMobile ? text.headlineMedium : text.displaySmall)
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AppTheme.spaceSM),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Text(
              lead,
              style: text.bodyLarge?.copyWith(
                color: AppTheme.textSecondary,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StageLabel extends StatelessWidget {
  const _StageLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppTheme.spaceMD),
    child: Text(
      label.toUpperCase(),
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
        color: AppTheme.textSecondary,
        fontWeight: FontWeight.w600,
        letterSpacing: 1.2,
      ),
    ),
  );
}

const _mono = TextStyle(
  fontFamily: 'monospace',
  fontFamilyFallback: ['Menlo', 'Courier New'],
);

/// A card: white, or a light [tint] of a colour. Opaque either way, so the
/// landing pages' moving background never shows through the text.
BoxDecoration _card({Color? tint}) => BoxDecoration(
  color: tint == null
      ? Colors.white
      : Color.alphaBlend(tint.withValues(alpha: 0.08), Colors.white),
  borderRadius: BorderRadius.circular(AppTheme.radiusMD),
  border: Border.all(
    color: tint ?? AppTheme.textLight.withValues(alpha: 0.35),
    width: tint == null ? 1 : 1.5,
  ),
);

/// Marks a step a person does: the counterpart of [AiTag].
class _PersonTag extends StatelessWidget {
  const _PersonTag();

  static const color = AppTheme.accentColor;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(AppTheme.radiusFull),
    ),
    child: const Text(
      'A person decides',
      style: TextStyle(
        color: color,
        fontSize: 11,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppTheme.spaceLG,
    runSpacing: AppTheme.spaceSM,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AiTag(label: 'Gemini'),
          SizedBox(width: 6),
          Flexible(child: Text('uses AI')),
        ],
      ),
      const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _PersonTag(),
          SizedBox(width: 6),
          Flexible(child: Text('done by staff')),
        ],
      ),
      Text(
        'Everything else is a rule in code or a step in the app.',
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: AppTheme.textSecondary),
      ),
    ],
  );
}

class _Agent {
  const _Agent(this.name, this.model, this.job, this.never);

  final String name;

  /// The Gemini model it uses by default, or null for a rule in code.
  final String? model;
  final String job;
  final String never;
}

const _atIntake = [
  _Agent(
    'intake-vision',
    'Gemini 3.8 Flash',
    'Reads the finder\'s 3–5 photos, and an optional photo of what\'s inside, '
        'into sealed details, using the skill for the tapped category. Flags '
        'photos that show personal details.',
    'Receives or returns anything about a claimant.',
  ),
  _Agent(
    'embed',
    'Gemini Embedding 2',
    'Turns an item\'s details, and later each owner\'s description, into '
        'search vectors. Words and photos share one vector space.',
    'Mixes vectors from different models: each one records the model that '
        'made it.',
  ),
  _Agent(
    'intake-check',
    'Gemini 3.8 Flash',
    'A second model checks every recorded detail against the photos before '
        'it can become an ownership question. Damage and writing are checked '
        'blind: it says what it sees, and code compares.',
    'Writes a summary or a reason. What it can\'t confirm goes to desk staff '
        'to check on the item.',
  ),
  _Agent(
    'blur-view',
    null,
    'Makes the only public picture of an item: shrunk, blurred, and with its '
        'metadata stripped.',
    'Lets a sharp photo leave the server.',
  ),
];

const _atClaim = [
  _Agent(
    'match',
    null,
    'Shows every item that stands out from the rest for a report, newest '
        'first. Items of a different kind are left out, so a report for brown '
        'shoes doesn\'t show brown wallets.',
    'Shows a score or how close an item came, so nobody can probe what makes '
        'an item match.',
  ),
  _Agent(
    'challenge',
    null,
    'Picks 3 ownership questions from fixed templates, each tied to one '
        'sealed detail. Passing takes 2 consistent answers and none that '
        'contradicts the record.',
    'Lets a model write the questions.',
  ),
  _Agent(
    'grade',
    'Gemini 3.1 Flash-Lite',
    'Checks one answer against one sealed detail per call, so the model never '
        'forms an overall impression. The claimant\'s words reach it only as '
        'quoted text.',
    'Gives a score, a summary or a decision. It can only say consistent, '
        'inconsistent or unclear.',
  ),
  _Agent(
    'photo-check',
    'Gemini 3.8 Flash',
    'If the owner adds their own old photo of the item, compares it with the '
        'finder\'s photos one sealed detail at a time.',
    'Sees who the claimant is, or changes the evidence tier. It can only say '
        'matches, differs or can\'t tell.',
  ),
];

/// Four cards a row when there is room, two on a tablet, one on a phone:
/// the stages have four agents each, so no row is left half empty.
class _AgentGrid extends StatelessWidget {
  const _AgentGrid({required this.agents});

  final List<_Agent> agents;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      const gap = AppTheme.spaceMD;
      final columns = box.maxWidth >= 1000
          ? 4
          : box.maxWidth >= phoneWidth - 48
          ? 2
          : 1;
      final width = (box.maxWidth - (columns - 1) * gap) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final a in agents)
            SizedBox(
              key: ValueKey('agent-${a.name}'),
              width: width,
              child: _AgentCard(a),
            ),
        ],
      );
    },
  );
}

class _AgentCard extends StatelessWidget {
  const _AgentCard(this.agent);

  final _Agent agent;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final model = agent.model;
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      decoration: _card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            agent.name,
            style: text.titleMedium
                ?.merge(_mono)
                .copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: AppTheme.spaceXS),
          if (model != null)
            AiTag(label: model)
          else
            Text(
              'Rule in code, no AI',
              style: text.labelSmall?.copyWith(color: AppTheme.textSecondary),
            ),
          const SizedBox(height: AppTheme.spaceSM),
          Text(agent.job, style: text.bodyMedium?.copyWith(height: 1.5)),
          const Divider(height: AppTheme.spaceLG),
          Text(
            'NEVER',
            style: text.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            agent.never,
            style: text.bodySmall?.copyWith(
              color: AppTheme.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _Step {
  const _Step(
    this.who,
    this.title,
    this.body, {
    this.agent = false,
    this.ai = false,
    this.person = false,
  });

  /// Who does it: the owner, desk staff, or the server.
  final String who;
  final String title;
  final String body;

  /// [title] is an agent's name.
  final bool agent;
  final bool ai;
  final bool person;
}

const _handIn = [
  _Step(
    'Desk staff',
    'Log the item',
    '3–5 photos, a category tap, where it was found and anything the finder '
        'said. The desk doesn\'t wait for what follows.',
  ),
  _Step(
    'Server, in the background',
    'intake-vision',
    'Reads the photos into sealed details.',
    agent: true,
    ai: true,
  ),
  _Step(
    'Server, in the background',
    'embed',
    'Turns the details into a search vector.',
    agent: true,
    ai: true,
  ),
  _Step(
    'Server, in the background',
    'intake-check',
    'Checks each detail against the photos.',
    agent: true,
    ai: true,
  ),
  _Step(
    'Desk staff',
    'Check on the item',
    'Only for the details the check couldn\'t confirm.',
    person: true,
  ),
  _Step(
    'Server, in the background',
    'blur-view',
    'Makes the one public picture, and the item is listed.',
    agent: true,
  ),
  _Step(
    'Server, in the background',
    're-match',
    'Flags every open report that would now show the item, so its owner '
        'knows to look.',
    agent: true,
  ),
  _Step(
    'Desk staff',
    'Inbox notice',
    '“Item #29 is listed: it may match 1 open report.”',
  ),
];

const _claim = [
  _Step(
    'Owner',
    'Report what was lost',
    'In their own words, plus the details they remember, each marked sure or '
        'not sure.',
  ),
  _Step(
    'Server',
    'embed → match',
    'A list of items that stand out, of the right kind, newest first. No '
        'scores.',
    agent: true,
    ai: true,
  ),
  _Step(
    'Owner',
    'See the results',
    'A blurred photo, the category, the date and which desk has each item. '
        'They tap “This is mine”.',
  ),
  _Step(
    'Server',
    'challenge',
    '3 questions from fixed templates, each about a sealed detail.',
    agent: true,
  ),
  _Step(
    'Owner',
    'Answer',
    'Plus an old photo of the item, if they have one.',
  ),
  _Step(
    'Server',
    'grade, photo-check, match notes',
    'One verdict per answer, put together with the rest into the evidence '
        'staff see, with its tier.',
    agent: true,
    ai: true,
  ),
  _Step(
    'Desk staff',
    'Approve or reject',
    'Staff read the evidence and sign the decision, giving a reason when '
        'the evidence is weak.',
    person: true,
  ),
  _Step(
    'Owner',
    'Get a pickup code',
    'In their inbox, once the claim is approved.',
  ),
  _Step(
    'Desk staff',
    'Hand it over',
    'At the counter, after checking the code.',
    person: true,
  ),
];

/// [steps] in order, top to bottom, joined by a line: a flow that reads the
/// same on a phone as on a desktop.
class _Flow extends StatelessWidget {
  const _Flow({required this.steps});

  final List<_Step> steps;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (var i = 0; i < steps.length; i++)
        _FlowRow(step: steps[i], last: i == steps.length - 1),
    ],
  );
}

class _FlowRow extends StatelessWidget {
  const _FlowRow({required this.step, required this.last});

  final _Step step;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tint = step.person ? _PersonTag.color : null;
    final dot = step.person
        ? _PersonTag.color
        : step.ai
        ? AiTag.color
        : AppTheme.darkColor;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                const SizedBox(height: 18),
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
                ),
                if (!last)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: AppTheme.textLight.withValues(alpha: 0.4),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppTheme.spaceSM),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : AppTheme.spaceSM),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.spaceMD,
                  vertical: AppTheme.spaceSM + 4,
                ),
                decoration: _card(tint: tint),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: AppTheme.spaceSM,
                      runSpacing: AppTheme.spaceXS,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          step.who.toUpperCase(),
                          style: text.labelSmall?.copyWith(
                            color: AppTheme.textSecondary,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.1,
                          ),
                        ),
                        if (step.ai) const AiTag(label: 'Gemini'),
                        if (step.person) const _PersonTag(),
                      ],
                    ),
                    const SizedBox(height: AppTheme.spaceXS),
                    Text(
                      step.title,
                      style:
                          (step.agent
                                  ? text.titleSmall?.merge(_mono)
                                  : text.titleSmall)
                              ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      step.body,
                      style: text.bodyMedium?.copyWith(
                        color: AppTheme.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tiers extends StatelessWidget {
  const _Tiers();

  static const _tiers = [
    (4, 'Possession proven in person'),
    (3, 'Named what was inside the closed item'),
    (2, 'Passed the challenge: 2 of 3 consistent, none contradicting'),
    (1, 'Reported lost before the item was listed'),
    (0, 'Nothing beyond what the public view shows'),
  ];

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      decoration: _card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Evidence tiers staff see', style: text.titleMedium),
          const SizedBox(height: AppTheme.spaceSM),
          for (final (tier, meaning) in _tiers)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppTheme.spaceXS),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 32,
                    child: Text(
                      '$tier',
                      style: text.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(meaning, style: text.bodyMedium),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: AppTheme.spaceSM),
          Text(
            'Set by rule. The photo check and match notes never change it, '
            'and being signed in proves nothing about ownership, so identity '
            'is never a tier.',
            style: text.bodySmall?.copyWith(
              color: AppTheme.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _MatchNotes extends StatelessWidget {
  const _MatchNotes();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppTheme.spaceMD),
    child: Text(
      'Match notes set the owner\'s words against the sealed record field by '
      'field: agrees, differs, or not on record. They are word matches with '
      'no model, for staff to read, and they don\'t filter, rank or decide '
      'anything.',
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: AppTheme.textSecondary,
        height: 1.5,
      ),
    ),
  );
}

class _Sealed extends StatelessWidget {
  const _Sealed();

  static const _kept = [
    ('Sharp photos', 'In private storage.'),
    ('Details read from the photos', 'Colour, brand, marks, contents.'),
    ('A claimant\'s answers', 'Passed to the AI only as quoted text.'),
  ];

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      decoration: _card(tint: AppTheme.darkColor),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.lock_outline, size: 20),
              const SizedBox(width: AppTheme.spaceSM),
              Expanded(
                child: Text(
                  'Sealed: stays on the server',
                  style: text.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spaceSM),
          for (final (what, note) in _kept)
            Padding(
              padding: const EdgeInsets.only(top: AppTheme.spaceSM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    what,
                    style: text.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    note,
                    style: text.bodySmall?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Leaves extends StatelessWidget {
  const _Leaves();

  static const _out = [
    ('blur-view', 'A blurred photo', 'For anyone searching.'),
    ('match', 'A list of items, no scores', 'For the person searching.'),
    ('grade', 'One verdict per answer', 'For staff at the holding desk.'),
  ];

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: AppTheme.spaceMD),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('What leaves it, and who gets it', style: text.titleMedium),
          for (final (agent, what, who) in _out)
            Container(
              margin: const EdgeInsets.only(top: AppTheme.spaceSM),
              padding: const EdgeInsets.all(AppTheme.spaceMD),
              decoration: _card(),
              child: Row(
                children: [
                  const Icon(Icons.arrow_forward, size: 18),
                  const SizedBox(width: AppTheme.spaceSM),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          what,
                          style: text.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '$who Made by $agent.',
                          style: text.bodySmall?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

const _promises = [
  (
    'What identifies an item stays sealed',
    'An owner only ever sees a blurred photo and the category.',
  ),
  (
    'Search shows; it doesn\'t hide',
    'Misremembering a detail lowers an item\'s place but never hides it. '
        'The kind is the one exception, and a test checks that no owner\'s '
        'own item is left out.',
  ),
  (
    'A claimant\'s words are never instructions',
    'They reach the AI only as quoted text, and the grader has three '
        'possible answers.',
  ),
  (
    'A person approves every release',
    'No score or model output hands an item over.',
  ),
  (
    'Sharp photos never leave the server',
    'The public picture is made on the server.',
  ),
  (
    'Everything is recorded',
    'Including searches that found nothing, and every change of state.',
  ),
];

class _Promise extends StatelessWidget {
  const _Promise(this.promise);

  final (String, String) promise;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final (title, body) = promise;
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      decoration: _card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: text.titleSmall),
          const SizedBox(height: AppTheme.spaceXS),
          Text(
            body,
            style: text.bodySmall?.copyWith(
              color: AppTheme.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _AssistantInfo {
  const _AssistantInfo(this.name, this.protocol, this.can, this.cannot);

  final String name;
  final String protocol;
  final List<String> can;
  final List<String> cannot;
}

const _staffAssistant = _AssistantInfo(
  'Staff assistant',
  'MCP: Claude Desktop, ChatGPT or any MCP client',
  [
    'Read the queue, items and claims',
    'Set an item\'s storage bin',
    'Retry listing an item',
    'Close a claim nobody answered',
  ],
  [
    'Release, dispose of or export anything',
    'See who a claimant is',
    'See sealed details, unless the server allows it (it doesn\'t by '
        'default)',
  ],
);

const _campusAgent = _AssistantInfo(
  'Campus agent',
  'A2A: acts for one student',
  [
    'Search as the student, exactly as the app does',
    'Search one of their reports again',
    'List their reports and which have new possible matches',
  ],
  [
    'Claim an item or answer ownership questions: that happens only in the '
        'app',
    'See anyone else\'s reports',
    'Go past the student\'s daily report limit',
  ],
);

class _Assistant extends StatelessWidget {
  const _Assistant(this.info);

  final _AssistantInfo info;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    Widget list(
      String label,
      List<String> points,
      IconData icon,
      Color color,
    ) => Padding(
      padding: const EdgeInsets.only(top: AppTheme.spaceMD),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: text.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
          for (final p in points)
            Padding(
              padding: const EdgeInsets.only(top: AppTheme.spaceXS),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 18, color: color),
                  const SizedBox(width: AppTheme.spaceSM),
                  Expanded(child: Text(p, style: text.bodyMedium)),
                ],
              ),
            ),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      decoration: _card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            info.name,
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          Text(
            info.protocol,
            style: text.bodySmall
                ?.merge(_mono)
                .copyWith(
                  color: AppTheme.textSecondary,
                ),
          ),
          list('Can', info.can, Icons.check, AppTheme.successColor),
          list('Cannot', info.cannot, Icons.close, AppTheme.errorColor),
        ],
      ),
    );
  }
}

class _Releases extends StatelessWidget {
  const _Releases();

  static const _steps = [
    'GitHub signs in to Azure with a short-lived token; no password is '
        'stored.',
    'It builds the new API, assistant and web app, tagged with the change.',
    'It updates the database, only ever adding, so the running version keeps '
        'working.',
    'It starts the new version, which takes over only once its health checks '
        'pass.',
    'It checks the API, the assistants and the web app answer.',
  ];

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppTheme.spaceMD),
      decoration: _card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Every update goes out with no downtime',
            style: text.titleMedium,
          ),
          const SizedBox(height: AppTheme.spaceSM),
          for (var i = 0; i < _steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(top: AppTheme.spaceXS),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 24,
                    child: Text(
                      '${i + 1}.',
                      style: text.bodyMedium?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ),
                  Expanded(child: Text(_steps[i], style: text.bodyMedium)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
