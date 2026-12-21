-- =====================================================================================
-- Fill the fields Euronet / BANKS need on ONE application (customer server, pgAdmin)
--   * Father name (English)          -> Euronet fatherName
--   * Residence street (English)     -> Euronet addr1 / addr2  (only if empty or without English letters)
--   * Passport expiry date           -> BANKS customer creation (only if a passport is filled and expiry empty)
-- Only the main application form (AppForm) of that application is changed.
-- After STEP 2: open the application, F5, then "Retry Euronet debit card"
-- (or "Retry BANKS customer creation" if that step failed).
-- =====================================================================================

-- ---------- STEP 1: CHECK (read-only) - change '8' to your application number ----------
SELECT f."Number",
       a."GivenName", a."UsrFatherName", a."MiddleName", a."Surname", a."UsrFatherNameAr",
       a."ResidenceAddressStreet",
       (SELECT "Name" FROM "City" WHERE "Id" = a."ResidenceAddressCityId") AS residence_city,
       a."UsrPassportNumber", a."UsrPassportExpiryDate"::date,
       a."UsrCivilIdNumber",  a."UsrCivilIdExpiryDate"::date
FROM "FinApplication" f
JOIN "AppForm" a ON a."FinApplicationId" = f."Id" AND a."ParentAppFormId" IS NULL
WHERE split_part(f."Number", ' /', 1) = '8';


-- ---------- STEP 2: FILL ----------
DO $$
DECLARE
    app_no        text := '8';            -- <<< application number
    father_en     text := 'ALI';          -- <<< father name in ENGLISH letters (A-Z and spaces)
    street_en     text := 'STREET 64';    -- <<< residence street in English letters / digits
    passport_exp  date := (now() + interval '5 years')::date;  -- used only if passport filled and expiry empty
    form_id uuid; n int;
BEGIN
    IF father_en !~ '^[A-Za-z ]+$' THEN
        RAISE EXCEPTION 'father_en must contain English letters and spaces only: %', father_en;
    END IF;
    IF street_en !~ '[A-Za-z0-9]' THEN
        RAISE EXCEPTION 'street_en must contain English letters or digits: %', street_en;
    END IF;

    SELECT count(*) INTO n
      FROM "AppForm" a JOIN "FinApplication" f ON f."Id" = a."FinApplicationId"
     WHERE split_part(f."Number", ' /', 1) = app_no AND a."ParentAppFormId" IS NULL;
    IF n <> 1 THEN
        RAISE EXCEPTION 'Application % has % main forms (expected 1) - nothing changed', app_no, n;
    END IF;

    SELECT a."Id" INTO form_id
      FROM "AppForm" a JOIN "FinApplication" f ON f."Id" = a."FinApplicationId"
     WHERE split_part(f."Number", ' /', 1) = app_no AND a."ParentAppFormId" IS NULL;

    -- father name (English): always set to father_en
    UPDATE "AppForm" SET "UsrFatherName" = upper(father_en), "ModifiedOn" = now() AT TIME ZONE 'UTC'
     WHERE "Id" = form_id;
    RAISE NOTICE 'Father name (English) set to %', upper(father_en);

    -- residence street: only when empty or without any English letter / digit
    UPDATE "AppForm" SET "ResidenceAddressStreet" = upper(street_en), "ModifiedOn" = now() AT TIME ZONE 'UTC'
     WHERE "Id" = form_id
       AND ("ResidenceAddressStreet" IS NULL OR "ResidenceAddressStreet" !~ '[A-Za-z0-9]');
    GET DIAGNOSTICS n = ROW_COUNT;
    RAISE NOTICE 'Residence street %', CASE WHEN n = 1 THEN 'set to ' || upper(street_en) ELSE 'kept (already in English)' END;

    -- passport expiry: only when a passport number exists and the expiry is empty
    UPDATE "AppForm" SET "UsrPassportExpiryDate" = passport_exp, "ModifiedOn" = now() AT TIME ZONE 'UTC'
     WHERE "Id" = form_id
       AND coalesce("UsrPassportNumber", '') <> '' AND "UsrPassportExpiryDate" IS NULL;
    GET DIAGNOSTICS n = ROW_COUNT;
    RAISE NOTICE 'Passport expiry %', CASE WHEN n = 1 THEN 'set to ' || passport_exp ELSE 'kept' END;
END $$;


-- ---------- STEP 3: run STEP 1 again and check the values ----------
