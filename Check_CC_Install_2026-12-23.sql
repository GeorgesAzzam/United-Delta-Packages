SELECT 'Package installed' AS what, max(p."ModifiedOn") AS time_utc
FROM "SysPackage" p WHERE p."Name" IN ('UsrRTB_CC', 'UsrRTBCallCenter')
UNION ALL
SELECT 'Last compile', max(h."CreatedOn")
FROM "CompilationHistory" h WHERE h."ProjectName" = 'Terrasoft.Configuration.Dev.csproj';
