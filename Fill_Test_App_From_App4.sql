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
