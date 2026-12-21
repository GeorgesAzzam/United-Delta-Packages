The pasted rows show the risk score and Fusion calls, but not the customer creation. Two things stand out:

1. The customer-creation rows didn't appear in what you pasted. Search by the URL instead, which always contains MCIB0 for this API:
SELECT "CreatedOn", "UsrApiName", "UsrUrl", "UsrRequestBody", "UsrResponseBody"
FROM "UsrRTBIntegrationLog"
WHERE "UsrUrl" ILIKE '%MCIB0%'
ORDER BY "CreatedOn" DESC
LIMIT 1;
Or by its exact channel reference from the log you pasted earlier:
SELECT "CreatedOn", "UsrUrl", "UsrRequestBody", "UsrResponseBody"
FROM "UsrRTBIntegrationLog"
WHERE "UsrRequestBody" LIKE '%CRM-MCIA2-20261221125146674%';
Copy UsrUrl into Postman's URL and the whole UsrRequestBody into Body → raw → XML. Use the cell viewer so the text isn't cut. Then change <inpChannelRefNum_inout> to something new, like CRM-MCIA2-TEST-001, and press Send.

2. The risk score on the customer server is in mock mode. Its URL is mock://banks/e04css10. So the "LOW" risk result for app 8 was simulated, not calculated by BANKS. That fits the scoring item still being on hold with RTB, but keep it in mind: no real risk score has run on the customer server yet. This mock call also sent inpIdType 4 for the passport, but because it's simulated, it doesn't tell us whether BANKS accepts 4.

Paste me what Postman returns for type 4, and for type 1 if you also try it.
