-- =====================================================================================
-- Fill a NEW test application with the customer details of a working application, as a NEW customer
-- and put it on the DCM stage "Customer details", so you can press Next stage directly.
-- Customer server (PostgreSQL) - run in pgAdmin.
--
-- HOW TO USE
--   1. In Creatio create a new INDIVIDUAL application as usual (product + contact).
--      Note its Number (e.g. 9).
--   2. Set target_no below (and source_no if you want another source than app 4).
--   3. Run STEP 1 (preview, read-only). Check both rows show 1 form each.
--   4. Run STEP 2 (the DO block). Read the NOTICE messages.
--   5. Run STEP 3 (check), then open the application and press F5.
--
-- What it does:
--   * copies every customer-detail column of AppForm from the source app to the target
--     (names, Arabic names, birth date, citizenship, ID dates, address, income, FATCA, PEP...)
--   * does NOT copy: Id, application/contact/company links, status, type, BANKS customer
--     number, created/modified info
--   * gives the target a NEW customer: new names (English + Arabic), gender + marital status
--     (default SARA KARIM HASSAN ALI, Female, Single -> BANKS title 4 MISS), a NEW unique
--     Civil ID and a NEW unique mobile (BANKS would otherwise find the existing customer of app 4)
--   * sets FinApplication stage = "Customer details" (SQL does not fire DCM signals:
--     the next step must be done from the UI with Next stage)
-- Nothing else is changed. Source application is only read.
-- =====================================================================================

-- ---------- STEP 1: PREVIEW (read-only) - change the numbers in BOTH places ----------
SELECT f."Number", s."Name" AS stage, count(a."Id") AS forms,
       max(a."GivenName") AS given, max(a."Surname") AS surname,
       max(a."UsrCivilIdNumber") AS civil_id, max(a."BirthDate")::date AS birth
FROM "FinApplication" f
LEFT JOIN "FinAppStage" s ON s."Id" = f."StageId"
LEFT JOIN "AppForm" a ON a."FinApplicationId" = f."Id" AND a."ParentAppFormId" IS NULL
WHERE split_part(f."Number", ' /', 1) IN ('4', '9')          -- source, target
GROUP BY f."Number", s."Name";


-- ---------- STEP 2: COPY + SET STAGE ----------
DO $$
DECLARE
    source_no   text := '4';            -- working application to copy from
    target_no   text := '9';            -- <<< YOUR NEW APPLICATION NUMBER
    new_civil   text := '1990' || to_char(clock_timestamp(), 'MMDDHH24MISS');  -- 12 digits, unique
    -- NEW CUSTOMER (change freely; English letters only for English names)
    new_given      text := 'SARA';
    new_father     text := 'KARIM';
    new_grandfather text := 'HASSAN';
    new_surname    text := 'ALI';
    new_given_ar   text := 'سارة';
    new_father_ar  text := 'كريم';
    new_grandfather_ar text := 'حسن';
    new_surname_ar text := 'علي';
    new_gender     text := 'Female';   -- Male / Female
    new_marital    text := 'Single';   -- Single / Married / Divorced / Widowed
    new_mobile     text := '0770' || to_char(clock_timestamp(), 'DDHH24MISS');  -- 11 digits, unique
    gender_id uuid; marital_id uuid;

    excluded    text[] := ARRAY[
        'Id','FinApplicationId','ContactId','AccountId','AccountAppFormDetailId',
        'ParentAppFormId','AppFormTypeId','StatusId','OpportunityId','ParticipantRoleId',
        'Participant','Name','PhotoId','ProcessListeners','UsrBanksCustomerNumber',
        'CreatedOn','CreatedById','ModifiedOn','ModifiedById','ClosingReasonId','ClosingReasonDetails'];

    src_app uuid; tgt_app uuid; src_form uuid; tgt_form uuid;
    stage_id uuid; set_list text; n int;
BEGIN
    SELECT "Id" INTO src_app FROM "FinApplication" WHERE split_part("Number", ' /', 1) = source_no;
    SELECT "Id" INTO tgt_app FROM "FinApplication" WHERE split_part("Number", ' /', 1) = target_no;
    IF src_app IS NULL OR tgt_app IS NULL THEN
        RAISE EXCEPTION 'Application not found (source % = %, target % = %)', source_no, src_app, target_no, tgt_app;
    END IF;
    IF src_app = tgt_app THEN RAISE EXCEPTION 'Source and target are the same application'; END IF;

    SELECT count(*) INTO n FROM "AppForm" WHERE "FinApplicationId" = src_app AND "ParentAppFormId" IS NULL;
    IF n <> 1 THEN RAISE EXCEPTION 'Source app % has % main forms (expected 1)', source_no, n; END IF;
    SELECT count(*) INTO n FROM "AppForm" WHERE "FinApplicationId" = tgt_app AND "ParentAppFormId" IS NULL;
    IF n <> 1 THEN RAISE EXCEPTION 'Target app % has % main forms (expected 1) - open it once in Creatio first', target_no, n; END IF;

    SELECT "Id" INTO src_form FROM "AppForm" WHERE "FinApplicationId" = src_app AND "ParentAppFormId" IS NULL;
    SELECT "Id" INTO tgt_form FROM "AppForm" WHERE "FinApplicationId" = tgt_app AND "ParentAppFormId" IS NULL;

    SELECT string_agg(format('%I = s.%I', column_name, column_name), ', ')
      INTO set_list
      FROM information_schema.columns
     WHERE table_schema = 'public' AND table_name = 'AppForm'
       AND column_name <> ALL (excluded);

    EXECUTE format('UPDATE "AppForm" t SET %s FROM "AppForm" s WHERE s."Id" = $1 AND t."Id" = $2', set_list)
      USING src_form, tgt_form;
    GET DIAGNOSTICS n = ROW_COUNT;
    RAISE NOTICE 'AppForm copied: % row', n;

    SELECT "Id" INTO gender_id  FROM "Gender"        WHERE "Name" ILIKE new_gender  LIMIT 1;
    SELECT "Id" INTO marital_id FROM "MaritalStatus" WHERE "Name" ILIKE new_marital LIMIT 1;
    IF gender_id IS NULL OR marital_id IS NULL THEN
        RAISE EXCEPTION 'Gender % or marital status % not found', new_gender, new_marital;
    END IF;

    UPDATE "AppForm"
       SET "UsrCivilIdNumber" = new_civil,
           "Number"           = new_civil,
           "GivenName" = new_given, "UsrFatherName" = new_father, "UsrGrandfatherName" = new_grandfather, "Surname" = new_surname,
           "UsrFirstNameAr" = new_given_ar, "UsrFatherNameAr" = new_father_ar, "UsrGrandfatherNameAr" = new_grandfather_ar, "UsrFamilyNameAr" = new_surname_ar,
           "GenderId" = gender_id, "MaritalStatusId" = marital_id,
           "PrimaryPhoneNumber" = new_mobile,
           "ModifiedOn"       = now() AT TIME ZONE 'UTC'
     WHERE "Id" = tgt_form;
    RAISE NOTICE 'Target customer: % % % % (% / %), Civil ID %, mobile %', new_given, new_father, new_grandfather, new_surname, new_gender, new_marital, new_civil, new_mobile;

    SELECT "Id" INTO stage_id FROM "FinAppStage" WHERE "Name" ILIKE 'Customer details' LIMIT 1;
    IF stage_id IS NULL THEN RAISE EXCEPTION 'Stage "Customer details" not found in FinAppStage'; END IF;

    UPDATE "FinApplication"
       SET "StageId" = stage_id, "ModifiedOn" = now() AT TIME ZONE 'UTC'
     WHERE "Id" = tgt_app;
    RAISE NOTICE 'Application % stage set to Customer details (%)', target_no, stage_id;
END $$;


-- ---------- STEP 3: CHECK ----------
SELECT f."Number", s."Name" AS stage, a."GivenName", a."UsrFatherName", a."Surname", a."UsrFirstNameAr", a."UsrFamilyNameAr",
       (SELECT "Name" FROM "Gender" WHERE "Id" = a."GenderId") AS gender,
       (SELECT "Name" FROM "MaritalStatus" WHERE "Id" = a."MaritalStatusId") AS marital,
       a."UsrCivilIdNumber", a."UsrCivilIdExpiryDate"::date, a."BirthDate"::date,
       a."PrimaryPhoneNumber", a."PrimaryEmail", a."ResidenceAddressStreet",
       a."UsrBanksCustomerNumber"
FROM "FinApplication" f
JOIN "FinAppStage" s ON s."Id" = f."StageId"
JOIN "AppForm" a ON a."FinApplicationId" = f."Id" AND a."ParentAppFormId" IS NULL
WHERE split_part(f."Number", ' /', 1) IN ('4', '9');
