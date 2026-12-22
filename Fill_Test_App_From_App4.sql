To unblock app 9 now (customer server)

App 9's data is correct, so clear the old "Issue debit card" product parameter on this one application. Nothing else reads that parameter:
UPDATE "FinApplicationSpec" fs
SET "SpecificationListItemId" = NULL
FROM "FinApplication" f
WHERE fs."FinApplicationId" = f."Id"
  AND split_part(f."Number", ' /', 1) = '9'
  AND fs."SpecificationId" = '38771521-bc0a-4f11-9014-9dc135204e11';  -- "Issue debit card" parameter
Expect UPDATE 1. Then press F5 and move to Ready for settlement again. If you also remove the "Issue debit card" parameter from the product, as you did with Card categories, new applications won't hit this.

Merchant card category not locked after Settled

The "Final-stage lock" rules make Card category read-only from Settled onwards, except for System administrators. That exception is by design, so admins can correct data. If you're testing as Supervisor or any other admin, the field stays editable. Log in as a normal branch user and it should be locked.

If you want it locked for everyone, admins included, I can add a separate rule on uniteddelta: merchant + Settled or later → Card category read-only, no exceptions.

Two changes are ready for uniteddelta:
1. Should I change the validation process to check the real Issue debit card and Card category fields?
2. Should I lock Card category for merchants after Settled for all users, including admins?
