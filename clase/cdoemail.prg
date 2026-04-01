Parameters locserver, locuser, locpass, lonport, lolusessl, loemail, ;
	lofilepdf, lofilexml,  cdoc, cpass, cnombre, loempresa

Public oSmtp
oSmtp = CreateObject("CsFoxySmtp")
oSmtp.server = locserver
oSmtp.port = lonport
oSmtp.ssl = lolusessl
oSmtp.user = locuser
oSmtp.password = locpass
oSmtp.from =locuser
oSmtp.subjet = "Factura Electrónica"
oSmtp.priority = 2

nMails=GetWordCount(loemail, ',')
DO case
CASE nMails=1
oSmtp.AddTo(GETWORDNUM(loemail,1,','))
CASE nMails=2
oSmtp.AddTo(GETWORDNUM(loemail,1,','))
oSmtp.AddTo(GETWORDNUM(loemail,2,','))
CASE nMails=>3
oSmtp.AddTo(GETWORDNUM(loemail,1,','))
oSmtp.AddTo(GETWORDNUM(loemail,2,','))
oSmtp.AddTo(GETWORDNUM(loemail,3,','))
ENDCASE 
oSmtp.AddAttachments(lofilepdf)
oSmtp.AddAttachments(lofilexml)

TEXT TO _mensaje TEXTMERGE PRETEXT 7 NOSHOW
 <html>
    <body>
	    <div><h1>Sacfin Profesional</h1></div>
	    <img src='cid:imagen1' />
		<h5>Estimado:<<UPPER(cNombre)>>
		<br>
		<h5>Reciba un cordial saludo de <<UPPER(loempresa)>>
		<br>
		<h5>Adjunto encontrará su Documento Electrónico Nº : <<TRANSFORM(cdoc)>> con Autorización Nº <<TRANSFORM(cpass)>>
		<br>
		<h5>Por los bienes y/o servicios brindados; en formato XML y PDF para su mejor visualizacion cualquier duda tambien puede descargar el presente documento del portal del SRI
		</h5>
    </body>
    </html>
ENDTEXT
oSmtp.body = _mensaje
* Incrustar imágenes 
oSmtp.EmbedImage("C:\SACFIN\SACFIN.ICO", "imagen1")
IF oSmtp.Smtp() = .t.
_screen.ScaleMode= 0
lcvalida1 = " >>  El documento ha sido enviado sin contratiempos!  << "
lcvalida2 = "            Espere un momento por Favor...     "
Wait Window lcvalida1+Chr(13)+lcvalida2 At Srows()/2,(Scols()/2 - (Len(lcvalida1)/2)) Nowait
_screen.ScaleMode= 3
ELSE
MessageBox(oSmtp.Error, 0+48, "Error")
ENDIF
