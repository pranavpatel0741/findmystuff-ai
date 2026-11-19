BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "desk" (
    "id" bigserial PRIMARY KEY,
    "name" text NOT NULL,
    "active" boolean NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "desk_name_idx" ON "desk" USING btree ("name");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "desk_staff" (
    "id" bigserial PRIMARY KEY,
    "deskId" bigint NOT NULL,
    "authUserId" uuid NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "desk_staff_user_idx" ON "desk_staff" USING btree ("authUserId");

--
-- ACTION ALTER TABLE
--
ALTER TABLE "item_sealed" ADD COLUMN "finderEmail" text;
--
-- ACTION ALTER TABLE
--
ALTER TABLE "items" ADD COLUMN "deskId" bigint;
--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "desk_staff"
    ADD CONSTRAINT "desk_staff_fk_0"
    FOREIGN KEY("deskId")
    REFERENCES "desk"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "items"
    ADD CONSTRAINT "items_fk_0"
    FOREIGN KEY("deskId")
    REFERENCES "desk"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;

--
-- MIGRATION VERSION FOR lost_and_found
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('lost_and_found', '20261106045707434-desks', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261106045707434-desks', "timestamp" = now();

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
