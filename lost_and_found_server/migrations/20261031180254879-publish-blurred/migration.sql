BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "item_sealed" ADD COLUMN "visionModel" text;
ALTER TABLE "item_sealed" ADD COLUMN "visionPrompt" text;
ALTER TABLE "item_sealed" ADD COLUMN "piiFrames" json;
ALTER TABLE "item_sealed" ADD COLUMN "unverifiable" boolean;
--
-- ACTION ALTER TABLE
--
ALTER TABLE "items" ADD COLUMN "firstPublicVisibility" timestamp without time zone;

--
-- MIGRATION VERSION FOR lost_and_found
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('lost_and_found', '20261031180254879-publish-blurred', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261031180254879-publish-blurred', "timestamp" = now();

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
