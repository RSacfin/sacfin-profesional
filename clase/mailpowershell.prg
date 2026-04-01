Parameters locserver, locuser, locpass, lonport, lolusessl, loemail, ;
	lofilepdf, lofilexml,  cdoc, cpass, cnombre, loempresa
Local lopsserver, lomessage, losubject
losubject="Factura electrónica..."
* -- New server definition.
lopsserver   			= Createobject("clsPsSmtpServer")
lopsserver.cserver		= ALLTRIM(locserver) &&"pro.turbo-smtp.com"
lopsserver.cuser		= ALLTRIM(locuser) &&"contacto@sacfinpro.com"
lopsserver.cpass		= ALLTRIM(locpass) &&"SRNwbCpD"
lcalias                 = Alltrim(loempresa)
lopsserver.lneedcreds	= .T.
lopsserver.nport		= lonport &&587
lopsserver.lusessl 		= lolusessl &&.f.


* -- Add a message to the server definition. The cDNO setting indicates
* -- that a delivery notification will only be sent back on failure.
lomessage = Createobject("clsPsMessage")
lomessage.lishtml		= .T.
lomessage.cfrom 		= lopsserver.cuser
lomessage.cpriority		= "High"		&& Or Normal or Low
lomessage.cdno			= "OnFailure"	&& Or None,OnSuccess,Delay,None

* -- Add recipients (normal, CC and BCC)

nMails=GetWordCount(loemail, ',')
DO case
CASE nMails=1
    lomail1=ALLTRIM(GETWORDNUM(loemail,1,','))
	lomessage.colrecipients.Add(Createobject("clsRecipient", "", lomail1))
CASE nMails=2
	lomail1=ALLTRIM(GETWORDNUM(loemail,1,','))
	lomail2=ALLTRIM(GETWORDNUM(loemail,2,','))
	lomessage.colrecipients.Add(Createobject("clsRecipient", "", lomail1))
	loMessage.colCC.Add(CreateObject("clsRecipient", "", lomail2))
CASE nMails=>3
	lomail1=ALLTRIM(GETWORDNUM(loemail,1,','))
	lomail2=ALLTRIM(GETWORDNUM(loemail,2,','))
	lomail3=ALLTRIM(GETWORDNUM(loemail,3,','))
	lomessage.colrecipients.Add(Createobject("clsRecipient", "", lomail1))
	loMessage.colCC.Add(CreateObject("clsRecipient", "", lomail2))
	loMessage.colBCC.Add(CreateObject("clsRecipient", "", lomail13))
ENDCASE 

* -- Add attachments.
*lomessage.colattach.Add('C:\SACFIN\SACFIN.ICO')

If File(lofilepdf)
	lomessage.colattach.Add(lofilepdf)
Endif
If File(lofilexml)
	lomessage.colattach.Add(lofilexml)
Endif

lcPictFile="C:\SACFIN\SACFIN.ICO"

* -- Body and subject etc.
lomessage.csubject = '"'+losubject + Ttoc(Datetime()) + '"'

TEXT TO loBody TEXTMERGE PRETEXT 7 NOSHOW
 <html>
    <body>
	    <div><h1>Sacfin Profesional</h1></div>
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
lomessage.cbody='"'+loBody+'"'

* -- Get ready and send.
lopsserver.omessages.Add(lomessage)
lopsserver.sendmessages()

* -- exito/error//zarlu
lcfileerr = Getenv("TEMP")+"_errpwmail.txt"
lcresult=Strconv(Filetostr(lcfileerr),6)
Delete File (lcfileerr)
If Empty(lcresult)
	_screen.ScaleMode= 0
	lcvalida1 = " >>  El documento ha sido enviado sin contratiempos!  << "
	lcvalida2 = "            Espere un momento por Favor...     "
	Wait Window lcvalida1+Chr(13)+lcvalida2 At Srows()/2,(Scols()/2 - (Len(lcvalida1)/2)) Nowait
	_screen.ScaleMode= 3
Else
	Messagebox("Error de envío ! ! !"+Chr(13)+Chr(13)+lcresult,0+48,"Aviso")
Endif
***** EXAMPLE USAGE END *****
Return	&& -- Main Prog ends here.


***************************************************************************
*- Name............: clsPsSMTPServer
*- Description.....: Class to encapsulate an SMTP server with settings and
*- ................: associated messages.
***************************************************************************
Define Class clspssmtpserver As Custom

	Add Object omessages As Collection

	* -- SMTP server specific items.
	cserver	= ""

	cuser		= ""
	cpass		= ""
	lneedcreds	= .T.
	ccredcode	= ""
	nport		= 587
	lusessl 	= .F.

	***************************************************************************
	*- Name............: PrepareCreds
	*- Description.....: Prepares PowerShell code that creates a PsCredentials
	*- ................: object in the generated script.
	***************************************************************************
	Hidden Function preparecreds(lcusername As String, lcpassword As String)
		Local locreds

		locreds = Createobject("clsPsCredentials")
		This.ccredcode = locreds.getcredentialscode(lcusername, lcpassword)

	Endfunc

	***************************************************************************
	*- Name............: PrepareMessages
	*- Description.....: Prepares PowerShell code that creates a PsCredentials
	*- ................: object in the generated script.
	***************************************************************************
	Hidden Function preparemessages
		Local lomessage

		* -- Do credentials need to be supplied (probably don't with your own mail server).
		If This.lneedcreds
			This.preparecreds(This.cuser, This.cpass)
		Endif

		* -- Build a PowerShell command for each message.
		For Each lomessage In This.omessages
			lomessage.preparemessage(This)
		Endfor

	Endfunc

	***************************************************************************
	*- Name............: SendMessages
	*- Description.....: Prepares and sends any messages that have been added.
	***************************************************************************
	Function sendmessages
		Local lctempscript, lccmd, lcpowershell, lowsh, lomessage

		If This.omessages.Count > 0

			* -- For each message, prepare a PowerShell Send-MailMessage call.
			This.preparemessages()

			* -- Output to a PowerShell script and run.
			* -- The format for executing a PS script from CMD.EXE is:
			* --    powershell -ExecutionPolicy RemoteSigned -File "myscript.ps1"
			lctempscript = Addbs(Sys(2023)) + Sys(3) + ".ps1"

			* -- If credentials used, add that code in first.
			lccmd = Iif(This.lneedcreds, This.ccredcode, "")

			* -- Add the PowerShell commands to send mail.
			For Each lomessage In This.omessages
				lccmd = lccmd + lomessage.ccmd + Chr(13) + Chr(10)
			Endfor

			If Strtofile(lccmd, lctempscript) > 0
				lcpowershell = 'powershell.exe -ExecutionPolicy RemoteSigned -File "' + lctempscript + '"'
				lowsh = Createobject("wscript.shell")
				lowsh.Run(lcpowershell, 0, .T.)		&& -- Execute, hide PowerShell window, and wait for return.
				*Modify File (lcTempScript)
				Delete File (lctempscript)
			Endif

		Endif

	Endfunc

Enddefine

***************************************************************************
*- Name............: clsPsMessage
*- Description.....: Class to encapsulate an email message.
***************************************************************************
Define Class clspsmessage As Custom
	cfrom 		= ""
	cpriority	= "Normal"		&& Or High or Low
	cdno		= "OnFailure"	&& Or None,OnSuccess,Delay,None
	csubject 	= ""
	cbody		= ""
	lishtml		= .T.
	* -- Message components.
	Add Object colrecipients As "clsRecipientCollection"
	Add Object colcc As "clsRecipientCollection"
	Add Object colbcc As "clsRecipientCollection"
	Add Object colattach As "clsAttachmentCollection"

	ccmd			= ""

	* -- Builds a Send-EmailMessage string.
	Procedure preparemessage(loserver As Object)
		Local lcrecipients, lccc, lcbcc, lcattach

		lcrecipients = This.colrecipients.stringify()
		lccc = This.colcc.stringify()
		lcbcc = This.colbcc.stringify()
		lcattach = This.colattach.stringify()

		With This

			* -- Build the PowerShell command.
			.ccmd = ""

			.ccmd = .ccmd +  'send-mailmessage ' + '-from "' + .cfrom + '" '
			.ccmd = .ccmd + "-to " + lcrecipients + " "
			If !Empty(lccc)
				.ccmd = .ccmd + "-cc " + lccc + " "
			Endif
			If !Empty(lcbcc)
				.ccmd = .ccmd + "-bcc " + lcbcc + " "
			Endif
			If !Empty(lcattach)
				.ccmd = .ccmd + "-attachments " + lcattach + " "
			Endif

			.ccmd = .ccmd + "-subject " + .csubject + " "
			.ccmd = .ccmd + "-body " + .cbody + " "
			.ccmd = .ccmd + "-smtpserver " + loserver.cserver + " "
			.ccmd = .ccmd + Iif(loserver.lusessl, "-UseSSL ", "")
			.ccmd = .ccmd + "-port " + Alltrim(Str(loserver.nport, 5, 0)) + " "
			.ccmd = .ccmd + "-priority " + .cpriority + " "
			.ccmd = .ccmd + "-DeliveryNotificationOption " + .cdno + " "
			.ccmd = .ccmd + Iif(.lishtml, "-bodyashtml ", "")

			If loserver.lneedcreds
				.ccmd = .ccmd + "-credential $mycreds" + " "
			Endif

			*resultado de powershell
			lcfileerr = Getenv("TEMP")+"_errpwmail.txt"
			.ccmd = .ccmd + Chr(13)+"$error >"+["]+lcfileerr+["]
		Endwith

	Endproc

Enddefine

***************************************************************************
*- Name............: clsRecipient
*- Description.....: Class to encapsulate a recipient.
***************************************************************************
Define Class clsrecipient As Custom

	cname 			= ""
	cemailaddress 	= ""

	Function Init(lcname As String, lcemailaddress As String) As boolean
		This.cname = lcname
		This.cemailaddress = lcemailaddress
		Return .T.

Enddefine

***************************************************************************
*- Name............: clsRecipientCollection
*- Description.....: A recipient collection class with method to return
*- ................: recipients in correct string format.
***************************************************************************
Define Class clsrecipientcollection As Collection

	Function stringify As String
		Local lcret, lorecip

		lcret = ""

		If This.Count > 0
			For Each lorecip In This
				lcret = lcret + '"' + lorecip.cname + ' <' + lorecip.cemailaddress + '>",'
			Endfor
			lcret = Left(lcret, Len(lcret)-1) 		&& Strip trailing quotes.
		Endif

		Return lcret


Enddefine

***************************************************************************
*- Name............: clsAttachmentCollection
*- Description.....: An attachment collection class with method to return
*- ................: attachments in correct string format.
***************************************************************************
Define Class clsattachmentcollection As Collection

	Function stringify As String
		Local lcret, loattachment

		lcret = ""

		If This.Count > 0
			For Each loattachment In This
				lcret = lcret + '"' + loattachment + '",'
			Endfor
			lcret = Left(lcret, Len(lcret)-1)		&& Strip trailing quotes.
		Endif

		Return lcret


Enddefine

***************************************************************************
*- Name............: clsPsCredentials
*- Description.....: Encapsulates the PowerShell PSCredentials class
*- ................: if username/password need to be supplied.
***************************************************************************
Define Class clspscredentials As Custom

	* -- Returns PowerShell script code that will generate a PsCredentials object.
	Function getcredentialscode(lcusername As String, lcpassword As String) As String
		Local lcret

		lcret = '$secpasswd = ConvertTo-SecureString "' + lcpassword + '" -AsPlainText -Force' + Chr(13) + Chr(10)
		lcret = lcret + '$mycreds = New-Object System.Management.Automation.PSCredential ("' + lcusername + '", $secpasswd)' + Chr(13) + Chr(10)

		Return lcret

Enddefine
