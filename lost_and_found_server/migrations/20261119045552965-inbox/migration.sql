BEGIN;

--
-- ACTION CREATE TABLE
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
