Define Class signaturesri As Custom OlePublic
   lcclave         = ''
   lcmail          = ''
   lcpassemail     = ''
   lcfono          = ''
   lnresultado     = 0
   lcpasssignature = ''
   lcfirma         = ''
   lcpathsign	   = ''
   lcpathgen	   = ''
   loresp          = ''
   lcmensaje       = ''
   lcestado        = ''
   lcformatfac	   = ''
   lcformatret     = ''
   lcformatgui     = ''
   lcformatncr     = ''
   lcformatnde     = ''
   lcformatliq     = ''
   lcdocpdfs	   = ''
   lcrechaza       = ''
   lcautoriza      = ''
   lcsmtpserver    = ''
   lcsmtpport      = 0
   lcambiente      = ''
   lctipoemision   = '1'
   serror          = ""
   istatus         = 0
   surl_ws         = ''
   leyenda1        = ''
   preciosventasiniva= 0
   agenteretencion = 0
   codigocontribuyente = ''
   siconta        = ''
   resolucion     =''
   resolucion2    =''
   lcempresa      = ''
   lcruc          = ''
   lcdireccion    = ''
   lcrazon        = ''
   lcfechaaut     = ''
   lcinfo         = ''
   lcIdentificador= ''
   


   Procedure signature_send
      This.serror = ""
      This.istatus = 0
      cbiblioteca='C:\SACFIN\firma.exe'
      If !File(cbiblioteca)
         Return
      Endif
      cpassw=This.lcpasssignature
      cfirma=This.lcfirma
      cxmlfile=This.lcpathgen+Alltrim(This.lcclave)+'.xml'
      xmloutput=Alltrim(This.lcclave)+'.xml'
      cfirmados=Alltrim(This.lcpathsign)
      
      If File(Alltrim(Upper(cxmlfile)))
         oshell = Createobject("WScript.Shell")
         oshell.Run(cbiblioteca+' '+cfirma+' '+cpassw+' '+cxmlfile+' '+cfirmados+' '+xmloutput,0,.T.)
        * oshell.release()
         Delete File (cxmlfile) recycle
         lcfilesign=This.lcpathsign+Alltrim(This.lcclave)+'.xml'
         Set Procedure To base64helper Additive
         Local lofile As "base64Helper", xdoc As msxml2.domdocument, lchtml, loshell
         lofile = Createobject("base64Helper")
         xdoc = Createobject( "msxml.domdocument")
         If File(lcfilesign)
            m.codificado=Alltrim(lofile.encodefile(Alltrim(lcfilesign)))
            m.codificado=Substr(m.codificado,1,Len(m.codificado)-1)  && esto lo uso porque descubrí que si esto me fallaba .
            This.validacomprobante(m.codificado)
            Sleep(500)
            DO CASE 
            CASE This.lcestado='RECIBIDA'
               This.autorizacioncomprobante(This.lcclave)
            CASE this.lcIdentificador='43'
               This.autorizacioncomprobante(This.lcclave)
             CASE this.lcIdentificador='45'
               This.autorizacioncomprobante(This.lcclave)
            ENDCASE 
            
         Endif
      ENDIF
      
      
      
   Endproc

   Procedure validacomprobante
      Parameters xmlbase64
      lcrespuesta = This.validarcomprobante(xmlbase64)
      If This.istatus != 0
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

      Endif

   Function validarcomprobante(arg1)
      This.surl_ws="https://cel.sri.gob.ec/comprobantes-electronicos-ws/RecepcionComprobantesOffline?wsdl"
      * --- Paso 1. Creo el XML Request ---
      sxmlrequest = This.crearequest(arg1)
      pxmlresponse = Addbs(Sys(2023)) + Sys(2015) + [.xml]
      * --- Paso 2. Ejecuto el WS | Paso 3. Obtengo el Response ---
      This.istatus =  This.ejecutaws( This.surl_ws, sxmlrequest , pxmlresponse )

      If This.istatus != 0  && Ocurrió un error el cual está especificado en sError.
         *this.loresp='Ocurrió un error el cual está especificado en sError.'
         Return ""
      Endif
      *sxmlresponse = Filetostr(pxmlresponse)
      * --- Parseamos el XML Response ---
      * --- Para el ejemplo está así, manejando texto, ustedes deben manejar XML (falta de tiempo, perdón) ---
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
         Strtofile(respuestaws,'valida.xml')
         lcrecepcion=Strextract(Strconv(respuestaws,9),'<RespuestaRecepcionComprobante>','</RespuestaRecepcionComprobante>')
         lcestado=Strextract(lcrecepcion,'<estado>','</estado>')
         lcclaveacceso=Strextract(lcrecepcion,'<claveAcceso>','</claveAcceso>')
         this.lcIdentificador=Strextract(lcrecepcion,'<identificador>','</identificador>')
         lcmensaje=Strextract(lcrecepcion,'</identificador><mensaje>','</mensaje>')
         lcinfoad=Strextract(lcrecepcion,'<informacionAdicional>','</informacionAdicional>')
         lctipo=Strextract(lcrecepcion,'<tipo>','</tipo>')
         This.lcestado       = lcestado
         This.lcmensaje      = lcmensaje
         This.lcfechaaut     = ''
         This.lcinfo         = lcinfoad


         If lcestado<>'RECIBIDA'
             This.loresp='['+lctipo+']'+  lcestado+Chr(13);
               +'Nº:'+this.lcidentificador+lcclaveacceso+Chr(13);
               +lcmensaje+Chr(13);
               +lcinfoad
         ELSE
          This.loresp=lcestado
         Endif

         * --- Se genera el XML del response | Este es el paso 3!! ---
         This.istatus = 0
         This.serror = ""
         Return 0
      Else
         This.serror = "Error: No se logró la conexión con el Web Service."
         This.istatus = -1
         Return -1
      Endif
   Endfunc



   Function ejecutaws1(purl_wsdl, pfilerequest , pfileresponse )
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
         Strtofile(Strconv(respuestaws,9),'autoriza.xml')
         respuestaws = ohttp.responsetext
         lcrecepcion=Strextract(Strconv(respuestaws,9),'<RespuestaAutorizacionComprobante>','</RespuestaAutorizacionComprobante>')
         lcclaveacceso=Strextract(lcrecepcion,'<claveAccesoConsultada>','</claveAccesoConsultada>')
         lcnumautoriz=Strextract(lcrecepcion,'<numeroAutorizacion>','</numeroAutorizacion>')
         lcfecautoriz=Strextract(lcrecepcion,'<fechaAutorizacion>','</fechaAutorizacion>')
         lcestado=Strextract(lcrecepcion,'<estado>','</estado>')
         lctipo=Strextract(lcrecepcion,'<tipo>','</tipo>')
         lcinfo=Strextract(lcrecepcion,'<informacionAdicional>','</informacionAdicional>')
         lcmess=Strextract(lcrecepcion,'</identificador><mensaje>','</mensaje>')
         this.lcIdentificador=Strextract(lcrecepcion,'<identificador>','</identificador>')


         This.lcestado       =lcestado
         This.lcfechaaut     = lcfecautoriz
         This.lcinfo         = lcinfo

         If lctipo='ERROR'
            This.loresp='['+lctipo+']: '+  lcestado+Chr(13);
               +lcmess+Chr(13);
               +lcinfo
         Else
            This.loresp='['+lcclaveacceso+']: '+  lcestado+Chr(13);
               +'Nº Autorización : '+lcnumautoriz+Chr(13);
               +'Fecha           : '+ lcfecautoriz
         Endif

         This.istatus = 0
         This.serror = ""
         Return 0
      Else
         This.serror = "Error: el autorizar el documento."
         This.istatus = -1
         Return -1
      Endif
   Endfunc

   *---------------------------------------------------
   Function crearequest(arg1)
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
      Return sxmlrequest
   Endfunc


   Function crearequest1(arg1)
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
      *   This.lcclave         = ''
      *   This.lcmail          = ''
      *   This.lcfono          = ''
      *  This.lnresultado     = 0
      *   This.lcpasssignature = ''
      *   This.lcfirma         = ''
      *   This.lcpathsign	   = ''
      *   This.lcpathgen	   = ''
      This.serror = ""
      This.istatus = 0
      This.surl_ws = ''
      *   lThis.oresp=''
		DECLARE Integer Sleep IN Win32API Integer

   Endproc
   *---------------------------------------------------

   Function autorizacioncomprobante(arg1)
      * --- Paso 1. Creo el XML Request ---
      sxmlrequest = This.crearequest1(arg1)
      pxmlresponse = Addbs(Sys(2023)) + Sys(2015) + [.xml]
      This.surl_ws="https://cel.sri.gob.ec/comprobantes-electronicos-ws/AutorizacionComprobantesOffline?wsdl"
      * --- Paso 2. Ejecuto el WS | Paso 3. Obtengo el Response ---
      This.istatus =  This.ejecutaws1( This.surl_ws, sxmlrequest , pxmlresponse )
      If This.istatus != 0  && Ocurrió un error el cual está especificado en sError.
         Return ""
      Endif
      * --- Parseamos el XML Response ---
      * --- Para el ejemplo está así, manejando texto, ustedes deben manejar XML (falta de tiempo, perdón) ---
      This.borraarchivo(pxmlresponse)
   Endfunc
Enddefine






