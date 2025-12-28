BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "claims" (
    "id" bigserial PRIMARY KEY,
    "itemId" bigint NOT NULL,
    "claimerId" bigint NOT NULL,
    "status" text NOT NULL,
    "notes" text NOT NULL,
    "description" text,
    "proofPhotos" json,
    "contactEmail" text,
    "contactPhone" text,
    "rejectionReason" text,
    "createdAt" timestamp without time zone,
    "updatedAt" timestamp without time zone
);

-- Indexes
CREATE INDEX "claims_item_idx" ON "claims" USING btree ("itemId");
CREATE INDEX "claims_claimer_idx" ON "claims" USING btree ("claimerId");
CREATE INDEX "claims_status_idx" ON "claims" USING btree ("status");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "items" (
    "id" bigserial PRIMARY KEY,
    "type" text NOT NULL,
    "title" text NOT NULL,
    "description" text NOT NULL,
    "category" text NOT NULL,
    "location" text NOT NULL,
    "dateLostFound" timestamp without time zone NOT NULL,
    "status" text NOT NULL,
    "reporterId" bigint NOT NULL,
    "createdAt" timestamp without time zone,
    "updatedAt" timestamp without time zone
);

-- Indexes
CREATE INDEX "items_type_idx" ON "items" USING btree ("type");
CREATE INDEX "items_status_idx" ON "items" USING btree ("status");
CREATE INDEX "items_reporter_idx" ON "items" USING btree ("reporterId");
CREATE INDEX "items_created_idx" ON "items" USING btree ("createdAt");

--
-- ACTION CREATE TABLE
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
-- MIGRATION VERSION FOR lost_and_found
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('lost_and_found', '20251228200736492', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20251228200736492', "timestamp" = now();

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
