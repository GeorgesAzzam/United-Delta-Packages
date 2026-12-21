SELECT f."Number",
       (SELECT "Name" FROM "Country" WHERE "Id" = a."CitizenshipId") AS citizenship,
       a."UsrCivilIdNumber", a."UsrCivilIdExpiryDate"::date,
       a."UsrPassportNumber", a."UsrPassportExpiryDate"::date
FROM "FinApplication" f
JOIN "AppForm" a ON a."FinApplicationId" = f."Id" AND a."ParentAppFormId" IS NULL
WHERE split_part(f."Number", ' /', 1) = '8';
