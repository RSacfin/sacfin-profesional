Parameters cedula
oWS = Createobject( "VFP_WebService","http://datosec.com/app/datosfiscales/consultaDeDatos.php?wsdl")
lcRespuesta = oWS.consultaDeDatos(Cedula, "999", "1001", "3003", "152439", "webService", "pazminoa43dqsa0v55e2qo6889tj7f9t2")  &&procelec33e9af2eb1f284d69278fd93be588f86
*lcRespuesta =oWS.consultaDeDatos(Cedula, "999", "1001", "1001", "Leonidas", "002", "procelec33e9af2eb1f284d69278fd93be588f86")  &&
If ows.istatus != 0
	Messagebox(ows.serror,0+16,"Error al consultar al registro civil")
Else
Endif

Define Class vfp_webservice As Custom


	* --- Definimos las propiedades ---
	serror = ""
	istatus = 0
	surl_ws = ""


	* --- Definimos la función del WebService ---
	Function consultadedatos(arg1,arg2,arg3,arg4,arg5,arg6,arg7)


		* --- Paso 1. Creo el XML Request ---
		sxmlrequest = This.crearequest(arg1,arg2,arg3,arg4,arg5,arg6,arg7)

		pxmlresponse = Addbs(Sys(2023)) + Sys(2015) + [.xml]

		* --- Paso 2. Ejecuto el WS | Paso 3. Obtengo el Response ---
		This.istatus =  This.ejecutaws( This.surl_ws, sxmlrequest , pxmlresponse )


		If This.istatus != 0  && Ocurrió un error el cual está especificado en sError.
			Return ""
		Endif
		sxmlresponse = Filetostr(pxmlresponse)
        =ReadXML(pxmlresponse)


		* --- Parseamos el XML Response ---
		* --- Para el ejemplo está así, manejando texto, ustedes deben manejar XML (falta de tiempo, perdón) ---
		*Create Cursor rCivil(campo1 c(13), campo2 c(80), campo3 c(1), campo4 c(80))

		*sRespuestaWS = "insert into rcivil(campo1, campo2, campo3, campo4) values('"+Alltrim(Strextract(sXMLResponse ,'<identificacion xsi:type="xsd:string">','</identificacion>'))+"', '"
		*sRespuestaWS =sRespuestaWS + Alltrim(Strextract(sXMLResponse ,'<razonsocial xsi:type="xsd:string">','</razonsocial>'))+"', '"
		*sRespuestaWS =sRespuestaWS + Alltrim(Strextract(sXMLResponse ,'<tipo xsi:type="xsd:string">','</tipo>'))+"', '"
		*sRespuestaWS =sRespuestaWS + Alltrim(Strextract(sXMLResponse ,'<mensaje xsi:type="xsd:string">','</mensaje>'))+"')"
		*&sRespuestaWS
		This.borraarchivo(pxmlresponse)
		*Return sRespuestaWS

	Endfunc


	*---------------------------------------------------
	Function ejecutaws(purl_wsdl, pfilerequest , pfileresponse )
		*---------------------------------------------------
		Try
			ohttp = Createobject('Msxml2.ServerXMLHTTP.6.0')
			ohttp.Open("POST", purl_wsdl, .F.)
			ohttp.setrequestheader("User-Agent", "EjecutandoWS desde VFP - Sacfin Pro")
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
			Strtofile(Alltrim(respuestaws),pxmlresponse,4) &&STRCONV(RespuestaWS,8)
			Strtofile(Alltrim(respuestaws),'pXMLResponse.xml',4) &&STRCONV(RespuestaWS,8)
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
	Function crearequest(arg1, arg2, arg3, arg4, arg5, arg6, arg7)
		*---------------------------------------------------
		TEXT TO sXMLRequest TEXTMERGE NOSHOW
<soapenv:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/" xmlns:con="http://datosec.com/app/datosfiscales/consultaDeDatos.php">
   <soapenv:Header/>
   <soapenv:Body>
      <con:consultaDeDatos soapenv:encodingStyle="http://schemas.xmlsoap.org/soap/encoding/">
         <cedulaRUC xsi:type="xsd:string"><<arg1>></cedulaRUC>
         <accesoAutorizacion xsi:type="xsd:int"><<arg2>></accesoAutorizacion>
         <accesoNegocio xsi:type="xsd:int"><<arg3>></accesoNegocio>
         <accesoEstablecimiento xsi:type="xsd:int"><<arg4>></accesoEstablecimiento>
         <plan xsi:type="xsd:string"><<arg5>></plan>
         <usuario xsi:type="xsd:string"><<arg6>></usuario>
         <key xsi:type="xsd:string"><<arg7>></key>
      </con:consultaDeDatos>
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
			*	Delete File (pFile)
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
