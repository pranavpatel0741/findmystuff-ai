BEGIN;

--
-- ACTION CREATE TABLE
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
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "photo_check"
    ADD CONSTRAINT "photo_check_fk_0"
    FOREIGN KEY("claimId")
    REFERENCES "claims"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR lost_and_found
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('lost_and_found', '20261104154058171-owner-photo-check', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261104154058171-owner-photo-check', "timestamp" = now();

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
