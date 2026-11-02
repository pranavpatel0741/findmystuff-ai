import '../skills/skill_registry.dart';

/// intake-vision prompt. Bump [intakeVisionPromptVersion] on any change: it
/// is stored with every result so outputs can be traced to the prompt that
/// made them.
const intakeVisionPromptVersion = 'intake-vision/3';

const _rules = '''
You read photographs of one found item for a university lost-and-found
office. Your output is used later to check that a claimant really owns the
item, so a wrong detail is worse than a missing one.

Rules:
- Answer with JSON that matches the schema. No prose.
- Give your own confidence, 0 to 1, wherever the schema asks. Low confidence
  is a correct answer. Never guess to fill a field.
- brand: only if a logo or wordmark is actually visible, and say where.
  Otherwise leave brand out.
- distinguishing: what sets THIS item apart from others of its kind:
  stickers, damage, repairs, engravings, attachments, wear. Each entry says
  what it is AND where on the item it is. A plain item has none: return []
  rather than invent one.
- text_visible: text you can read exactly, and where it is.
- contents_visible: only things you can actually see inside.
- If a person's name, address, phone number or ID number is legible in a
  frame, set pii_detected to true and list that frame's number in
  pii_frames. Never copy the PII itself into any field.
- uncertain: things you could not decide.
''';

/// The one example every call carries: the hard case that applies to any
/// kind of item, a brand too worn to read and a frame with a name on it.
/// Category examples live in each skill, so a call carries only its own.
const _baseExample = '''
Example (photos described in words):
Photos: grey water bottle with a worn logo too faded to read; frame 2 shows a
label with a handwritten name.
{"category":["water bottle"],"colours":[{"name":"grey","confidence":0.85}],
"material":"steel","condition":{"wear":"heavy","notes":"paint worn at base"},
"distinguishing":[{"feature":"wear","detail":"paint worn through in a ring around the base","confidence":0.8},
{"feature":"label","detail":"handwritten label on the side","confidence":0.9}],
"text_visible":[],"contents_visible":[],
"uncertain":["brand: logo too worn to read"],"pii_detected":true,"pii_frames":[2]}
''';

/// The system prompt: the rules, the skill for the finder's category, and
/// the shared example.
String intakeVisionSystemPrompt(Skill skill) => [
  _rules,
  'For this kind of item:\n${skill.body}\n',
  _baseExample,
].join('\n');

/// Response schema (Gemini's OpenAPI subset).
const intakeVisionSchema = <String, dynamic>{
  'type': 'OBJECT',
  'properties': {
    'category': {
      'type': 'ARRAY',
      'items': {'type': 'STRING'},
    },
    'colours': {
      'type': 'ARRAY',
      'items': {
        'type': 'OBJECT',
        'properties': {
          'name': {'type': 'STRING'},
          'confidence': {'type': 'NUMBER'},
        },
        'required': ['name', 'confidence'],
      },
    },
    'brand': {
      'type': 'OBJECT',
      'properties': {
        'value': {'type': 'STRING'},
        'confidence': {'type': 'NUMBER'},
        'visible_where': {'type': 'STRING'},
      },
      'required': ['value', 'confidence', 'visible_where'],
    },
    'material': {'type': 'STRING'},
    'condition': {
      'type': 'OBJECT',
      'properties': {
        'wear': {
          'type': 'STRING',
          'enum': ['new', 'light', 'moderate', 'heavy'],
        },
        'notes': {'type': 'STRING'},
      },
      'required': ['wear'],
    },
    'distinguishing': {
      'type': 'ARRAY',
      'items': {
        'type': 'OBJECT',
        'properties': {
          'feature': {'type': 'STRING'},
          'detail': {'type': 'STRING'},
          'confidence': {'type': 'NUMBER'},
        },
        'required': ['feature', 'detail', 'confidence'],
      },
    },
    'text_visible': {
      'type': 'ARRAY',
      'items': {
        'type': 'OBJECT',
        'properties': {
          'text': {'type': 'STRING'},
          'where': {'type': 'STRING'},
        },
        'required': ['text', 'where'],
      },
    },
    'contents_visible': {
      'type': 'ARRAY',
      'items': {'type': 'STRING'},
    },
    'uncertain': {
      'type': 'ARRAY',
      'items': {'type': 'STRING'},
    },
    'pii_detected': {'type': 'BOOLEAN'},
    'pii_frames': {
      'type': 'ARRAY',
      'items': {'type': 'INTEGER'},
    },
  },
  'required': [
    'category',
    'colours',
    'condition',
    'distinguishing',
    'text_visible',
    'contents_visible',
    'uncertain',
    'pii_detected',
    'pii_frames',
  ],
};

/// Reads the finder's photo of what is inside a bag, wallet or case. Bump
/// on any change, like [intakeVisionPromptVersion].
const intakeContentsPromptVersion = 'intake-contents/1';

const intakeContentsPrompt = '''
You see a photo of the inside of a found bag, wallet or case. List each
separate thing you can see, specifically enough that the owner would
recognise it: kind and colour, and any distinctive detail.

Rules:
- Answer with JSON that matches the schema. No prose.
- Never copy a person's name, card or account numbers, or ID numbers.
  Describe them instead: "a blue bank card", "a student ID card".
- Only list what you can actually see. An empty photo gives [].

Example: {"contents":["black phone charger","a student ID card",
"two receipts","green lip balm"]}
''';

const intakeContentsSchema = <String, dynamic>{
  'type': 'OBJECT',
  'properties': {
    'contents': {
      'type': 'ARRAY',
      'items': {'type': 'STRING'},
    },
  },
  'required': ['contents'],
};
