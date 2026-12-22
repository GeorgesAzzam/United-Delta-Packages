SELECT "CreatedOn", "ProjectName", "Result", "DurationInSeconds"
FROM "CompilationHistory"
ORDER BY "CreatedOn" DESC
LIMIT 15;

"2026-12-22 07:20:40.62848"	"Terrasoft.Configuration.ODataEntities.csproj"	true	14
"2026-12-22 07:19:30.603999"	"UsrRTB_OnBoarding.csproj"	true	22
"2026-12-22 07:19:08.334503"	"CrtFinservAppMgmtAI.csproj"	true	7
"2026-12-22 07:19:06.860659"	"CrtFinservSalesMgmtInMarketing.csproj"	true	5
"2026-12-22 07:19:06.789748"	"CrtFinservAppPrms.csproj"	true	5
"2026-12-22 07:19:01.075161"	"CrtFinservAppMgmt.csproj"	true	6
"2026-12-22 07:18:59.922842"	"CrtFinservSalesMgmt.csproj"	true	5
"2026-12-22 07:18:54.338635"	"CrtPipelineMovementInLeadOppMgmt.csproj"	true	6
"2026-12-22 07:18:53.729081"	"CrtFinservSalesAndServiceApp.csproj"	true	6
"2026-12-22 07:18:53.700535"	"CrtFinservAppMgmtObjMdl.csproj"	true	6
"2026-12-22 07:18:53.537081"	"CrtFinservAccMgmtAI.csproj"	true	5
"2026-12-22 07:18:53.510154"	"CrtFinservSalesMgmtObjMdl.csproj"	true	5
"2026-12-22 07:18:47.620515"	"CrtEngagementInBulkEmail.csproj"	true	8
"2026-12-22 07:18:47.214482"	"CrtMeddpiccInLeadOppMgmt.csproj"	true	8
"2026-12-22 07:18:46.935092"	"CrtFinservLead.csproj"	true	7


2. If any row shows Result = false, see the errors. Copy the error text and send it to me:
SELECT "CreatedOn", "ProjectName", "ErrorsWarnings"
FROM "CompilationHistory"
WHERE "Result" = false
ORDER BY "CreatedOn" DESC
LIMIT 5;
return emtpu

3. Optional: is anything still waiting to compile? This should return 0 rows. Rows mean those schemas need a compile:
SELECT s."Name", p."Name" AS package
FROM "SysSchema" s JOIN "SysPackage" p ON p."Id" = s."SysPackageId"
WHERE p."Name" IN ('UsrRTB', 'UsrRTB_INT', 'UsrRTB_OnBoarding')
  AND s."IsChanged" = true;

  return emtpu
