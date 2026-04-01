CLEAR
TCNUM_DOC='1712302510001'
Local LCURL, LCJSON, LCHTML, LCRESPONSETEXT, LCTEXTO, LCMSG
LCHTML = ""
LCRESPONSETEXT = ""
LCURL = "https://sri-en-linea.com/ruc/" +  + TCNUM_DOC
#Define CRLF Chr(13)+Chr(10)
Local OERR As Exception
Local SW As BOOLEAN
SW = .T.
Try
   LOXMLHTTP = Createobject("MSXML2.XMLHTTP.6.0")
   LOXMLHTTP.Open("GET" , LCURL, .F.)
   LOXMLHTTP.Send()
   If LOXMLHTTP.Status = 200
      LCRESPONSETEXT =STREXTRACT(LOXMLHTTP.RESPONSETEXT,'<div id="inmuebledesc">','<div style="clear:both;">')
      Strtofile(LCRESPONSETEXT,'sri5.txt')
   ENDIF
	loOccurs=Occurs('<div class="inmueblefila">',LCRESPONSETEXT)
	For i=1 To loOccurs
		loEtiqueta=Strextract(LCRESPONSETEXT, '<div class="inmueblecampo1">', '</div>',i)
		loValor=Strextract(LCRESPONSETEXT, '<div class="inmueblecampo2 paddtop"', '</div>',i)
		? loEtiqueta+' '+UPPER(STRTRAN(loValor,'>',''))
	ENDFOR
   Release LOXMLHTTP
Catch To OERR
   Do Case
      Case OERR.ErrorNo=1429
         Messagebox("SRI en linea esta caido...",4112,'Sacfin Pro') &&4112
      Otherwise
         LCERRORMSG = "Error:" + CRLF + CRLF + ;
            "[  Error: ] " + Str(OERR.ErrorNo) + CRLF + ;
            "[  Mensaje: ] " + OERR.Message
         Messagebox(LCERRORMSG,4112,'Sacfin Pro')
   Endcase
   SW = .F.
   Release LOXMLHTTP
ENDTRY
