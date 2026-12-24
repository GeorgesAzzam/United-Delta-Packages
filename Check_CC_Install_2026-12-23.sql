SELECT 'Schemas installed' AS what, max(s."ModifiedOn") AS time_utc
FROM "SysSchema" s JOIN "SysPackage" p ON p."Id" = s."SysPackageId"
WHERE p."Name" IN ('UsrRTB_CC', 'UsrRTBCallCenter')
UNION ALL
SELECT 'SLA code (UsrRTBCaseStageRules)', max(s."ModifiedOn")
FROM "SysSchema" s WHERE s."Name" = 'UsrRTBCaseStageRules'
UNION ALL
SELECT 'Last compile', max(h."CreatedOn")
FROM "CompilationHistory" h WHERE h."ProjectName" = 'Terrasoft.Configuration.Dev.csproj';
