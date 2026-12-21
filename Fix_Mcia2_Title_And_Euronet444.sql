-- =====================================================================================
-- RTB - 2 code changes (same code as uniteddelta-bankai, 21/12/2026). Customer server (PostgreSQL), run in pgAdmin.
--   A. Customer creation in BANKS (UsrFinAppBanksCustomerCreation): inpTitCode from the application
--      Male -> 1 MR. | Female single or marital status empty -> 4 MISS | Female married/widowed/divorced -> 2 MRS.
--      | gender empty -> TitCode of setting UsrMcia2Defaults (1)
--   B. Euronet card (UsrFinAppEuronetCard): built-in default conditionSet 469 -> 444 (used only if the setting is empty)
--
-- ORDER: run Fix_Euronet_Remove_4_Fields.sql FIRST, then this file, then Compile all + iisreset (once for both).
-- Only the code files *.cs are changed (NOT the generated *Schema.cs). Nothing changes unless every piece is
-- found exactly once. Backup tables are made first. Rollback: end of this file.
-- =====================================================================================

-- ---------- STEP 1: CHECK (read-only) ----------
-- expect: 1 row for each file; customer creation t1..t6 = 1 ; euronet e1 = 1
SELECT ss."Name",
       (SELECT count(*) FROM regexp_matches(convert_from(ss."Source", 'UTF8'), 'r\.Add\("inpTitCode", P\(d, "TitCode", "1"\)\);', 'g')) AS t1,
       (SELECT count(*) FROM regexp_matches(convert_from(ss."Source", 'UTF8'), '"UsrMotherFullName", "UsrCivilIdExpiryDate", "UsrStreetAr", "UsrNearestLandmarkAr"(\r?\n)', 'g')) AS t2,
       (SELECT count(*) FROM regexp_matches(convert_from(ss."Source", 'UTF8'), 'StreetAr = s\("UsrStreetAr"\), LandmarkAr = s\("UsrNearestLandmarkAr"\)(\r?\n)', 'g')) AS t3,
       (SELECT count(*) FROM regexp_matches(convert_from(ss."Source", 'UTF8'), '(public string LandmarkAr \{ get; set; \})(\r?\n)([[:blank:]]*public Guid SecondNationalityId)', 'g')) AS t4,
       (SELECT count(*) FROM regexp_matches(convert_from(ss."Source", 'UTF8'), 'private static readonly Guid IraqCountry = new Guid\("09ffcac1-d9c7-42a2-bfe5-ed245a2b997e"\);(\r?\n)', 'g')) AS t5,
       (SELECT count(*) FROM regexp_matches(convert_from(ss."Source", 'UTF8'), '(\r?\n)([[:blank:]]*)private static bool HasLatin\(string value\) \{', 'g')) AS t6
FROM "SysSchema" s JOIN "SysPackage" p ON p."Id" = s."SysPackageId" JOIN "SysSchemaSource" ss ON ss."SysSchemaId" = s."Id"
WHERE s."Name" = 'UsrFinAppBanksCustomerCreation' AND p."Name" = 'UsrRTB_OnBoarding' AND ss."Name" = 'UsrFinAppBanksCustomerCreation.cs';

SELECT ss."Name",
       (SELECT count(*) FROM regexp_matches(convert_from(ss."Source", 'UTF8'), 'ConditionSet=469;', 'g')) AS e1
FROM "SysSchema" s JOIN "SysPackage" p ON p."Id" = s."SysPackageId" JOIN "SysSchemaSource" ss ON ss."SysSchemaId" = s."Id"
WHERE s."Name" = 'UsrFinAppEuronetCard' AND p."Name" = 'UsrRTB_OnBoarding' AND ss."Name" = 'UsrFinAppEuronetCard.cs';


-- ---------- STEP 2: BACKUP + CHANGE ----------
DO $$
DECLARE
    source_id uuid; src text; n int; rows_found int; i int;
    pats text[] := ARRAY['r\.Add\("inpTitCode", P\(d, "TitCode", "1"\)\);',
        '"UsrMotherFullName", "UsrCivilIdExpiryDate", "UsrStreetAr", "UsrNearestLandmarkAr"(\r?\n)',
        'StreetAr = s\("UsrStreetAr"\), LandmarkAr = s\("UsrNearestLandmarkAr"\)(\r?\n)',
        '(public string LandmarkAr \{ get; set; \})(\r?\n)([[:blank:]]*public Guid SecondNationalityId)',
        'private static readonly Guid IraqCountry = new Guid\("09ffcac1-d9c7-42a2-bfe5-ed245a2b997e"\);(\r?\n)',
        '(\r?\n)([[:blank:]]*)private static bool HasLatin\(string value\) \{'];
    reps text[] := ARRAY['r.Add("inpTitCode", IndividualTitle(f, d));',
        '"UsrMotherFullName", "UsrCivilIdExpiryDate", "UsrStreetAr", "UsrNearestLandmarkAr",\1				"Gender.Id", "Gender.Name", "MaritalStatus.Id", "MaritalStatus.Name"\1',
        'StreetAr = s("UsrStreetAr"), LandmarkAr = s("UsrNearestLandmarkAr"),\1				GenderId = g("Gender.Id"), GenderName = s("Gender.Name"),\1				MaritalId = g("MaritalStatus.Id"), MaritalName = s("MaritalStatus.Name")\1',
        '\1\2			public Guid GenderId { get; set; }\2			public string GenderName { get; set; }\2			public Guid MaritalId { get; set; }\2			public string MaritalName { get; set; }\2\3',
        'private static readonly Guid IraqCountry = new Guid("09ffcac1-d9c7-42a2-bfe5-ed245a2b997e");\1		private static readonly Guid GenderMale = new Guid("eeac42ee-65b6-df11-831a-001d60e938c6");\1		private static readonly Guid GenderFemale = new Guid("fc2483f8-65b6-df11-831a-001d60e938c6");\1		private static readonly Guid MaritalSingle = new Guid("6e2c607c-c521-455e-bc40-1246309ee232");\1',
        '\1		/// <summary>\1		/// Title (BANKS text table 90) from the application (agreed with RTB 21/12/2026):\1		/// Male -> 1 MR.; Female single or marital status empty -> 4 MISS; Female married / widowed /\1		/// divorced / other -> 2 MRS.; gender empty -> TitCode of UsrMcia2Defaults (1).\1		/// Codes can be overridden in UsrMcia2Defaults: TitMale, TitFemaleSingle, TitFemaleMarried.\1		/// </summary>\1		private static string IndividualTitle(Form f, Dictionary<string, string> d) {\1			bool male = f.GenderId == GenderMale || string.Equals(f.GenderName, "Male", StringComparison.OrdinalIgnoreCase);\1			bool female = f.GenderId == GenderFemale || string.Equals(f.GenderName, "Female", StringComparison.OrdinalIgnoreCase);\1			if (male) {\1				return P(d, "TitMale", "1");\1			}\1			if (!female) {\1				return P(d, "TitCode", "1");\1			}\1			bool single = f.MaritalId == MaritalSingle || string.Equals(f.MaritalName, "Single", StringComparison.OrdinalIgnoreCase);\1			bool noStatus = f.MaritalId == Guid.Empty && string.IsNullOrEmpty(f.MaritalName);\1			return single || noStatus ? P(d, "TitFemaleSingle", "4") : P(d, "TitFemaleMarried", "2");\1		}\1\1\2private static bool HasLatin(string value) {'];
    e_id uuid; e_src text;
BEGIN
    -- A. customer creation
    SELECT count(*) INTO rows_found FROM "SysSchema" s JOIN "SysPackage" p ON p."Id" = s."SysPackageId" JOIN "SysSchemaSource" ss ON ss."SysSchemaId" = s."Id" WHERE s."Name" = 'UsrFinAppBanksCustomerCreation' AND p."Name" = 'UsrRTB_OnBoarding' AND ss."Name" = 'UsrFinAppBanksCustomerCreation.cs';
    IF rows_found <> 1 THEN
        RAISE EXCEPTION 'Expected exactly 1 file UsrFinAppBanksCustomerCreation.cs, found % - nothing changed', rows_found;
    END IF;
    SELECT ss."Id", convert_from(ss."Source", 'UTF8') INTO source_id, src FROM "SysSchema" s JOIN "SysPackage" p ON p."Id" = s."SysPackageId" JOIN "SysSchemaSource" ss ON ss."SysSchemaId" = s."Id" WHERE s."Name" = 'UsrFinAppBanksCustomerCreation' AND p."Name" = 'UsrRTB_OnBoarding' AND ss."Name" = 'UsrFinAppBanksCustomerCreation.cs';
    FOR i IN 1 .. array_length(pats, 1) LOOP
        SELECT count(*) INTO n FROM regexp_matches(src, pats[i], 'g');
        IF n <> 1 THEN
            RAISE EXCEPTION 'Customer creation code not as expected (piece t% found % times, expected 1) - nothing changed. Already done, or a different version?', i, n;
        END IF;
    END LOOP;

    -- B. euronet default
    SELECT count(*) INTO rows_found FROM "SysSchema" s JOIN "SysPackage" p ON p."Id" = s."SysPackageId" JOIN "SysSchemaSource" ss ON ss."SysSchemaId" = s."Id" WHERE s."Name" = 'UsrFinAppEuronetCard' AND p."Name" = 'UsrRTB_OnBoarding' AND ss."Name" = 'UsrFinAppEuronetCard.cs';
    IF rows_found <> 1 THEN
        RAISE EXCEPTION 'Expected exactly 1 file UsrFinAppEuronetCard.cs, found % - nothing changed', rows_found;
    END IF;
    SELECT ss."Id", convert_from(ss."Source", 'UTF8') INTO e_id, e_src FROM "SysSchema" s JOIN "SysPackage" p ON p."Id" = s."SysPackageId" JOIN "SysSchemaSource" ss ON ss."SysSchemaId" = s."Id" WHERE s."Name" = 'UsrFinAppEuronetCard' AND p."Name" = 'UsrRTB_OnBoarding' AND ss."Name" = 'UsrFinAppEuronetCard.cs';
    SELECT count(*) INTO n FROM regexp_matches(e_src, 'ConditionSet=469;', 'g');
    IF n <> 1 THEN
        RAISE EXCEPTION 'Euronet code: ConditionSet=469; found % times, expected 1 - nothing changed. Already done?', n;
    END IF;

    CREATE TABLE IF NOT EXISTS "UsrBackup_Mcia2TitleSource_20261221" AS SELECT * FROM "SysSchemaSource" WHERE "Id" = source_id;
    CREATE TABLE IF NOT EXISTS "UsrBackup_EuronetCardSource444_20261221" AS SELECT * FROM "SysSchemaSource" WHERE "Id" = e_id;
    RAISE NOTICE 'Backup tables UsrBackup_Mcia2TitleSource_20261221 and UsrBackup_EuronetCardSource444_20261221 ready';

    FOR i IN 1 .. array_length(pats, 1) LOOP
        src := regexp_replace(src, pats[i], reps[i]);
    END LOOP;
    UPDATE "SysSchemaSource" SET "Source" = convert_to(src, 'UTF8'), "ModifiedOn" = now() AT TIME ZONE 'UTC' WHERE "Id" = source_id;

    e_src := replace(e_src, 'ConditionSet=469;', 'ConditionSet=444;');
    UPDATE "SysSchemaSource" SET "Source" = convert_to(e_src, 'UTF8'), "ModifiedOn" = now() AT TIME ZONE 'UTC' WHERE "Id" = e_id;

    RAISE NOTICE 'Done: title from gender + marital status; Euronet default 444. Now: Compile all + iisreset.';
END $$;


-- ---------- STEP 3: VERIFY - run STEP 1 again: expect t1 = t2 = t3 = t4 = 0 and e1 = 0
--            (t5 and t6 stay 1 after the change - that is normal: those pieces are kept and code is added next to them)


-- ---------- ROLLBACK (only if needed) ----------
-- UPDATE "SysSchemaSource" ss SET "Source" = b."Source" FROM "UsrBackup_Mcia2TitleSource_20261221" b WHERE ss."Id" = b."Id";
-- UPDATE "SysSchemaSource" ss SET "Source" = b."Source" FROM "UsrBackup_EuronetCardSource444_20261221" b WHERE ss."Id" = b."Id";
-- then Compile all + iisreset.
