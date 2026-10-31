BEGIN;

--
-- Guard (hand-added): the old claims table was never written by the server,
-- so it should be empty. If it holds rows, stop instead of dropping them.
--
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM "claims") THEN
        RAISE EXCEPTION 'claims has rows: move them to the new model by hand before running this migration';
    END IF;
END $$;

--
-- ACTION CREATE TABLE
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
-- ACTION CREATE TABLE
--
CREATE TABLE "challenge" (
    "id" bigserial PRIMARY KEY,
    "claimId" bigint NOT NULL,
    "featureKeys" json NOT NULL,
    "questions" json NOT NULL,
    "required" bigint NOT NULL,
    "unverifiable" boolean NOT NULL,
    "answers" json,
    "results" json,
    "gradeModel" text,
    "gradePrompt" text,
    "answeredAt" timestamp without time zone
);

-- Indexes
CREATE UNIQUE INDEX "challenge_claim_idx" ON "challenge" USING btree ("claimId");

--
-- ACTION CREATE TABLE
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
-- ACTION DROP TABLE
--
DROP TABLE "claims" CASCADE;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "claims" (
    "id" bigserial PRIMARY KEY,
    "itemId" bigint NOT NULL,
    "reportId" bigint NOT NULL,
    "claimantId" uuid NOT NULL,
    "openedAt" timestamp without time zone NOT NULL,
    "status" text NOT NULL,
    "reportPredatesListing" boolean NOT NULL,
    "retryAllowed" boolean NOT NULL
);

-- Indexes
CREATE INDEX "claims_item_idx" ON "claims" USING btree ("itemId");
CREATE INDEX "claims_claimant_idx" ON "claims" USING btree ("claimantId");

--
-- ACTION ALTER TABLE
--
ALTER TABLE "item_sealed" ADD COLUMN "contentsImageKey" text;
ALTER TABLE "item_sealed" ADD COLUMN "contentsInside" json;
--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "challenge"
    ADD CONSTRAINT "challenge_fk_0"
    FOREIGN KEY("claimId")
    REFERENCES "claims"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "claim_decision"
    ADD CONSTRAINT "claim_decision_fk_0"
    FOREIGN KEY("claimId")
    REFERENCES "claims"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "claims"
    ADD CONSTRAINT "claims_fk_0"
    FOREIGN KEY("itemId")
    REFERENCES "items"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "claims"
    ADD CONSTRAINT "claims_fk_1"
    FOREIGN KEY("reportId")
    REFERENCES "loss_report"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR lost_and_found
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('lost_and_found', '20261031193120485-claims-and-release', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261031193120485-claims-and-release', "timestamp" = now();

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
