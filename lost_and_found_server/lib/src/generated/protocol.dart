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
import 'agent_report_view.dart' as _i11;
import 'agent_token.dart' as _i12;
import 'agent_token_created.dart' as _i13;
import 'audit_log.dart' as _i14;
import 'challenge.dart' as _i15;
import 'challenge_view.dart' as _i16;
import 'claim.dart' as _i17;
import 'claim_decision.dart' as _i18;
import 'claim_queue_entry.dart' as _i19;
import 'claim_rejected.dart' as _i20;
import 'claim_status.dart' as _i21;
import 'claim_view.dart' as _i22;
import 'desk.dart' as _i23;
import 'desk_staff.dart' as _i24;
import 'desk_view.dart' as _i25;
import 'detail_check.dart' as _i26;
import 'detail_verdict.dart' as _i27;
import 'evidence_packet.dart' as _i28;
import 'google_place_details.dart' as _i29;
import 'google_place_prediction.dart' as _i30;
import 'grade_result.dart' as _i31;
import 'graded_answer.dart' as _i32;
import 'intake_flag.dart' as _i33;
import 'intake_job.dart' as _i34;
import 'intake_rejected.dart' as _i35;
import 'item.dart' as _i36;
import 'item_analysis.dart' as _i37;
import 'item_public.dart' as _i38;
import 'item_sealed.dart' as _i39;
import 'item_status.dart' as _i40;
import 'item_summary.dart' as _i41;
import 'item_type.dart' as _i42;
import 'loss_field.dart' as _i43;
import 'loss_field_type.dart' as _i44;
import 'loss_report.dart' as _i45;
import 'loss_report_rejected.dart' as _i46;
import 'loss_report_result.dart' as _i47;
import 'loss_report_state.dart' as _i48;
import 'match_confirmation.dart' as _i49;
import 'match_note.dart' as _i50;
import 'match_outcome.dart' as _i51;
import 'photo_check.dart' as _i52;
import 'photo_check_job.dart' as _i53;
import 'photo_check_row.dart' as _i54;
import 'photo_check_status.dart' as _i55;
import 'photo_check_view.dart' as _i56;
import 'photo_match.dart' as _i57;
import 'private_detail.dart' as _i58;
import 'report_match.dart' as _i59;
import 'report_matches.dart' as _i60;
import 'report_view.dart' as _i61;
import 'result_set.dart' as _i62;
import 'retention_report.dart' as _i63;
import 'seen_detail.dart' as _i64;
import 'staff_desks.dart' as _i65;
import 'staff_detail.dart' as _i66;
import 'user_profile.dart' as _i67;
import 'package:lost_and_found_server/src/generated/claim_queue_entry.dart'
    as _i68;
import 'package:lost_and_found_server/src/generated/report_view.dart' as _i69;
import 'package:lost_and_found_server/src/generated/admin_item_view.dart'
    as _i70;
import 'package:lost_and_found_server/src/generated/agent_token.dart' as _i71;
import 'package:lost_and_found_server/src/generated/claim_view.dart' as _i72;
import 'package:lost_and_found_server/src/generated/google_place_prediction.dart'
    as _i73;
import 'package:lost_and_found_server/src/generated/intake_flag.dart' as _i74;
import 'package:lost_and_found_server/src/generated/loss_field.dart' as _i75;
import 'package:lost_and_found_server/src/generated/agent_report_view.dart'
    as _i76;
import 'package:lost_and_found_server/src/generated/loss_report.dart' as _i77;
import 'package:lost_and_found_server/src/generated/agent_item_view.dart'
    as _i78;
export 'admin_item_view.dart';
export 'admin_overview.dart';
export 'agent_claim_view.dart';
export 'agent_item_view.dart';
export 'agent_kind.dart';
export 'agent_not_allowed.dart';
export 'agent_report_view.dart';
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
export 'desk.dart';
export 'desk_staff.dart';
export 'desk_view.dart';
export 'detail_check.dart';
export 'detail_verdict.dart';
export 'evidence_packet.dart';
export 'google_place_details.dart';
export 'google_place_prediction.dart';
export 'grade_result.dart';
export 'graded_answer.dart';
export 'intake_flag.dart';
export 'intake_job.dart';
export 'intake_rejected.dart';
export 'item.dart';
export 'item_analysis.dart';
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
export 'match_note.dart';
export 'match_outcome.dart';
export 'photo_check.dart';
export 'photo_check_job.dart';
export 'photo_check_row.dart';
export 'photo_check_status.dart';
export 'photo_check_view.dart';
export 'photo_match.dart';
export 'private_detail.dart';
export 'report_match.dart';
export 'report_matches.dart';
export 'report_view.dart';
export 'result_set.dart';
export 'retention_report.dart';
export 'seen_detail.dart';
export 'staff_desks.dart';
export 'staff_detail.dart';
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
          name: 'sealedDetails',
          columnType: _i2.ColumnType.json,
          isNullable: true,
          dartType: 'List<String>?',
        ),
        _i2.ColumnDefinition(
          name: 'detailSources',
          columnType: _i2.ColumnType.json,
          isNullable: true,
          dartType: 'List<String>?',
        ),
        _i2.ColumnDefinition(
          name: 'selection',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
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
      name: 'desk',
      dartName: 'Desk',
      schema: 'public',
      module: 'lost_and_found',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'desk_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'name',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'active',
          columnType: _i2.ColumnType.boolean,
          isNullable: false,
          dartType: 'bool',
        ),
      ],
      foreignKeys: [],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'desk_pkey',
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
          indexName: 'desk_name_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'name',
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
      name: 'desk_staff',
      dartName: 'DeskStaff',
      schema: 'public',
      module: 'lost_and_found',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'desk_staff_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'deskId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'authUserId',
          columnType: _i2.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'desk_staff_fk_0',
          columns: ['deskId'],
          referenceTable: 'desk',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.cascade,
          matchType: null,
        ),
      ],
      indexes: [
        _i2.IndexDefinition(
          indexName: 'desk_staff_pkey',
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
          indexName: 'desk_staff_user_idx',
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
          isNullable: true,
          dartType: 'String?',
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
          name: 'finderNote',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'finderEmail',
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
          name: 'detailChecks',
          columnType: _i2.ColumnType.json,
          isNullable: true,
          dartType: 'List<protocol:DetailCheck>?',
        ),
        _i2.ColumnDefinition(
          name: 'checkModel',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'checkPrompt',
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
          name: 'deskId',
          columnType: _i2.ColumnType.bigint,
          isNullable: true,
          dartType: 'int?',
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
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'items_fk_0',
          columns: ['deskId'],
          referenceTable: 'desk',
          referenceTableSchema: 'public',
          referenceColumns: ['id'],
          onUpdate: _i2.ForeignKeyAction.noAction,
          onDelete: _i2.ForeignKeyAction.restrict,
          matchType: null,
        ),
      ],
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
      name: 'photo_check',
      dartName: 'PhotoCheck',
      schema: 'public',
      module: 'lost_and_found',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'photo_check_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'claimId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'photoKey',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'takenAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: true,
          dartType: 'DateTime?',
        ),
        _i2.ColumnDefinition(
          name: 'addedAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
        _i2.ColumnDefinition(
          name: 'status',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:PhotoCheckStatus',
        ),
        _i2.ColumnDefinition(
          name: 'details',
          columnType: _i2.ColumnType.json,
          isNullable: true,
          dartType: 'List<String>?',
        ),
        _i2.ColumnDefinition(
          name: 'results',
          columnType: _i2.ColumnType.json,
          isNullable: true,
          dartType: 'List<protocol:PhotoMatch>?',
        ),
        _i2.ColumnDefinition(
          name: 'model',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'prompt',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'checkedAt',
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
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'photo_check_fk_0',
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
          indexName: 'photo_check_pkey',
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
          indexName: 'photo_check_claim_idx',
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
          name: 'scores',
          columnType: _i2.ColumnType.json,
          isNullable: true,
          dartType: 'List<double>?',
        ),
        _i2.ColumnDefinition(
          name: 'cutoff',
          columnType: _i2.ColumnType.doublePrecision,
          isNullable: true,
          dartType: 'double?',
        ),
        _i2.ColumnDefinition(
          name: 'matchRule',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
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
      name: 'staff_detail',
      dartName: 'StaffDetail',
      schema: 'public',
      module: 'lost_and_found',
      columns: [
        _i2.ColumnDefinition(
          name: 'id',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int?',
          columnDefault: 'nextval(\'staff_detail_id_seq\'::regclass)',
        ),
        _i2.ColumnDefinition(
          name: 'itemId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'kind',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'detail',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'addedBy',
          columnType: _i2.ColumnType.uuid,
          isNullable: false,
          dartType: 'UuidValue',
        ),
        _i2.ColumnDefinition(
          name: 'addedByEmail',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'addedAt',
          columnType: _i2.ColumnType.timestampWithoutTimeZone,
          isNullable: false,
          dartType: 'DateTime',
        ),
      ],
      foreignKeys: [
        _i2.ForeignKeyDefinition(
          constraintName: 'staff_detail_fk_0',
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
          indexName: 'staff_detail_pkey',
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
          indexName: 'staff_detail_item_idx',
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
    if (t == _i11.AgentReportView) {
      return _i11.AgentReportView.fromJson(data) as T;
    }
    if (t == _i12.AgentToken) {
      return _i12.AgentToken.fromJson(data) as T;
    }
    if (t == _i13.AgentTokenCreated) {
      return _i13.AgentTokenCreated.fromJson(data) as T;
    }
    if (t == _i14.AuditLog) {
      return _i14.AuditLog.fromJson(data) as T;
    }
    if (t == _i15.Challenge) {
      return _i15.Challenge.fromJson(data) as T;
    }
    if (t == _i16.ChallengeView) {
      return _i16.ChallengeView.fromJson(data) as T;
    }
    if (t == _i17.Claim) {
      return _i17.Claim.fromJson(data) as T;
    }
    if (t == _i18.ClaimDecision) {
      return _i18.ClaimDecision.fromJson(data) as T;
    }
    if (t == _i19.ClaimQueueEntry) {
      return _i19.ClaimQueueEntry.fromJson(data) as T;
    }
    if (t == _i20.ClaimRejected) {
      return _i20.ClaimRejected.fromJson(data) as T;
    }
    if (t == _i21.ClaimStatus) {
      return _i21.ClaimStatus.fromJson(data) as T;
    }
    if (t == _i22.ClaimView) {
      return _i22.ClaimView.fromJson(data) as T;
    }
    if (t == _i23.Desk) {
      return _i23.Desk.fromJson(data) as T;
    }
    if (t == _i24.DeskStaff) {
      return _i24.DeskStaff.fromJson(data) as T;
    }
    if (t == _i25.DeskView) {
      return _i25.DeskView.fromJson(data) as T;
    }
    if (t == _i26.DetailCheck) {
      return _i26.DetailCheck.fromJson(data) as T;
    }
    if (t == _i27.DetailVerdict) {
      return _i27.DetailVerdict.fromJson(data) as T;
    }
    if (t == _i28.EvidencePacket) {
      return _i28.EvidencePacket.fromJson(data) as T;
    }
    if (t == _i29.GooglePlaceDetails) {
      return _i29.GooglePlaceDetails.fromJson(data) as T;
    }
    if (t == _i30.GooglePlacePrediction) {
      return _i30.GooglePlacePrediction.fromJson(data) as T;
    }
    if (t == _i31.GradeResult) {
      return _i31.GradeResult.fromJson(data) as T;
    }
    if (t == _i32.GradedAnswer) {
      return _i32.GradedAnswer.fromJson(data) as T;
    }
    if (t == _i33.IntakeFlag) {
      return _i33.IntakeFlag.fromJson(data) as T;
    }
    if (t == _i34.IntakeJob) {
      return _i34.IntakeJob.fromJson(data) as T;
    }
    if (t == _i35.IntakeRejected) {
      return _i35.IntakeRejected.fromJson(data) as T;
    }
    if (t == _i36.Item) {
      return _i36.Item.fromJson(data) as T;
    }
    if (t == _i37.ItemAnalysis) {
      return _i37.ItemAnalysis.fromJson(data) as T;
    }
    if (t == _i38.ItemPublic) {
      return _i38.ItemPublic.fromJson(data) as T;
    }
    if (t == _i39.ItemSealed) {
      return _i39.ItemSealed.fromJson(data) as T;
    }
    if (t == _i40.ItemStatus) {
      return _i40.ItemStatus.fromJson(data) as T;
    }
    if (t == _i41.ItemSummary) {
      return _i41.ItemSummary.fromJson(data) as T;
    }
    if (t == _i42.ItemType) {
      return _i42.ItemType.fromJson(data) as T;
    }
    if (t == _i43.LossField) {
      return _i43.LossField.fromJson(data) as T;
    }
    if (t == _i44.LossFieldType) {
      return _i44.LossFieldType.fromJson(data) as T;
    }
    if (t == _i45.LossReport) {
      return _i45.LossReport.fromJson(data) as T;
    }
    if (t == _i46.LossReportRejected) {
      return _i46.LossReportRejected.fromJson(data) as T;
    }
    if (t == _i47.LossReportResult) {
      return _i47.LossReportResult.fromJson(data) as T;
    }
    if (t == _i48.LossReportState) {
      return _i48.LossReportState.fromJson(data) as T;
    }
    if (t == _i49.MatchConfirmation) {
      return _i49.MatchConfirmation.fromJson(data) as T;
    }
    if (t == _i50.MatchNote) {
      return _i50.MatchNote.fromJson(data) as T;
    }
    if (t == _i51.MatchOutcome) {
      return _i51.MatchOutcome.fromJson(data) as T;
    }
    if (t == _i52.PhotoCheck) {
      return _i52.PhotoCheck.fromJson(data) as T;
    }
    if (t == _i53.PhotoCheckJob) {
      return _i53.PhotoCheckJob.fromJson(data) as T;
    }
    if (t == _i54.PhotoCheckRow) {
      return _i54.PhotoCheckRow.fromJson(data) as T;
    }
    if (t == _i55.PhotoCheckStatus) {
      return _i55.PhotoCheckStatus.fromJson(data) as T;
    }
    if (t == _i56.PhotoCheckView) {
      return _i56.PhotoCheckView.fromJson(data) as T;
    }
    if (t == _i57.PhotoMatch) {
      return _i57.PhotoMatch.fromJson(data) as T;
    }
    if (t == _i58.PrivateDetail) {
      return _i58.PrivateDetail.fromJson(data) as T;
    }
    if (t == _i59.ReportMatch) {
      return _i59.ReportMatch.fromJson(data) as T;
    }
    if (t == _i60.ReportMatches) {
      return _i60.ReportMatches.fromJson(data) as T;
    }
    if (t == _i61.ReportView) {
      return _i61.ReportView.fromJson(data) as T;
    }
    if (t == _i62.ResultSet) {
      return _i62.ResultSet.fromJson(data) as T;
    }
    if (t == _i63.RetentionReport) {
      return _i63.RetentionReport.fromJson(data) as T;
    }
    if (t == _i64.SeenDetail) {
      return _i64.SeenDetail.fromJson(data) as T;
    }
    if (t == _i65.StaffDesks) {
      return _i65.StaffDesks.fromJson(data) as T;
    }
    if (t == _i66.StaffDetail) {
      return _i66.StaffDetail.fromJson(data) as T;
    }
    if (t == _i67.UserProfile) {
      return _i67.UserProfile.fromJson(data) as T;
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
    if (t == _i1.getType<_i11.AgentReportView?>()) {
      return (data != null ? _i11.AgentReportView.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i12.AgentToken?>()) {
      return (data != null ? _i12.AgentToken.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i13.AgentTokenCreated?>()) {
      return (data != null ? _i13.AgentTokenCreated.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i14.AuditLog?>()) {
      return (data != null ? _i14.AuditLog.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i15.Challenge?>()) {
      return (data != null ? _i15.Challenge.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i16.ChallengeView?>()) {
      return (data != null ? _i16.ChallengeView.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i17.Claim?>()) {
      return (data != null ? _i17.Claim.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i18.ClaimDecision?>()) {
      return (data != null ? _i18.ClaimDecision.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i19.ClaimQueueEntry?>()) {
      return (data != null ? _i19.ClaimQueueEntry.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i20.ClaimRejected?>()) {
      return (data != null ? _i20.ClaimRejected.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i21.ClaimStatus?>()) {
      return (data != null ? _i21.ClaimStatus.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i22.ClaimView?>()) {
      return (data != null ? _i22.ClaimView.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i23.Desk?>()) {
      return (data != null ? _i23.Desk.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i24.DeskStaff?>()) {
      return (data != null ? _i24.DeskStaff.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i25.DeskView?>()) {
      return (data != null ? _i25.DeskView.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i26.DetailCheck?>()) {
      return (data != null ? _i26.DetailCheck.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i27.DetailVerdict?>()) {
      return (data != null ? _i27.DetailVerdict.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i28.EvidencePacket?>()) {
      return (data != null ? _i28.EvidencePacket.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i29.GooglePlaceDetails?>()) {
      return (data != null ? _i29.GooglePlaceDetails.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i30.GooglePlacePrediction?>()) {
      return (data != null ? _i30.GooglePlacePrediction.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i31.GradeResult?>()) {
      return (data != null ? _i31.GradeResult.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i32.GradedAnswer?>()) {
      return (data != null ? _i32.GradedAnswer.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i33.IntakeFlag?>()) {
      return (data != null ? _i33.IntakeFlag.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i34.IntakeJob?>()) {
      return (data != null ? _i34.IntakeJob.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i35.IntakeRejected?>()) {
      return (data != null ? _i35.IntakeRejected.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i36.Item?>()) {
      return (data != null ? _i36.Item.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i37.ItemAnalysis?>()) {
      return (data != null ? _i37.ItemAnalysis.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i38.ItemPublic?>()) {
      return (data != null ? _i38.ItemPublic.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i39.ItemSealed?>()) {
      return (data != null ? _i39.ItemSealed.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i40.ItemStatus?>()) {
      return (data != null ? _i40.ItemStatus.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i41.ItemSummary?>()) {
      return (data != null ? _i41.ItemSummary.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i42.ItemType?>()) {
      return (data != null ? _i42.ItemType.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i43.LossField?>()) {
      return (data != null ? _i43.LossField.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i44.LossFieldType?>()) {
      return (data != null ? _i44.LossFieldType.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i45.LossReport?>()) {
      return (data != null ? _i45.LossReport.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i46.LossReportRejected?>()) {
      return (data != null ? _i46.LossReportRejected.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i47.LossReportResult?>()) {
      return (data != null ? _i47.LossReportResult.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i48.LossReportState?>()) {
      return (data != null ? _i48.LossReportState.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i49.MatchConfirmation?>()) {
      return (data != null ? _i49.MatchConfirmation.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i50.MatchNote?>()) {
      return (data != null ? _i50.MatchNote.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i51.MatchOutcome?>()) {
      return (data != null ? _i51.MatchOutcome.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i52.PhotoCheck?>()) {
      return (data != null ? _i52.PhotoCheck.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i53.PhotoCheckJob?>()) {
      return (data != null ? _i53.PhotoCheckJob.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i54.PhotoCheckRow?>()) {
      return (data != null ? _i54.PhotoCheckRow.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i55.PhotoCheckStatus?>()) {
      return (data != null ? _i55.PhotoCheckStatus.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i56.PhotoCheckView?>()) {
      return (data != null ? _i56.PhotoCheckView.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i57.PhotoMatch?>()) {
      return (data != null ? _i57.PhotoMatch.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i58.PrivateDetail?>()) {
      return (data != null ? _i58.PrivateDetail.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i59.ReportMatch?>()) {
      return (data != null ? _i59.ReportMatch.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i60.ReportMatches?>()) {
      return (data != null ? _i60.ReportMatches.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i61.ReportView?>()) {
      return (data != null ? _i61.ReportView.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i62.ResultSet?>()) {
      return (data != null ? _i62.ResultSet.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i63.RetentionReport?>()) {
      return (data != null ? _i63.RetentionReport.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i64.SeenDetail?>()) {
      return (data != null ? _i64.SeenDetail.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i65.StaffDesks?>()) {
      return (data != null ? _i65.StaffDesks.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i66.StaffDetail?>()) {
      return (data != null ? _i66.StaffDetail.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i67.UserProfile?>()) {
      return (data != null ? _i67.UserProfile.fromJson(data) : null) as T;
    }
    if (t == List<_i33.IntakeFlag>) {
      return (data as List).map((e) => deserialize<_i33.IntakeFlag>(e)).toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_i58.PrivateDetail>) {
      return (data as List)
              .map((e) => deserialize<_i58.PrivateDetail>(e))
              .toList()
          as T;
    }
    if (t == List<_i26.DetailCheck>) {
      return (data as List)
              .map((e) => deserialize<_i26.DetailCheck>(e))
              .toList()
          as T;
    }
    if (t == List<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toList() as T;
    }
    if (t == List<_i32.GradedAnswer>) {
      return (data as List)
              .map((e) => deserialize<_i32.GradedAnswer>(e))
              .toList()
          as T;
    }
    if (t == _i1.getType<List<_i32.GradedAnswer>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i32.GradedAnswer>(e))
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
    if (t == List<_i31.GradeResult>) {
      return (data as List)
              .map((e) => deserialize<_i31.GradeResult>(e))
              .toList()
          as T;
    }
    if (t == _i1.getType<List<_i31.GradeResult>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i31.GradeResult>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i50.MatchNote>) {
      return (data as List).map((e) => deserialize<_i50.MatchNote>(e)).toList()
          as T;
    }
    if (t == _i1.getType<List<_i33.IntakeFlag>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i33.IntakeFlag>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i64.SeenDetail>) {
      return (data as List).map((e) => deserialize<_i64.SeenDetail>(e)).toList()
          as T;
    }
    if (t == Map<String, String>) {
      return (data as Map).map(
            (k, v) => MapEntry(deserialize<String>(k), deserialize<String>(v)),
          )
          as T;
    }
    if (t == _i1.getType<List<_i26.DetailCheck>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i26.DetailCheck>(e))
                    .toList()
              : null)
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
    if (t == List<_i43.LossField>) {
      return (data as List).map((e) => deserialize<_i43.LossField>(e)).toList()
          as T;
    }
    if (t == List<_i41.ItemSummary>) {
      return (data as List)
              .map((e) => deserialize<_i41.ItemSummary>(e))
              .toList()
          as T;
    }
    if (t == List<_i57.PhotoMatch>) {
      return (data as List).map((e) => deserialize<_i57.PhotoMatch>(e)).toList()
          as T;
    }
    if (t == _i1.getType<List<_i57.PhotoMatch>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i57.PhotoMatch>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i54.PhotoCheckRow>) {
      return (data as List)
              .map((e) => deserialize<_i54.PhotoCheckRow>(e))
              .toList()
          as T;
    }
    if (t == List<_i59.ReportMatch>) {
      return (data as List)
              .map((e) => deserialize<_i59.ReportMatch>(e))
              .toList()
          as T;
    }
    if (t == List<_i25.DeskView>) {
      return (data as List).map((e) => deserialize<_i25.DeskView>(e)).toList()
          as T;
    }
    if (t == List<_i68.ClaimQueueEntry>) {
      return (data as List)
              .map((e) => deserialize<_i68.ClaimQueueEntry>(e))
              .toList()
          as T;
    }
    if (t == List<_i69.ReportView>) {
      return (data as List).map((e) => deserialize<_i69.ReportView>(e)).toList()
          as T;
    }
    if (t == List<_i70.AdminItemView>) {
      return (data as List)
              .map((e) => deserialize<_i70.AdminItemView>(e))
              .toList()
          as T;
    }
    if (t == List<_i71.AgentToken>) {
      return (data as List).map((e) => deserialize<_i71.AgentToken>(e)).toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_i72.ClaimView>) {
      return (data as List).map((e) => deserialize<_i72.ClaimView>(e)).toList()
          as T;
    }
    if (t == List<_i73.GooglePlacePrediction>) {
      return (data as List)
              .map((e) => deserialize<_i73.GooglePlacePrediction>(e))
              .toList()
          as T;
    }
    if (t == List<_i74.IntakeFlag>) {
      return (data as List).map((e) => deserialize<_i74.IntakeFlag>(e)).toList()
          as T;
    }
    if (t == List<_i75.LossField>) {
      return (data as List).map((e) => deserialize<_i75.LossField>(e)).toList()
          as T;
    }
    if (t == List<_i76.AgentReportView>) {
      return (data as List)
              .map((e) => deserialize<_i76.AgentReportView>(e))
              .toList()
          as T;
    }
    if (t == List<_i77.LossReport>) {
      return (data as List).map((e) => deserialize<_i77.LossReport>(e)).toList()
          as T;
    }
    if (t == List<_i78.AgentItemView>) {
      return (data as List)
              .map((e) => deserialize<_i78.AgentItemView>(e))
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
      _i11.AgentReportView => 'AgentReportView',
      _i12.AgentToken => 'AgentToken',
      _i13.AgentTokenCreated => 'AgentTokenCreated',
      _i14.AuditLog => 'AuditLog',
      _i15.Challenge => 'Challenge',
      _i16.ChallengeView => 'ChallengeView',
      _i17.Claim => 'Claim',
      _i18.ClaimDecision => 'ClaimDecision',
      _i19.ClaimQueueEntry => 'ClaimQueueEntry',
      _i20.ClaimRejected => 'ClaimRejected',
      _i21.ClaimStatus => 'ClaimStatus',
      _i22.ClaimView => 'ClaimView',
      _i23.Desk => 'Desk',
      _i24.DeskStaff => 'DeskStaff',
      _i25.DeskView => 'DeskView',
      _i26.DetailCheck => 'DetailCheck',
      _i27.DetailVerdict => 'DetailVerdict',
      _i28.EvidencePacket => 'EvidencePacket',
      _i29.GooglePlaceDetails => 'GooglePlaceDetails',
      _i30.GooglePlacePrediction => 'GooglePlacePrediction',
      _i31.GradeResult => 'GradeResult',
      _i32.GradedAnswer => 'GradedAnswer',
      _i33.IntakeFlag => 'IntakeFlag',
      _i34.IntakeJob => 'IntakeJob',
      _i35.IntakeRejected => 'IntakeRejected',
      _i36.Item => 'Item',
      _i37.ItemAnalysis => 'ItemAnalysis',
      _i38.ItemPublic => 'ItemPublic',
      _i39.ItemSealed => 'ItemSealed',
      _i40.ItemStatus => 'ItemStatus',
      _i41.ItemSummary => 'ItemSummary',
      _i42.ItemType => 'ItemType',
      _i43.LossField => 'LossField',
      _i44.LossFieldType => 'LossFieldType',
      _i45.LossReport => 'LossReport',
      _i46.LossReportRejected => 'LossReportRejected',
      _i47.LossReportResult => 'LossReportResult',
      _i48.LossReportState => 'LossReportState',
      _i49.MatchConfirmation => 'MatchConfirmation',
      _i50.MatchNote => 'MatchNote',
      _i51.MatchOutcome => 'MatchOutcome',
      _i52.PhotoCheck => 'PhotoCheck',
      _i53.PhotoCheckJob => 'PhotoCheckJob',
      _i54.PhotoCheckRow => 'PhotoCheckRow',
      _i55.PhotoCheckStatus => 'PhotoCheckStatus',
      _i56.PhotoCheckView => 'PhotoCheckView',
      _i57.PhotoMatch => 'PhotoMatch',
      _i58.PrivateDetail => 'PrivateDetail',
      _i59.ReportMatch => 'ReportMatch',
      _i60.ReportMatches => 'ReportMatches',
      _i61.ReportView => 'ReportView',
      _i62.ResultSet => 'ResultSet',
      _i63.RetentionReport => 'RetentionReport',
      _i64.SeenDetail => 'SeenDetail',
      _i65.StaffDesks => 'StaffDesks',
      _i66.StaffDetail => 'StaffDetail',
      _i67.UserProfile => 'UserProfile',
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
      case _i11.AgentReportView():
        return 'AgentReportView';
      case _i12.AgentToken():
        return 'AgentToken';
      case _i13.AgentTokenCreated():
        return 'AgentTokenCreated';
      case _i14.AuditLog():
        return 'AuditLog';
      case _i15.Challenge():
        return 'Challenge';
      case _i16.ChallengeView():
        return 'ChallengeView';
      case _i17.Claim():
        return 'Claim';
      case _i18.ClaimDecision():
        return 'ClaimDecision';
      case _i19.ClaimQueueEntry():
        return 'ClaimQueueEntry';
      case _i20.ClaimRejected():
        return 'ClaimRejected';
      case _i21.ClaimStatus():
        return 'ClaimStatus';
      case _i22.ClaimView():
        return 'ClaimView';
      case _i23.Desk():
        return 'Desk';
      case _i24.DeskStaff():
        return 'DeskStaff';
      case _i25.DeskView():
        return 'DeskView';
      case _i26.DetailCheck():
        return 'DetailCheck';
      case _i27.DetailVerdict():
        return 'DetailVerdict';
      case _i28.EvidencePacket():
        return 'EvidencePacket';
      case _i29.GooglePlaceDetails():
        return 'GooglePlaceDetails';
      case _i30.GooglePlacePrediction():
        return 'GooglePlacePrediction';
      case _i31.GradeResult():
        return 'GradeResult';
      case _i32.GradedAnswer():
        return 'GradedAnswer';
      case _i33.IntakeFlag():
        return 'IntakeFlag';
      case _i34.IntakeJob():
        return 'IntakeJob';
      case _i35.IntakeRejected():
        return 'IntakeRejected';
      case _i36.Item():
        return 'Item';
      case _i37.ItemAnalysis():
        return 'ItemAnalysis';
      case _i38.ItemPublic():
        return 'ItemPublic';
      case _i39.ItemSealed():
        return 'ItemSealed';
      case _i40.ItemStatus():
        return 'ItemStatus';
      case _i41.ItemSummary():
        return 'ItemSummary';
      case _i42.ItemType():
        return 'ItemType';
      case _i43.LossField():
        return 'LossField';
      case _i44.LossFieldType():
        return 'LossFieldType';
      case _i45.LossReport():
        return 'LossReport';
      case _i46.LossReportRejected():
        return 'LossReportRejected';
      case _i47.LossReportResult():
        return 'LossReportResult';
      case _i48.LossReportState():
        return 'LossReportState';
      case _i49.MatchConfirmation():
        return 'MatchConfirmation';
      case _i50.MatchNote():
        return 'MatchNote';
      case _i51.MatchOutcome():
        return 'MatchOutcome';
      case _i52.PhotoCheck():
        return 'PhotoCheck';
      case _i53.PhotoCheckJob():
        return 'PhotoCheckJob';
      case _i54.PhotoCheckRow():
        return 'PhotoCheckRow';
      case _i55.PhotoCheckStatus():
        return 'PhotoCheckStatus';
      case _i56.PhotoCheckView():
        return 'PhotoCheckView';
      case _i57.PhotoMatch():
        return 'PhotoMatch';
      case _i58.PrivateDetail():
        return 'PrivateDetail';
      case _i59.ReportMatch():
        return 'ReportMatch';
      case _i60.ReportMatches():
        return 'ReportMatches';
      case _i61.ReportView():
        return 'ReportView';
      case _i62.ResultSet():
        return 'ResultSet';
      case _i63.RetentionReport():
        return 'RetentionReport';
      case _i64.SeenDetail():
        return 'SeenDetail';
      case _i65.StaffDesks():
        return 'StaffDesks';
      case _i66.StaffDetail():
        return 'StaffDetail';
      case _i67.UserProfile():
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
    if (dataClassName == 'AgentReportView') {
      return deserialize<_i11.AgentReportView>(data['data']);
    }
    if (dataClassName == 'AgentToken') {
      return deserialize<_i12.AgentToken>(data['data']);
    }
    if (dataClassName == 'AgentTokenCreated') {
      return deserialize<_i13.AgentTokenCreated>(data['data']);
    }
    if (dataClassName == 'AuditLog') {
      return deserialize<_i14.AuditLog>(data['data']);
    }
    if (dataClassName == 'Challenge') {
      return deserialize<_i15.Challenge>(data['data']);
    }
    if (dataClassName == 'ChallengeView') {
      return deserialize<_i16.ChallengeView>(data['data']);
    }
    if (dataClassName == 'Claim') {
      return deserialize<_i17.Claim>(data['data']);
    }
    if (dataClassName == 'ClaimDecision') {
      return deserialize<_i18.ClaimDecision>(data['data']);
    }
    if (dataClassName == 'ClaimQueueEntry') {
      return deserialize<_i19.ClaimQueueEntry>(data['data']);
    }
    if (dataClassName == 'ClaimRejected') {
      return deserialize<_i20.ClaimRejected>(data['data']);
    }
    if (dataClassName == 'ClaimStatus') {
      return deserialize<_i21.ClaimStatus>(data['data']);
    }
    if (dataClassName == 'ClaimView') {
      return deserialize<_i22.ClaimView>(data['data']);
    }
    if (dataClassName == 'Desk') {
      return deserialize<_i23.Desk>(data['data']);
    }
    if (dataClassName == 'DeskStaff') {
      return deserialize<_i24.DeskStaff>(data['data']);
    }
    if (dataClassName == 'DeskView') {
      return deserialize<_i25.DeskView>(data['data']);
    }
    if (dataClassName == 'DetailCheck') {
      return deserialize<_i26.DetailCheck>(data['data']);
    }
    if (dataClassName == 'DetailVerdict') {
      return deserialize<_i27.DetailVerdict>(data['data']);
    }
    if (dataClassName == 'EvidencePacket') {
      return deserialize<_i28.EvidencePacket>(data['data']);
    }
    if (dataClassName == 'GooglePlaceDetails') {
      return deserialize<_i29.GooglePlaceDetails>(data['data']);
    }
    if (dataClassName == 'GooglePlacePrediction') {
      return deserialize<_i30.GooglePlacePrediction>(data['data']);
    }
    if (dataClassName == 'GradeResult') {
      return deserialize<_i31.GradeResult>(data['data']);
    }
    if (dataClassName == 'GradedAnswer') {
      return deserialize<_i32.GradedAnswer>(data['data']);
    }
    if (dataClassName == 'IntakeFlag') {
      return deserialize<_i33.IntakeFlag>(data['data']);
    }
    if (dataClassName == 'IntakeJob') {
      return deserialize<_i34.IntakeJob>(data['data']);
    }
    if (dataClassName == 'IntakeRejected') {
      return deserialize<_i35.IntakeRejected>(data['data']);
    }
    if (dataClassName == 'Item') {
      return deserialize<_i36.Item>(data['data']);
    }
    if (dataClassName == 'ItemAnalysis') {
      return deserialize<_i37.ItemAnalysis>(data['data']);
    }
    if (dataClassName == 'ItemPublic') {
      return deserialize<_i38.ItemPublic>(data['data']);
    }
    if (dataClassName == 'ItemSealed') {
      return deserialize<_i39.ItemSealed>(data['data']);
    }
    if (dataClassName == 'ItemStatus') {
      return deserialize<_i40.ItemStatus>(data['data']);
    }
    if (dataClassName == 'ItemSummary') {
      return deserialize<_i41.ItemSummary>(data['data']);
    }
    if (dataClassName == 'ItemType') {
      return deserialize<_i42.ItemType>(data['data']);
    }
    if (dataClassName == 'LossField') {
      return deserialize<_i43.LossField>(data['data']);
    }
    if (dataClassName == 'LossFieldType') {
      return deserialize<_i44.LossFieldType>(data['data']);
    }
    if (dataClassName == 'LossReport') {
      return deserialize<_i45.LossReport>(data['data']);
    }
    if (dataClassName == 'LossReportRejected') {
      return deserialize<_i46.LossReportRejected>(data['data']);
    }
    if (dataClassName == 'LossReportResult') {
      return deserialize<_i47.LossReportResult>(data['data']);
    }
    if (dataClassName == 'LossReportState') {
      return deserialize<_i48.LossReportState>(data['data']);
    }
    if (dataClassName == 'MatchConfirmation') {
      return deserialize<_i49.MatchConfirmation>(data['data']);
    }
    if (dataClassName == 'MatchNote') {
      return deserialize<_i50.MatchNote>(data['data']);
    }
    if (dataClassName == 'MatchOutcome') {
      return deserialize<_i51.MatchOutcome>(data['data']);
    }
    if (dataClassName == 'PhotoCheck') {
      return deserialize<_i52.PhotoCheck>(data['data']);
    }
    if (dataClassName == 'PhotoCheckJob') {
      return deserialize<_i53.PhotoCheckJob>(data['data']);
    }
    if (dataClassName == 'PhotoCheckRow') {
      return deserialize<_i54.PhotoCheckRow>(data['data']);
    }
    if (dataClassName == 'PhotoCheckStatus') {
      return deserialize<_i55.PhotoCheckStatus>(data['data']);
    }
    if (dataClassName == 'PhotoCheckView') {
      return deserialize<_i56.PhotoCheckView>(data['data']);
    }
    if (dataClassName == 'PhotoMatch') {
      return deserialize<_i57.PhotoMatch>(data['data']);
    }
    if (dataClassName == 'PrivateDetail') {
      return deserialize<_i58.PrivateDetail>(data['data']);
    }
    if (dataClassName == 'ReportMatch') {
      return deserialize<_i59.ReportMatch>(data['data']);
    }
    if (dataClassName == 'ReportMatches') {
      return deserialize<_i60.ReportMatches>(data['data']);
    }
    if (dataClassName == 'ReportView') {
      return deserialize<_i61.ReportView>(data['data']);
    }
    if (dataClassName == 'ResultSet') {
      return deserialize<_i62.ResultSet>(data['data']);
    }
    if (dataClassName == 'RetentionReport') {
      return deserialize<_i63.RetentionReport>(data['data']);
    }
    if (dataClassName == 'SeenDetail') {
      return deserialize<_i64.SeenDetail>(data['data']);
    }
    if (dataClassName == 'StaffDesks') {
      return deserialize<_i65.StaffDesks>(data['data']);
    }
    if (dataClassName == 'StaffDetail') {
      return deserialize<_i66.StaffDetail>(data['data']);
    }
    if (dataClassName == 'UserProfile') {
      return deserialize<_i67.UserProfile>(data['data']);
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
      case _i14.AuditLog:
        return _i14.AuditLog.t;
      case _i15.Challenge:
        return _i15.Challenge.t;
      case _i17.Claim:
        return _i17.Claim.t;
      case _i18.ClaimDecision:
        return _i18.ClaimDecision.t;
      case _i23.Desk:
        return _i23.Desk.t;
      case _i24.DeskStaff:
        return _i24.DeskStaff.t;
      case _i36.Item:
        return _i36.Item.t;
      case _i38.ItemPublic:
        return _i38.ItemPublic.t;
      case _i39.ItemSealed:
        return _i39.ItemSealed.t;
      case _i45.LossReport:
        return _i45.LossReport.t;
      case _i49.MatchConfirmation:
        return _i49.MatchConfirmation.t;
      case _i52.PhotoCheck:
        return _i52.PhotoCheck.t;
      case _i62.ResultSet:
        return _i62.ResultSet.t;
      case _i66.StaffDetail:
        return _i66.StaffDetail.t;
      case _i67.UserProfile:
        return _i67.UserProfile.t;
    }
    return null;
  }

  @override
  List<_i2.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  String getModuleName() => 'lost_and_found';
}
