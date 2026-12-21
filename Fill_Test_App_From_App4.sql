BANKS rejected the ID type code we sent for the passport. The error is "-16: SPECIAL ID TYPE IS NOT DEFINED IN TEXT TABLE 1575", on the field inpTypeOfId. It fails now because app 8 is the first application to go to BANKS with a passport. All earlier ones used the Civil ID (type 1), which works.

Where the code comes from: the customer-creation code takes it from the system setting UsrMcia2Defaults:
- IdTypeNational: used for a Civil ID. The default is 1.
- IdTypePassport: used for a passport. The default is 4.

RTB's own list (DATA\id_type.xlsx, table 1575) says 4 = PASSPORT NUMBER_FIRST. So BANKS should accept 4. The customer server most likely has a different value in the setting, for example 9 like the old card setting had.

Check on the customer server:
SELECT s."Code", v."TextValue"
FROM "SysSettings" s JOIN "SysSettingsValue" v ON v."SysSettingsId" = s."Id"
WHERE s."Code" = 'UsrMcia2Defaults';
In the RTB integration log, the failed customer creation request for app 8 also shows the exact inpTypeOfId that was sent.

Fix:
- If IdTypePassport isn't 4: change it to 4, keeping the rest of the value as it is. Then run iisreset and use Retry BANKS customer creation on app 8.
- If it already is 4 and BANKS still refuses: RTB's test BANKS doesn't have code 4 in table 1575, even though their list says so. Then:
  - Ask RTB which code to use for a passport.
  - Meanwhile, test app 8 with a Civil ID instead: fill the Civil ID number and Civil ID expiry date, then retry.

On uniteddelta, the passport expiry rule is now in place. When a passport number is filled in Customer details (for individuals and merchants), the passport expiry date is required. For the customer server, you can add the same rule by hand in the page designer, or it comes with the next package install.

Paste me the UsrMcia2Defaults value, and I'll give you the exact text to put back.
