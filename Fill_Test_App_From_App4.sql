1. Check the code changed (pgAdmin, read-only)

SELECT ss."Name",
       position('string clientBranch = branchCode;' IN convert_from(ss."Source",'UTF8')) > 0  AS branch_from_app,
       position('add("idNumber"'          IN convert_from(ss."Source",'UTF8')) = 0     AS idnumber_removed,
       position('add("passportNumber"'    IN convert_from(ss."Source",'UTF8')) = 0     AS passport_removed,
       position('add("clientCity"'        IN convert_from(ss."Source",'UTF8')) = 0     AS clientcity_removed,
       position('add("addressClientCity"' IN convert_from(ss."Source",'UTF8')) = 0     AS addresscity_removed,
       position('ConditionSet=444;'       IN convert_from(ss."Source",'UTF8')) > 0     AS default_444,
       position('IndividualTitle(f, d)'   IN convert_from(ss."Source",'UTF8')) > 0     AS title_from_app,
       ss."ModifiedOn"
FROM "SysSchemaSource" ss
WHERE ss."Name" IN ('UsrFinAppEuronetCard.cs', 'UsrFinAppBanksCustomerCreation.cs');
Expected:
- The Euronet row (UsrFinAppEuronetCard.cs) should be all true in the first 6 columns. title_from_app is false there, which is normal.
- The customer creation row (UsrFinAppBanksCustomerCreation.cs) should have title_from_app = true. The Euronet columns don't apply to it.

The backup tables also prove the change scripts ran. Each should return 1:
SELECT (SELECT count(*) FROM "UsrBackup_EuronetCardSource_20261221")    AS euronet_backup,
       (SELECT count(*) FROM "UsrBackup_Mcia2TitleSource_20261221")     AS title_backup,
       (SELECT count(*) FROM "UsrBackup_EuronetCardSource444_20261221") AS e444_backup;

2. Check the compile worked

In Configuration, Compile all should finish with no errors. If an error names UsrFinAppEuronetCard or UsrFinAppBanksCustomerCreation, stop and send it to me. Don't retry first.

3. Next: system settings

Change these three in System settings:
- UsrEuronetDefaults:
  CardType=DEBIT;InstitutionNumber=99;ServiceContractId=000;ConditionSet=444;SettlementMethod=000;ClientLevel=000;BillingLevel=000;Currency=368;Language=001;AccountDigits=16
- UsrCcs11Defaults:
  ChannelId=499;CcReqType=0;IdTypeNational=1;IdTypePassport=4;AnnRevenue=0;SolcBy=;EmbossMax=26
- UsrFusionManualDecisionEnabled: unchecked (false)

To check them all at once:
SELECT s."Code", v."TextValue", v."BooleanValue"
FROM "SysSettings" s JOIN "SysSettingsValue" v ON v."SysSettingsId" = s."Id"
WHERE s."Code" IN ('UsrEuronetDefaults','UsrCcs11Defaults','UsrFusionManualDecisionEnabled');
Then run iisreset once more so the new values are picked up.

4. Live test: retry Euronet on app 3

Open this in the browser while logged in:
http://localhost:82/0/ServiceModel/ProcessEngineService.svc/UsrFinApplication_RetryEuronetDebitCard/Execute?ApplicationIdParameter=128591d6-a125-46d2-9ee4-557a4af3f25c

Then check the result:
SELECT "Number", "UsrEuronetCardRequestRef", "UsrEuronetCardError", "UsrEuronetCardComment", "ModifiedOn"
FROM "FinApplication" WHERE split_part("Number",' /',1) = '3';
Expected:
- UsrEuronetCardRequestRef is filled with Euronet's id, like the 255 you got in Postman.
- UsrEuronetCardError is empty.
- On the application, the BANKS card step and the Debit Card Ready task follow.

If it fails, paste me the error and the request body from the integration log. The body should show conditionSet 444, clientBranch matching the application's branch, and none of the 4 removed fields.

5. After that

- Fusion API user: create the user, add it in Operation permissions to UsrCanSubmitFusionDecision, and send RTB the URL and login.
- Title test: on a new individual application, the customer-creation request should show inpTitCode matching gender and marital status. For example, a single woman gets 4.