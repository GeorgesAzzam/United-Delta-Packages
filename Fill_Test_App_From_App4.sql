SELECT f."Number",
       p."Name"  AS product,
       yn."Name" AS issue_debit_card,
       cc."Name" AS card_category,
       st."Name" AS subtype
FROM "FinApplication" f
LEFT JOIN "Product"            p  ON p."Id"  = f."ProductId"
LEFT JOIN "BaseYesNoLookup"    yn ON yn."Id" = f."UsrIssueDebitCardId"
LEFT JOIN "BankCardCategory"   cc ON cc."Id" = f."UsrCardCategoryId"
LEFT JOIN "UsrCustomerSubtype" st ON st."Id" = f."UsrCustomerSubtypeId"
WHERE split_part(f."Number", ' /', 1) = '9';
