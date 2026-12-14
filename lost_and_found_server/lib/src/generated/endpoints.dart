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
import '../auth/email_idp_endpoint.dart' as _i2;
import '../auth/jwt_refresh_endpoint.dart' as _i3;
import '../endpoints/admin_endpoint.dart' as _i4;
import '../endpoints/agent_access_endpoint.dart' as _i5;
import '../endpoints/claim_endpoint.dart' as _i6;
import '../endpoints/desks_endpoint.dart' as _i7;
import '../endpoints/google_places_endpoint.dart' as _i8;
import '../endpoints/intake_endpoint.dart' as _i9;
import '../endpoints/items_endpoint.dart' as _i10;
import '../endpoints/notices_endpoint.dart' as _i11;
import '../endpoints/search_agent_endpoint.dart' as _i12;
import '../endpoints/search_endpoint.dart' as _i13;
import '../endpoints/staff_agent_endpoint.dart' as _i14;
import '../endpoints/user_profile_endpoint.dart' as _i15;
import 'package:lost_and_found_server/src/generated/agent_kind.dart' as _i16;
import 'package:lost_and_found_server/src/generated/intake_flag.dart' as _i17;
import 'package:lost_and_found_server/src/generated/loss_field.dart' as _i18;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _i19;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _i20;

class Endpoints extends _i1.EndpointDispatch {
  @override
  void initializeEndpoints(_i1.Server server) {
    var endpoints = <String, _i1.Endpoint>{
      'emailIdp': _i2.EmailIdpEndpoint()
        ..initialize(
          server,
          'emailIdp',
          null,
        ),
      'jwtRefresh': _i3.JwtRefreshEndpoint()
        ..initialize(
          server,
          'jwtRefresh',
          null,
        ),
      'admin': _i4.AdminEndpoint()
        ..initialize(
          server,
          'admin',
          null,
        ),
      'agentAccess': _i5.AgentAccessEndpoint()
        ..initialize(
          server,
          'agentAccess',
          null,
        ),
      'claim': _i6.ClaimEndpoint()
        ..initialize(
          server,
          'claim',
          null,
        ),
      'desks': _i7.DesksEndpoint()
        ..initialize(
          server,
          'desks',
          null,
        ),
      'googlePlaces': _i8.GooglePlacesEndpoint()
        ..initialize(
          server,
          'googlePlaces',
          null,
        ),
      'intake': _i9.IntakeEndpoint()
        ..initialize(
          server,
          'intake',
          null,
        ),
      'items': _i10.ItemsEndpoint()
        ..initialize(
          server,
          'items',
          null,
        ),
      'notices': _i11.NoticesEndpoint()
        ..initialize(
          server,
          'notices',
          null,
        ),
      'searchAgent': _i12.SearchAgentEndpoint()
        ..initialize(
          server,
          'searchAgent',
          null,
        ),
      'search': _i13.SearchEndpoint()
        ..initialize(
          server,
          'search',
          null,
        ),
      'staffAgent': _i14.StaffAgentEndpoint()
        ..initialize(
          server,
          'staffAgent',
          null,
        ),
      'userProfile': _i15.UserProfileEndpoint()
        ..initialize(
          server,
          'userProfile',
          null,
        ),
    };
    connectors['emailIdp'] = _i1.EndpointConnector(
      name: 'emailIdp',
      endpoint: endpoints['emailIdp']!,
      methodConnectors: {
        'startRegistration': _i1.MethodConnector(
          name: 'startRegistration',
          params: {
            'email': _i1.ParameterDescription(
              name: 'email',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _i2.EmailIdpEndpoint)
                  .startRegistration(
                    session,
                    email: params['email'],
                  ),
        ),
        'startPasswordReset': _i1.MethodConnector(
          name: 'startPasswordReset',
          params: {
            'email': _i1.ParameterDescription(
              name: 'email',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _i2.EmailIdpEndpoint)
                  .startPasswordReset(
                    session,
                    email: params['email'],
                  ),
        ),
        'login': _i1.MethodConnector(
          name: 'login',
          params: {
            'email': _i1.ParameterDescription(
              name: 'email',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'password': _i1.ParameterDescription(
              name: 'password',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _i2.EmailIdpEndpoint).login(
                session,
                email: params['email'],
                password: params['password'],
              ),
        ),
        'verifyRegistrationCode': _i1.MethodConnector(
          name: 'verifyRegistrationCode',
          params: {
            'accountRequestId': _i1.ParameterDescription(
              name: 'accountRequestId',
              type: _i1.getType<_i1.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _i1.ParameterDescription(
              name: 'verificationCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _i2.EmailIdpEndpoint)
                  .verifyRegistrationCode(
                    session,
                    accountRequestId: params['accountRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'finishRegistration': _i1.MethodConnector(
          name: 'finishRegistration',
          params: {
            'registrationToken': _i1.ParameterDescription(
              name: 'registrationToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'password': _i1.ParameterDescription(
              name: 'password',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _i2.EmailIdpEndpoint)
                  .finishRegistration(
                    session,
                    registrationToken: params['registrationToken'],
                    password: params['password'],
                  ),
        ),
        'verifyPasswordResetCode': _i1.MethodConnector(
          name: 'verifyPasswordResetCode',
          params: {
            'passwordResetRequestId': _i1.ParameterDescription(
              name: 'passwordResetRequestId',
              type: _i1.getType<_i1.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _i1.ParameterDescription(
              name: 'verificationCode',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _i2.EmailIdpEndpoint)
                  .verifyPasswordResetCode(
                    session,
                    passwordResetRequestId: params['passwordResetRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'finishPasswordReset': _i1.MethodConnector(
          name: 'finishPasswordReset',
          params: {
            'finishPasswordResetToken': _i1.ParameterDescription(
              name: 'finishPasswordResetToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'newPassword': _i1.ParameterDescription(
              name: 'newPassword',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _i2.EmailIdpEndpoint)
                  .finishPasswordReset(
                    session,
                    finishPasswordResetToken:
                        params['finishPasswordResetToken'],
                    newPassword: params['newPassword'],
                  ),
        ),
      },
    );
    connectors['jwtRefresh'] = _i1.EndpointConnector(
      name: 'jwtRefresh',
      endpoint: endpoints['jwtRefresh']!,
      methodConnectors: {
        'refreshAccessToken': _i1.MethodConnector(
          name: 'refreshAccessToken',
          params: {
            'refreshToken': _i1.ParameterDescription(
              name: 'refreshToken',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['jwtRefresh'] as _i3.JwtRefreshEndpoint)
                  .refreshAccessToken(
                    session,
                    refreshToken: params['refreshToken'],
                  ),
        ),
      },
    );
    connectors['admin'] = _i1.EndpointConnector(
      name: 'admin',
      endpoint: endpoints['admin']!,
      methodConnectors: {
        'claimQueue': _i1.MethodConnector(
          name: 'claimQueue',
          params: {
            'allDesks': _i1.ParameterDescription(
              name: 'allDesks',
              type: _i1.getType<bool?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['admin'] as _i4.AdminEndpoint).claimQueue(
                session,
                allDesks: params['allDesks'],
              ),
        ),
        'evidencePacket': _i1.MethodConnector(
          name: 'evidencePacket',
          params: {
            'claimId': _i1.ParameterDescription(
              name: 'claimId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['admin'] as _i4.AdminEndpoint).evidencePacket(
                    session,
                    params['claimId'],
                  ),
        ),
        'claimPhotos': _i1.MethodConnector(
          name: 'claimPhotos',
          params: {
            'claimId': _i1.ParameterDescription(
              name: 'claimId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['admin'] as _i4.AdminEndpoint).claimPhotos(
                session,
                params['claimId'],
              ),
        ),
        'release': _i1.MethodConnector(
          name: 'release',
          params: {
            'claimId': _i1.ParameterDescription(
              name: 'claimId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'possessionProof': _i1.ParameterDescription(
              name: 'possessionProof',
              type: _i1.getType<bool>(),
              nullable: false,
            ),
            'reason': _i1.ParameterDescription(
              name: 'reason',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['admin'] as _i4.AdminEndpoint).release(
                session,
                params['claimId'],
                possessionProof: params['possessionProof'],
                reason: params['reason'],
              ),
        ),
        'reject': _i1.MethodConnector(
          name: 'reject',
          params: {
            'claimId': _i1.ParameterDescription(
              name: 'claimId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'reason': _i1.ParameterDescription(
              name: 'reason',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['admin'] as _i4.AdminEndpoint).reject(
                session,
                params['claimId'],
                reason: params['reason'],
              ),
        ),
        'pickup': _i1.MethodConnector(
          name: 'pickup',
          params: {
            'code': _i1.ParameterDescription(
              name: 'code',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['admin'] as _i4.AdminEndpoint).pickup(
                session,
                params['code'],
              ),
        ),
        'handOver': _i1.MethodConnector(
          name: 'handOver',
          params: {
            'code': _i1.ParameterDescription(
              name: 'code',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['admin'] as _i4.AdminEndpoint).handOver(
                session,
                params['code'],
              ),
        ),
        'allowRetry': _i1.MethodConnector(
          name: 'allowRetry',
          params: {
            'claimId': _i1.ParameterDescription(
              name: 'claimId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['admin'] as _i4.AdminEndpoint).allowRetry(
                session,
                params['claimId'],
              ),
        ),
        'openReports': _i1.MethodConnector(
          name: 'openReports',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['admin'] as _i4.AdminEndpoint).openReports(
                session,
              ),
        ),
        'reportMatches': _i1.MethodConnector(
          name: 'reportMatches',
          params: {
            'reportId': _i1.ParameterDescription(
              name: 'reportId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['admin'] as _i4.AdminEndpoint).reportMatches(
                    session,
                    params['reportId'],
                  ),
        ),
        'itemReports': _i1.MethodConnector(
          name: 'itemReports',
          params: {
            'itemId': _i1.ParameterDescription(
              name: 'itemId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['admin'] as _i4.AdminEndpoint).itemReports(
                session,
                params['itemId'],
              ),
        ),
        'desks': _i1.MethodConnector(
          name: 'desks',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['admin'] as _i4.AdminEndpoint).desks(session),
        ),
        'people': _i1.MethodConnector(
          name: 'people',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['admin'] as _i4.AdminEndpoint).people(session),
        ),
        'overview': _i1.MethodConnector(
          name: 'overview',
          params: {
            'allDesks': _i1.ParameterDescription(
              name: 'allDesks',
              type: _i1.getType<bool?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['admin'] as _i4.AdminEndpoint).overview(
                session,
                allDesks: params['allDesks'],
              ),
        ),
        'items': _i1.MethodConnector(
          name: 'items',
          params: {
            'filter': _i1.ParameterDescription(
              name: 'filter',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'allDesks': _i1.ParameterDescription(
              name: 'allDesks',
              type: _i1.getType<bool?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['admin'] as _i4.AdminEndpoint).items(
                session,
                params['filter'],
                allDesks: params['allDesks'],
              ),
        ),
        'item': _i1.MethodConnector(
          name: 'item',
          params: {
            'itemId': _i1.ParameterDescription(
              name: 'itemId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['admin'] as _i4.AdminEndpoint).item(
                session,
                params['itemId'],
              ),
        ),
        'itemPhotos': _i1.MethodConnector(
          name: 'itemPhotos',
          params: {
            'itemId': _i1.ParameterDescription(
              name: 'itemId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['admin'] as _i4.AdminEndpoint).itemPhotos(
                session,
                params['itemId'],
              ),
        ),
        'searchInventory': _i1.MethodConnector(
          name: 'searchInventory',
          params: {
            'text': _i1.ParameterDescription(
              name: 'text',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'photo': _i1.ParameterDescription(
              name: 'photo',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['admin'] as _i4.AdminEndpoint).searchInventory(
                    session,
                    params['text'],
                    photo: params['photo'],
                  ),
        ),
        'inviteToDesk': _i1.MethodConnector(
          name: 'inviteToDesk',
          params: {
            'reportId': _i1.ParameterDescription(
              name: 'reportId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'itemId': _i1.ParameterDescription(
              name: 'itemId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['admin'] as _i4.AdminEndpoint).inviteToDesk(
                session,
                params['reportId'],
                params['itemId'],
              ),
        ),
        'checkDescription': _i1.MethodConnector(
          name: 'checkDescription',
          params: {
            'itemId': _i1.ParameterDescription(
              name: 'itemId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'text': _i1.ParameterDescription(
              name: 'text',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['admin'] as _i4.AdminEndpoint).checkDescription(
                    session,
                    params['itemId'],
                    params['text'],
                  ),
        ),
        'returnInPerson': _i1.MethodConnector(
          name: 'returnInPerson',
          params: {
            'itemId': _i1.ParameterDescription(
              name: 'itemId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'ownerName': _i1.ParameterDescription(
              name: 'ownerName',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'ownerContact': _i1.ParameterDescription(
              name: 'ownerContact',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
            'described': _i1.ParameterDescription(
              name: 'described',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'idChecked': _i1.ParameterDescription(
              name: 'idChecked',
              type: _i1.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['admin'] as _i4.AdminEndpoint).returnInPerson(
                    session,
                    params['itemId'],
                    ownerName: params['ownerName'],
                    ownerContact: params['ownerContact'],
                    described: params['described'],
                    idChecked: params['idChecked'],
                  ),
        ),
        'putBackOnShelf': _i1.MethodConnector(
          name: 'putBackOnShelf',
          params: {
            'claimId': _i1.ParameterDescription(
              name: 'claimId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['admin'] as _i4.AdminEndpoint).putBackOnShelf(
                    session,
                    params['claimId'],
                  ),
        ),
        'reportPhoto': _i1.MethodConnector(
          name: 'reportPhoto',
          params: {
            'reportId': _i1.ParameterDescription(
              name: 'reportId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['admin'] as _i4.AdminEndpoint).reportPhoto(
                session,
                params['reportId'],
              ),
        ),
        'setBin': _i1.MethodConnector(
          name: 'setBin',
          params: {
            'itemId': _i1.ParameterDescription(
              name: 'itemId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'bin': _i1.ParameterDescription(
              name: 'bin',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['admin'] as _i4.AdminEndpoint).setBin(
                session,
                params['itemId'],
                params['bin'],
              ),
        ),
        'moveItem': _i1.MethodConnector(
          name: 'moveItem',
          params: {
            'itemId': _i1.ParameterDescription(
              name: 'itemId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'deskId': _i1.ParameterDescription(
              name: 'deskId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['admin'] as _i4.AdminEndpoint).moveItem(
                session,
                params['itemId'],
                params['deskId'],
              ),
        ),
        'addPrivateDetail': _i1.MethodConnector(
          name: 'addPrivateDetail',
          params: {
            'itemId': _i1.ParameterDescription(
              name: 'itemId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'kind': _i1.ParameterDescription(
              name: 'kind',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'detail': _i1.ParameterDescription(
              name: 'detail',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['admin'] as _i4.AdminEndpoint).addPrivateDetail(
                    session,
                    params['itemId'],
                    params['kind'],
                    params['detail'],
                  ),
        ),
        'decideDetail': _i1.MethodConnector(
          name: 'decideDetail',
          params: {
            'itemId': _i1.ParameterDescription(
              name: 'itemId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'source': _i1.ParameterDescription(
              name: 'source',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'index': _i1.ParameterDescription(
              name: 'index',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'present': _i1.ParameterDescription(
              name: 'present',
              type: _i1.getType<bool>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['admin'] as _i4.AdminEndpoint).decideDetail(
                session,
                params['itemId'],
                params['source'],
                params['index'],
                params['present'],
              ),
        ),
        'recheckDetails': _i1.MethodConnector(
          name: 'recheckDetails',
          params: {
            'itemId': _i1.ParameterDescription(
              name: 'itemId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['admin'] as _i4.AdminEndpoint).recheckDetails(
                    session,
                    params['itemId'],
                  ),
        ),
        'removePrivateDetail': _i1.MethodConnector(
          name: 'removePrivateDetail',
          params: {
            'itemId': _i1.ParameterDescription(
              name: 'itemId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'detailId': _i1.ParameterDescription(
              name: 'detailId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['admin'] as _i4.AdminEndpoint).removePrivateDetail(
                    session,
                    params['itemId'],
                    params['detailId'],
                  ),
        ),
        'retryPipeline': _i1.MethodConnector(
          name: 'retryPipeline',
          params: {
            'itemId': _i1.ParameterDescription(
              name: 'itemId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['admin'] as _i4.AdminEndpoint).retryPipeline(
                    session,
                    params['itemId'],
                  ),
        ),
        'disposeItem': _i1.MethodConnector(
          name: 'disposeItem',
          params: {
            'itemId': _i1.ParameterDescription(
              name: 'itemId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'note': _i1.ParameterDescription(
              name: 'note',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['admin'] as _i4.AdminEndpoint).disposeItem(
                session,
                params['itemId'],
                note: params['note'],
              ),
        ),
        'exportItemsCsv': _i1.MethodConnector(
          name: 'exportItemsCsv',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['admin'] as _i4.AdminEndpoint)
                  .exportItemsCsv(session),
        ),
        'runRetention': _i1.MethodConnector(
          name: 'runRetention',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['admin'] as _i4.AdminEndpoint).runRetention(
                session,
              ),
        ),
      },
    );
    connectors['agentAccess'] = _i1.EndpointConnector(
      name: 'agentAccess',
      endpoint: endpoints['agentAccess']!,
      methodConnectors: {
        'createToken': _i1.MethodConnector(
          name: 'createToken',
          params: {
            'kind': _i1.ParameterDescription(
              name: 'kind',
              type: _i1.getType<_i16.AgentKind>(),
              nullable: false,
            ),
            'label': _i1.ParameterDescription(
              name: 'label',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'days': _i1.ParameterDescription(
              name: 'days',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['agentAccess'] as _i5.AgentAccessEndpoint)
                  .createToken(
                    session,
                    params['kind'],
                    params['label'],
                    params['days'],
                  ),
        ),
        'myTokens': _i1.MethodConnector(
          name: 'myTokens',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['agentAccess'] as _i5.AgentAccessEndpoint)
                  .myTokens(session),
        ),
        'revokeToken': _i1.MethodConnector(
          name: 'revokeToken',
          params: {
            'id': _i1.ParameterDescription(
              name: 'id',
              type: _i1.getType<_i1.UuidValue>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['agentAccess'] as _i5.AgentAccessEndpoint)
                  .revokeToken(
                    session,
                    params['id'],
                  ),
        ),
      },
    );
    connectors['claim'] = _i1.EndpointConnector(
      name: 'claim',
      endpoint: endpoints['claim']!,
      methodConnectors: {
        'openClaim': _i1.MethodConnector(
          name: 'openClaim',
          params: {
            'reportId': _i1.ParameterDescription(
              name: 'reportId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'itemId': _i1.ParameterDescription(
              name: 'itemId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['claim'] as _i6.ClaimEndpoint).openClaim(
                session,
                params['reportId'],
                params['itemId'],
              ),
        ),
        'answerChallenge': _i1.MethodConnector(
          name: 'answerChallenge',
          params: {
            'claimId': _i1.ParameterDescription(
              name: 'claimId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'answers': _i1.ParameterDescription(
              name: 'answers',
              type: _i1.getType<List<String>>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['claim'] as _i6.ClaimEndpoint).answerChallenge(
                    session,
                    params['claimId'],
                    params['answers'],
                  ),
        ),
        'addOwnerPhoto': _i1.MethodConnector(
          name: 'addOwnerPhoto',
          params: {
            'claimId': _i1.ParameterDescription(
              name: 'claimId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'photo': _i1.ParameterDescription(
              name: 'photo',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['claim'] as _i6.ClaimEndpoint).addOwnerPhoto(
                    session,
                    params['claimId'],
                    params['photo'],
                  ),
        ),
        'myChallenge': _i1.MethodConnector(
          name: 'myChallenge',
          params: {
            'claimId': _i1.ParameterDescription(
              name: 'claimId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['claim'] as _i6.ClaimEndpoint).myChallenge(
                session,
                params['claimId'],
              ),
        ),
        'myClaims': _i1.MethodConnector(
          name: 'myClaims',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['claim'] as _i6.ClaimEndpoint).myClaims(session),
        ),
        'deskInvites': _i1.MethodConnector(
          name: 'deskInvites',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['claim'] as _i6.ClaimEndpoint).deskInvites(
                session,
              ),
        ),
        'isAdmin': _i1.MethodConnector(
          name: 'isAdmin',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['claim'] as _i6.ClaimEndpoint).isAdmin(session),
        ),
      },
    );
    connectors['desks'] = _i1.EndpointConnector(
      name: 'desks',
      endpoint: endpoints['desks']!,
      methodConnectors: {
        'list': _i1.MethodConnector(
          name: 'list',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['desks'] as _i7.DesksEndpoint).list(session),
        ),
      },
    );
    connectors['googlePlaces'] = _i1.EndpointConnector(
      name: 'googlePlaces',
      endpoint: endpoints['googlePlaces']!,
      methodConnectors: {
        'search': _i1.MethodConnector(
          name: 'search',
          params: {
            'input': _i1.ParameterDescription(
              name: 'input',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['googlePlaces'] as _i8.GooglePlacesEndpoint)
                  .search(
                    session,
                    params['input'],
                  ),
        ),
        'getDetails': _i1.MethodConnector(
          name: 'getDetails',
          params: {
            'placeId': _i1.ParameterDescription(
              name: 'placeId',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['googlePlaces'] as _i8.GooglePlacesEndpoint)
                  .getDetails(
                    session,
                    params['placeId'],
                  ),
        ),
      },
    );
    connectors['intake'] = _i1.EndpointConnector(
      name: 'intake',
      endpoint: endpoints['intake']!,
      methodConnectors: {
        'submitFound': _i1.MethodConnector(
          name: 'submitFound',
          params: {
            'photos': _i1.ParameterDescription(
              name: 'photos',
              type: _i1.getType<List<String>>(),
              nullable: false,
            ),
            'category': _i1.ParameterDescription(
              name: 'category',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'flags': _i1.ParameterDescription(
              name: 'flags',
              type: _i1.getType<List<_i17.IntakeFlag>>(),
              nullable: false,
            ),
            'location': _i1.ParameterDescription(
              name: 'location',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'intakeMillis': _i1.ParameterDescription(
              name: 'intakeMillis',
              type: _i1.getType<int?>(),
              nullable: true,
            ),
            'contentsPhoto': _i1.ParameterDescription(
              name: 'contentsPhoto',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
            'finderNote': _i1.ParameterDescription(
              name: 'finderNote',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
            'finderEmail': _i1.ParameterDescription(
              name: 'finderEmail',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['intake'] as _i9.IntakeEndpoint).submitFound(
                    session,
                    photos: params['photos'],
                    category: params['category'],
                    flags: params['flags'],
                    location: params['location'],
                    intakeMillis: params['intakeMillis'],
                    contentsPhoto: params['contentsPhoto'],
                    finderNote: params['finderNote'],
                    finderEmail: params['finderEmail'],
                  ),
        ),
      },
    );
    connectors['items'] = _i1.EndpointConnector(
      name: 'items',
      endpoint: endpoints['items']!,
      methodConnectors: {
        'getById': _i1.MethodConnector(
          name: 'getById',
          params: {
            'id': _i1.ParameterDescription(
              name: 'id',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['items'] as _i10.ItemsEndpoint).getById(
                session,
                params['id'],
              ),
        ),
      },
    );
    connectors['notices'] = _i1.EndpointConnector(
      name: 'notices',
      endpoint: endpoints['notices']!,
      methodConnectors: {
        'mine': _i1.MethodConnector(
          name: 'mine',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['notices'] as _i11.NoticesEndpoint).mine(session),
        ),
        'unreadCount': _i1.MethodConnector(
          name: 'unreadCount',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['notices'] as _i11.NoticesEndpoint)
                  .unreadCount(session),
        ),
        'markRead': _i1.MethodConnector(
          name: 'markRead',
          params: {
            'ids': _i1.ParameterDescription(
              name: 'ids',
              type: _i1.getType<List<int>>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['notices'] as _i11.NoticesEndpoint).markRead(
                    session,
                    params['ids'],
                  ),
        ),
        'markAllRead': _i1.MethodConnector(
          name: 'markAllRead',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['notices'] as _i11.NoticesEndpoint)
                  .markAllRead(session),
        ),
        'watch': _i1.MethodStreamConnector(
          name: 'watch',
          params: {},
          streamParams: {},
          returnType: _i1.MethodStreamReturnType.streamType,
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
                Map<String, Stream> streamParams,
              ) =>
                  (endpoints['notices'] as _i11.NoticesEndpoint).watch(session),
        ),
      },
    );
    connectors['searchAgent'] = _i1.EndpointConnector(
      name: 'searchAgent',
      endpoint: endpoints['searchAgent']!,
      methodConnectors: {
        'findItems': _i1.MethodConnector(
          name: 'findItems',
          params: {
            'text': _i1.ParameterDescription(
              name: 'text',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'fields': _i1.ParameterDescription(
              name: 'fields',
              type: _i1.getType<List<_i18.LossField>>(),
              nullable: false,
            ),
            'lostAt': _i1.ParameterDescription(
              name: 'lostAt',
              type: _i1.getType<DateTime?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['searchAgent'] as _i12.SearchAgentEndpoint)
                  .findItems(
                    session,
                    params['text'],
                    params['fields'],
                    params['lostAt'],
                  ),
        ),
        'searchAgain': _i1.MethodConnector(
          name: 'searchAgain',
          params: {
            'reportId': _i1.ParameterDescription(
              name: 'reportId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['searchAgent'] as _i12.SearchAgentEndpoint)
                  .searchAgain(
                    session,
                    params['reportId'],
                  ),
        ),
        'myReports': _i1.MethodConnector(
          name: 'myReports',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['searchAgent'] as _i12.SearchAgentEndpoint)
                  .myReports(session),
        ),
      },
    );
    connectors['search'] = _i1.EndpointConnector(
      name: 'search',
      endpoint: endpoints['search']!,
      methodConnectors: {
        'fileLossReport': _i1.MethodConnector(
          name: 'fileLossReport',
          params: {
            'text': _i1.ParameterDescription(
              name: 'text',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'fields': _i1.ParameterDescription(
              name: 'fields',
              type: _i1.getType<List<_i18.LossField>>(),
              nullable: false,
            ),
            'photo': _i1.ParameterDescription(
              name: 'photo',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
            'lostAt': _i1.ParameterDescription(
              name: 'lostAt',
              type: _i1.getType<DateTime?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['search'] as _i13.SearchEndpoint).fileLossReport(
                    session,
                    text: params['text'],
                    fields: params['fields'],
                    photo: params['photo'],
                    lostAt: params['lostAt'],
                  ),
        ),
        'searchAgain': _i1.MethodConnector(
          name: 'searchAgain',
          params: {
            'reportId': _i1.ParameterDescription(
              name: 'reportId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['search'] as _i13.SearchEndpoint).searchAgain(
                    session,
                    params['reportId'],
                  ),
        ),
        'myLossReports': _i1.MethodConnector(
          name: 'myLossReports',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['search'] as _i13.SearchEndpoint)
                  .myLossReports(session),
        ),
        'closeLossReport': _i1.MethodConnector(
          name: 'closeLossReport',
          params: {
            'reportId': _i1.ParameterDescription(
              name: 'reportId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['search'] as _i13.SearchEndpoint).closeLossReport(
                    session,
                    params['reportId'],
                  ),
        ),
      },
    );
    connectors['staffAgent'] = _i1.EndpointConnector(
      name: 'staffAgent',
      endpoint: endpoints['staffAgent']!,
      methodConnectors: {
        'overview': _i1.MethodConnector(
          name: 'overview',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['staffAgent'] as _i14.StaffAgentEndpoint)
                  .overview(session),
        ),
        'items': _i1.MethodConnector(
          name: 'items',
          params: {
            'filter': _i1.ParameterDescription(
              name: 'filter',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['staffAgent'] as _i14.StaffAgentEndpoint).items(
                    session,
                    params['filter'],
                  ),
        ),
        'item': _i1.MethodConnector(
          name: 'item',
          params: {
            'itemId': _i1.ParameterDescription(
              name: 'itemId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['staffAgent'] as _i14.StaffAgentEndpoint).item(
                    session,
                    params['itemId'],
                  ),
        ),
        'claimQueue': _i1.MethodConnector(
          name: 'claimQueue',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['staffAgent'] as _i14.StaffAgentEndpoint)
                  .claimQueue(session),
        ),
        'claimStatus': _i1.MethodConnector(
          name: 'claimStatus',
          params: {
            'claimId': _i1.ParameterDescription(
              name: 'claimId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['staffAgent'] as _i14.StaffAgentEndpoint)
                  .claimStatus(
                    session,
                    params['claimId'],
                  ),
        ),
        'setBin': _i1.MethodConnector(
          name: 'setBin',
          params: {
            'itemId': _i1.ParameterDescription(
              name: 'itemId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'bin': _i1.ParameterDescription(
              name: 'bin',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['staffAgent'] as _i14.StaffAgentEndpoint).setBin(
                    session,
                    params['itemId'],
                    params['bin'],
                  ),
        ),
        'retryListing': _i1.MethodConnector(
          name: 'retryListing',
          params: {
            'itemId': _i1.ParameterDescription(
              name: 'itemId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['staffAgent'] as _i14.StaffAgentEndpoint)
                  .retryListing(
                    session,
                    params['itemId'],
                  ),
        ),
        'closeUnansweredClaim': _i1.MethodConnector(
          name: 'closeUnansweredClaim',
          params: {
            'claimId': _i1.ParameterDescription(
              name: 'claimId',
              type: _i1.getType<int>(),
              nullable: false,
            ),
            'reason': _i1.ParameterDescription(
              name: 'reason',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['staffAgent'] as _i14.StaffAgentEndpoint)
                  .closeUnansweredClaim(
                    session,
                    params['claimId'],
                    params['reason'],
                  ),
        ),
      },
    );
    connectors['userProfile'] = _i1.EndpointConnector(
      name: 'userProfile',
      endpoint: endpoints['userProfile']!,
      methodConnectors: {
        'getMyProfile': _i1.MethodConnector(
          name: 'getMyProfile',
          params: {},
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['userProfile'] as _i15.UserProfileEndpoint)
                  .getMyProfile(session),
        ),
        'upsertMyProfile': _i1.MethodConnector(
          name: 'upsertMyProfile',
          params: {
            'name': _i1.ParameterDescription(
              name: 'name',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'fullAddress': _i1.ParameterDescription(
              name: 'fullAddress',
              type: _i1.getType<String?>(),
              nullable: true,
            ),
            'city': _i1.ParameterDescription(
              name: 'city',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'state': _i1.ParameterDescription(
              name: 'state',
              type: _i1.getType<String>(),
              nullable: false,
            ),
            'country': _i1.ParameterDescription(
              name: 'country',
              type: _i1.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _i1.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['userProfile'] as _i15.UserProfileEndpoint)
                  .upsertMyProfile(
                    session,
                    name: params['name'],
                    fullAddress: params['fullAddress'],
                    city: params['city'],
                    state: params['state'],
                    country: params['country'],
                  ),
        ),
      },
    );
    modules['serverpod_auth_idp'] = _i19.Endpoints()
      ..initializeEndpoints(server);
    modules['serverpod_auth_core'] = _i20.Endpoints()
      ..initializeEndpoints(server);
  }
}
