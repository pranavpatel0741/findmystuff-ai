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
import 'claim.dart' as _i5;
import 'claim_status.dart' as _i6;
import 'google_place_details.dart' as _i7;
import 'google_place_prediction.dart' as _i8;
import 'intake_flag.dart' as _i9;
import 'intake_job.dart' as _i10;
import 'intake_rejected.dart' as _i11;
import 'item.dart' as _i12;
import 'item_public.dart' as _i13;
import 'item_sealed.dart' as _i14;
import 'item_status.dart' as _i15;
import 'item_summary.dart' as _i16;
import 'item_type.dart' as _i17;
import 'loss_field.dart' as _i18;
import 'loss_field_type.dart' as _i19;
import 'loss_report.dart' as _i20;
import 'loss_report_rejected.dart' as _i21;
import 'loss_report_result.dart' as _i22;
import 'loss_report_state.dart' as _i23;
import 'match_confirmation.dart' as _i24;
import 'result_set.dart' as _i25;
import 'user_profile.dart' as _i26;
import 'package:lost_and_found_server/src/generated/google_place_prediction.dart'
    as _i27;
import 'package:lost_and_found_server/src/generated/intake_flag.dart' as _i28;
import 'package:lost_and_found_server/src/generated/item.dart' as _i29;
import 'package:lost_and_found_server/src/generated/loss_field.dart' as _i30;
import 'package:lost_and_found_server/src/generated/loss_report.dart' as _i31;
export 'claim.dart';
export 'claim_status.dart';
export 'google_place_details.dart';
export 'google_place_prediction.dart';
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
export 'user_profile.dart';

class Protocol extends _i1.SerializationManagerServer {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

  static final List<_i2.TableDefinition> targetTableDefinitions = [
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
          name: 'claimerId',
          columnType: _i2.ColumnType.bigint,
          isNullable: false,
          dartType: 'int',
        ),
        _i2.ColumnDefinition(
          name: 'status',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'protocol:ClaimStatus',
        ),
        _i2.ColumnDefinition(
          name: 'notes',
          columnType: _i2.ColumnType.text,
          isNullable: false,
          dartType: 'String',
        ),
        _i2.ColumnDefinition(
          name: 'description',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'proofPhotos',
          columnType: _i2.ColumnType.json,
          isNullable: true,
          dartType: 'List<String>?',
        ),
        _i2.ColumnDefinition(
          name: 'contactEmail',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'contactPhone',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
        ),
        _i2.ColumnDefinition(
          name: 'rejectionReason',
          columnType: _i2.ColumnType.text,
          isNullable: true,
          dartType: 'String?',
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
          indexName: 'claims_claimer_idx',
          tableSpace: null,
          elements: [
            _i2.IndexElementDefinition(
              type: _i2.IndexElementDefinitionType.column,
              definition: 'claimerId',
            ),
          ],
          type: 'btree',
          isUnique: false,
          isPrimary: false,
        ),
        _i2.IndexDefinition(
          indexName: 'claims_status_idx',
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

    if (t == _i5.Claim) {
      return _i5.Claim.fromJson(data) as T;
    }
    if (t == _i6.ClaimStatus) {
      return _i6.ClaimStatus.fromJson(data) as T;
    }
    if (t == _i7.GooglePlaceDetails) {
      return _i7.GooglePlaceDetails.fromJson(data) as T;
    }
    if (t == _i8.GooglePlacePrediction) {
      return _i8.GooglePlacePrediction.fromJson(data) as T;
    }
    if (t == _i9.IntakeFlag) {
      return _i9.IntakeFlag.fromJson(data) as T;
    }
    if (t == _i10.IntakeJob) {
      return _i10.IntakeJob.fromJson(data) as T;
    }
    if (t == _i11.IntakeRejected) {
      return _i11.IntakeRejected.fromJson(data) as T;
    }
    if (t == _i12.Item) {
      return _i12.Item.fromJson(data) as T;
    }
    if (t == _i13.ItemPublic) {
      return _i13.ItemPublic.fromJson(data) as T;
    }
    if (t == _i14.ItemSealed) {
      return _i14.ItemSealed.fromJson(data) as T;
    }
    if (t == _i15.ItemStatus) {
      return _i15.ItemStatus.fromJson(data) as T;
    }
    if (t == _i16.ItemSummary) {
      return _i16.ItemSummary.fromJson(data) as T;
    }
    if (t == _i17.ItemType) {
      return _i17.ItemType.fromJson(data) as T;
    }
    if (t == _i18.LossField) {
      return _i18.LossField.fromJson(data) as T;
    }
    if (t == _i19.LossFieldType) {
      return _i19.LossFieldType.fromJson(data) as T;
    }
    if (t == _i20.LossReport) {
      return _i20.LossReport.fromJson(data) as T;
    }
    if (t == _i21.LossReportRejected) {
      return _i21.LossReportRejected.fromJson(data) as T;
    }
    if (t == _i22.LossReportResult) {
      return _i22.LossReportResult.fromJson(data) as T;
    }
    if (t == _i23.LossReportState) {
      return _i23.LossReportState.fromJson(data) as T;
    }
    if (t == _i24.MatchConfirmation) {
      return _i24.MatchConfirmation.fromJson(data) as T;
    }
    if (t == _i25.ResultSet) {
      return _i25.ResultSet.fromJson(data) as T;
    }
    if (t == _i26.UserProfile) {
      return _i26.UserProfile.fromJson(data) as T;
    }
    if (t == _i1.getType<_i5.Claim?>()) {
      return (data != null ? _i5.Claim.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i6.ClaimStatus?>()) {
      return (data != null ? _i6.ClaimStatus.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i7.GooglePlaceDetails?>()) {
      return (data != null ? _i7.GooglePlaceDetails.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i8.GooglePlacePrediction?>()) {
      return (data != null ? _i8.GooglePlacePrediction.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i9.IntakeFlag?>()) {
      return (data != null ? _i9.IntakeFlag.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i10.IntakeJob?>()) {
      return (data != null ? _i10.IntakeJob.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i11.IntakeRejected?>()) {
      return (data != null ? _i11.IntakeRejected.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i12.Item?>()) {
      return (data != null ? _i12.Item.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i13.ItemPublic?>()) {
      return (data != null ? _i13.ItemPublic.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i14.ItemSealed?>()) {
      return (data != null ? _i14.ItemSealed.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i15.ItemStatus?>()) {
      return (data != null ? _i15.ItemStatus.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i16.ItemSummary?>()) {
      return (data != null ? _i16.ItemSummary.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i17.ItemType?>()) {
      return (data != null ? _i17.ItemType.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i18.LossField?>()) {
      return (data != null ? _i18.LossField.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i19.LossFieldType?>()) {
      return (data != null ? _i19.LossFieldType.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i20.LossReport?>()) {
      return (data != null ? _i20.LossReport.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i21.LossReportRejected?>()) {
      return (data != null ? _i21.LossReportRejected.fromJson(data) : null)
          as T;
    }
    if (t == _i1.getType<_i22.LossReportResult?>()) {
      return (data != null ? _i22.LossReportResult.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i23.LossReportState?>()) {
      return (data != null ? _i23.LossReportState.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i24.MatchConfirmation?>()) {
      return (data != null ? _i24.MatchConfirmation.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i25.ResultSet?>()) {
      return (data != null ? _i25.ResultSet.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i26.UserProfile?>()) {
      return (data != null ? _i26.UserProfile.fromJson(data) : null) as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == _i1.getType<List<String>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<String>(e)).toList()
              : null)
          as T;
    }
    if (t == List<_i9.IntakeFlag>) {
      return (data as List).map((e) => deserialize<_i9.IntakeFlag>(e)).toList()
          as T;
    }
    if (t == _i1.getType<List<_i9.IntakeFlag>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i9.IntakeFlag>(e))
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
    if (t == List<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toList() as T;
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
    if (t == List<_i18.LossField>) {
      return (data as List).map((e) => deserialize<_i18.LossField>(e)).toList()
          as T;
    }
    if (t == List<_i16.ItemSummary>) {
      return (data as List)
              .map((e) => deserialize<_i16.ItemSummary>(e))
              .toList()
          as T;
    }
    if (t == List<_i27.GooglePlacePrediction>) {
      return (data as List)
              .map((e) => deserialize<_i27.GooglePlacePrediction>(e))
              .toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_i28.IntakeFlag>) {
      return (data as List).map((e) => deserialize<_i28.IntakeFlag>(e)).toList()
          as T;
    }
    if (t == List<_i29.Item>) {
      return (data as List).map((e) => deserialize<_i29.Item>(e)).toList() as T;
    }
    if (t == List<_i30.LossField>) {
      return (data as List).map((e) => deserialize<_i30.LossField>(e)).toList()
          as T;
    }
    if (t == List<_i31.LossReport>) {
      return (data as List).map((e) => deserialize<_i31.LossReport>(e)).toList()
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
      _i5.Claim => 'Claim',
      _i6.ClaimStatus => 'ClaimStatus',
      _i7.GooglePlaceDetails => 'GooglePlaceDetails',
      _i8.GooglePlacePrediction => 'GooglePlacePrediction',
      _i9.IntakeFlag => 'IntakeFlag',
      _i10.IntakeJob => 'IntakeJob',
      _i11.IntakeRejected => 'IntakeRejected',
      _i12.Item => 'Item',
      _i13.ItemPublic => 'ItemPublic',
      _i14.ItemSealed => 'ItemSealed',
      _i15.ItemStatus => 'ItemStatus',
      _i16.ItemSummary => 'ItemSummary',
      _i17.ItemType => 'ItemType',
      _i18.LossField => 'LossField',
      _i19.LossFieldType => 'LossFieldType',
      _i20.LossReport => 'LossReport',
      _i21.LossReportRejected => 'LossReportRejected',
      _i22.LossReportResult => 'LossReportResult',
      _i23.LossReportState => 'LossReportState',
      _i24.MatchConfirmation => 'MatchConfirmation',
      _i25.ResultSet => 'ResultSet',
      _i26.UserProfile => 'UserProfile',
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
      case _i5.Claim():
        return 'Claim';
      case _i6.ClaimStatus():
        return 'ClaimStatus';
      case _i7.GooglePlaceDetails():
        return 'GooglePlaceDetails';
      case _i8.GooglePlacePrediction():
        return 'GooglePlacePrediction';
      case _i9.IntakeFlag():
        return 'IntakeFlag';
      case _i10.IntakeJob():
        return 'IntakeJob';
      case _i11.IntakeRejected():
        return 'IntakeRejected';
      case _i12.Item():
        return 'Item';
      case _i13.ItemPublic():
        return 'ItemPublic';
      case _i14.ItemSealed():
        return 'ItemSealed';
      case _i15.ItemStatus():
        return 'ItemStatus';
      case _i16.ItemSummary():
        return 'ItemSummary';
      case _i17.ItemType():
        return 'ItemType';
      case _i18.LossField():
        return 'LossField';
      case _i19.LossFieldType():
        return 'LossFieldType';
      case _i20.LossReport():
        return 'LossReport';
      case _i21.LossReportRejected():
        return 'LossReportRejected';
      case _i22.LossReportResult():
        return 'LossReportResult';
      case _i23.LossReportState():
        return 'LossReportState';
      case _i24.MatchConfirmation():
        return 'MatchConfirmation';
      case _i25.ResultSet():
        return 'ResultSet';
      case _i26.UserProfile():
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
    if (dataClassName == 'Claim') {
      return deserialize<_i5.Claim>(data['data']);
    }
    if (dataClassName == 'ClaimStatus') {
      return deserialize<_i6.ClaimStatus>(data['data']);
    }
    if (dataClassName == 'GooglePlaceDetails') {
      return deserialize<_i7.GooglePlaceDetails>(data['data']);
    }
    if (dataClassName == 'GooglePlacePrediction') {
      return deserialize<_i8.GooglePlacePrediction>(data['data']);
    }
    if (dataClassName == 'IntakeFlag') {
      return deserialize<_i9.IntakeFlag>(data['data']);
    }
    if (dataClassName == 'IntakeJob') {
      return deserialize<_i10.IntakeJob>(data['data']);
    }
    if (dataClassName == 'IntakeRejected') {
      return deserialize<_i11.IntakeRejected>(data['data']);
    }
    if (dataClassName == 'Item') {
      return deserialize<_i12.Item>(data['data']);
    }
    if (dataClassName == 'ItemPublic') {
      return deserialize<_i13.ItemPublic>(data['data']);
    }
    if (dataClassName == 'ItemSealed') {
      return deserialize<_i14.ItemSealed>(data['data']);
    }
    if (dataClassName == 'ItemStatus') {
      return deserialize<_i15.ItemStatus>(data['data']);
    }
    if (dataClassName == 'ItemSummary') {
      return deserialize<_i16.ItemSummary>(data['data']);
    }
    if (dataClassName == 'ItemType') {
      return deserialize<_i17.ItemType>(data['data']);
    }
    if (dataClassName == 'LossField') {
      return deserialize<_i18.LossField>(data['data']);
    }
    if (dataClassName == 'LossFieldType') {
      return deserialize<_i19.LossFieldType>(data['data']);
    }
    if (dataClassName == 'LossReport') {
      return deserialize<_i20.LossReport>(data['data']);
    }
    if (dataClassName == 'LossReportRejected') {
      return deserialize<_i21.LossReportRejected>(data['data']);
    }
    if (dataClassName == 'LossReportResult') {
      return deserialize<_i22.LossReportResult>(data['data']);
    }
    if (dataClassName == 'LossReportState') {
      return deserialize<_i23.LossReportState>(data['data']);
    }
    if (dataClassName == 'MatchConfirmation') {
      return deserialize<_i24.MatchConfirmation>(data['data']);
    }
    if (dataClassName == 'ResultSet') {
      return deserialize<_i25.ResultSet>(data['data']);
    }
    if (dataClassName == 'UserProfile') {
      return deserialize<_i26.UserProfile>(data['data']);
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
      case _i5.Claim:
        return _i5.Claim.t;
      case _i12.Item:
        return _i12.Item.t;
      case _i13.ItemPublic:
        return _i13.ItemPublic.t;
      case _i14.ItemSealed:
        return _i14.ItemSealed.t;
      case _i20.LossReport:
        return _i20.LossReport.t;
      case _i24.MatchConfirmation:
        return _i24.MatchConfirmation.t;
      case _i25.ResultSet:
        return _i25.ResultSet.t;
      case _i26.UserProfile:
        return _i26.UserProfile.t;
    }
    return null;
  }

  @override
  List<_i2.TableDefinition> getTargetTableDefinitions() =>
      targetTableDefinitions;

  @override
  String getModuleName() => 'lost_and_found';
}
