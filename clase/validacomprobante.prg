PARAMETERS xmlBase64
oWS = CREATEOBJECT( "VFP_Valida","https://cel.sri.gob.ec/comprobantes-electronicos-ws/RecepcionComprobantesOffline?wsdl") 
lcRespuesta = oWS.validarComprobante(xmlBase64)
IF oWS.iStatus != 0
lccadena='<soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">';
   +'<soap:Body>';
      +'<ns2:validarComprobanteResponse xmlns:ns2="http://ec.gob.sri.ws.recepcion">';
         +'<RespuestaRecepcionComprobante>';
            +'<estado>SIN CONEXION</estado>';
            +'<comprobantes/>';
         +'</RespuestaRecepcionComprobante>';
      +'</ns2:validarComprobanteResponse>';
   +'</soap:Body>';
+'</soap:Envelope>'	
CREATE CURSOR respuesta(xmlFile m)
SELECT  respuesta
INSERT INTO respuesta(xmlfile) values(lCcadena)
ELSE
ENDIF


DEFINE CLASS VFP_Valida AS CUSTOM
 * --- Definimos las propiedades ---
 sError = ""
 iStatus = 0 
 sURL_WS = ""
 * --- Definimos la función del WebService ---
 
 FUNCTION validarComprobante(arg1)
  * --- Paso 1. Creo el XML Request ---
  sXMLRequest = this.CreaRequest(arg1)
  pXMLResponse = ADDBS(SYS(2023)) + SYS(2015) + [.xml]
  * --- Paso 2. Ejecuto el WS | Paso 3. Obtengo el Response ---
  this.iStatus =  this.EjecutaWS( this.sURL_WS, sXMLRequest , pXMLResponse )
  IF this.iStatus != 0  && Ocurrió un error el cual está especificado en sError.
   RETURN ""
  ENDIF 


  sXMLResponse = FILETOSTR(pXMLResponse)
  
  * --- Parseamos el XML Response ---
  * --- Para el ejemplo está así, manejando texto, ustedes deben manejar XML (falta de tiempo, perdón) ---
  CREATE CURSOR respuesta(xmlFile m)

  SELECT  respuesta
  INSERT INTO respuesta(xmlfile) values(sXMLResponse)

  this.borraArchivo(pXMLResponse)
 ENDFUNC 
 
  *---------------------------------------------------
 FUNCTION EjecutaWS(pURL_WSDL, pFileRequest , pFileResponse )
 *---------------------------------------------------
    TRY 
     oHTTP = CREATEOBJECT('Msxml2.ServerXMLHTTP.6.0')
     oHTTP.OPEN("POST", pURL_WSDL, .F.)
     oHTTP.setRequestHeader("User-Agent", "EjecutandoWS desde Sacfin Profesional")
     oHTTP.setRequestHeader("Content-Type", "text/xml;charset=utf-8")
     oHTTP.SEND(pFileRequest)
    CATCH TO loErr
      this.sError = "Error: " + TRANSFORM(loErr.ErrorNo) +  " Mensaje: " + loErr.Message
      this.iStatus = -1      
    ENDTRY 
    IF this.iStatus != 0
     RETURN -1
    ENDIF 
     * --- Si el status es diferente a 200, ocurrió algún error de conectividad con el WS ---
     IF oHTTP.STATUS = 200
         RespuestaWS = oHTTP.responseText
      * --- Se genera el XML del response | Este es el paso 3!! ---
      STRTOFILE(STRCONV(RespuestaWS,9),pXMLResponse)
      this.iStatus = 0
      this.sError = ""
      RETURN 0
     ELSE
         this.sError = "Error: No se logró la conexión con el Web Service."
         this.iStatus = -1
   RETURN -1
     ENDIF
 ENDFUNC 

 *---------------------------------------------------
 FUNCTION CreaRequest(arg1)
 *---------------------------------------------------
 
TEXT TO sXMLRequest TEXTMERGE NOSHOW 
<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/" xmlns:ec="http://ec.gob.sri.ws.recepcion">
   <soapenv:Header/>
   <soapenv:Body>
      <ec:validarComprobante>
         <!--Optional:-->
         <xml><<arg1>></xml>
      </ec:validarComprobante>
   </soapenv:Body>
</soapenv:Envelope>
ENDTEXT 
  RETURN sXMLRequest
 ENDFUNC  
 *---------------------------------------------------


 *---------------------------------------------------
 FUNCTION BorraArchivo(pFile)
 *---------------------------------------------------
  IF FILE(pFile)
   DELETE FILE (pFile)
  ENDIF 
 ENDFUNC 
 *---------------------------------------------------


 *---------------------------------------------------
 * Evento constructor
 PROCEDURE Init
 *---------------------------------------------------
  LPARAMETERS tcURLWS
        this.sURL_WS = tcURLWS
        this.iStatus = 0
        this.sError = ""
 ENDPROC
 *---------------------------------------------------


ENDDEFINE 
