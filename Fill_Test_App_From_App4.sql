That's the same error text, so I still can't tell from it which code was sent. This query reads the exact value from the integration log. Run it in pgAdmin on the customer server:

SELECT "CreatedOn", "UsrApiName", "UsrRecordNumber", "UsrIsSuccess", "UsrResultCode",
       substring("UsrRequestBody" from '(?i)inpTypeOfId[^0-9A-Za-z]{0,40}([0-9]+)') AS type_of_id_sent,
       substring("UsrRequestBody" from '(?i)inpIdNum[^0-9A-Za-z]{0,40}([0-9A-Za-z]+)') AS id_number_sent
FROM "UsrRTBIntegrationLog"
WHERE split_part("UsrRecordNumber", ' /', 1) = '8'
ORDER BY "CreatedOn" DESC
LIMIT 5;

"2026-12-21 12:51:47.178575"	"BANKS create customer"	"8 / Checking account"	false	"ERROR"	"4"	
"2026-12-21 12:49:40.401559"	"BANKS create customer"	"8 / Checking account"	false	"ERROR"	"4"	
"2026-12-21 12:38:19.787476"	"BANKS create customer"	"8 / Checking account"	false	"ERROR"	"4"	
"2026-12-21 12:32:32.720555"	"BANKS create customer"	"8 / Checking account"	false	"VALIDATION"		
"2026-12-21 12:29:49.333416"	"BANKS risk score"	"8 / Checking account"	true	"LOW"		"ber"

If type_of_id_sent comes back empty, run this one and paste me the body of the newest customer-creation row:
SELECT "CreatedOn", "UsrApiName", left("UsrRequestBody", 3000) AS body
FROM "UsrRTBIntegrationLog"
WHERE split_part("UsrRecordNumber", ' /', 1) = '8'
ORDER BY "CreatedOn" DESC LIMIT 1;

"2026-12-21 12:51:47.178575"	"BANKS create customer"	"<soapenv:Envelope xmlns:soapenv=""http://schemas.xmlsoap.org/soap/envelope/"" xmlns:ban=""http://com/icsfs/banks/ws/BanksMiddleware_PE04MCIB0.wsdl"" xmlns:typ=""http://com/icsfs/banks/ws/BanksMiddleware_PE04MCIB0.wsdl/types/"">
  <soapenv:Header/>
  <soapenv:Body>
    <ban:e04mcia2>
      <reqLanInd_inout>1</reqLanInd_inout>
      <inpChannelId_inout>499</inpChannelId_inout>
      <inpChannelRefNum_inout>CRM-MCIA2-20261221125146674</inpChannelRefNum_inout>
      <inpExtraData_inout>
        <typ:ExtraDataRecoUser>
          <typ:VFieldType>0</typ:VFieldType>
          <typ:VFieldName>0</typ:VFieldName>
          <typ:VFieldValue>0</typ:VFieldValue>
        </typ:ExtraDataRecoUser>
      </inpExtraData_inout>
      <inpBraCode>301</inpBraCode>
      <inpRelType>1</inpRelType>
      <inpTitCode>1</inpTitCode>
      <inpNameLine1Ref>TG</inpNameLine1Ref>
      <inpNameLine2Ref>WEGS</inpNameLine2Ref>
      <inpShoNameRef>TG WEGS</inpShoNameRef>
      <inpStreetRef>STREET 64</inpStreetRef>
      <inpBuildNumRef>1</inpBuildNumRef>
      <inpResSta>1</inpResSta>
      <inpDisAddRef>ALGIERS</inpDisAddRef>
      <inpFlatNumRef>1</inpFlatNumRef>
      <inpBlockNo>1</inpBlockNo>
      <inpStreetNo>1</inpStreetNo>
      <inpBuildFlag>1</inpBuildFlag>
      <inpAddLine1Ref>ALGIERS</inpAddLine1Ref>
      <inpAddLine2Ref>STREET 64</inpAddLine2Ref>
      <inpNameLine1Oth>حسن علي</inpNameLine1Oth>
      <inpNameLine2Oth>كريم كريم</inpNameLine2Oth>
      <inpShoNameOth>حسن علي كريم</inpShoNameOth>
      <inpStreetOth>64</inpStreetOth>
      <inpBuildNumOth>1</inpBuildNumOth>
      <inpDisAddOth>الجزائر</inpDisAddOth>
      <inpFlatNumOth>1</inpFlatNumOth>
      <inpAddLine1Oth>الجزائر</inpAddLine1Oth>
      <inpAddLine2Oth>64</inpAddLine2Oth>
      <inpPostcode>1503</inpPostcode>
      <inpPoBoxNum>0</inpPoBoxNum>
      <inpCityLocCode>2101</inpCityLocCode>
      <inpTelNum1>0</inpTelNum1>
      <inpTelNum2>0</inpTelNum2>
      <inpFaxNum>0</inpFaxNum>
      <inpMobNum>009647703262357</inpMobNum>
      <inpMobNum2>0</inpMobNum2>
      <inpSrvcMob1>0</inpSrvcMob1>
      <inpSrvcMob2>0</inpSrvcMob2>
      <inpEmail>merch@gmail.com</inpEmail>
      <inpChqBookCusName>TG WEGS</inpChqBookCusName>
      <inpResiCode>1</inpResiCode>
      <inpCouOfResi>12</inpCouOfResi>
      <inpNationality>368</inpNationality>
      <inpSecNationality/>
      <inpTypeOfId>4</inpTypeOfId>
      <inpNatNum>43536789</inpNatNum>
      <inpIdExpDate>21122031</inpIdExpDate>
      <inpSocSecNum>0</inpSocSecNum>
      <inpRegNum>0</inpRegNum>
      <inpRegCou>368</inpRegCou>
      <inpEcoSec>46</inpEcoSec>
      <inpCusClass>2</inpCusClass>
      <inpTypeOfDep>20</inpTypeOfDep>
      <inpCustSeg/>
      <inpState>0</inpState>
      <inpProvince>0</inpProvince>
      <inpDistrict>0</inpDistrict>
      <inpTown>ALGIERS</inpTown>
      <inpMothName/>
      <inpBirthCou>368</inpBirthCou>
      <inpBirthPlace>GVSDF</inpBirthPlace>
      <inpBirthDate>05081969</inpBirthDate>
      <inpCustMang/>
      <inp"
       
What it tells us:
- Not 4: the old cached value was used. Run iisreset, then retry.
- 4: RTB's test BANKS refuses 4 for a passport. Then:
  - Ask RTB for the right passport code, using the email text from my last message.
  - Meanwhile, put a Civil ID number and Civil ID expiry date on app 8 and retry, so the rest of the merchant test can continue.
