-- RTB Call Center - check after installing RTB_CC_and_CallCenter_2026-12-23.zip
-- PostgreSQL, READ ONLY (only SELECT). Run in pgAdmin on the customer database.
-- Each row shows: check | result | expected.  Every "ok" column should be true.

SELECT * FROM (

-- 1. Required-activity rules: ATM subcategories on their own services, new Mobile App Issue rule
SELECT 1 AS n, 'Rule ' || r."Name" AS check_item, trim(si."Name") AS result,
       CASE WHEN r."Name" LIKE 'RA-01%' THEN 'ATM Issue – Cash not dispensed, Wrong amount dispensed or  Deposit issue'
            WHEN r."Name" LIKE 'RA-02%' THEN 'ATM Issue – Card retained'
            WHEN r."Name" LIKE 'RA-03%' THEN 'ATM Issue – ATM out of service'
            ELSE 'Mobile Application Issue' END AS expected,
       si."Id" = CASE WHEN r."Name" LIKE 'RA-01%' THEN '5b73a32d-cbce-4d84-bc3d-37eef980af81'::uuid
                      WHEN r."Name" LIKE 'RA-02%' THEN 'b0e92910-ce03-4450-9d1b-4505ca359c57'::uuid
                      WHEN r."Name" LIKE 'RA-03%' THEN '49816a7b-608e-4bde-becd-e151b35955e6'::uuid
                      ELSE '5967ed70-cf30-4e73-add4-6ac9f40293cc'::uuid END AS ok
FROM "UsrRTBRequiredActivityRule" r
LEFT JOIN "ServiceItem" si ON si."Id" = r."UsrServiceItemId"
WHERE r."Name" ~ '^RA-0[123] ' OR r."Name" LIKE 'RA-15%'

UNION ALL
SELECT 1, 'Rule RA-15 Mobile Application Issue exists', count(*)::text, '1', count(*) = 1
FROM "UsrRTBRequiredActivityRule" WHERE "Id" = 'c0ffee15-0001-4e00-9a00-000000000015'

-- 2. Call codes 53 and 54 open ATM Issue – Card retained, type Issue
UNION ALL
SELECT 2, 'Call code ' || c."Name", trim(si."Name") || ' / ' || cc."Name", 'ATM Issue – Card retained / Issue',
       c."UsrServiceItemId" = 'b0e92910-ce03-4450-9d1b-4505ca359c57' AND c."UsrCaseCategoryId" = '1b0bc159-150a-e111-a31b-00155d04c01d'
FROM "UsrRTBCallCode" c
LEFT JOIN "ServiceItem" si ON si."Id" = c."UsrServiceItemId"
LEFT JOIN "CaseCategory" cc ON cc."Id" = c."UsrCaseCategoryId"
WHERE c."UsrCode" IN (53, 54)

-- 3. Route field of Card Complaint and No App Profile
UNION ALL
SELECT 3, 'Route of ' || si."Name", r."Name",
       CASE WHEN si."Id" = '68555829-313e-47f7-98a4-89804c286ece' THEN 'DC-14' ELSE 'DC-02' END,
       r."Name" = CASE WHEN si."Id" = '68555829-313e-47f7-98a4-89804c286ece' THEN 'DC-14' ELSE 'DC-02' END
FROM "ServiceItem" si LEFT JOIN "UsrRTBDcmRoute" r ON r."Id" = si."UsrRTBDcmRouteId"
WHERE si."Id" IN ('68555829-313e-47f7-98a4-89804c286ece', 'd452d54c-f929-40ec-9175-dfd526f5d389')

-- 4. DCM start filters (which services start which DCM)
UNION ALL
SELECT 4, 'DCM ' || s."Caption" || ' (' || s."Name" || ')',
       array_to_string(ARRAY(SELECT DISTINCT m[1] FROM regexp_matches(convert_from(s."MetaData", 'UTF8'), 'displayValue\\":\\"([^\\]+)', 'g') m), ' | '),
       CASE s."Name" WHEN 'UsrCase_087639dUsrRTB_CC7' THEN 'Salary Statement Request'
                     WHEN 'UsrCase_2d91296' THEN 'Transaction Complaint'
                     WHEN 'UsrCase_fc19d72UsrRTB_CC1' THEN 'Amount Hold (Pending)'
                     WHEN 'UsrCase_d6b7053' THEN 'Dispute' END,
       array_to_string(ARRAY(SELECT DISTINCT m[1] FROM regexp_matches(convert_from(s."MetaData", 'UTF8'), 'displayValue\\":\\"([^\\]+)', 'g') m), ' | ')
       = CASE s."Name" WHEN 'UsrCase_087639dUsrRTB_CC7' THEN 'Salary Statement Request'
                       WHEN 'UsrCase_2d91296' THEN 'Transaction Complaint'
                       WHEN 'UsrCase_fc19d72UsrRTB_CC1' THEN 'Amount Hold (Pending)'
                       WHEN 'UsrCase_d6b7053' THEN 'Dispute' END
FROM "SysSchema" s
WHERE s."Name" IN ('UsrCase_087639dUsrRTB_CC7', 'UsrCase_2d91296', 'UsrCase_fc19d72UsrRTB_CC1', 'UsrCase_d6b7053')

-- 5. SLA recalculation code is in the installed source
UNION ALL
SELECT 5, 'UsrRTBCaseStageRules has RecalculateTerms',
       bool_or(convert_from(ss."Source", 'UTF8') LIKE '%RecalculateTerms%')::text, 'true',
       coalesce(bool_or(convert_from(ss."Source", 'UTF8') LIKE '%RecalculateTerms%'), false)
FROM "SysSchema" s JOIN "SysSchemaSource" ss ON ss."SysSchemaId" = s."Id"
WHERE s."Name" = 'UsrRTBCaseStageRules'

-- 6. RTB SLAs and calendar (created by the package setup script when missing)
UNION ALL
SELECT 6, 'SLA ' || coalesce(p."Name", '?'), 'present', 'present', true
FROM "ServicePact" p
WHERE p."Id" IN ('c0ffee12-0010-4e00-9a00-0000000000f1', 'c0ffee12-0010-4e00-9a00-0000000000f2')
UNION ALL
SELECT 6, 'Number of RTB SLAs', count(*)::text, '2', count(*) = 2
FROM "ServicePact" WHERE "Id" IN ('c0ffee12-0010-4e00-9a00-0000000000f1', 'c0ffee12-0010-4e00-9a00-0000000000f2')
UNION ALL
SELECT 6, 'RTB working calendar', string_agg("Name", ', '), 'RTB working calendar', count(*) >= 1
FROM "Calendar" WHERE "Name" ILIKE 'RTB%'

-- 7. Call Center team roles (10) and their members
UNION ALL
SELECT 7, 'CC team roles', count(*)::text, '10', count(*) = 10
FROM "SysAdminUnit" WHERE "Id"::text LIKE 'c0ffee10-0001-4e00-9a00-00000000cc%'
UNION ALL
SELECT 7, 'Users in CC team roles', count(DISTINCT "SysUserId")::text, 'at least 1 (set members by hand)', count(DISTINCT "SysUserId") >= 1
FROM "SysUserInRole" WHERE "SysRoleId"::text LIKE 'c0ffee10-0001-4e00-9a00-00000000cc%'

-- 8. Last compile of the configuration (run Compile after the install)
UNION ALL
SELECT 8, 'Last Dev.csproj compile', to_char(h."CreatedOn", 'YYYY-MM-DD HH24:MI') || ' UTC, result ' || h."Result"::text,
       'today, after the install, result true', h."Result"
FROM (SELECT * FROM "CompilationHistory" WHERE "ProjectName" = 'Terrasoft.Configuration.Dev.csproj' ORDER BY "CreatedOn" DESC LIMIT 1) h
UNION ALL
SELECT 8, 'Compilation errors', count(*)::text, '0', count(*) = 0 FROM "VwCompilationErrors"

) t
ORDER BY n, check_item;
