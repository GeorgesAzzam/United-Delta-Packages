Next: check the BANKS card step (ccs11) and the Debit Card Ready task.

1. Run this to see all card-related columns for app 3:
SELECT column_name FROM information_schema.columns
WHERE table_name = 'FinApplication' AND (column_name ILIKE '%card%' OR column_name ILIKE '%ccs%')
ORDER BY 1;
   Then select those columns for app 3, adding them after "Number":
SELECT "Number", <the card columns from above>
FROM "FinApplication" WHERE split_part("Number",' /',1) = '3';
2. Expected: the BANKS debit card fields show a card request number or comment, with no error.
3. Open app 3 in the UI and check that the Debit Card Ready task is there.
4. In the RTB integration log, open the ccs11 request. It should show channel 499 and inpIdType 1 (or 4 for a passport).

If the BANKS card step shows an error, paste me the error and the request body.

Still open after this:
- Fusion API user: create it, add it to UsrCanSubmitFusionDecision, and send RTB the URL and login.
- Title test: a new individual application should send inpTitCode matching gender and marital status.
- On hold with RTB: scoring (css10), production endpoints, and the first real 1/0 Fusion call.
