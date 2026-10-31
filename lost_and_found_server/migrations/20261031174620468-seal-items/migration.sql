BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "item_public" (
    "id" bigserial PRIMARY KEY,
    "itemId" bigint NOT NULL,
    "blurredImageKey" text NOT NULL,
    "coarseAttrs" json NOT NULL,
    "intakeDate" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "item_public_item_id_idx" ON "item_public" USING btree ("itemId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "item_sealed" (
    "id" bigserial PRIMARY KEY,
    "itemId" bigint NOT NULL,
    "attributes" text,
    "embedding" json,
    "embeddingModel" text
);

-- Indexes
CREATE UNIQUE INDEX "item_sealed_item_id_idx" ON "item_sealed" USING btree ("itemId");

--
-- Move existing Vision output into the sealed store before its columns are
-- dropped from items (hand-added; the generator would have discarded it).
--
INSERT INTO "item_sealed" ("itemId", "attributes", "embedding", "embeddingModel")
    SELECT "id", "aiAnalysis", "embedding", "embeddingModel" FROM "items"
    WHERE "aiAnalysis" IS NOT NULL OR "embedding" IS NOT NULL;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "items" DROP COLUMN "aiAnalysis";
ALTER TABLE "items" DROP COLUMN "embedding";
ALTER TABLE "items" DROP COLUMN "embeddingModel";
--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "item_public"
    ADD CONSTRAINT "item_public_fk_0"
    FOREIGN KEY("itemId")
    REFERENCES "items"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "item_sealed"
    ADD CONSTRAINT "item_sealed_fk_0"
    FOREIGN KEY("itemId")
    REFERENCES "items"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR lost_and_found
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('lost_and_found', '20261031174620468-seal-items', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261031174620468-seal-items', "timestamp" = now();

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
