BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "desk_invite" (
    "id" bigserial PRIMARY KEY,
    "reportId" bigint NOT NULL,
    "itemId" bigint NOT NULL,
    "deskId" bigint NOT NULL,
    "invitedBy" uuid NOT NULL,
    "invitedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "desk_invite_report_item_idx" ON "desk_invite" USING btree ("reportId", "itemId");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "desk_invite"
    ADD CONSTRAINT "desk_invite_fk_0"
    FOREIGN KEY("reportId")
    REFERENCES "loss_report"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "desk_invite"
    ADD CONSTRAINT "desk_invite_fk_1"
    FOREIGN KEY("itemId")
    REFERENCES "items"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "desk_invite"
    ADD CONSTRAINT "desk_invite_fk_2"
    FOREIGN KEY("deskId")
    REFERENCES "desk"("id")
    ON DELETE RESTRICT
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR lost_and_found
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('lost_and_found', '20261109175655776-desk-invite', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261109175655776-desk-invite', "timestamp" = now();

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
