1. Postman settings

┌─────────────────────┬──────────────────────────────────────────────────────────────────┐
│                     │                              Value                               │
├─────────────────────┼──────────────────────────────────────────────────────────────────┤
│ Method              │ POST                                                             │
├─────────────────────┼──────────────────────────────────────────────────────────────────┤
│ URL                 │ {UsrIcsBaseUrl}/BanksESB_PE04MCIB0/BanksMiddleware_PE04MCIB0Port │
├─────────────────────┼──────────────────────────────────────────────────────────────────┤
│ Header Content-Type │ text/xml; charset=utf-8                                          │
├─────────────────────┼──────────────────────────────────────────────────────────────────┤
│ Header SOAPAction   │ "" (two double quotes)                                           │
├─────────────────────┼──────────────────────────────────────────────────────────────────┤
│ Auth                │ None. Creatio sends no login.                                    │
├─────────────────────┼──────────────────────────────────────────────────────────────────┤
│ Body                │ raw → XML: the full request from step 2                          │
└─────────────────────┴──────────────────────────────────────────────────────────────────┘

Run it from a machine that can reach BANKS, such as the customer server.

2. Get the exact URL and the full request from the log (pgAdmin, customer server)

SELECT "CreatedOn", "UsrUrl", "UsrRequestBody", "UsrResponseBody"
FROM "UsrRTBIntegrationLog"
WHERE "UsrApiName" = 'BANKS create customer'
  AND split_part("UsrRecordNumber", ' /', 1) = '8'
ORDER BY "CreatedOn" DESC
LIMIT 1;
- UsrUrl: the full URL. Paste it into Postman as is.
- UsrRequestBody: the complete SOAP XML. In pgAdmin, click the cell, open it in the viewer and copy all of it. Don't copy from the grid, which cuts long text.
- UsrResponseBody: BANKS's answer, so you can compare it with what Postman gets.

If you only need the base URL:
SELECT v."TextValue" FROM "SysSettings" s JOIN "SysSettingsValue" v ON v."SysSettingsId" = s."Id"
WHERE s."Code" = 'UsrIcsBaseUrl';

3. Before each Send, change these in the XML

┌──────────────────────────────┬────────────────────────────────────────────────────────────────────────────────────────────────────────────┐
│             Tag              │                                                    Why                                                     │
├──────────────────────────────┼────────────────────────────────────────────────────────────────────────────────────────────────────────────┤
│ <inpChannelRefNum_inout>     │ Make it unique each time, e.g. CRM-MCIA2-TEST-001, -002, and so on. BANKS can refuse a repeated reference. │
├──────────────────────────────┼────────────────────────────────────────────────────────────────────────────────────────────────────────────┤
│ <inpTypeOfId>                │ The value you're testing: 4 now, or another code if RTB tells you                                          │
├──────────────────────────────┼────────────────────────────────────────────────────────────────────────────────────────────────────────────┤
│ <inpNatNum> + <inpIdExpDate> │ The ID number and its expiry (format ddMMyyyy, e.g. 21122031)                                              │
└──────────────────────────────┴────────────────────────────────────────────────────────────────────────────────────────────────────────────┘

4. Suggested tests

1. Same request, inpTypeOfId = 4. It should give the same -16, which proves the problem is on BANKS's side and not in Creatio.
2. inpTypeOfId = 1 with a Civil ID number in inpNatNum. It should succeed. ⚠️ This creates a real customer in RTB's test BANKS, so use a new number each time.
3. Send both results to RTB with your email. The -16 response for type 4 next to the working type 1 shows them exactly what to fix.

If Postman gets an HTML page or a timeout instead of a SOAP answer, paste it to me. That would mean the URL or network path differs from what Creatio uses.




SELECT "CreatedOn", "UsrApiName", "UsrUrl", "UsrRequestBody", "UsrResponseBody"
FROM "UsrRTBIntegrationLog"
WHERE "UsrApiName" ILIKE '%create customer%'
  AND split_part("UsrRecordNumber", ' /', 1) = '8'
ORDER BY "CreatedOn" DESC
LIMIT 1;

If that's still empty, drop the API name filter. The newest app 8 row was the customer creation:
SELECT "CreatedOn", "UsrApiName", "UsrUrl", "UsrRequestBody", "UsrResponseBody"
FROM "UsrRTBIntegrationLog"
WHERE split_part("UsrRecordNumber", ' /', 1) = '8'
ORDER BY "CreatedOn" DESC
LIMIT 3;

Then:
- UsrUrl: paste into Postman as the URL.
- UsrRequestBody: open the cell in pgAdmin's viewer and copy the whole XML into Postman (Body → raw → XML).
- Before Send: change <inpChannelRefNum_inout> to a new value, e.g. CRM-MCIA2-TEST-001.

Brewed for 7s · done 3:02 PM



"2026-12-21 12:29:49.333416"	"BANKS risk score"	"mock://banks/e04css10"	"<soapenv:Envelope xmlns:soapenv=""http://schemas.xmlsoap.org/soap/envelope/"" xmlns:ban=""http://com/icsfs/banks/ws/BanksMiddleware_PE04CSS20.wsdl"" xmlns:typ=""http://com/icsfs/banks/ws/BanksMiddleware_PE04CSS20.wsdl/types/"">
  <soapenv:Header/>
  <soapenv:Body>
    <ban:e04css10>
      <inpCustType>NON RTB</inpCustType>
      <inpBraCode>301</inpBraCode>
      <inpCusNum/>
      <inpAcctOpenDate>21/12/2026</inpAcctOpenDate>
      <inpNationality>368</inpNationality>
      <inpIdType>4</inpIdType>
      <inpIdNumber>43536789</inpIdNumber>
      <inpResiType>N</inpResiType>
      <inpCouOfResi>12</inpCouOfResi>
      <inpCity>2101</inpCity>
      <inpStreet>STREET 64</inpStreet>
      <inpTypeOfDep>20</inpTypeOfDep>
      <inpBenefOwnName>tg wegs</inpBenefOwnName>
      <inpBenefOwnNationality>368</inpBenefOwnNationality>
      <inpBenefOwnCouOfResi>12</inpBenefOwnCouOfResi>
      <inpProxyFlag>Y</inpProxyFlag>
      <inpProxyName>ewg</inpProxyName>
      <inpProxyNationality>16</inpProxyNationality>
      <inpProxyPepFlag>2</inpProxyPepFlag>
      <inpExpMonthCreditAmt>1500000</inpExpMonthCreditAmt>
      <inpExpMonthCreditNum>12</inpExpMonthCreditNum>
      <inpPepFlag>Y</inpPepFlag>
      <inpNonFtfOpenFlag>N</inpNonFtfOpenFlag>
      <inpSafeDepBoxFlag>N</inpSafeDepBoxFlag>
      <inpPrepaidCardFlag>N</inpPrepaidCardFlag>
      <inpTellId>700</inpTellId>
      <inpZipCode>0</inpZipCode>
      <inpSecNationalityPassport>0</inpSecNationalityPassport>
      <inpEtda>0</inpEtda>
      <inpTnde>0</inpTnde>
      <inpFirstNameAr>حسن</inpFirstNameAr>
      <inpSecNameAr>علي</inpSecNameAr>
      <inpThirdNameAr>كريم</inpThirdNameAr>
      <inpLastNameAr>كريم</inpLastNameAr>
      <inpFirstNameEng>TG</inpFirstNameEng>
      <inpSecNameEng/>
      <inpThirdNameEng/>
      <inpLastNameEng>WEGS</inpLastNameEng>
      <inpSecNationalityFlag>N</inpSecNationalityFlag>
      <inpSecNationalityId>0</inpSecNationalityId>
      <inpGender>1</inpGender>
      <inpBirthDate>05/08/1969</inpBirthDate>
      <inpCountryOfBirth>368</inpCountryOfBirth>
      <inpProfession>8</inpProfession>
      <inpMonthlyIncome>0</inpMonthlyIncome>
      <inpProxyCouOfResi>16</inpProxyCouOfResi>
      <inpExtraData_inout/>
      <outCusNum_out>0</outCusNum_out>
      <outNationalId_out>0</outNationalId_out>
      <outFinalRisk_out>0</outFinalRisk_out>
      <outFinalRiskLongText_out>0</outFinalRiskLongText_out>
      <outFinalRiskShortText_out>0</outFinalRiskShortText_out>
      <outManualRisk_out>0</outManualRisk_out>
      <outManualRiskLongText_out>0</outManualRiskLongText_out>
      <outManualRiskShortText_out>0</outManualRiskShortText_out>
      <reqLanInd_inout>1</reqLanInd_inout>
      <inpChannelId_inout>499</inpChannelId_inout>
      <inpChannelRefNum_inout>CRM-CSS10-20261221122949307</inpChannelRefNum_inout>
      <outMsgTxt_out>0</outMsgTxt_out>
      <outStatus_out>0</outStatus_out>
      <outReqId_out>0</outReqId_out>
      <outProcName_out>0</outProcName_out>
      <outDetInfo_out>0</outDetInfo_out>
    </ban:e04css10>
  </soapenv:Body>
</soapenv:Envelope>"
"2026-12-21 12:29:45.158831"	"Fusion screening"	"http://10.0.67.2/FusionAPI/api/RTB/ProspectCustomers/AddAndSearch_V3"	"{
  ""Customers"": [
    {
      ""Customer_No"": ""CRM-APP-8"",
      ""Customer_Name"": ""tg wegs"",
      ""Customer_branch"": ""301"",
      ""Customer_DOB"": ""1969-08-05"",
      ""Customer_Identifier"": ""43536789"",
      ""Customer_ID_Type"": ""Passport"",
      ""Customer_Type"": ""Individual"",
      ""Customer_Nat"": ""IQ"",
      ""Customer_NameSource"": ""Main"",
      ""Customer_miscInfo"": ""135 - Current Account"",
      ""Ongoing"": true,
      ""Profession"": [],
      ""Countries"": [],
      ""Customer_Gender"": ""M""
    }
  ],
  ""Entity"": ""Extended"",
  ""Threshold"": 80,
  ""returnResult"": true,
  ""MainCustomerId"": ""CRM-APP-8"",
  ""SourceInfo"": ""Creatio customer onboarding"",
  ""WithRisk"": false,
  ""WithRiskDetails"": false
}"
