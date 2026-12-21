That's the same error text, so I still can't tell from it which code was sent. This query reads the exact value from the integration log. Run it in pgAdmin on the customer server:

SELECT "CreatedOn", "UsrApiName", "UsrRecordNumber", "UsrIsSuccess", "UsrResultCode",
       substring("UsrRequestBody" from '(?i)inpTypeOfId[^0-9A-Za-z]{0,40}([0-9]+)') AS type_of_id_sent,
       substring("UsrRequestBody" from '(?i)inpIdNum[^0-9A-Za-z]{0,40}([0-9A-Za-z]+)') AS id_number_sent
FROM "UsrRTBIntegrationLog"
WHERE split_part("UsrRecordNumber", ' /', 1) = '8'
ORDER BY "CreatedOn" DESC
LIMIT 5;

If type_of_id_sent comes back empty, run this one and paste me the body of the newest customer-creation row:
SELECT "CreatedOn", "UsrApiName", left("UsrRequestBody", 3000) AS body
FROM "UsrRTBIntegrationLog"
WHERE split_part("UsrRecordNumber", ' /', 1) = '8'
ORDER BY "CreatedOn" DESC LIMIT 1;

What it tells us:
- Not 4: the old cached value was used. Run iisreset, then retry.
- 4: RTB's test BANKS refuses 4 for a passport. Then:
  - Ask RTB for the right passport code, using the email text from my last message.
  - Meanwhile, put a Civil ID number and Civil ID expiry date on app 8 and retry, so the rest of the merchant test can continue.
