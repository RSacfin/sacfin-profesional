*!* SMS Application using VFP via IrDA
*!* Created by : Handi Rusli
*!* Member Of http://www.fox-id.com
*!* Komunitas Programmer FoxPro Indonesia

Local oForm As Form

oForm = Createobject("FormSMS")
oForm.Show(1)

Return

Define Class FormSMS As Form

	DataSession = 2
	Height = 440
	Width = 527
	AutoCenter = .T.
	Caption = "Envios Masivos de SMS desde Sacfin Pro."

	Add Object sms As mysms With Visible = .F.

	Add Object pageframe1 As mypageframe1

	Add Object label1 As myLabel With ;
		Caption = "Puerto Com :", ;
		Height = 17, ;
		Left = 13, ;
		Top = 126, ;
		Width = 60

	Add Object label2 As myLabel With ;
		FontBold = .T., ;
		FontName = "Verdana", ;
		FontSize = 10, ;
		Caption = "Sistema Administrativo y Contable Sacfin Pro.", ;
		Height = 18, ;
		Left = 7, ;
		Top = 416, ;
		Width = 512

	Add Object label3 As myLabel With ;
		Caption = "Baud Rate Settings :", ;
		Height = 17, ;
		Left = 13, ;
		Top = 153, ;
		Width = 114

	Add Object label4 As myLabel With ;
		Caption = "(9600,N,8,1) - Valor x Defecto", ;
		Height = 17, ;
		Left = 225, ;
		Top = 154, ;
		Width = 153

	Add Object label5 As myLabel With ;
		FontBold = .T., ;
		FontSize = 12, ;
		Caption = "Intentando Enviar un SMS a este número", ;
		Height = 22, ;
		Left = 158, ;
		Top = 378, ;
		Visible = .F., ;
		Width = 211, ;
		ForeColor = Rgb(255,0,0)


	Add Object label7 As myLabel With ;
		FontBold = .T., ;
		Caption = "* Esta Aplicacion esta probada con un telefono Nokia 303,  Samsung Galaxy S3", ;
		Height = 17, ;
		Left = 3, ;
		Top = 99, ;
		Width = 454, ;
		ForeColor = Rgb(0,0,255)


	Add Object command1 As CommandButton With ;
		Top = 138, ;
		Left = 396, ;
		Height = 27, ;
		Width = 108, ;
		Caption = "Conectar"

	Add Object command2 As CommandButton With ;
		Top = 165, ;
		Left = 396, ;
		Height = 27, ;
		Width = 108, ;
		Caption = "Envios Masivos",;
		visible=.F.


	Add Object text1 As TextBox With ;
		Height = 23, ;
		InputMask = "#", ;
		Left = 133, ;
		Top = 124, ;
		Width = 30

	Add Object text2 As TextBox With ;
		Height = 23, ;
		Left = 133, ;
		Top = 150, ;
		Width = 87


	Procedure Init
		Thisform.text1.Value = Thisform.sms.CommPort
		Thisform.text2.Value = Thisform.sms.settings
	Endproc

	
	Procedure command1.Click
		If This.Caption="Conectar"
			=Messagebox("Asegurese que este conectado al puerto Correcto"+Chr(013)+;
				"Presione 'OK' si esta Seguro",48,"Cuidado")
			Thisform.sms.PortOpen = .T.
			With Thisform.pageframe1.page3
				.text1.Value = Thisform.sms.ManufacturerInfo()
				.text2.Value = Thisform.sms.ModelInfo()
				.text3.Value = Thisform.sms.IMEIInfo()
				.edit1.Value = Thisform.sms.FirmwareInfo()
			Endwith
			Thisform.pageframe1.page1.Activate
			This.Caption="Desconectar"
			With This.Parent
				Store .F. To .text1.Enabled, .text2.Enabled
			Endwith
			With Thisform
				Store .T. To .label5.Visible, .command2.Visible
			Endwith
		Else
			Thisform.command2.Visible=.F.
			Thisform.sms.PortOpen = .F.
			This.Caption="Conectar"
			With This.Parent
				Store .T. To .text1.Enabled, .text2.Enabled
			Endwith
			With Thisform.pageframe1.page3
				Store "" To .text1.Value,.text2.Value,.text3.Value,.edit1.Value
			Endwith
			With Thisform
				Store .F. To .label5.Visible,.command2.Visible
			Endwith
		Endif

	Endproc


	Procedure text1.LostFocus
		Thisform.sms.CommPort=This.Value
	Endproc


	Procedure text2.LostFocus

		Thisform.sms.settings=Alltrim(This.Value)

	ENDPROC
	
	Procedure command2.Click
		lcCadena="select docfiscal, empresa, telefono from cgexped where tipoExp='C'"
		oApp.mexecute(lcCadena)
		SELECT * FROM sqlresult WHERE !EMPTY(telefono) INTO CURSOR clientes
	    BROWSE 
	    DO while NOT EOF()
	   
	    
	    
	    SKIP
	    ENDDO
	Endproc

Enddefine

Define Class mypageframe1 As PageFrame

	TabStyle = 1
	Top = 179
	Left = 0
	Width = 528
	Height = 196

	Add Object page1 As mypage1
	Add Object page2 As mypage2
	Add Object page3 As mypage3

Enddefine

Define Class mypage1 As Page

	FontBold = .T.
	Caption = "Leer SMS"

	Add Object label1 As myLabel With ;
		Caption = "Inbox No :", ;
		Height = 17, ;
		Left = 8, ;
		Top = 20, ;
		Width = 56

	Add Object label2 As myLabel With ;
		Caption = "Remitente :", ;
		Height = 17, ;
		Left = 8, ;
		Top = 46, ;
		Width = 109

	Add Object label3 As myLabel With ;
		Caption = "Fecha de Envio :", ;
		Height = 17, ;
		Left = 8, ;
		Top = 69, ;
		Width = 57

	Add Object label4 As myLabel With ;
		Caption = "Hora de Envio :", ;
		Height = 17, ;
		Left = 8, ;
		Top = 92, ;
		Width = 64

	Add Object label5 As myLabel With ;
		Caption = "Pesan (Message) :", ;
		Height = 17, ;
		Left = 262, ;
		Top = 18, ;
		Width = 106

	Add Object spinner1 As Spinner With ;
		Height = 24, ;
		InputMask = "##", ;
		KeyboardHighValue = 15, ;
		KeyboardLowValue = 1, ;
		Left = 119, ;
		SpinnerHighValue =  15.00, ;
		SpinnerLowValue =   1.00, ;
		Top = 19, ;
		Width = 43, ;
		Value = 1

	Add Object text1 As TextBox With ;
		Height = 23, ;
		Left = 119, ;
		ReadOnly = .T., ;
		Top = 43, ;
		Width = 134


	Add Object text2 As TextBox With ;
		Height = 23, ;
		Left = 119, ;
		ReadOnly = .T., ;
		Top = 66, ;
		Width = 134

	Add Object text3 As TextBox With ;
		Height = 23, ;
		Left = 119, ;
		ReadOnly = .T., ;
		Top = 89, ;
		Width = 134

	Add Object edit1 As EditBox With ;
		Height = 109, ;
		Left = 262, ;
		ReadOnly = .T., ;
		Top = 38, ;
		Width = 254

	Add Object command1 As CommandButton With ;
		Top = 116, ;
		Left = 138, ;
		Height = 27, ;
		Width = 84, ;
		Caption = "Borrar"

	Procedure Activate

		This.spinner1.InteractiveChange

	Endproc

	Procedure spinner1.InteractiveChange

		If Thisform.sms.readsms(This.Value)
			With This.Parent
				.text1.Value = Thisform.sms.pengirim
				.text2.Value = Thisform.sms.tglkirim
				.text3.Value = Thisform.sms.jamkirim
				.edit1.Value = Thisform.sms.pesan
			Endwith
			This.Parent.command1.Enabled= .T.
		Else
			With This.Parent
				Store "(Vacio)" To .text1.Value,.text2.Value,.text3.Value,.edit1.Value
			Endwith
			This.Parent.command1.Enabled= .F.
		Endif

	Endproc

	Procedure command1.Click

		Thisform.sms.deletesms(This.Parent.spinner1.Value)
		This.Parent.spinner1.InteractiveChange

	Endproc

Enddefine

Define Class mypage2 As Page

	FontBold = .T.
	Caption = "Enviar SMS"

	Add Object label1 As myLabel With ;
		Caption = "Numero a Enviar :", ;
		Height = 17, ;
		Left = 50, ;
		Top = 23, ;
		Width = 128

	Add Object label2 As myLabel With ;
		FontBold = .T., ;
		Caption = "* (Max. 200 caracteres)", ;
		Height = 17, ;
		Left = 167, ;
		Top = 105, ;
		Width = 149

	Add Object label3 As myLabel With ;
		Caption = "Mensaje :", ;
		Height = 17, ;
		Left = 50, ;
		Top = 50, ;
		Width = 44

	Add Object text1 As TextBox With ;
		Height = 23, ;
		Left = 167, ;
		Top = 21, ;
		Width = 132

	Add Object edit1 As EditBox With ;
		Height = 55, ;
		Left = 167, ;
		MaxLength = 200, ;
		Top = 48, ;
		Width = 321

	Add Object command1 As CommandButton With ;
		Top = 127, ;
		Left = 220, ;
		Height = 27, ;
		Width = 84, ;
		Caption = "Enviar"

	Procedure command1.Click

		If Thisform.sms.sendsms(Alltrim(This.Parent.text1.Value),Alltrim(This.Parent.edit1.Value))
			=Messagebox("El mensaje ha sido enviado",64,"Sacfin Pro.")
		Else
			=Messagebox("No se pudo enviar el mensaje",16,"ERROR")
		Endif

	Endproc

Enddefine

Define Class mypage3 As Page

	FontBold = .T.
	Caption = "Información del teléfono movil"

	Add Object label1 As myLabel With ;
		Caption = "Fabricante :", ;
		Height = 17, ;
		Left = 66, ;
		Top = 24, ;
		Width = 102

	Add Object label2 As myLabel With ;
		Caption = "Modelo :", ;
		Height = 17, ;
		Left = 66, ;
		Top = 48, ;
		Width = 64

	Add Object label3 As myLabel With ;
		Caption = "Firmware :", ;
		Height = 17, ;
		Left = 66, ;
		Top = 94, ;
		Width = 83

	Add Object label4 As myLabel With ;
		Caption = "Número de serie :", ;
		Height = 17, ;
		Left = 66, ;
		Top = 71, ;
		Width = 88

	Add Object text1 As TextBox With ;
		Height = 23, ;
		Left = 171, ;
		ReadOnly = .T., ;
		Top = 22, ;
		Width = 286

	Add Object text2 As TextBox With ;
		Height = 23, ;
		Left = 171, ;
		ReadOnly = .T., ;
		Top = 45, ;
		Width = 286

	Add Object edit1 As EditBox With ;
		Height = 53, ;
		Left = 171, ;
		ReadOnly = .T., ;
		Top = 91, ;
		Width = 286

	Add Object text3 As TextBox With ;
		Height = 23, ;
		Left = 171, ;
		ReadOnly = .T., ;
		Top = 68, ;
		Width = 286

Enddefine

Define Class myLabel As Label

	AutoSize = .T.
	BackStyle = 0

Enddefine

Define Class mysms As Container

	nTimeOut = 10
	CommPort = 4
	PortOpen = .F.
	settings = "9600,N,8,1"
	myBuffer = ""

	pengirim = ""
	UdahDiBaca = .T.
	tglkirim = ""
	jamkirim = ""
	pesan = ""

	Add Object oSMS As myOLE

	Procedure PortOpen_Assign
		Lparameters newValue
		This.PortOpen = m.newValue
		If This.PortOpen
			This.oSMS.settings = This.settings
			This.oSMS.InputLen = 0
			This.oSMS.CommPort = This.CommPort
			This.oSMS.Handshaking = 3 && Setting Buffer
		Endif
		This.oSMS.PortOpen = This.PortOpen
		If This.PortOpen
			*!* Memerintahkan HP/Modem untuk berjalan di Mode Teks
			This.SendReceiveData("AT+CMGF=1")
			*!* Memerintahkan HP/Modem untuk mem-"ByPass" SMS yg masuk langsung ke PC (tidak disimpan ke SIM Card)
			This.SendReceiveData("AT+CNMI=2,2")
		Endif
	Endproc

	Procedure SendReceiveData
		Lparameters cString,lRemoveATCommand
		If Pcount()=1
			lRemoveATCommand = .T.
		Endif
		Local nWaktu As Long, lSendSMS As Boolean
		With This.oSMS
			Store 0 To .Rthreshold,.Sthreshold
			.InBufferCount = 0
			If ("AT+CMGS=" $ cString)
				lSendSMS = .T.
			Else
				lSendSMS = .F.
			Endif
			.Output = cString + Chr(13)
			cString = ""
			nWaktu = Seconds() + This.nTimeOut
			Do While (nWaktu>Seconds()) .And. ;
					IIF(lSendSMS,!(">" $ cString),(!("OK" $ cString) .And. !("ERROR" $ cString)))
				If (.InBufferCount>0)
					cString = cString + .Input
				Endif
			Enddo
			Store 1 To .Rthreshold,.Sthreshold
		Endwith
		If lRemoveATCommand
			cString = Substr(cString,At(Chr(13),cString),Rat(Chr(13),cString,2)-At(Chr(13),cString))
		Endif
		Return (cString)
	Endproc

	Procedure IMEIInfo
		Return Strtran(Strtran(This.SendReceiveData("AT+CGSN"),Chr(13),""),Chr(10),"")
	Endproc

	Procedure ModelInfo
		Return Strtran(Strtran(This.SendReceiveData("AT+CGMM"),Chr(13),""),Chr(10),"")
	Endproc

	Procedure ManufacturerInfo
		Return Strtran(Strtran(This.SendReceiveData("AT+CGMI"),Chr(13),""),Chr(10),"")
	Endproc

	Procedure FirmwareInfo
		Local cTemp As String
		cTemp = This.SendReceiveData("AT+CGMR")
		Do While Left(cTemp,1)=Chr(13)
			cTemp = Substr(cTemp,2)
		Enddo
		Do While Left(cTemp,1)=Chr(10)
			cTemp = Substr(cTemp,2)
		Enddo
		Return (cTemp)
	Endproc

	Procedure NetworkFieldStrength
		Return (This.SendReceiveData("AT+CSQ"))
	Endproc

	Procedure sendsms
		Lparameters tSMSNum, tMessage
		Local cString
		cString = This.SendReceiveData("AT+CMGS=" + ["] + tSMSNum + ["],.F.)
		cString = This.SendReceiveData(tMessage + Chr(26),.F.)
		Return !("ERROR" $ cString)
	Endproc

	Procedure deletesms
		Lparameters lSMSNum
		Return !("ERROR" $ This.SendReceiveData("AT+CMGD=" + Transform(lSMSNum) + Chr(13)))
	Endproc

	Procedure readsms
		Lparameters tSMSNum
		Local tChar, i, tRead, lQuoteNum, tDateTime, tData, balik

		Try
			tData = "AT+CMGR=" + Transform(tSMSNum) + Chr(13)
			With This.oSMS
				Store 0 To .Rthreshold,.Sthreshold
				.InBufferCount = 0
				.Output = tData
			Endwith
			tData = ""

			i = Seconds() + This.nTimeOut
			Do While (i > Seconds()) .And. !("OK" $ tData) .And. !("ERROR" $ tData)
				If (This.oSMS.InBufferCount > 0)
					tChar = This.oSMS.Input
					tData = tData + tChar
				Endif
			Enddo

			Store 1 To This.oSMS.Rthreshold, This.oSMS.Sthreshold

			If !Empty(tData) .And. !("ERROR" $ tData)
				lQuoteNum = 0
				Store "" To tRead, tSender, tDateTime, tMessage
				For i = 1 To Len(tData)
					tChar = Substr(tData, i, 1)
					If tChar = ["]
						lQuoteNum = lQuoteNum + 1
					Endif
					If (lQuoteNum = 1) .And. !(tChar=["])
						tRead = tRead + tChar
					Endif
					If (lQuoteNum = 3) .And. !(tChar=["])
						tSender = tSender + tChar
					Endif
					If (lQuoteNum = 5) .And. !(tChar=["])
						tDateTime = tDateTime + tChar
					Endif
					If (lQuoteNum = 6) .And. !(tChar=["])
						tMessage = tMessage + tChar
					Endif
				Endfor
				This.UdahDiBaca = (tRead = "REC READ")
				This.pengirim = tSender
				This.tglkirim = Left(tDateTime, 8)
				This.jamkirim = Substr(tDateTime,10,8)
				tMessage = Right(tMessage,Len(tMessage)-2)
				This.pesan = Substr(tMessage, 1, At(Chr(13),tMessage) - 1)
				balik = .T.
			Endif
		Catch
			balik = .F.
		Endtry
		Return (balik)
	Endproc

Enddefine

Define Class myOLE As OleControl

	OleClass = "MSCommLib.MSComm.1"

	Procedure OnComm
		If (This.CommEvent = 2) .And. (This.InBufferCount>0)
			This.Parent.myBuffer = This.Input
			If !Empty(This.Parent.myBuffer) .And. !("ERROR" $ This.Parent.myBuffer)
				lQuoteNum = 0
				Store "" To tSender, tDateTime, tMessage
				For i = 1 To Len(This.Parent.myBuffer)
					tChar = Substr(This.Parent.myBuffer, i, 1)
					If tChar = ["]
						lQuoteNum = lQuoteNum + 1
					Endif
					If (lQuoteNum = 1) .And. !(tChar=["])
						tSender = tSender + tChar
					Endif
					If (lQuoteNum = 3) .And. !(tChar=["])
						tDateTime = tDateTime + tChar
					Endif
					If (lQuoteNum = 4) .And. !(tChar=["])
						tMessage = tMessage + tChar
					Endif
				Endfor
				With This.Parent
					.UdahDiBaca = .F.
					.pengirim = tSender
					.tglkirim = Left(tDateTime, 8)
					.jamkirim = Substr(tDateTime,10,8)
					.pesan = Alltrim(tMessage)
					=Messagebox("Remitente : "+.pengirim+Chr(013)+;
						"Date : "+.tglkirim+Chr(013)+;
						"Time : "+.jamkirim+Chr(013)+;
						"Message : "+.pesan,64,"Incoming SMS Received !!",5000)
				Endwith
			Endif
		Endif
	Endproc

Enddefine
