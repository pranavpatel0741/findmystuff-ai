BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "claims" DROP CONSTRAINT "claims_fk_0";
ALTER TABLE "claims" DROP CONSTRAINT "claims_fk_1";
--
-- ACTION ALTER TABLE
--
ALTER TABLE "result_set" ADD COLUMN "skippedItemIds" json;
--
-- ACTION CREATE FOREIGN KEY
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
-- MIGRATION VERSION FOR lost_and_found
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('lost_and_found', '20261102004524788-claims-restrict', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261102004524788-claims-restrict', "timestamp" = now();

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
