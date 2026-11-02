/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod/serverpod.dart' as _i1;
import 'package:serverpod/protocol.dart' as _i2;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _i3;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _i4;
import 'admin_item_view.dart' as _i5;
import 'admin_overview.dart' as _i6;
import 'agent_claim_view.dart' as _i7;
import 'agent_item_view.dart' as _i8;
import 'agent_kind.dart' as _i9;
import 'agent_not_allowed.dart' as _i10;
import 'agent_token.dart' as _i11;
import 'agent_token_created.dart' as _i12;
import 'audit_log.dart' as _i13;
import 'challenge.dart' as _i14;
import 'challenge_view.dart' as _i15;
import 'claim.dart' as _i16;
import 'claim_decision.dart' as _i17;
import 'claim_queue_entry.dart' as _i18;
import 'claim_rejected.dart' as _i19;
import 'claim_status.dart' as _i20;
import 'claim_view.dart' as _i21;
import 'evidence_packet.dart' as _i22;
import 'google_place_details.dart' as _i23;
import 'google_place_prediction.dart' as _i24;
import 'grade_result.dart' as _i25;
import 'graded_answer.dart' as _i26;
import 'intake_flag.dart' as _i27;
import 'intake_job.dart' as _i28;
import 'intake_rejected.dart' as _i29;
import 'item.dart' as _i30;
import 'item_public.dart' as _i31;
import 'item_sealed.dart' as _i32;
import 'item_status.dart' as _i33;
import 'item_summary.dart' as _i34;
import 'item_type.dart' as _i35;
import 'loss_field.dart' as _i36;
import 'loss_field_type.dart' as _i37;
import 'loss_report.dart' as _i38;
import 'loss_report_rejected.dart' as _i39;
import 'loss_report_result.dart' as _i40;
import 'loss_report_state.dart' as _i41;
import 'match_confirmation.dart' as _i42;
import 'result_set.dart' as _i43;
import 'retention_report.dart' as _i44;
import 'user_profile.dart' as _i45;
import 'package:lost_and_found_server/src/generated/claim_queue_entry.dart'
    as _i46;
import 'package:lost_and_found_server/src/generated/admin_item_view.dart'
    as _i47;
import 'package:lost_and_found_server/src/generated/agent_token.dart' as _i48;
import 'package:lost_and_found_server/src/generated/claim_view.dart' as _i49;
import 'package:lost_and_found_server/src/generated/google_place_prediction.dart'
    as _i50;
import 'package:lost_and_found_server/src/generated/intake_flag.dart' as _i51;
import 'package:lost_and_found_server/src/generated/item.dart' as _i52;
import 'package:lost_and_found_server/src/generated/loss_field.dart' as _i53;
import 'package:lost_and_found_server/src/generated/loss_report.dart' as _i54;
import 'package:lost_and_found_server/src/generated/agent_item_view.dart'
    as _i55;
export 'admin_item_view.dart';
export 'admin_overview.dart';
export 'agent_claim_view.dart';
export 'agent_item_view.dart';
export 'agent_kind.dart';
export 'agent_not_allowed.dart';
export 'agent_token.dart';
export 'agent_token_created.dart';
export 'audit_log.dart';
export 'challenge.dart';
export 'challenge_view.dart';
export 'claim.dart';
export 'claim_decision.dart';
export 'claim_queue_entry.dart';
export 'claim_rejected.dart';
export 'claim_status.dart';
export 'claim_view.dart';
export 'evidence_packet.dart';
export 'google_place_details.dart';
export 'google_place_prediction.dart';
export 'grade_result.dart';
export 'graded_answer.dart';
export 'intake_flag.dart';
export 'intake_job.dart';
export 'intake_rejected.dart';
export 'item.dart';
export 'item_public.dart';
export 'item_sealed.dart';
export 'item_status.dart';
export 'item_summary.dart';
export 'item_type.dart';
export 'loss_field.dart';
export 'loss_field_type.dart';
export 'loss_report.dart';
export 'loss_report_rejected.dart';
export 'loss_report_result.dart';
export 'loss_report_state.dart';
export 'match_confirmation.dart';
export 'result_set.dart';
export 'retention_report.dart';
export 'user_profile.dart';

class Protocol extends _i1.SerializationManagerServer {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

  static final List<_i2.TableDefinition> targetTableDefinitions = [
    _i2.TableDefinition(
      name: 'audit_log',
      dartName: 'AuditLog',
      schema: 'public',
      module: 'lost_and_found',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'audit_log_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'entity',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'entityId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'fromState',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'toState',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'actor',
          columnType: _i2.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _i2.ColumnDefinition(
          name: 'at',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _i2.ColumnDefinition(
          name: 'reason',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'audit_log_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'audit_log_entity_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'entity',
            ),
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'entityId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'challenge',
      dartName: 'Challenge',
      schema: 'public',
      module: 'lost_and_found',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'challenge_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'claimId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'featureKeys',
          columnType: _i2.ColumnType.json,
          isNullable: false,
          dartType: 'List<String>',
        ),
        _i2.ColumnDefinition(
          name: 'questions',
          columnType: _i2.ColumnType.json,
          isNullable: false,
          dartType: 'List<String>',
        ),
        _i2.ColumnDefinition(
          name: 'required',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'unverifiable',
          columnType: _i2.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _i2.ColumnDefinition(
          name: 'answers',
          columnType: _i2.ColumnType.json,
          isNullable: true,
          dartType: 'List<String>?',
        ),
        _i2.ColumnDefinition(
          name: 'results',
          columnType: _i2.ColumnType.json,
          isNullable: true,
          dartType: 'List<protocol:GradeResult>?',
        ),
        _i2.ColumnDefinition(
          name: 'gradeModel',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'gradePrompt',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'gradeSkills',
          columnType: _i2.ColumnType.json,
          isNullable: true,
          dartType: 'List<String>?',
        ),
        _i2.ColumnDefinition(
          name: 'answeredAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'challenge_fk_0',
          columns: ['claimId'],
          referenceTable: 'claims',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'challenge_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'challenge_claim_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'claimId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'claim_decision',
      dartName: 'ClaimDecision',
      schema: 'public',
      module: 'lost_and_found',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'claim_decision_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'claimId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'signerId',
          columnType: _i2.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _i2.ColumnDefinition(
          name: 'signedAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _i2.ColumnDefinition(
          name: 'released',
          columnType: _i2.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _i2.ColumnDefinition(
          name: 'tier',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'possessionProof',
          columnType: _i2.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _i2.ColumnDefinition(
          name: 'transcript',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'reason',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'claim_decision_fk_0',
          columns: ['claimId'],
          referenceTable: 'claims',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'claim_decision_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'claim_decision_claim_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'claimId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'claims',
      dartName: 'Claim',
      schema: 'public',
      module: 'lost_and_found',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'claims_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'itemId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'reportId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'claimantId',
          columnType: _i2.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _i2.ColumnDefinition(
          name: 'openedAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _i2.ColumnDefinition(
          name: 'status',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:ClaimStatus',
        ),
        _i2.ColumnDefinition(
          name: 'reportPredatesListing',
          columnType: _i2.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
        _i2.ColumnDefinition(
          name: 'retryAllowed',
          columnType: _i2.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'claims_fk_0',
          columns: ['itemId'],
          referenceTable: 'items',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.restrict,
          matchType: null,
        ),
        _i2.ForeignKeyDefinition(
          constraintName: 'claims_fk_1',
          columns: ['reportId'],
          referenceTable: 'loss_report',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.restrict,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'claims_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'claims_item_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'itemId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'claims_claimant_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'claimantId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'item_public',
      dartName: 'ItemPublic',
      schema: 'public',
      module: 'lost_and_found',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'item_public_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'itemId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'blurredImageKey',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'coarseAttrs',
          columnType: _i2.ColumnType.json,
          isNullable: false,
          dartType: 'Map<String,String>',
        ),
        _i2.ColumnDefinition(
          name: 'intakeDate',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'item_public_fk_0',
          columns: ['itemId'],
          referenceTable: 'items',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'item_public_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'item_public_item_id_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'itemId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'item_sealed',
      dartName: 'ItemSealed',
      schema: 'public',
      module: 'lost_and_found',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'item_sealed_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'itemId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'sharpImageKeys',
          columnType: _i2.ColumnType.json,
          isNullable: true,
          dartType: 'List<String>?',
        ),
        _i2.ColumnDefinition(
          name: 'contentsImageKey',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'contentsInside',
          columnType: _i2.ColumnType.json,
          isNullable: true,
          dartType: 'List<String>?',
        ),
        _i2.ColumnDefinition(
          name: 'contentsPrompt',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'attributes',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'visionModel',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'visionPrompt',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'visionSkill',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'piiFrames',
          columnType: _i2.ColumnType.json,
          isNullable: true,
          dartType: 'List<int>?',
        ),
        _i2.ColumnDefinition(
          name: 'unverifiable',
          columnType: _i2.ColumnType.boolean,
          isNullable: true,
          dartType: 'bool?',
        ),
        _i2.ColumnDefinition(
          name: 'embedding',
          columnType: _i2.ColumnType.json,
          isNullable: true,
          dartType: 'List<double>?',
        ),
        _i2.ColumnDefinition(
          name: 'imageEmbedding',
          columnType: _i2.ColumnType.json,
          isNullable: true,
          dartType: 'List<double>?',
        ),
        _i2.ColumnDefinition(
          name: 'embeddingModel',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'item_sealed_fk_0',
          columns: ['itemId'],
          referenceTable: 'items',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'item_sealed_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'item_sealed_item_id_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'itemId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'items',
      dartName: 'Item',
      schema: 'public',
      module: 'lost_and_found',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'items_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'type',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:ItemType',
        ),
        _i2.ColumnDefinition(
          name: 'title',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'description',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'category',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'location',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'bin',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'dateLostFound',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _i2.ColumnDefinition(
          name: 'status',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:ItemStatus',
        ),
        _i2.ColumnDefinition(
          name: 'reporterId',
          columnType: _i2.ColumnType.uuid,
          isNullable: true,
          dartType: 'UuidValue?',
        ),
        _i2.ColumnDefinition(
          name: 'flags',
          columnType: _i2.ColumnType.json,
          isNullable: true,
          dartType: 'List<protocol:IntakeFlag>?',
        ),
        _i2.ColumnDefinition(
          name: 'intakeMillis',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'firstPublicVisibility',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'purgedAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'createdAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'updatedAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'items_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'items_type_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'type',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'items_status_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'status',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'items_reporter_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'reporterId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'items_created_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'createdAt',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'loss_report',
      dartName: 'LossReport',
      schema: 'public',
      module: 'lost_and_found',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'loss_report_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'userId',
          columnType: _i2.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _i2.ColumnDefinition(
          name: 'text',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'fields',
          columnType: _i2.ColumnType.json,
          isNullable: false,
          dartType: 'List<protocol:LossField>',
        ),
        _i2.ColumnDefinition(
          name: 'lostAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'filedAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _i2.ColumnDefinition(
          name: 'state',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:LossReportState',
        ),
        _i2.ColumnDefinition(
          name: 'alertedAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'closedAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'purgedAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'photoKey',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'textVector',
          columnType: _i2.ColumnType.json,
          isNullable: true,
          dartType: 'List<double>?',
        ),
        _i2.ColumnDefinition(
          name: 'imageVector',
          columnType: _i2.ColumnType.json,
          isNullable: true,
          dartType: 'List<double>?',
        ),
        _i2.ColumnDefinition(
          name: 'embeddingModel',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'loss_report_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'loss_report_user_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'userId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'match_confirmations',
      dartName: 'MatchConfirmation',
      schema: 'public',
      module: 'lost_and_found',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'match_confirmations_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'lostItemId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'foundItemId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'loserUserId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'finderUserId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'matchRequestId',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
        ),
        _i2.ColumnDefinition(
          name: 'confirmedAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _i2.ColumnDefinition(
          name: 'notes',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'match_confirmations_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'match_confirmations_lost_item_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'lostItemId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'match_confirmations_found_item_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'foundItemId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'result_set',
      dartName: 'ResultSet',
      schema: 'public',
      module: 'lost_and_found',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'result_set_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'reportId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'shownAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _i2.ColumnDefinition(
          name: 'itemIds',
          columnType: _i2.ColumnType.json,
          isNullable: false,
          dartType: 'List<int>',
        ),
        _i2.ColumnDefinition(
          name: 'skippedItemIds',
          columnType: _i2.ColumnType.json,
          isNullable: true,
          dartType: 'List<int>?',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'result_set_fk_0',
          columns: ['reportId'],
          referenceTable: 'loss_report',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'result_set_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'result_set_report_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'reportId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    _i2.TableDefinition(
      name: 'user_profile',
      dartName: 'UserProfile',
      schema: 'public',
      module: 'lost_and_found',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'user_profile_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'authUserId',
          columnType: _i2.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _i2.ColumnDefinition(
          name: 'name',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'fullAddress',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'city',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'state',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'country',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'user_profile_pkey',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'id',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: true,
        ),
        _i2.IndexDefinition(
          indexName: 'user_profile_auth_user_id_unique',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'authUserId',
            ),
          ],
          type: 'btree',
          isUnique: true,
          isPrimary: false,
        ),
      ],
      managed: true,
    ),
    ..._i3.Protocol.targetTableDefinitions,
    ..._i4.Protocol.targetTableDefinitions,
    ..._i2.Protocol.targetTableDefinitions,
  ];

  static String? getClassNameFromObjectJson(dynamic data) {
    if (data is! Map) return null;
    final className = data['__className__'] as String?;
    return className;
  }

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;

    final dataClassName = getClassNameFromObjectJson(data);
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on FormatException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _i5.AdminItemView) {
      return _i5.AdminItemView.fromJson(data) as T;
    }
    if (t == _i6.AdminOverview) {
      return _i6.AdminOverview.fromJson(data) as T;
    }
    if (t == _i7.AgentClaimView) {
      return _i7.AgentClaimView.fromJson(data) as T;
    }
    if (t == _i8.AgentItemView) {
      return _i8.AgentItemView.fromJson(data) as T;
    }
    if (t == _i9.AgentKind) {
      return _i9.AgentKind.fromJson(data) as T;
    }
    if (t == _i10.AgentNotAllowed) {
      return _i10.AgentNotAllowed.fromJson(data) as T;
    }
    if (t == _i11.AgentToken) {
      return _i11.AgentToken.fromJson(data) as T;
    }
    if (t == _i12.AgentTokenCreated) {
      return _i12.AgentTokenCreated.fromJson(data) as T;
    }
    if (t == _i13.AuditLog) {
      return _i13.AuditLog.fromJson(data) as T;
    }
    if (t == _i14.Challenge) {
      return _i14.Challenge.fromJson(data) as T;
    }
    if (t == _i15.ChallengeView) {
      return _i15.ChallengeView.fromJson(data) as T;
    }
    if (t == _i16.Claim) {
      return _i16.Claim.fromJson(data) as T;
    }
    if (t == _i17.ClaimDecision) {
      return _i17.ClaimDecision.fromJson(data) as T;
    }
    if (t == _i18.ClaimQueueEntry) {
      return _i18.ClaimQueueEntry.fromJson(data) as T;
    }
    if (t == _i19.ClaimRejected) {
      return _i19.ClaimRejected.fromJson(data) as T;
    }
    if (t == _i20.ClaimStatus) {
      return _i20.ClaimStatus.fromJson(data) as T;
    }
    if (t == _i21.ClaimView) {
      return _i21.ClaimView.fromJson(data) as T;
    }
    if (t == _i22.EvidencePacket) {
      return _i22.EvidencePacket.fromJson(data) as T;
    }
    if (t == _i23.GooglePlaceDetails) {
      return _i23.GooglePlaceDetails.fromJson(data) as T;
    }
    if (t == _i24.GooglePlacePrediction) {
      return _i24.GooglePlacePrediction.fromJson(data) as T;
    }
    if (t == _i25.GradeResult) {
      return _i25.GradeResult.fromJson(data) as T;
    }
    if (t == _i26.GradedAnswer) {
      return _i26.GradedAnswer.fromJson(data) as T;
    }
    if (t == _i27.IntakeFlag) {
      return _i27.IntakeFlag.fromJson(data) as T;
    }
    if (t == _i28.IntakeJob) {
      return _i28.IntakeJob.fromJson(data) as T;
    }
    if (t == _i29.IntakeRejected) {
      return _i29.IntakeRejected.fromJson(data) as T;
    }
    if (t == _i30.Item) {
      return _i30.Item.fromJson(data) as T;
    }
    if (t == _i31.ItemPublic) {
      return _i31.ItemPublic.fromJson(data) as T;
    }
    if (t == _i32.ItemSealed) {
      return _i32.ItemSealed.fromJson(data) as T;
    }
    if (t == _i33.ItemStatus) {
      return _i33.ItemStatus.fromJson(data) as T;
    }
    if (t == _i34.ItemSummary) {
      return _i34.ItemSummary.fromJson(data) as T;
    }
    if (t == _i35.ItemType) {
      return _i35.ItemType.fromJson(data) as T;
    }
    if (t == _i36.LossField) {
      return _i36.LossField.fromJson(data) as T;
    }
    if (t == _i37.LossFieldType) {
      return _i37.LossFieldType.fromJson(data) as T;
    }
    if (t == _i38.LossReport) {
      return _i38.LossReport.fromJson(data) as T;
    }
    if (t == _i39.LossReportRejected) {
      return _i39.LossReportRejected.fromJson(data) as T;
    }
    if (t == _i40.LossReportResult) {
      return _i40.LossReportResult.fromJson(data) as T;
    }
    if (t == _i41.LossReportState) {
      return _i41.LossReportState.fromJson(data) as T;
    }
    if (t == _i42.MatchConfirmation) {
      return _i42.MatchConfirmation.fromJson(data) as T;
    }
    if (t == _i43.ResultSet) {
      return _i43.ResultSet.fromJson(data) as T;
    }
    if (t == _i44.RetentionReport) {
      return _i44.RetentionReport.fromJson(data) as T;
    }
    if (t == _i45.UserProfile) {
      return _i45.UserProfile.fromJson(data) as T;
    }
    if (t == _i1.getType<_i5.AdminItemView?>()) {
      return (data != null ? _i5.AdminItemView.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i6.AdminOverview?>()) {
      return (data != null ? _i6.AdminOverview.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i7.AgentClaimView?>()) {
      return (data != null ? _i7.AgentClaimView.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i8.AgentItemView?>()) {
      return (data != null ? _i8.AgentItemView.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i9.AgentKind?>()) {
      return (data != null ? _i9.AgentKind.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i10.AgentNotAllowed?>()) {
      return (data != null ? _i10.AgentNotAllowed.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i11.AgentToken?>()) {
      return (data != null ? _i11.AgentToken.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i12.AgentTokenCreated?>()) {
      return (data != null ? _i12.AgentTokenCreated.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i13.AuditLog?>()) {
      return (data != null ? _i13.AuditLog.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i14.Challenge?>()) {
      return (data != null ? _i14.Challenge.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i15.ChallengeView?>()) {
      return (data != null ? _i15.ChallengeView.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i16.Claim?>()) {
      return (data != null ? _i16.Claim.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i17.ClaimDecision?>()) {
      return (data != null ? _i17.ClaimDecision.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i18.ClaimQueueEntry?>()) {
      return (data != null ? _i18.ClaimQueueEntry.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i19.ClaimRejected?>()) {
      return (data != null ? _i19.ClaimRejected.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i20.ClaimStatus?>()) {
      return (data != null ? _i20.ClaimStatus.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i21.ClaimView?>()) {
      return (data != null ? _i21.ClaimView.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i22.EvidencePacket?>()) {
      return (data != null ? _i22.EvidencePacket.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i23.GooglePlaceDetails?>()) {
      return (data != null ? _i23.GooglePlaceDetails.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i24.GooglePlacePrediction?>()) {
      return (data != null ? _i24.GooglePlacePrediction.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i25.GradeResult?>()) {
      return (data != null ? _i25.GradeResult.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i26.GradedAnswer?>()) {
      return (data != null ? _i26.GradedAnswer.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i27.IntakeFlag?>()) {
      return (data != null ? _i27.IntakeFlag.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i28.IntakeJob?>()) {
      return (data != null ? _i28.IntakeJob.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i29.IntakeRejected?>()) {
      return (data != null ? _i29.IntakeRejected.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i30.Item?>()) {
      return (data != null ? _i30.Item.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i31.ItemPublic?>()) {
      return (data != null ? _i31.ItemPublic.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i32.ItemSealed?>()) {
      return (data != null ? _i32.ItemSealed.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i33.ItemStatus?>()) {
      return (data != null ? _i33.ItemStatus.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i34.ItemSummary?>()) {
      return (data != null ? _i34.ItemSummary.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i35.ItemType?>()) {
      return (data != null ? _i35.ItemType.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i36.LossField?>()) {
      return (data != null ? _i36.LossField.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i37.LossFieldType?>()) {
      return (data != null ? _i37.LossFieldType.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i38.LossReport?>()) {
      return (data != null ? _i38.LossReport.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i39.LossReportRejected?>()) {
      return (data != null ? _i39.LossReportRejected.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i40.LossReportResult?>()) {
      return (data != null ? _i40.LossReportResult.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i41.LossReportState?>()) {
      return (data != null ? _i41.LossReportState.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i42.MatchConfirmation?>()) {
      return (data != null ? _i42.MatchConfirmation.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i43.ResultSet?>()) {
      return (data != null ? _i43.ResultSet.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i44.RetentionReport?>()) {
      return (data != null ? _i44.RetentionReport.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i45.UserProfile?>()) {
      return (data != null ? _i45.UserProfile.fromJson(data) : null) as T;
    }
    if (t == List<_i27.IntakeFlag>) {
      return (data as List).map((e) => deserialize<_i27.IntakeFlag>(e)).toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toList() as T;
    }
    if (t == List<_i26.GradedAnswer>) {
      return (data as List)
              .map((e) => deserialize<_i26.GradedAnswer>(e))
              .toList()
          as T;
    }
    if (t == _i1.getType<List<_i26.GradedAnswer>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i26.GradedAnswer>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == _i1.getType<List<String>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<String>(e)).toList()
              : null)
          as T;
    }
    if (t == List<_i25.GradeResult>) {
      return (data as List)
              .map((e) => deserialize<_i25.GradeResult>(e))
              .toList()
          as T;
    }
    if (t == _i1.getType<List<_i25.GradeResult>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i25.GradeResult>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == _i1.getType<List<_i27.IntakeFlag>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i27.IntakeFlag>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == Map<String, String>) {
      return (data as Map).map(
            (k, v) => MapEntry(deserialize<String>(k), deserialize<String>(v)),
          )
          as T;
    }
    if (t == _i1.getType<List<int>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<int>(e)).toList()
              : null)
          as T;
    }
    if (t == List<double>) {
      return (data as List).map((e) => deserialize<double>(e)).toList() as T;
    }
    if (t == _i1.getType<List<double>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<double>(e)).toList()
              : null)
          as T;
    }
    if (t == List<_i36.LossField>) {
      return (data as List).map((e) => deserialize<_i36.LossField>(e)).toList()
          as T;
    }
    if (t == List<_i34.ItemSummary>) {
      return (data as List)
              .map((e) => deserialize<_i34.ItemSummary>(e))
              .toList()
          as T;
    }
    if (t == List<_i46.ClaimQueueEntry>) {
      return (data as List)
              .map((e) => deserialize<_i46.ClaimQueueEntry>(e))
              .toList()
          as T;
    }
    if (t == List<_i47.AdminItemView>) {
      return (data as List)
              .map((e) => deserialize<_i47.AdminItemView>(e))
              .toList()
          as T;
    }
    if (t == List<_i48.AgentToken>) {
      return (data as List).map((e) => deserialize<_i48.AgentToken>(e)).toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_i49.ClaimView>) {
      return (data as List).map((e) => deserialize<_i49.ClaimView>(e)).toList()
          as T;
    }
    if (t == List<_i50.GooglePlacePrediction>) {
      return (data as List)
              .map((e) => deserialize<_i50.GooglePlacePrediction>(e))
              .toList()
          as T;
    }
    if (t == List<_i51.IntakeFlag>) {
      return (data as List).map((e) => deserialize<_i51.IntakeFlag>(e)).toList()
          as T;
    }
    if (t == List<_i52.Item>) {
      return (data as List).map((e) => deserialize<_i52.Item>(e)).toList() as T;
    }
    if (t == List<_i53.LossField>) {
      return (data as List).map((e) => deserialize<_i53.LossField>(e)).toList()
          as T;
    }
    if (t == List<_i54.LossReport>) {
      return (data as List).map((e) => deserialize<_i54.LossReport>(e)).toList()
          as T;
    }
    if (t == List<_i55.AgentItemView>) {
      return (data as List)
              .map((e) => deserialize<_i55.AgentItemView>(e))
              .toList()
          as T;
    }
    try {
      return _i3.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    try {
      return _i4.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    try {
      return _i2.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _i5.AdminItemView => 'AdminItemView',
      _i6.AdminOverview => 'AdminOverview',
      _i7.AgentClaimView => 'AgentClaimView',
      _i8.AgentItemView => 'AgentItemView',
      _i9.AgentKind => 'AgentKind',
      _i10.AgentNotAllowed => 'AgentNotAllowed',
      _i11.AgentToken => 'AgentToken',
      _i12.AgentTokenCreated => 'AgentTokenCreated',
      _i13.AuditLog => 'AuditLog',
      _i14.Challenge => 'Challenge',
      _i15.ChallengeView => 'ChallengeView',
      _i16.Claim => 'Claim',
      _i17.ClaimDecision => 'ClaimDecision',
      _i18.ClaimQueueEntry => 'ClaimQueueEntry',
      _i19.ClaimRejected => 'ClaimRejected',
      _i20.ClaimStatus => 'ClaimStatus',
      _i21.ClaimView => 'ClaimView',
      _i22.EvidencePacket => 'EvidencePacket',
      _i23.GooglePlaceDetails => 'GooglePlaceDetails',
      _i24.GooglePlacePrediction => 'GooglePlacePrediction',
      _i25.GradeResult => 'GradeResult',
      _i26.GradedAnswer => 'GradedAnswer',
      _i27.IntakeFlag => 'IntakeFlag',
      _i28.IntakeJob => 'IntakeJob',
      _i29.IntakeRejected => 'IntakeRejected',
      _i30.Item => 'Item',
      _i31.ItemPublic => 'ItemPublic',
      _i32.ItemSealed => 'ItemSealed',
      _i33.ItemStatus => 'ItemStatus',
      _i34.ItemSummary => 'ItemSummary',
      _i35.ItemType => 'ItemType',
      _i36.LossField => 'LossField',
      _i37.LossFieldType => 'LossFieldType',
      _i38.LossReport => 'LossReport',
      _i39.LossReportRejected => 'LossReportRejected',
      _i40.LossReportResult => 'LossReportResult',
      _i41.LossReportState => 'LossReportState',
      _i42.MatchConfirmation => 'MatchConfirmation',
      _i43.ResultSet => 'ResultSet',
      _i44.RetentionReport => 'RetentionReport',
      _i45.UserProfile => 'UserProfile',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst(
        'lost_and_found.',
        '',
      );
    }

    switch (data) {
      case _i5.AdminItemView():
        return 'AdminItemView';
      case _i6.AdminOverview():
        return 'AdminOverview';
      case _i7.AgentClaimView():
        return 'AgentClaimView';
      case _i8.AgentItemView():
        return 'AgentItemView';
      case _i9.AgentKind():
        return 'AgentKind';
      case _i10.AgentNotAllowed():
        return 'AgentNotAllowed';
      case _i11.AgentToken():
        return 'AgentToken';
      case _i12.AgentTokenCreated():
        return 'AgentTokenCreated';
      case _i13.AuditLog():
        return 'AuditLog';
      case _i14.Challenge():
        return 'Challenge';
      case _i15.ChallengeView():
        return 'ChallengeView';
      case _i16.Claim():
        return 'Claim';
      case _i17.ClaimDecision():
        return 'ClaimDecision';
      case _i18.ClaimQueueEntry():
        return 'ClaimQueueEntry';
      case _i19.ClaimRejected():
        return 'ClaimRejected';
      case _i20.ClaimStatus():
        return 'ClaimStatus';
      case _i21.ClaimView():
        return 'ClaimView';
      case _i22.EvidencePacket():
        return 'EvidencePacket';
      case _i23.GooglePlaceDetails():
        return 'GooglePlaceDetails';
      case _i24.GooglePlacePrediction():
        return 'GooglePlacePrediction';
      case _i25.GradeResult():
        return 'GradeResult';
      case _i26.GradedAnswer():
        return 'GradedAnswer';
      case _i27.IntakeFlag():
        return 'IntakeFlag';
      case _i28.IntakeJob():
        return 'IntakeJob';
      case _i29.IntakeRejected():
        return 'IntakeRejected';
      case _i30.Item():
        return 'Item';
      case _i31.ItemPublic():
        return 'ItemPublic';
      case _i32.ItemSealed():
        return 'ItemSealed';
      case _i33.ItemStatus():
        return 'ItemStatus';
      case _i34.ItemSummary():
        return 'ItemSummary';
      case _i35.ItemType():
        return 'ItemType';
      case _i36.LossField():
        return 'LossField';
      case _i37.LossFieldType():
        return 'LossFieldType';
      case _i38.LossReport():
        return 'LossReport';
      case _i39.LossReportRejected():
        return 'LossReportRejected';
      case _i40.LossReportResult():
        return 'LossReportResult';
      case _i41.LossReportState():
        return 'LossReportState';
      case _i42.MatchConfirmation():
        return 'MatchConfirmation';
      case _i43.ResultSet():
        return 'ResultSet';
      case _i44.RetentionReport():
        return 'RetentionReport';
      case _i45.UserProfile():
        return 'UserProfile';
    }
    className = _i2.Protocol().getClassNameForObject(data);
    if (className != null) {
      return 'serverpod.$className';
    }
    className = _i3.Protocol().getClassNameForObject(data);
    if (className != null) {
      return 'serverpod_auth_idp.$className';
    }
    className = _i4.Protocol().getClassNameForObject(data);
    if (className != null) {
      return 'serverpod_auth_core.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'AdminItemView') {
      return deserialize<_i5.AdminItemView>(data['data']);
    }
    if (dataClassName == 'AdminOverview') {
      return deserialize<_i6.AdminOverview>(data['data']);
    }
    if (dataClassName == 'AgentClaimView') {
      return deserialize<_i7.AgentClaimView>(data['data']);
    }
    if (dataClassName == 'AgentItemView') {
      return deserialize<_i8.AgentItemView>(data['data']);
    }
    if (dataClassName == 'AgentKind') {
      return deserialize<_i9.AgentKind>(data['data']);
    }
    if (dataClassName == 'AgentNotAllowed') {
      return deserialize<_i10.AgentNotAllowed>(data['data']);
    }
    if (dataClassName == 'AgentToken') {
      return deserialize<_i11.AgentToken>(data['data']);
    }
    if (dataClassName == 'AgentTokenCreated') {
      return deserialize<_i12.AgentTokenCreated>(data['data']);
    }
    if (dataClassName == 'AuditLog') {
      return deserialize<_i13.AuditLog>(data['data']);
    }
    if (dataClassName == 'Challenge') {
      return deserialize<_i14.Challenge>(data['data']);
    }
    if (dataClassName == 'ChallengeView') {
      return deserialize<_i15.ChallengeView>(data['data']);
    }
    if (dataClassName == 'Claim') {
      return deserialize<_i16.Claim>(data['data']);
    }
    if (dataClassName == 'ClaimDecision') {
      return deserialize<_i17.ClaimDecision>(data['data']);
    }
    if (dataClassName == 'ClaimQueueEntry') {
      return deserialize<_i18.ClaimQueueEntry>(data['data']);
    }
    if (dataClassName == 'ClaimRejected') {
      return deserialize<_i19.ClaimRejected>(data['data']);
    }
    if (dataClassName == 'ClaimStatus') {
      return deserialize<_i20.ClaimStatus>(data['data']);
    }
    if (dataClassName == 'ClaimView') {
      return deserialize<_i21.ClaimView>(data['data']);
    }
    if (dataClassName == 'EvidencePacket') {
      return deserialize<_i22.EvidencePacket>(data['data']);
    }
    if (dataClassName == 'GooglePlaceDetails') {
      return deserialize<_i23.GooglePlaceDetails>(data['data']);
    }
    if (dataClassName == 'GooglePlacePrediction') {
      return deserialize<_i24.GooglePlacePrediction>(data['data']);
    }
    if (dataClassName == 'GradeResult') {
      return deserialize<_i25.GradeResult>(data['data']);
    }
    if (dataClassName == 'GradedAnswer') {
      return deserialize<_i26.GradedAnswer>(data['data']);
    }
    if (dataClassName == 'IntakeFlag') {
      return deserialize<_i27.IntakeFlag>(data['data']);
    }
    if (dataClassName == 'IntakeJob') {
      return deserialize<_i28.IntakeJob>(data['data']);
    }
    if (dataClassName == 'IntakeRejected') {
      return deserialize<_i29.IntakeRejected>(data['data']);
    }
    if (dataClassName == 'Item') {
      return deserialize<_i30.Item>(data['data']);
    }
    if (dataClassName == 'ItemPublic') {
      return deserialize<_i31.ItemPublic>(data['data']);
    }
    if (dataClassName == 'ItemSealed') {
      return deserialize<_i32.ItemSealed>(data['data']);
    }
    if (dataClassName == 'ItemStatus') {
      return deserialize<_i33.ItemStatus>(data['data']);
    }
    if (dataClassName == 'ItemSummary') {
      return deserialize<_i34.ItemSummary>(data['data']);
    }
    if (dataClassName == 'ItemType') {
      return deserialize<_i35.ItemType>(data['data']);
    }
    if (dataClassName == 'LossField') {
      return deserialize<_i36.LossField>(data['data']);
    }
    if (dataClassName == 'LossFieldType') {
      return deserialize<_i37.LossFieldType>(data['data']);
    }
    if (dataClassName == 'LossReport') {
      return deserialize<_i38.LossReport>(data['data']);
    }
    if (dataClassName == 'LossReportRejected') {
      return deserialize<_i39.LossReportRejected>(data['data']);
    }
    if (dataClassName == 'LossReportResult') {
      return deserialize<_i40.LossReportResult>(data['data']);
    }
    if (dataClassName == 'LossReportState') {
      return deserialize<_i41.LossReportState>(data['data']);
    }
    if (dataClassName == 'MatchConfirmation') {
      return deserialize<_i42.MatchConfirmation>(data['data']);
    }
    if (dataClassName == 'ResultSet') {
      return deserialize<_i43.ResultSet>(data['data']);
    }
    if (dataClassName == 'RetentionReport') {
      return deserialize<_i44.RetentionReport>(data['data']);
    }
    if (dataClassName == 'UserProfile') {
      return deserialize<_i45.UserProfile>(data['data']);
    }
    if (dataClassName.startsWith('serverpod.')) {
      data['className'] = dataClassName.substring(10);
      return _i2.Protocol().deserializeByClassName(data);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      data['className'] = dataClassName.substring(19);
      return _i3.Protocol().deserializeByClassName(data);
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      data['className'] = dataClassName.substring(20);
      return _i4.Protocol().deserializeByClassName(data);
    }
    return super.deserializeByClassName(data);
  }

  @override
  _i1.Table? getTableForType(Type t) {
    {
      var table = _i3.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _i4.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    {
      var table = _i2.Protocol().getTableForType(t);
      if (table != null) {
        return table;
      }
    }
    switch (t) {
      case _i13.AuditLog:
        return _i13.AuditLog.t;
      case _i14.Challenge:
        return _i14.Challenge.t;
      case _i16.Claim:
        return _i16.Claim.t;
      case _i17.ClaimDecision:
        return _i17.ClaimDecision.t;
      case _i30.Item:
        return _i30.Item.t;
      case _i31.ItemPublic:
        return _i31.ItemPublic.t;
      case _i32.ItemSealed:
        return _i32.ItemSealed.t;
      case _i38.LossReport:
        return _i38.LossReport.t;
      case _i42.MatchConfirmation:
        return _i42.MatchConfirmation.t;
      case _i43.ResultSet:
        return _i43.ResultSet.t;
      case _i45.UserProfile:
        return _i45.UserProfile.t;
    }
    return null;
  }

  @override
  List<_i2.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  String getModuleName() => 'lost_and_found';
}
