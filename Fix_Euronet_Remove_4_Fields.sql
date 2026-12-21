-- =====================================================================================
-- Euronet card request (UsrFinAppEuronetCard, package UsrRTB_OnBoarding) - 2 changes:
--   A. stop sending idNumber, passportNumber, clientCity, addressClientCity
--      (test Euronet answered HTTP 500 with them; without them Postman got 201, id 255 - 21/12/2026)
--   B. clientBranch ALWAYS = BANKS branch of the application (Customer details);
--      the ClientBranch value in system setting UsrEuronetDefaults is no longer used
-- Same code as uniteddelta-bankai. Customer server (PostgreSQL): run in pgAdmin, then Compile all + iisreset.
--
-- Only the code file UsrFinAppEuronetCard.cs is changed (NOT the generated UsrFinAppEuronetCardSchema.cs).
-- Safe: changes nothing unless every piece is found exactly once; makes a backup table first.
-- Rollback: end of this file.
-- =====================================================================================

-- ---------- STEP 1: CHECK (read-only) - expect 1 row with p1 = p2 = p3 = p4 = 1 ----------
SELECT ss."Name", p."Name" AS package,
       (SELECT count(*) FROM regexp_matches(convert_from(ss."Source", 'UTF8'), '[[:blank:]]*if \(f\.CitizenshipId == IraqCountry && !string\.IsNullOrEmpty\(f\.CivilId\)\) \{\r?\n[[:blank:]]*add\("idNumber", Cut\(Alnum\(f\.CivilId\), 15\)\);\r?\n[[:blank:]]*\}\r?\n[[:blank:]]*add\("passportNumber", Cut\(Alnum\(f\.Passport\), 15\)\);\r?\n', 'g')) AS p1,
       (SELECT count(*) FROM regexp_matches(convert_from(ss."Source", 'UTF8'), '[[:blank:]]*add\("clientCity", Letters\(f\.CityName, 13\)\);\r?\n', 'g')) AS p2,
       (SELECT count(*) FROM regexp_matches(convert_from(ss."Source", 'UTF8'), '[[:blank:]]*add\("addressClientCity", city\);\r?\n', 'g')) AS p3,
       (SELECT count(*) FROM regexp_matches(convert_from(ss."Source", 'UTF8'), '([[:blank:]]*)string clientBranch = First\(P\(d, "ClientBranch", string\.Empty\), branchCode\);', 'g')) AS p4
FROM "SysSchema" s
JOIN "SysPackage" p ON p."Id" = s."SysPackageId"
JOIN "SysSchemaSource" ss ON ss."SysSchemaId" = s."Id"
WHERE s."Name" = 'UsrFinAppEuronetCard' AND p."Name" = 'UsrRTB_OnBoarding' AND ss."Name" = 'UsrFinAppEuronetCard.cs';


-- ---------- STEP 2: BACKUP + CHANGE ----------
DO $$
DECLARE
    source_id uuid;
    src text;
    n1 int; n2 int; n3 int; n4 int; rows_found int;
BEGIN
    SELECT count(*) INTO rows_found
      FROM "SysSchema" s JOIN "SysPackage" p ON p."Id" = s."SysPackageId"
      JOIN "SysSchemaSource" ss ON ss."SysSchemaId" = s."Id"
     WHERE s."Name" = 'UsrFinAppEuronetCard' AND p."Name" = 'UsrRTB_OnBoarding' AND ss."Name" = 'UsrFinAppEuronetCard.cs';
    IF rows_found <> 1 THEN
        RAISE EXCEPTION 'Expected exactly 1 source file UsrFinAppEuronetCard.cs, found % - nothing changed', rows_found;
    END IF;

    SELECT ss."Id", convert_from(ss."Source", 'UTF8') INTO source_id, src
      FROM "SysSchema" s JOIN "SysPackage" p ON p."Id" = s."SysPackageId"
      JOIN "SysSchemaSource" ss ON ss."SysSchemaId" = s."Id"
     WHERE s."Name" = 'UsrFinAppEuronetCard' AND p."Name" = 'UsrRTB_OnBoarding' AND ss."Name" = 'UsrFinAppEuronetCard.cs';

    SELECT count(*) INTO n1 FROM regexp_matches(src, '[[:blank:]]*if \(f\.CitizenshipId == IraqCountry && !string\.IsNullOrEmpty\(f\.CivilId\)\) \{\r?\n[[:blank:]]*add\("idNumber", Cut\(Alnum\(f\.CivilId\), 15\)\);\r?\n[[:blank:]]*\}\r?\n[[:blank:]]*add\("passportNumber", Cut\(Alnum\(f\.Passport\), 15\)\);\r?\n', 'g');
    SELECT count(*) INTO n2 FROM regexp_matches(src, '[[:blank:]]*add\("clientCity", Letters\(f\.CityName, 13\)\);\r?\n', 'g');
    SELECT count(*) INTO n3 FROM regexp_matches(src, '[[:blank:]]*add\("addressClientCity", city\);\r?\n', 'g');
    SELECT count(*) INTO n4 FROM regexp_matches(src, '([[:blank:]]*)string clientBranch = First\(P\(d, "ClientBranch", string\.Empty\), branchCode\);', 'g');
    IF n1 <> 1 OR n2 <> 1 OR n3 <> 1 OR n4 <> 1 THEN
        RAISE EXCEPTION 'Code not as expected (found % / % / % / %, expected 1 / 1 / 1 / 1) - nothing changed. Already done, or a different version?', n1, n2, n3, n4;
    END IF;

    CREATE TABLE IF NOT EXISTS "UsrBackup_EuronetCardSource_20261221" AS
        SELECT * FROM "SysSchemaSource" WHERE "Id" = source_id;
    RAISE NOTICE 'Backup table UsrBackup_EuronetCardSource_20261221 ready';

    src := regexp_replace(src, '[[:blank:]]*if \(f\.CitizenshipId == IraqCountry && !string\.IsNullOrEmpty\(f\.CivilId\)\) \{\r?\n[[:blank:]]*add\("idNumber", Cut\(Alnum\(f\.CivilId\), 15\)\);\r?\n[[:blank:]]*\}\r?\n[[:blank:]]*add\("passportNumber", Cut\(Alnum\(f\.Passport\), 15\)\);\r?\n', '', 'g');
    src := regexp_replace(src, '[[:blank:]]*add\("clientCity", Letters\(f\.CityName, 13\)\);\r?\n', '', 'g');
    src := regexp_replace(src, '[[:blank:]]*add\("addressClientCity", city\);\r?\n', '', 'g');
    src := regexp_replace(src, '([[:blank:]]*)string clientBranch = First\(P\(d, "ClientBranch", string\.Empty\), branchCode\);', '\1string clientBranch = branchCode;', 'g');

    UPDATE "SysSchemaSource"
       SET "Source" = convert_to(src, 'UTF8'), "ModifiedOn" = now() AT TIME ZONE 'UTC'
     WHERE "Id" = source_id;
    RAISE NOTICE 'UsrFinAppEuronetCard.cs updated (4 fields removed, branch from application). Now: Compile all + iisreset.';
END $$;


-- ---------- STEP 3: VERIFY - run STEP 1 again: expect p1 = p2 = p3 = p4 = 0 ----------


-- ---------- ROLLBACK (only if needed) ----------
-- UPDATE "SysSchemaSource" ss SET "Source" = b."Source"
--   FROM "UsrBackup_EuronetCardSource_20261221" b WHERE ss."Id" = b."Id";
-- then Compile all + iisreset.
