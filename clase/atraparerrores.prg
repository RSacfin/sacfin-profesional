Lparameters tnerrornro, tcmensaje1, tcmensaje2, tcprograma, tnlineanro

l_regerror =  'Error No. ' + Alltrim(Str(tnerrornro)) + Chr(13) + ;
	tcmensaje1+ Chr(13) + ;
	tcmensaje2+ Chr(13) + ;
	'llamado en: ' + tcprograma+ Chr(13) + ;
	'linea No. ' + Alltrim(Str(tnlineanro)) + Chr(13)

Set Textmerge On

Set Textmerge To 'sacfinpro.err' Additive Noshow
  \< - - - - - - - - - - - - - - - - >
  \<<DATETIME()>>
  \<<l_regerror>>
Set Textmerge To
Set Textmerge Off

Do Case
	Case tnerrornro=1429
		oapp.mensajebox("Nº: "+Alltrim(Str(tnerrornro))+Chr(13)+;
			+tcmensaje1+Chr(13)+;
			+tcmensaje2+Chr(13)+;
			+"Programa: "+tcprograma+Chr(13)+;
			+"Linea: "+Alltrim(Str(tnlineanro)),"0+16",'Control de Errores'	)

	Case tnerrornro=1943

	Case tnerrornro=1429

	Case tnerrornro=1049


	Case tnerrornro=1300

	Case tnerrornro=1925

	Case tnerrornro=1029

	Case tnerrornro=1152
		oapp.mensajebox("Nº: "+Alltrim(Str(tnerrornro))+Chr(13)+;
			+tcmensaje1+Chr(13)+;
			+tcmensaje2+Chr(13)+;
			+"Programa: "+tcprograma+Chr(13)+;
			+"Linea: "+Alltrim(Str(tnlineanro)),"0+16",'Control de Errores'	)

	Case tnerrornro=1957
		oapp.mensajebox("Impresora no disponible, verifique por favor...","0+16",'Sacfin Profesional')
	Case tnerrornro=1961
	Case tnerrornro=1429
	
	Case tnerrornro=1252
		oapp.mensajebox("Nº: "+Alltrim(Str(tnerrornro))+Chr(13)+;
			+tcmensaje1+Chr(13)+;
			+tcmensaje2+Chr(13)+;
			+"Programa: "+tcprograma+Chr(13)+;
			+"Linea: "+Alltrim(Str(tnlineanro)),"0+16",'Control de Errores')
	
	
	Case tnerrornro=1812
		oapp.mensajebox("Nº: "+Alltrim(Str(tnerrornro))+Chr(13)+;
			+tcmensaje1+Chr(13)+;
			+tcmensaje2+Chr(13)+;
			+"Programa: "+tcprograma+Chr(13)+;
			+"Linea: "+Alltrim(Str(tnlineanro)),"0+16",'Control de Errores')
	
	Case tnerrornro=18
		oapp.mensajebox("Nº: "+Alltrim(Str(tnerrornro))+Chr(13)+;
			+tcmensaje1+Chr(13)+;
			+tcmensaje2+Chr(13)+;
			+"Programa: "+tcprograma+Chr(13)+;
			+"Linea: "+Alltrim(Str(tnlineanro)),"0+16",'Control de Errores')
	
	Case tnerrornro=1426
		Set Default To c:\sacfin
		Run /N regsvr32 /s mswinsck.ocx
	Otherwise
		MESSAGEBOX("Nº: "+Alltrim(Str(tnerrornro))+Chr(13)+;
			+tcmensaje1+Chr(13)+;
			+tcmensaje2+Chr(13)+;
			+"Programa: "+tcprograma+Chr(13)+;
			+"Linea: "+Alltrim(Str(tnlineanro)),0+16,'Control de Errores')
Endcase
Return
