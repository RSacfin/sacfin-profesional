SET PROCEDURE TO UTILITY 
Set Library To myFll 
lodiskserial=''
?getdiskserial()
TRY
	lodiskserial=getdiskserial()
CATCH TO loerr
	lomess= "Error Api Mac/Equipo...."+CHR(13);
		+"ErrorNo:"+ STR(loerr.ERRORNO)+CHR(13);
		+ "LineNo:"+ STR(loerr.LINENO)+CHR(13);
		+ "Procedure:"+ loerr.PROCEDURE +CHR(13);
		+ "Message:"+ loerr.MESSAGE
	MESSAGEBOX (lomess,0+16,'SACFINPRO')
	RETURN
	
ENDTRY


	TEXT TO lcUrl TEXTMERGE NOSHOW PRETEXT 15
	https://sacfin-contable-api-production.up.railway.app/admin/0890033318001/<<loDiskSerial>>/start-session
	ENDTEXT
	lcjsonstr=gethttp(lcurl)
	STRTOFILE(lcjsonstr,'respuestaApi.log')
	lojson = CREATEOBJECT('Chilkat_9_5_0.JsonObject')
	lnsuccess = lojson.LOAD(lcjsonstr)
	IF (lnsuccess <> 1) THEN
		RELEASE lojson
	ENDIF
	lcmessage=lojson.stringof("message")
	IF lojson.SIZE>=13
		louserobj = lojson.objectat(1)
		loequiposobj=louserobj.objectat(15)
		lcwsri=IIF(louserobj.stringof("wsri")='false',0,1)
		lcapiwhatsapp=IIF(louserobj.stringof("apiWhatsapp")='false',0,1)
		lcagricola=IIF(louserobj.stringof("agricola")='false',0,1)
		lcestado=IIF(louserobj.stringof("estado")='false',0,1)
		lchotel=IIF(louserobj.stringof("hotel")='false',0,1)
		lcrestaurante=IIF(louserobj.stringof("restaurante")='falase',0,1)
		lcfincas=IIF(louserobj.stringof("fincas")='false',0,1)
		lcaguapotable=IIF(louserobj.stringof("aguaPotable")='false',0,1)
		lcnomina=IIF(louserobj.stringof("nomina")='false',0,1)
		lccontabilidad=IIF(louserobj.stringof("contabilidad")='false',0,1)
		lcapptelefonica=IIF(louserobj.stringof("appTelefonica")='false',0,1)
		lctributacion=IIF(louserobj.stringof("tributacion")='false',0,1)
		lcdatosper=IIF(louserobj.stringof("datosPersonales")='false',0,1)
		lcplan=louserobj.stringof("plan")
		lccontrato=louserobj.stringof("contrato")
		lctoken=louserobj.stringof("jwtToken")
		lcmac=loequiposobj.stringof("mac")
		lcestadoequipo=IIF(loequiposobj.stringof("state")='false',0,1)
		CREATE CURSOR datauser(wsri N(8), apiwhatsapp N(8), agricola N(8), estado N(8), hotel N(8), restaurante N(8),  fincas N(8), aguapotable N(8),;
			nomina N(8),  contabilidad N(8), apptelefonica N(8), state N(8), lcmac c(100), plan c(30), contrato c(30), minas N(8) DEFAULT 0, tributacion N(8), datosper N(8))
		INSERT INTO datauser(wsri , apiwhatsapp , agricola  , estado , hotel , restaurante ,  fincas , aguapotable ,;
			nomina ,  contabilidad , apptelefonica , state , lcmac, plan, contrato, tributacion,datosper) VALUES (lcwsri, lcapiwhatsapp, lcagricola, lcestado, lchotel,;
			lcrestaurante, lcfincas, lcaguapotable, lcnomina, lccontabilidad, lcapptelefonica,  lcestadoequipo, lcmac,lcplan, lccontrato,;
			lctributacion, lcdatosper)
BROWSE 			
	ENDIF 			