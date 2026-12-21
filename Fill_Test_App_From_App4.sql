UPDATE "AppForm" a
   SET "UsrPassportExpiryDate" = (now() + interval '5 years')::date, "ModifiedOn" = now() AT TIME ZONE 'UTC'
  FROM "FinApplication" f
 WHERE a."FinApplicationId" = f."Id" AND a."ParentAppFormId" IS NULL
   AND split_part(f."Number", ' /', 1) = '8';
