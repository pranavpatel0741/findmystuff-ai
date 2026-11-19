BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "claims" ADD COLUMN "endedBecause" text;
--
-- ACTION CREATE TABLE
--
CREATE TABLE "in_person_return" (
    "id" bigserial PRIMARY KEY,
    "itemId" bigint NOT NULL,
    "deskId" bigint NOT NULL,
    "handedOverBy" uuid NOT NULL,
    "ownerName" text NOT NULL,
    "ownerContact" text,
    "described" text NOT NULL,
    "at" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "in_person_return_item_idx" ON "in_person_return" USING btree ("itemId");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "in_person_return"
    ADD CONSTRAINT "in_person_return_fk_0"
    FOREIGN KEY("itemId")
    REFERENCES "items"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "in_person_return"
    ADD CONSTRAINT "in_person_return_fk_1"
    FOREIGN KEY("deskId")
    REFERENCES "desk"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR lost_and_found
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('lost_and_found', '20261109184824022-counter-handover', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261109184824022-counter-handover', "timestamp" = now();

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
