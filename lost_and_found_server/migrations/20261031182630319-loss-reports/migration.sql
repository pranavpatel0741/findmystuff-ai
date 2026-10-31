BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "item_sealed" ADD COLUMN "imageEmbedding" json;
--
-- ACTION CREATE TABLE
--
CREATE TABLE "loss_report" (
    "id" bigserial PRIMARY KEY,
    "userId" uuid NOT NULL,
    "text" text NOT NULL,
    "fields" json NOT NULL,
    "lostAt" timestamp without time zone,
    "filedAt" timestamp without time zone NOT NULL,
    "state" text NOT NULL,
    "photoKey" text,
    "textVector" json,
    "imageVector" json,
    "embeddingModel" text
);

-- Indexes
CREATE INDEX "loss_report_user_idx" ON "loss_report" USING btree ("userId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "result_set" (
    "id" bigserial PRIMARY KEY,
    "reportId" bigint NOT NULL,
    "shownAt" timestamp without time zone NOT NULL,
    "itemIds" json NOT NULL
);

-- Indexes
CREATE INDEX "result_set_report_idx" ON "result_set" USING btree ("reportId");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "result_set"
    ADD CONSTRAINT "result_set_fk_0"
    FOREIGN KEY("reportId")
    REFERENCES "loss_report"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR lost_and_found
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('lost_and_found', '20261031182630319-loss-reports', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261031182630319-loss-reports', "timestamp" = now();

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
