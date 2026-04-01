Parameters Cedula
*cedula='1712302510'
oWS = Createobject( "VFP_WebService","http://datosec.com/app/datosfiscales/consultaDeDatos.php?wsdl")
lcRespuesta = oWS.consultaDeDatos(Cedula, "999", "1001", "3003", "152439", "webService", "pazminoa43dqsa0v55e2qo6889tj7f9t2")  &&procelec33e9af2eb1f284d69278fd93be588f86
*lcRespuesta =oWS.consultaDeDatos(Cedula, "999", "1001", "1001", "Leonidas", "002", "procelec33e9af2eb1f284d69278fd93be588f86")  &&

If oWS.iStatus != 0
	oApp.Mensajebox(oWS.sError,"0+16","Error al consultar al registro civil")
	Else
Endif




Define Class VFP_WebService As Custom


	* --- Definimos las propiedades ---
	sError = ""
	iStatus = 0
	sURL_WS = ""


	* --- Definimos la función del WebService ---
	Function consultaDeDatos(arg1,arg2,arg3,arg4,arg5,arg6,arg7)


		* --- Paso 1. Creo el XML Request ---
		sXMLRequest = This.CreaRequest(arg1,arg2,arg3,arg4,arg5,arg6,arg7)

		pXMLResponse = Addbs(Sys(2023)) + Sys(2015) + [.xml]

		* --- Paso 2. Ejecuto el WS | Paso 3. Obtengo el Response ---
		This.iStatus =  This.EjecutaWS( This.sURL_WS, sXMLRequest , pXMLResponse )


		If This.iStatus != 0  && Ocurrió un error el cual está especificado en sError.
			Return ""
		ENDIF
		oApp.wsri(pXMLResponse)
		
		sXMLResponse = Filetostr(pXMLResponse)
		strtofile(sXMLResponse,'CEDULA.XML')
		* --- Parseamos el XML Response ---
		* --- Para el ejemplo está así, manejando texto, ustedes deben manejar XML (falta de tiempo, perdón) ---
		*Create Cursor rCivil(campo1 c(13), campo2 c(80), campo3 c(1), campo4 c(80))

		*sRespuestaWS = "insert into rcivil(campo1, campo2, campo3, campo4) values('"+Alltrim(Strextract(sXMLResponse ,'<identificacion xsi:type="xsd:string">','</identificacion>'))+"', '"
		*sRespuestaWS =sRespuestaWS + Alltrim(Strextract(sXMLResponse ,'<razonsocial xsi:type="xsd:string">','</razonsocial>'))+"', '"
		*sRespuestaWS =sRespuestaWS + Alltrim(Strextract(sXMLResponse ,'<tipo xsi:type="xsd:string">','</tipo>'))+"', '"
		*sRespuestaWS =sRespuestaWS + Alltrim(Strextract(sXMLResponse ,'<mensaje xsi:type="xsd:string">','</mensaje>'))+"')"
		*&sRespuestaWS
		This.borraArchivo(pXMLResponse)
	*Return sRespuestaWS

	Endfunc


	*---------------------------------------------------
	Function EjecutaWS(pURL_WSDL, pFileRequest , pFileResponse )
		*---------------------------------------------------
		Try
			oHTTP = Createobject('Msxml2.ServerXMLHTTP.6.0')
			oHTTP.Open("POST", pURL_WSDL, .F.)
			oHTTP.setRequestHeader("User-Agent", "EjecutandoWS desde VFP - Sacfin Pro")
			oHTTP.setRequestHeader("Content-Type", "text/xml;charset=utf-8")
			oHTTP.Send(pFileRequest)
		Catch To loErr
		    IF loErr.ErrorNo=1429
			This.sError = "[Sistema caido] WEB SERVICES DATOS PERSONALES" 
			ELSE
			This.sError = "Error: " + Transform(loErr.ErrorNo) +  " Mensaje: " + loErr.Message
			endif
			This.iStatus = -1
		Endtry
		If This.iStatus != 0
			Return -1
		Endif
		* --- Si el status es diferente a 200, ocurrió algún error de conectividad con el WS ---
		If oHTTP.Status = 200
			RespuestaWS = oHTTP.responseText
			* --- Se genera el XML del response | Este es el paso 3!! ---
			Strtofile(Alltrim(RespuestaWS),pXMLResponse,4) &&STRCONV(RespuestaWS,8)
			Strtofile(Alltrim(RespuestaWS),'pXMLResponse.xml',4) &&STRCONV(RespuestaWS,8)
			This.iStatus = 0
			This.sError = ""
			Return 0
		Else
			This.sError = "Error: No se logró la conexión con el Web Service."
			This.iStatus = -1
			Return -1
		Endif
	Endfunc
	*---------------------------------------------------


	*---------------------------------------------------
	Function CreaRequest(arg1, arg2, arg3, arg4, arg5, arg6, arg7)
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
		Return sXMLRequest
	Endfunc
	*---------------------------------------------------


	*---------------------------------------------------
	Function borraArchivo(pFile)
		*---------------------------------------------------
		If File(pFile)
		*	Delete File (pFile)
		Endif
	Endfunc
	*---------------------------------------------------


	*---------------------------------------------------
	* Evento constructor
	Procedure Init
		*---------------------------------------------------
		Lparameters tcURLWS
		This.sURL_WS = tcURLWS
		This.iStatus = 0
		This.sError = ""
	Endproc
	*---------------------------------------------------


Enddefine
