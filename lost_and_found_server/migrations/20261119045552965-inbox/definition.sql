BEGIN;

--
-- Function: gen_random_uuid_v7()
-- Source: https://gist.github.com/kjmph/5bd772b2c2df145aa645b837da7eca74
-- License: MIT (copyright notice included on the generator source code).
--
create or replace function gen_random_uuid_v7()
returns uuid
as $$
begin
  -- use random v4 uuid as starting point (which has the same variant we need)
  -- then overlay timestamp
  -- then set version 7 by flipping the 2 and 1 bit in the version 4 string
  return encode(
    set_bit(
      set_bit(
        overlay(uuid_send(gen_random_uuid())
                placing substring(int8send(floor(extract(epoch from clock_timestamp()) * 1000)::bigint) from 3)
                from 1 for 6
        ),
        52, 1
      ),
      53, 1
    ),
    'hex')::uuid;
end
$$
language plpgsql
volatile;

--
-- Class AuditLog as table audit_log
--
CREATE TABLE "audit_log" (
    "id" bigserial PRIMARY KEY,
    "entity" text NOT NULL,
    "entityId" bigint NOT NULL,
    "fromState" text,
    "toState" text NOT NULL,
    "actor" uuid,
    "at" timestamp without time zone NOT NULL,
    "reason" text
);

-- Indexes
CREATE INDEX "audit_log_entity_idx" ON "audit_log" USING btree ("entity", "entityId");

--
-- Class Challenge as table challenge
--
CREATE TABLE "challenge" (
    "id" bigserial PRIMARY KEY,
    "claimId" bigint NOT NULL,
    "featureKeys" json NOT NULL,
    "questions" json NOT NULL,
    "sealedDetails" json,
    "detailSources" json,
    "selection" text,
    "required" bigint NOT NULL,
    "unverifiable" boolean NOT NULL,
    "answers" json,
    "results" json,
    "gradeModel" text,
    "gradePrompt" text,
    "gradeSkills" json,
    "answeredAt" timestamp without time zone
);

-- Indexes
CREATE UNIQUE INDEX "challenge_claim_idx" ON "challenge" USING btree ("claimId");

--
-- Class ClaimDecision as table claim_decision
--
CREATE TABLE "claim_decision" (
    "id" bigserial PRIMARY KEY,
    "claimId" bigint NOT NULL,
    "signerId" uuid NOT NULL,
    "signedAt" timestamp without time zone NOT NULL,
    "released" boolean NOT NULL,
    "tier" bigint NOT NULL,
    "possessionProof" boolean NOT NULL,
    "transcript" text NOT NULL,
    "reason" text
);

-- Indexes
CREATE UNIQUE INDEX "claim_decision_claim_idx" ON "claim_decision" USING btree ("claimId");

--
-- Class Claim as table claims
--
CREATE TABLE "claims" (
    "id" bigserial PRIMARY KEY,
    "itemId" bigint NOT NULL,
    "reportId" bigint NOT NULL,
    "claimantId" uuid NOT NULL,
    "openedAt" timestamp without time zone NOT NULL,
    "status" text NOT NULL,
    "reportPredatesListing" boolean NOT NULL,
    "retryAllowed" boolean NOT NULL,
    "pickupCode" text,
    "collectBy" timestamp without time zone,
    "collectedAt" timestamp without time zone,
    "handedOverBy" uuid,
    "pickupRemindedAt" timestamp without time zone,
    "endedBecause" text
);

-- Indexes
CREATE INDEX "claims_item_idx" ON "claims" USING btree ("itemId");
CREATE INDEX "claims_claimant_idx" ON "claims" USING btree ("claimantId");

--
-- Class Desk as table desk
--
CREATE TABLE "desk" (
    "id" bigserial PRIMARY KEY,
    "name" text NOT NULL,
    "active" boolean NOT NULL,
    "location" text,
    "hours" text
);

-- Indexes
CREATE UNIQUE INDEX "desk_name_idx" ON "desk" USING btree ("name");

--
-- Class DeskInvite as table desk_invite
--
CREATE TABLE "desk_invite" (
    "id" bigserial PRIMARY KEY,
    "reportId" bigint NOT NULL,
    "itemId" bigint NOT NULL,
    "deskId" bigint NOT NULL,
    "invitedBy" uuid NOT NULL,
    "invitedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "desk_invite_report_item_idx" ON "desk_invite" USING btree ("reportId", "itemId");

--
-- Class DeskStaff as table desk_staff
--
CREATE TABLE "desk_staff" (
    "id" bigserial PRIMARY KEY,
    "deskId" bigint NOT NULL,
    "authUserId" uuid NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "desk_staff_user_idx" ON "desk_staff" USING btree ("authUserId");

--
-- Class InPersonReturn as table in_person_return
--
CREATE TABLE "in_person_return" (
    "id" bigserial PRIMARY KEY,
    "itemId" bigint NOT NULL,
    "deskId" bigint NOT NULL,
    "handedOverBy" uuid NOT NULL,
    "ownerName" text NOT NULL,
    "ownerContact" text,
    "described" text NOT NULL,
    "at" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "in_person_return_item_idx" ON "in_person_return" USING btree ("itemId");

--
-- Class ItemPublic as table item_public
--
CREATE TABLE "item_public" (
    "id" bigserial PRIMARY KEY,
    "itemId" bigint NOT NULL,
    "blurredImageKey" text,
    "coarseAttrs" json NOT NULL,
    "intakeDate" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "item_public_item_id_idx" ON "item_public" USING btree ("itemId");

--
-- Class ItemSealed as table item_sealed
--
CREATE TABLE "item_sealed" (
    "id" bigserial PRIMARY KEY,
    "itemId" bigint NOT NULL,
    "sharpImageKeys" json,
    "contentsImageKey" text,
    "contentsInside" json,
    "contentsPrompt" text,
    "finderNote" text,
    "finderEmail" text,
    "attributes" text,
    "visionModel" text,
    "visionPrompt" text,
    "visionSkill" text,
    "detailChecks" json,
    "checkModel" text,
    "checkPrompt" text,
    "piiFrames" json,
    "unverifiable" boolean,
    "embedding" json,
    "imageEmbedding" json,
    "embeddingModel" text
);

-- Indexes
CREATE UNIQUE INDEX "item_sealed_item_id_idx" ON "item_sealed" USING btree ("itemId");

--
-- Class Item as table items
--
CREATE TABLE "items" (
    "id" bigserial PRIMARY KEY,
    "type" text NOT NULL,
    "title" text NOT NULL,
    "description" text NOT NULL,
    "category" text NOT NULL,
    "location" text NOT NULL,
    "bin" text,
    "dateLostFound" timestamp without time zone NOT NULL,
    "status" text NOT NULL,
    "reporterId" uuid,
    "deskId" bigint,
    "flags" json,
    "intakeMillis" bigint,
    "firstPublicVisibility" timestamp without time zone,
    "purgedAt" timestamp without time zone,
    "createdAt" timestamp without time zone,
    "updatedAt" timestamp without time zone
);

-- Indexes
CREATE INDEX "items_type_idx" ON "items" USING btree ("type");
CREATE INDEX "items_status_idx" ON "items" USING btree ("status");
CREATE INDEX "items_reporter_idx" ON "items" USING btree ("reporterId");
CREATE INDEX "items_created_idx" ON "items" USING btree ("createdAt");

--
-- Class LossReport as table loss_report
--
CREATE TABLE "loss_report" (
    "id" bigserial PRIMARY KEY,
    "userId" uuid NOT NULL,
    "text" text NOT NULL,
    "fields" json NOT NULL,
    "lostAt" timestamp without time zone,
    "filedAt" timestamp without time zone NOT NULL,
    "state" text NOT NULL,
    "alertedAt" timestamp without time zone,
    "closedAt" timestamp without time zone,
    "purgedAt" timestamp without time zone,
    "photoKey" text,
    "textVector" json,
    "imageVector" json,
    "embeddingModel" text
);

-- Indexes
CREATE INDEX "loss_report_user_idx" ON "loss_report" USING btree ("userId");

--
-- Class MatchConfirmation as table match_confirmations
--
CREATE TABLE "match_confirmations" (
    "id" bigserial PRIMARY KEY,
    "lostItemId" bigint NOT NULL,
    "foundItemId" bigint NOT NULL,
    "loserUserId" bigint NOT NULL,
    "finderUserId" bigint NOT NULL,
    "matchRequestId" bigint,
    "confirmedAt" timestamp without time zone NOT NULL,
    "notes" text
);

-- Indexes
CREATE INDEX "match_confirmations_lost_item_idx" ON "match_confirmations" USING btree ("lostItemId");
CREATE INDEX "match_confirmations_found_item_idx" ON "match_confirmations" USING btree ("foundItemId");

--
-- Class Notice as table notice
--
CREATE TABLE "notice" (
    "id" bigserial PRIMARY KEY,
    "userId" uuid NOT NULL,
    "kind" text NOT NULL,
    "title" text NOT NULL,
    "body" text NOT NULL,
    "itemId" bigint,
    "claimId" bigint,
    "reportId" bigint,
    "dedupeKey" text,
    "at" timestamp without time zone NOT NULL,
    "readAt" timestamp without time zone
);

-- Indexes
CREATE INDEX "notice_user_idx" ON "notice" USING btree ("userId", "at");
CREATE UNIQUE INDEX "notice_dedupe_idx" ON "notice" USING btree ("userId", "dedupeKey");

--
-- Class PhotoCheck as table photo_check
--
CREATE TABLE "photo_check" (
    "id" bigserial PRIMARY KEY,
    "claimId" bigint NOT NULL,
    "photoKey" text,
    "takenAt" timestamp without time zone,
    "addedAt" timestamp without time zone NOT NULL,
    "status" text NOT NULL,
    "details" json,
    "results" json,
    "model" text,
    "prompt" text,
    "checkedAt" timestamp without time zone,
    "purgedAt" timestamp without time zone
);

-- Indexes
CREATE UNIQUE INDEX "photo_check_claim_idx" ON "photo_check" USING btree ("claimId");

--
-- Class ReportAlert as table report_alert
--
CREATE TABLE "report_alert" (
    "id" bigserial PRIMARY KEY,
    "reportId" bigint NOT NULL,
    "itemId" bigint NOT NULL,
    "at" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "report_alert_report_item_idx" ON "report_alert" USING btree ("reportId", "itemId");

--
-- Class ResultSet as table result_set
--
CREATE TABLE "result_set" (
    "id" bigserial PRIMARY KEY,
    "reportId" bigint NOT NULL,
    "shownAt" timestamp without time zone NOT NULL,
    "itemIds" json NOT NULL,
    "scores" json,
    "cutoff" double precision,
    "matchRule" text,
    "skippedItemIds" json,
    "droppedByKind" json
);

-- Indexes
CREATE INDEX "result_set_report_idx" ON "result_set" USING btree ("reportId");

--
-- Class StaffDetail as table staff_detail
--
CREATE TABLE "staff_detail" (
    "id" bigserial PRIMARY KEY,
    "itemId" bigint NOT NULL,
    "kind" text NOT NULL,
    "detail" text NOT NULL,
    "addedBy" uuid NOT NULL,
    "addedByEmail" text NOT NULL,
    "addedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "staff_detail_item_idx" ON "staff_detail" USING btree ("itemId");

--
-- Class UserProfile as table user_profile
--
CREATE TABLE "user_profile" (
    "id" bigserial PRIMARY KEY,
    "authUserId" uuid NOT NULL,
    "name" text NOT NULL,
    "fullAddress" text,
    "city" text NOT NULL,
    "state" text NOT NULL,
    "country" text NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "user_profile_auth_user_id_unique" ON "user_profile" USING btree ("authUserId");

--
-- Class CloudStorageEntry as table serverpod_cloud_storage
--
CREATE TABLE "serverpod_cloud_storage" (
    "id" bigserial PRIMARY KEY,
    "storageId" text NOT NULL,
    "path" text NOT NULL,
    "addedTime" timestamp without time zone NOT NULL,
    "expiration" timestamp without time zone,
    "byteData" bytea NOT NULL,
    "verified" boolean NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_cloud_storage_path_idx" ON "serverpod_cloud_storage" USING btree ("storageId", "path");
CREATE INDEX "serverpod_cloud_storage_expiration" ON "serverpod_cloud_storage" USING btree ("expiration");

--
-- Class CloudStorageDirectUploadEntry as table serverpod_cloud_storage_direct_upload
--
CREATE TABLE "serverpod_cloud_storage_direct_upload" (
    "id" bigserial PRIMARY KEY,
    "storageId" text NOT NULL,
    "path" text NOT NULL,
    "expiration" timestamp without time zone NOT NULL,
    "authKey" text NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_cloud_storage_direct_upload_storage_path" ON "serverpod_cloud_storage_direct_upload" USING btree ("storageId", "path");

--
-- Class FutureCallEntry as table serverpod_future_call
--
CREATE TABLE "serverpod_future_call" (
    "id" bigserial PRIMARY KEY,
    "name" text NOT NULL,
    "time" timestamp without time zone NOT NULL,
    "serializedObject" text,
    "serverId" text NOT NULL,
    "identifier" text
);

-- Indexes
CREATE INDEX "serverpod_future_call_time_idx" ON "serverpod_future_call" USING btree ("time");
CREATE INDEX "serverpod_future_call_serverId_idx" ON "serverpod_future_call" USING btree ("serverId");
CREATE INDEX "serverpod_future_call_identifier_idx" ON "serverpod_future_call" USING btree ("identifier");

--
-- Class ServerHealthConnectionInfo as table serverpod_health_connection_info
--
CREATE TABLE "serverpod_health_connection_info" (
    "id" bigserial PRIMARY KEY,
    "serverId" text NOT NULL,
    "timestamp" timestamp without time zone NOT NULL,
    "active" bigint NOT NULL,
    "closing" bigint NOT NULL,
    "idle" bigint NOT NULL,
    "granularity" bigint NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_health_connection_info_timestamp_idx" ON "serverpod_health_connection_info" USING btree ("timestamp", "serverId", "granularity");

--
-- Class ServerHealthMetric as table serverpod_health_metric
--
CREATE TABLE "serverpod_health_metric" (
    "id" bigserial PRIMARY KEY,
    "name" text NOT NULL,
    "serverId" text NOT NULL,
    "timestamp" timestamp without time zone NOT NULL,
    "isHealthy" boolean NOT NULL,
    "value" double precision NOT NULL,
    "granularity" bigint NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_health_metric_timestamp_idx" ON "serverpod_health_metric" USING btree ("timestamp", "serverId", "name", "granularity");

--
-- Class LogEntry as table serverpod_log
--
CREATE TABLE "serverpod_log" (
    "id" bigserial PRIMARY KEY,
    "sessionLogId" bigint NOT NULL,
    "messageId" bigint,
    "reference" text,
    "serverId" text NOT NULL,
    "time" timestamp without time zone NOT NULL,
    "logLevel" bigint NOT NULL,
    "message" text NOT NULL,
    "error" text,
    "stackTrace" text,
    "order" bigint NOT NULL
);

-- Indexes
CREATE INDEX "serverpod_log_sessionLogId_idx" ON "serverpod_log" USING btree ("sessionLogId");

--
-- Class MessageLogEntry as table serverpod_message_log
--
CREATE TABLE "serverpod_message_log" (
    "id" bigserial PRIMARY KEY,
    "sessionLogId" bigint NOT NULL,
    "serverId" text NOT NULL,
    "messageId" bigint NOT NULL,
    "endpoint" text NOT NULL,
    "messageName" text NOT NULL,
    "duration" double precision NOT NULL,
    "error" text,
    "stackTrace" text,
    "slow" boolean NOT NULL,
    "order" bigint NOT NULL
);

--
-- Class MethodInfo as table serverpod_method
--
CREATE TABLE "serverpod_method" (
    "id" bigserial PRIMARY KEY,
    "endpoint" text NOT NULL,
    "method" text NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_method_endpoint_method_idx" ON "serverpod_method" USING btree ("endpoint", "method");

--
-- Class DatabaseMigrationVersion as table serverpod_migrations
--
CREATE TABLE "serverpod_migrations" (
    "id" bigserial PRIMARY KEY,
    "module" text NOT NULL,
    "version" text NOT NULL,
    "timestamp" timestamp without time zone
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_migrations_ids" ON "serverpod_migrations" USING btree ("module");

--
-- Class QueryLogEntry as table serverpod_query_log
--
CREATE TABLE "serverpod_query_log" (
    "id" bigserial PRIMARY KEY,
    "serverId" text NOT NULL,
    "sessionLogId" bigint NOT NULL,
    "messageId" bigint,
    "query" text NOT NULL,
    "duration" double precision NOT NULL,
    "numRows" bigint,
    "error" text,
    "stackTrace" text,
    "slow" boolean NOT NULL,
    "order" bigint NOT NULL
);

-- Indexes
CREATE INDEX "serverpod_query_log_sessionLogId_idx" ON "serverpod_query_log" USING btree ("sessionLogId");

--
-- Class ReadWriteTestEntry as table serverpod_readwrite_test
--
CREATE TABLE "serverpod_readwrite_test" (
    "id" bigserial PRIMARY KEY,
    "number" bigint NOT NULL
);

--
-- Class RuntimeSettings as table serverpod_runtime_settings
--
CREATE TABLE "serverpod_runtime_settings" (
    "id" bigserial PRIMARY KEY,
    "logSettings" json NOT NULL,
    "logSettingsOverrides" json NOT NULL,
    "logServiceCalls" boolean NOT NULL,
    "logMalformedCalls" boolean NOT NULL
);

--
-- Class SessionLogEntry as table serverpod_session_log
--
CREATE TABLE "serverpod_session_log" (
    "id" bigserial PRIMARY KEY,
    "serverId" text NOT NULL,
    "time" timestamp without time zone NOT NULL,
    "module" text,
    "endpoint" text,
    "method" text,
    "duration" double precision,
    "numQueries" bigint,
    "slow" boolean,
    "error" text,
    "stackTrace" text,
    "authenticatedUserId" bigint,
    "userId" text,
    "isOpen" boolean,
    "touched" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "serverpod_session_log_serverid_idx" ON "serverpod_session_log" USING btree ("serverId");
CREATE INDEX "serverpod_session_log_touched_idx" ON "serverpod_session_log" USING btree ("touched");
CREATE INDEX "serverpod_session_log_isopen_idx" ON "serverpod_session_log" USING btree ("isOpen");

--
-- Class AppleAccount as table serverpod_auth_idp_apple_account
--
CREATE TABLE "serverpod_auth_idp_apple_account" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "userIdentifier" text NOT NULL,
    "refreshToken" text NOT NULL,
    "refreshTokenRequestedWithBundleIdentifier" boolean NOT NULL,
    "lastRefreshedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "authUserId" uuid NOT NULL,
    "createdAt" timestamp without time zone NOT NULL,
    "email" text,
    "isEmailVerified" boolean,
    "isPrivateEmail" boolean,
    "firstName" text,
    "lastName" text
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_auth_apple_account_identifier" ON "serverpod_auth_idp_apple_account" USING btree ("userIdentifier");

--
-- Class EmailAccount as table serverpod_auth_idp_email_account
--
CREATE TABLE "serverpod_auth_idp_email_account" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "authUserId" uuid NOT NULL,
    "createdAt" timestamp without time zone NOT NULL,
    "email" text NOT NULL,
    "passwordHash" text NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_auth_idp_email_account_email" ON "serverpod_auth_idp_email_account" USING btree ("email");

--
-- Class EmailAccountPasswordResetRequest as table serverpod_auth_idp_email_account_password_reset_request
--
CREATE TABLE "serverpod_auth_idp_email_account_password_reset_request" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "emailAccountId" uuid NOT NULL,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "challengeId" uuid NOT NULL,
    "setPasswordChallengeId" uuid
);

--
-- Class EmailAccountRequest as table serverpod_auth_idp_email_account_request
--
CREATE TABLE "serverpod_auth_idp_email_account_request" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "email" text NOT NULL,
    "challengeId" uuid NOT NULL,
    "createAccountChallengeId" uuid
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_auth_idp_email_account_request_email" ON "serverpod_auth_idp_email_account_request" USING btree ("email");

--
-- Class GoogleAccount as table serverpod_auth_idp_google_account
--
CREATE TABLE "serverpod_auth_idp_google_account" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "authUserId" uuid NOT NULL,
    "created" timestamp without time zone NOT NULL,
    "email" text NOT NULL,
    "userIdentifier" text NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_auth_google_account_user_identifier" ON "serverpod_auth_idp_google_account" USING btree ("userIdentifier");

--
-- Class PasskeyAccount as table serverpod_auth_idp_passkey_account
--
CREATE TABLE "serverpod_auth_idp_passkey_account" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "authUserId" uuid NOT NULL,
    "createdAt" timestamp without time zone NOT NULL,
    "keyId" bytea NOT NULL,
    "keyIdBase64" text NOT NULL,
    "clientDataJSON" bytea NOT NULL,
    "attestationObject" bytea NOT NULL,
    "originalChallenge" bytea NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_auth_idp_passkey_account_key_id_base64" ON "serverpod_auth_idp_passkey_account" USING btree ("keyIdBase64");

--
-- Class PasskeyChallenge as table serverpod_auth_idp_passkey_challenge
--
CREATE TABLE "serverpod_auth_idp_passkey_challenge" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "createdAt" timestamp without time zone NOT NULL,
    "challenge" bytea NOT NULL
);

--
-- Class RateLimitedRequestAttempt as table serverpod_auth_idp_rate_limited_request_attempt
--
CREATE TABLE "serverpod_auth_idp_rate_limited_request_attempt" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "domain" text NOT NULL,
    "source" text NOT NULL,
    "nonce" text NOT NULL,
    "ipAddress" text,
    "attemptedAt" timestamp without time zone NOT NULL,
    "extraData" json
);

-- Indexes
CREATE INDEX "serverpod_auth_idp_rate_limited_request_attempt_domain" ON "serverpod_auth_idp_rate_limited_request_attempt" USING btree ("domain");
CREATE INDEX "serverpod_auth_idp_rate_limited_request_attempt_source" ON "serverpod_auth_idp_rate_limited_request_attempt" USING btree ("source");
CREATE INDEX "serverpod_auth_idp_rate_limited_request_attempt_nonce" ON "serverpod_auth_idp_rate_limited_request_attempt" USING btree ("nonce");

--
-- Class SecretChallenge as table serverpod_auth_idp_secret_challenge
--
CREATE TABLE "serverpod_auth_idp_secret_challenge" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "challengeCodeHash" text NOT NULL
);

--
-- Class RefreshToken as table serverpod_auth_core_jwt_refresh_token
--
CREATE TABLE "serverpod_auth_core_jwt_refresh_token" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "authUserId" uuid NOT NULL,
    "scopeNames" json NOT NULL,
    "extraClaims" text,
    "method" text NOT NULL,
    "fixedSecret" bytea NOT NULL,
    "rotatingSecretHash" text NOT NULL,
    "lastUpdatedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE INDEX "serverpod_auth_core_jwt_refresh_token_last_updated_at" ON "serverpod_auth_core_jwt_refresh_token" USING btree ("lastUpdatedAt");

--
-- Class UserProfile as table serverpod_auth_core_profile
--
CREATE TABLE "serverpod_auth_core_profile" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "authUserId" uuid NOT NULL,
    "userName" text,
    "fullName" text,
    "email" text,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "imageId" uuid
);

-- Indexes
CREATE UNIQUE INDEX "serverpod_auth_profile_user_profile_email_auth_user_id" ON "serverpod_auth_core_profile" USING btree ("authUserId");

--
-- Class UserProfileImage as table serverpod_auth_core_profile_image
--
CREATE TABLE "serverpod_auth_core_profile_image" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "userProfileId" uuid NOT NULL,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "storageId" text NOT NULL,
    "path" text NOT NULL,
    "url" text NOT NULL
);

--
-- Class ServerSideSession as table serverpod_auth_core_session
--
CREATE TABLE "serverpod_auth_core_session" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "authUserId" uuid NOT NULL,
    "scopeNames" json NOT NULL,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "lastUsedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expiresAt" timestamp without time zone,
    "expireAfterUnusedFor" bigint,
    "sessionKeyHash" bytea NOT NULL,
    "sessionKeySalt" bytea NOT NULL,
    "method" text NOT NULL
);

--
-- Class AuthUser as table serverpod_auth_core_user
--
CREATE TABLE "serverpod_auth_core_user" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "createdAt" timestamp without time zone NOT NULL,
    "scopeNames" json NOT NULL,
    "blocked" boolean NOT NULL
);

--
-- Foreign relations for "challenge" table
--
ALTER TABLE ONLY "challenge"
    ADD CONSTRAINT "challenge_fk_0"
    FOREIGN KEY("claimId")
    REFERENCES "claims"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "claim_decision" table
--
ALTER TABLE ONLY "claim_decision"
    ADD CONSTRAINT "claim_decision_fk_0"
    FOREIGN KEY("claimId")
    REFERENCES "claims"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "claims" table
--
ALTER TABLE ONLY "claims"
    ADD CONSTRAINT "claims_fk_0"
    FOREIGN KEY("itemId")
    REFERENCES "items"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "claims"
    ADD CONSTRAINT "claims_fk_1"
    FOREIGN KEY("reportId")
    REFERENCES "loss_report"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;

--
-- Foreign relations for "desk_invite" table
--
ALTER TABLE ONLY "desk_invite"
    ADD CONSTRAINT "desk_invite_fk_0"
    FOREIGN KEY("reportId")
    REFERENCES "loss_report"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "desk_invite"
    ADD CONSTRAINT "desk_invite_fk_1"
    FOREIGN KEY("itemId")
    REFERENCES "items"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "desk_invite"
    ADD CONSTRAINT "desk_invite_fk_2"
    FOREIGN KEY("deskId")
    REFERENCES "desk"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;

--
-- Foreign relations for "desk_staff" table
--
ALTER TABLE ONLY "desk_staff"
    ADD CONSTRAINT "desk_staff_fk_0"
    FOREIGN KEY("deskId")
    REFERENCES "desk"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "in_person_return" table
--
ALTER TABLE ONLY "in_person_return"
    ADD CONSTRAINT "in_person_return_fk_0"
    FOREIGN KEY("itemId")
    REFERENCES "items"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "in_person_return"
    ADD CONSTRAINT "in_person_return_fk_1"
    FOREIGN KEY("deskId")
    REFERENCES "desk"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;

--
-- Foreign relations for "item_public" table
--
ALTER TABLE ONLY "item_public"
    ADD CONSTRAINT "item_public_fk_0"
    FOREIGN KEY("itemId")
    REFERENCES "items"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "item_sealed" table
--
ALTER TABLE ONLY "item_sealed"
    ADD CONSTRAINT "item_sealed_fk_0"
    FOREIGN KEY("itemId")
    REFERENCES "items"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "items" table
--
ALTER TABLE ONLY "items"
    ADD CONSTRAINT "items_fk_0"
    FOREIGN KEY("deskId")
    REFERENCES "desk"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;

--
-- Foreign relations for "photo_check" table
--
ALTER TABLE ONLY "photo_check"
    ADD CONSTRAINT "photo_check_fk_0"
    FOREIGN KEY("claimId")
    REFERENCES "claims"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "report_alert" table
--
ALTER TABLE ONLY "report_alert"
    ADD CONSTRAINT "report_alert_fk_0"
    FOREIGN KEY("reportId")
    REFERENCES "loss_report"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "report_alert"
    ADD CONSTRAINT "report_alert_fk_1"
    FOREIGN KEY("itemId")
    REFERENCES "items"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "result_set" table
--
ALTER TABLE ONLY "result_set"
    ADD CONSTRAINT "result_set_fk_0"
    FOREIGN KEY("reportId")
    REFERENCES "loss_report"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "staff_detail" table
--
ALTER TABLE ONLY "staff_detail"
    ADD CONSTRAINT "staff_detail_fk_0"
    FOREIGN KEY("itemId")
    REFERENCES "items"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_log" table
--
ALTER TABLE ONLY "serverpod_log"
    ADD CONSTRAINT "serverpod_log_fk_0"
    FOREIGN KEY("sessionLogId")
    REFERENCES "serverpod_session_log"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_message_log" table
--
ALTER TABLE ONLY "serverpod_message_log"
    ADD CONSTRAINT "serverpod_message_log_fk_0"
    FOREIGN KEY("sessionLogId")
    REFERENCES "serverpod_session_log"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_query_log" table
--
ALTER TABLE ONLY "serverpod_query_log"
    ADD CONSTRAINT "serverpod_query_log_fk_0"
    FOREIGN KEY("sessionLogId")
    REFERENCES "serverpod_session_log"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_auth_idp_apple_account" table
--
ALTER TABLE ONLY "serverpod_auth_idp_apple_account"
    ADD CONSTRAINT "serverpod_auth_idp_apple_account_fk_0"
    FOREIGN KEY("authUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_auth_idp_email_account" table
--
ALTER TABLE ONLY "serverpod_auth_idp_email_account"
    ADD CONSTRAINT "serverpod_auth_idp_email_account_fk_0"
    FOREIGN KEY("authUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_auth_idp_email_account_password_reset_request" table
--
ALTER TABLE ONLY "serverpod_auth_idp_email_account_password_reset_request"
    ADD CONSTRAINT "serverpod_auth_idp_email_account_password_reset_request_fk_0"
    FOREIGN KEY("emailAccountId")
    REFERENCES "serverpod_auth_idp_email_account"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "serverpod_auth_idp_email_account_password_reset_request"
    ADD CONSTRAINT "serverpod_auth_idp_email_account_password_reset_request_fk_1"
    FOREIGN KEY("challengeId")
    REFERENCES "serverpod_auth_idp_secret_challenge"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "serverpod_auth_idp_email_account_password_reset_request"
    ADD CONSTRAINT "serverpod_auth_idp_email_account_password_reset_request_fk_2"
    FOREIGN KEY("setPasswordChallengeId")
    REFERENCES "serverpod_auth_idp_secret_challenge"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_auth_idp_email_account_request" table
--
ALTER TABLE ONLY "serverpod_auth_idp_email_account_request"
    ADD CONSTRAINT "serverpod_auth_idp_email_account_request_fk_0"
    FOREIGN KEY("challengeId")
    REFERENCES "serverpod_auth_idp_secret_challenge"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "serverpod_auth_idp_email_account_request"
    ADD CONSTRAINT "serverpod_auth_idp_email_account_request_fk_1"
    FOREIGN KEY("createAccountChallengeId")
    REFERENCES "serverpod_auth_idp_secret_challenge"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_auth_idp_google_account" table
--
ALTER TABLE ONLY "serverpod_auth_idp_google_account"
    ADD CONSTRAINT "serverpod_auth_idp_google_account_fk_0"
    FOREIGN KEY("authUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_auth_idp_passkey_account" table
--
ALTER TABLE ONLY "serverpod_auth_idp_passkey_account"
    ADD CONSTRAINT "serverpod_auth_idp_passkey_account_fk_0"
    FOREIGN KEY("authUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_auth_core_jwt_refresh_token" table
--
ALTER TABLE ONLY "serverpod_auth_core_jwt_refresh_token"
    ADD CONSTRAINT "serverpod_auth_core_jwt_refresh_token_fk_0"
    FOREIGN KEY("authUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_auth_core_profile" table
--
ALTER TABLE ONLY "serverpod_auth_core_profile"
    ADD CONSTRAINT "serverpod_auth_core_profile_fk_0"
    FOREIGN KEY("authUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "serverpod_auth_core_profile"
    ADD CONSTRAINT "serverpod_auth_core_profile_fk_1"
    FOREIGN KEY("imageId")
    REFERENCES "serverpod_auth_core_profile_image"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_auth_core_profile_image" table
--
ALTER TABLE ONLY "serverpod_auth_core_profile_image"
    ADD CONSTRAINT "serverpod_auth_core_profile_image_fk_0"
    FOREIGN KEY("userProfileId")
    REFERENCES "serverpod_auth_core_profile"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- Foreign relations for "serverpod_auth_core_session" table
--
ALTER TABLE ONLY "serverpod_auth_core_session"
    ADD CONSTRAINT "serverpod_auth_core_session_fk_0"
    FOREIGN KEY("authUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR lost_and_found
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('lost_and_found', '20261119045552965-inbox', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261119045552965-inbox', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20251208110333922-v3-0-0', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20251208110333922-v3-0-0', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20251208110420531-v3-0-0', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20251208110420531-v3-0-0', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20251208110412389-v3-0-0', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20251208110412389-v3-0-0', "timestamp" = now();


COMMIT;
