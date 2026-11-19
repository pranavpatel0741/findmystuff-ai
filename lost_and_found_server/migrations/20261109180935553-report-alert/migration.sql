BEGIN;

--
-- ACTION CREATE TABLE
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
-- ACTION CREATE FOREIGN KEY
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
-- MIGRATION VERSION FOR lost_and_found
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('lost_and_found', '20261109180935553-report-alert', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261109180935553-report-alert', "timestamp" = now();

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
