The Euronet retry worked: the card passed Euronet and moved on to the BANKS card step. BANKS refused it with ORA-01400 … MOTH_NAME because Mother full name is empty on this application. Our code sends that field as inpMotherName, and BANKS won't create a card without it.

Fix the current application (customer server)

1. Fill the mother name (pgAdmin). Change 8 and the name:
UPDATE "AppForm" a
SET "UsrMotherFullName" = 'FATIMA HASSAN', "ModifiedOn" = now() AT TIME ZONE 'UTC'
FROM "FinApplication" f
WHERE a."FinApplicationId" = f."Id" AND a."ParentAppFormId" IS NULL
  AND split_part(f."Number", ' /', 1) = '8';
It should report UPDATE 1. You can also just type it in the Mother full name field on the application and save.

2. Retry the BANKS card (not Euronet, which already passed). Get the Id first:
SELECT "Id" FROM "FinApplication" WHERE split_part("Number", ' /', 1) = '8';
Then open this in the browser where you're logged in to Creatio:
http://localhost:82/0/ServiceModel/ProcessEngineService.svc/UsrFinApplication_RetryBanksDebitCard/Execute?ApplicationIdParameter=<ID>

The Retry Euronet button (done on uniteddelta)

- Where: in the Settlement panel header, next to the Euronet card request field, with the caption "Retry Euronet debit card".
- When it shows: only when Euronet failed (UsrEuronetCardError = true). It runs the same retry process as the URL.
- Customer server: it comes with the next UsrRTB_OnBoarding install. Until then, use the URL.

I haven't checked it in the browser. To check on uniteddelta: open an application whose Euronet step failed, press F5, and confirm the button appears and runs. On an application where Euronet passed, it should be hidden.

Mother name: should it be mandatory?

I couldn't add a rule just now because my Creatio connection (clio) dropped while I was reading the card code. If you want Mother full name required in Customer details (like the English father name), restart the clio connection and tell me, and I'll add it on uniteddelta.
