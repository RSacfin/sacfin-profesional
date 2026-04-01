Parameters tcclaveacceso, cambiente
If cambiente='2'
	ows = Createobject( "VFP_Autoriza","https://cel.sri.gob.ec/comprobantes-electronicos-ws/AutorizacionComprobantesOffline?wsdl")
Else
	ows = Createobject( "VFP_Autoriza","https://celcer.sri.gob.ec/comprobantes-electronicos-ws/RecepcionComprobantesOffline?wsdl")
Endif


lcrespuesta = ows.autorizacioncomprobante(tcclaveacceso)
If ows.istatus != 0
	WAIT WINDOW ows.serror NOWAIT 
*	oApp.Mensajebox(ows.serror,"0+16","Error al Autorizar Documento")
Else
Endif






Define Class vfp_autoriza As Custom
	* --- Definimos las propiedades ---
	serror = ""
	istatus = 0
	surl_ws = ""
	* --- Definimos la función del WebService ---

	Function autorizacioncomprobante(arg1)
		* --- Paso 1. Creo el XML Request ---
		sxmlrequest = This.crearequest(arg1)
		pxmlresponse = Addbs(Sys(2023)) + Sys(2015) + [.xml]

		* --- Paso 2. Ejecuto el WS | Paso 3. Obtengo el Response ---
		This.istatus =  This.ejecutaws( This.surl_ws, sxmlrequest , pxmlresponse )
		If This.istatus != 0  && Ocurrió un error el cual está especificado en sError.
			Return ""
		Endif
		sxmlresponse = Filetostr(pxmlresponse)
		* --- Parseamos el XML Response ---
		* --- Para el ejemplo está así, manejando texto, ustedes deben manejar XML (falta de tiempo, perdón) ---
		
		Create Cursor respuesta(xmlfile m)
        STRTOFILE(sxmlresponse,'RESPUESTAX.XML')
		Select  respuesta
		Insert Into respuesta(xmlfile) Values(sxmlresponse)

		This.borraarchivo(pxmlresponse)
	Endfunc


	*---------------------------------------------------
	Function ejecutaws(purl_wsdl, pfilerequest , pfileresponse )
		*---------------------------------------------------
		Try
			ohttp = Createobject('Msxml2.ServerXMLHTTP.6.0')
			ohttp.Open("POST", purl_wsdl, .F.)
			ohttp.setrequestheader("User-Agent", "EjecutandoWS desde Sacfin Profesional")
			ohttp.setrequestheader("Content-Type", "text/xml;charset=utf-8")
			ohttp.Send(pfilerequest)
		Catch To loerr
			This.serror = "Error: " + Transform(loerr.ErrorNo) +  " Mensaje: " + loerr.Message
			This.istatus = -1
		Endtry
		If This.istatus != 0
			Return -1
		Endif
		* --- Si el status es diferente a 200, ocurrió algún error de conectividad con el WS ---
		If ohttp.Status = 200
			respuestaws = ohttp.responsetext
			* --- Se genera el XML del response | Este es el paso 3!! ---
			Strtofile(Strconv(respuestaws,9),pxmlresponse)
			This.istatus = 0
			This.serror = ""
			Return 0
		Else
			This.serror = "Error: No se logró la conexión con el Web Service."
			This.istatus = -1
			Return -1
		Endif
	Endfunc
	*---------------------------------------------------


	*---------------------------------------------------
	Function crearequest(arg1)
		*---------------------------------------------------
		TEXT TO sXMLRequest TEXTMERGE NOSHOW
			<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/" xmlns:ec="http://ec.gob.sri.ws.autorizacion">
			   <soapenv:Header/>
			   <soapenv:Body>
			      <ec:autorizacionComprobante>
			         <!--Optional:-->
			         <claveAccesoComprobante><<arg1>></claveAccesoComprobante>
			      </ec:autorizacionComprobante>
			   </soapenv:Body>
			</soapenv:Envelope>
		ENDTEXT
		Return sxmlrequest
	Endfunc
	*---------------------------------------------------


	*---------------------------------------------------
	Function borraarchivo(pfile)
		*---------------------------------------------------
		If File(pfile)
			Delete File (pfile)
		Endif
	Endfunc
	*---------------------------------------------------


	*---------------------------------------------------
	* Evento constructor
	Procedure Init
		*---------------------------------------------------
		Lparameters tcurlws
		This.surl_ws = tcurlws
		This.istatus = 0
		This.serror = ""
	Endproc
	*---------------------------------------------------


Enddefine
