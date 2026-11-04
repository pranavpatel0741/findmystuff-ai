BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "challenge" ADD COLUMN "sealedDetails" json;
ALTER TABLE "challenge" ADD COLUMN "detailSources" json;
--
-- ACTION ALTER TABLE
--
ALTER TABLE "item_public" ALTER COLUMN "blurredImageKey" DROP NOT NULL;
--
-- ACTION ALTER TABLE
--
ALTER TABLE "item_sealed" ADD COLUMN "finderNote" text;
--
-- ACTION CREATE TABLE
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
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "staff_detail"
    ADD CONSTRAINT "staff_detail_fk_0"
    FOREIGN KEY("itemId")
    REFERENCES "items"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR lost_and_found
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('lost_and_found', '20261102170144999-finder-note', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261102170144999-finder-note', "timestamp" = now();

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
