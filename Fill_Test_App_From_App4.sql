The Euronet card request needs these two values in English letters, and on this application they're empty or only in Arabic:

┌──────────────────────┬────────────────────────────────────┬────────────────────────────────────────────────────────────────────────────────────────┐
│    Euronet field     │ Taken from (application → Customer │                                          Rule                                          │
│                      │              details)              │                                                                                        │
├──────────────────────┼────────────────────────────────────┼────────────────────────────────────────────────────────────────────────────────────────┤
│ fatherName           │ Father name (English); if empty,   │ English letters A–Z only. Arabic letters, digits and symbols are dropped, so an        │
│                      │ Middle name                        │ Arabic-only father name ends up empty.                                                 │
├──────────────────────┼────────────────────────────────────┼────────────────────────────────────────────────────────────────────────────────────────┤
│ addr1 (residence     │ Residence street + Residence city  │ At least one of them must contain English letters or digits                            │
│ address)             │                                    │                                                                                        │
└──────────────────────┴────────────────────────────────────┴────────────────────────────────────────────────────────────────────────────────────────┘

Euronet's spec only accepts English letters (^[A-Za-z ]+$). That's why our code checks this before sending, instead of getting a 400 from Euronet.

Check which one is empty. Replace 8 with the application number that shows the error:
SELECT f."Number", a."UsrFatherName", a."MiddleName", a."UsrFatherNameAr",
       a."ResidenceAddressStreet",
       (SELECT "Name" FROM "City" WHERE "Id" = a."ResidenceAddressCityId") AS city
FROM "FinApplication" f
JOIN "AppForm" a ON a."FinApplicationId" = f."Id" AND a."ParentAppFormId" IS NULL
WHERE split_part(f."Number", ' /', 1) = '8';

Fix on the application (Customer details):
1. Father name (English): type it in English, e.g. KARIM. Having only the Arabic father name isn't enough for Euronet.
2. Residence street: in English or digits, e.g. STREET 64, and/or a Residence city whose name is in English. A city with only an Arabic name doesn't count.
3. Save, then use Retry Euronet debit card.

Separately, I've set the passport → ID type 1 change on uniteddelta. UsrMcia2Defaults now ends with IdTypeNational=1;IdTypePassport=1. On the customer server, set the same value:
RelType=1;TitCode=1;ResSta=1;BuildFlag=1;BuildNum=1;FlatNum=1;BlockNo=1;StreetNo=1;EcoSec=46;CusClass=2;State=0;Province=0;District=0;Postcode=00000;PoBox=0;ResiCodeResident=1;ResiCodeNonResident=2;IdTypeNational=1;IdTypePassport=1
Then run iisreset and retry BANKS customer creation on app 8. When RTB enables type 4, change IdTypePassport back to 4.
