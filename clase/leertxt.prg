*Code Snippet
Clear
Create Cursor COMPROBANTES(COMPROBANTE C(50),;
	SERIE_COMPROBANTE C(17),;
	RUC_EMISOR C(13),;
	RAZON_SOCIAL_EMISOR C(100),;
	FECHA_EMISION C(15),;
	FECHA_AUTORIZACION C(15),;
	TIPO_EMISION C(10),;
	IDKEY C(15),;
	IDENTIFICACION_RECEPTOR C(100),;
	CLAVE_ACCESO C(50),;
	NUMERO_AUTORIZACION C(50))
gnFieldcount = Afields(gaMyArray)  && Create array.
Local lnFileHandle && numeric file handle
lnFileHandle = Fopen("d:\retenciones.txt")
If lnFileHandle = -1
	?"jkhjhghjg"
	Return
Endif
Local lcLine && define a variable to hold each line
loLilea=0
Do While Not Feof(lnFileHandle) && loop through the file
	lcLine = Fgets(lnFileHandle) && store each line in lcLine
	loCampos=Getwordcount(lcLine,Chr(9))
	If loCampos=11
		Select COMPROBANTES
		Append Blank
		*	  Append From lcLine Delimited With Character '	'
		*If loLilea=1
		*	?loLilea
		For I=1 To loCampos
			loValue=Getwordnum(lcLine,I,Chr(9))
			loCampo=gaMyArray(I,1)
			*				?locampo+"=["+loValue+"]"
			Replace &loCampo With loValue
		Endfor
		* ?lcLine && do something with the line, such as display it
		*Endif
		loLilea=loLilea+1
		*wait
	Endif

Enddo
?loLilea
Fclose( lnFileHandle) && don't forget to close the file
Select COMPROBANTES
Go Top
Do While Not Eof()
	XMLRESPONSE=Alltrim(CLAVE_ACCESO)+".XML"
	xmlNombres="d:\"+Alltrim(CLAVE_ACCESO)+".XML"
	*thisform.secuencialelectronico =ALLTRIM(SERIE_COMPROBANTE)
	*thisform.rucelectronico =ALLTRIM(ruc_emisor)
	Do AUTORIZASRI With Alltrim(CLAVE_ACCESO),'2'
	*oApp.ambiente
	Select RESPUESTA
	sXMLResponse=XMLFILE
	sXMLResponse=Strtran(sXMLResponse , "&lt;", "<")
	sXMLResponse=Strtran(sXMLResponse , "&gt;", ">")
	LCTIMBRADOX=Alltrim(Strextract(sXMLResponse, '<impuestos>', '</impuestos>') )

	loOccurs=Occurs('<impuesto>', LCTIMBRADOX)
	For I=1 To loOccurs
		loCodigo=Strextract(LCTIMBRADOX, '<codigo>', '</codigo>',I)
		loCodret=Strextract(LCTIMBRADOX, '<codigoRetencion>', '</codigoRetencion>',I)
		loPorcentaje=Strextract(LCTIMBRADOX, '<porcentajeRetener>', '</porcentajeRetener>',I)
		loBase=Strextract(LCTIMBRADOX, '<baseImponible>', '</baseImponible>',I)
		loValor=Strextract(LCTIMBRADOX, '<valorRetenido>', '</valorRetenido>',I)
		loDocsustento=Strextract(LCTIMBRADOX, '<codDocSustento>', '</codDocSustento>',I)
		loNumDocsustento=Strextract(LCTIMBRADOX, '<numDocSustento>', '</numDocSustento>',I)
		Do Case
			Case Alltrim(loCodigo)='1' &&fuenta
			?"FUENTE"+loNumDocsustento+" "+loCodret+" "+LOBASE
			Case Alltrim(loCodigo)='2' &&iva
			?"IVA"+loNumDocsustento+" "+loCodret+" "+LOBASE
		Endcase
	Endfor
*	Strtofile(LCTIMBRADOX,xmlNombres)
	Select COMPROBANTES
	Skip
Enddo


BROWSE

Return && done
