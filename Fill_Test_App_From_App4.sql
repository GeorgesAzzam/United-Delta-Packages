Good, all the settings on the customer server are correct now.

Next:
1. Run iisreset so Creatio picks up the new values.
2. Log in, then open the Euronet retry link for app 3:
   http://localhost:82/0/ServiceModel/ProcessEngineService.svc/UsrFinApplication_RetryEuronetDebitCard/Execute?ApplicationIdParameter=128591d6-a125-46d2-9ee4-557a4af3f25c
3. Wait a few seconds, then run:
SELECT "Number", "UsrEuronetCardRequestRef", "UsrEuronetCardError", "UsrEuronetCardComment", "ModifiedOn"
FROM "FinApplication" WHERE split_part("Number",' /',1) = '3';

Expected:
- UsrEuronetCardRequestRef is filled with Euronet's id.
- UsrEuronetCardError is empty.
- The comment and ModifiedOn show today's time.

The BANKS card step should start next, and then the Debit Card Ready task.

Paste me the result. If it fails, also paste the Euronet request body from the integration log.


   "3 / Checking account"	"256"	false	"Debit card requested in Euronet on 21/12/2026 14:54 (Live) for account 4469100012517000, request id 256. Full request and response: RTB integration log."
