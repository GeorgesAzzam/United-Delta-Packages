1. Is it finished, and did it succeed?
SELECT "CreatedOn", "ProjectName", "Result", "DurationInSeconds"
FROM "CompilationHistory"
ORDER BY "CreatedOn" DESC
LIMIT 15;
- Finished: the top row is Terrasoft.Configuration.ODataEntities.csproj, with a time after you clicked Compile.
- Still running: the newest rows are older than when you clicked, or new rows keep appearing when you run the query again. Wait and rerun it.
- Succeeded: Result = true on every row from this run, including UsrRTB_OnBoarding.csproj and UsrRTB_INT.csproj.
- CreatedOn is in UTC. On uniteddelta it was 3 hours behind local time, for example.

2. If any row shows Result = false, see the errors. Copy the error text and send it to me:
SELECT "CreatedOn", "ProjectName", "ErrorsWarnings"
FROM "CompilationHistory"
WHERE "Result" = false
ORDER BY "CreatedOn" DESC
LIMIT 5;

3. Optional: is anything still waiting to compile? This should return 0 rows. Rows mean those schemas need a compile:
SELECT s."Name", p."Name" AS package
FROM "SysSchema" s JOIN "SysPackage" p ON p."Id" = s."SysPackageId"
WHERE p."Name" IN ('UsrRTB', 'UsrRTB_INT', 'UsrRTB_OnBoarding')
  AND s."IsChanged" = true;
