Why is it empty on your test application?

The most likely reasons, in order:
1. The category was set in the wrong place. It must be the Card category field in the Debit card block, next to "Issue debit card", under Application parameters. The old "Card Categories" product parameter you removed from the product isn't used by any integration.
2. Issue debit card was switched to Yes after a category was chosen. The page then clears the "N/A" category on purpose, so a real one must be picked again.
3. The product isn't Current Account or Salary Account. The Debit card block, including Card category, only shows for those two products. The validation still runs anyway.

Check it with this query. Change 9 to your application number:
SELECT f."Number", p."Name" AS product, f."UsrIssueDebitCard",
       (SELECT "Name" FROM "BankCardCategory" WHERE "Id" = f."UsrCardCategoryId") AS card_category,
       (SELECT "Name" FROM "UsrCustomerSubtype" WHERE "Id" = f."UsrCustomerSubtypeId") AS subtype
FROM "FinApplication" f
LEFT JOIN "Product" p ON p."Id" = f."ProductId"
WHERE split_part(f."Number", ' /', 1) = '9';
If UsrCustomerSubtype gives an error, remove that line. The rest still works.

Fix

- On the page: open the application, go to the Debit card block, choose Card category (Visa Classic, Gold or Platinum), save, and move to Ready for settlement again.
- Merchant: the category should fill itself with Visa Platinum (locked). If it's empty on a merchant, send me the query result, because that rule should have done it.
