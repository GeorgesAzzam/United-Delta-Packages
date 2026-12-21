UPDATE "SysSettingsValue" v
   SET "TextValue" = 'ChannelId=499;CcReqType=0;IdTypeNational=1;IdTypePassport=4;AnnRevenue=0;SolcBy=;EmbossMax=26'
  FROM "SysSettings" s
 WHERE v."SysSettingsId" = s."Id" AND s."Code" = 'UsrCcs11Defaults';

UPDATE "SysSettingsValue" v
   SET "BooleanValue" = false
  FROM "SysSettings" s
 WHERE v."SysSettingsId" = s."Id" AND s."Code" = 'UsrFusionManualDecisionEnabled';