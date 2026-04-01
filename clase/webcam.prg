PARAMETERS cNombre, cPath
*!* El siguiente ejemplo crea una imagen en la unidad c: con nombre aleatrorio con un ancho de
*!* 150x200 px. La ruta y nombre se almacenan en _screen.tag
loFrmPhotoCapture=CREATEOBJECT("frmphotocapture",cPath, cNombre+".jpg", 200, 200, _screen, "tag")
loFrmPhotoCapture.show()

**************************************************
*-- Class:		frmphotocapture
*-- Parametros:	tcPath			Ubicación de la imagen
*-- 			tcFileName		Nombre de la imagen (jpg)
*-- 			tnMaximumWidth	Ancho maximo de la imagen
*-- 			tnMaximumHeight	Alto maximo de la imagen
*-- 			toObject		Objeto referencia Ej: _screen
*-- 			tcProperty		Propiedada en doden se almacena la ruta y el nombre de la imagen
*
#DEFINE WS_CHILD					0x40000000
#DEFINE WS_VISIBLE					0x10000000
#DEFINE CAPSTATUS_SIZE				76
#DEFINE CAPDRIVERCAPS_SIZE			44

#DEFINE SWP_ASYNCWINDOWPOS			0x4000
#DEFINE SWP_DEFERERASE				0x2000
#DEFINE SWP_DRAWFRAME				0x0020
#DEFINE SWP_FRAMECHANGED			0x0020
#DEFINE SWP_HIDEWINDOW				0x0080
#DEFINE SWP_NOACTIVATE				0x0010
#DEFINE SWP_NOCOPYBITS				0x0100
#DEFINE SWP_NOMOVE					0x0002
#DEFINE SWP_NOOWNERZORDER			0x0200
#DEFINE SWP_NOREDRAW				0x0008
#DEFINE SWP_NOREPOSITION			0x0200
#DEFINE SWP_NOSENDCHANGING			0x0400
#DEFINE SWP_NOSIZE					0x0001
#DEFINE SWP_NOZORDER				0x0004
#DEFINE SWP_SHOWWINDOW				0x0040

#DEFINE HWND_BOTTOM					1
#DEFINE HWND_TOPMOST				-1
#DEFINE HWND_NOTOPMOST				-2

#DEFINE WM_CAP_START						0x0400
#DEFINE WM_CAP_GET_CAPSTREAMPTR 			(WM_CAP_START + 1)
#DEFINE WM_CAP_SET_CALLBACK_ERROR 			(WM_CAP_START + 2)
#DEFINE WM_CAP_SET_CALLBACK_STATUS 			(WM_CAP_START + 3)
#DEFINE WM_CAP_SET_CALLBACK_YIELD 			(WM_CAP_START + 4)
#DEFINE WM_CAP_SET_CALLBACK_FRAME 			(WM_CAP_START + 5)
#DEFINE WM_CAP_SET_CALLBACK_VIDEOSTREAM 	(WM_CAP_START + 6)
#DEFINE WM_CAP_SET_CALLBACK_WAVESTREAM 		(WM_CAP_START + 7)
#DEFINE WM_CAP_GET_USER_DATA 				(WM_CAP_START + 8)
#DEFINE WM_CAP_SET_USER_DATA 				(WM_CAP_START + 9)
#DEFINE WM_CAP_DRIVER_CONNECT 				(WM_CAP_START + 10)
#DEFINE WM_CAP_DRIVER_DISCONNECT 			(WM_CAP_START + 11)
#DEFINE WM_CAP_DRIVER_GET_NAME 				(WM_CAP_START + 12)
#DEFINE WM_CAP_DRIVER_GET_VERSION 			(WM_CAP_START + 13)
#DEFINE WM_CAP_DRIVER_GET_CAPS 				(WM_CAP_START + 14)
#DEFINE WM_CAP_FILE_SET_CAPTURE_FILE 		(WM_CAP_START + 20)
#DEFINE WM_CAP_FILE_GET_CAPTURE_FILE 		(WM_CAP_START + 21)
#DEFINE WM_CAP_FILE_ALLOCATE 				(WM_CAP_START + 22)
#DEFINE WM_CAP_FILE_SAVEAS 					(WM_CAP_START + 23)
#DEFINE WM_CAP_FILE_SET_INFOCHUNK 			(WM_CAP_START + 24)
#DEFINE WM_CAP_FILE_SAVEDIB 				(WM_CAP_START + 25)
#DEFINE WM_CAP_EDIT_COPY 					(WM_CAP_START + 30)
#DEFINE WM_CAP_SET_AUDIOFORMAT 				(WM_CAP_START + 35)
#DEFINE WM_CAP_GET_AUDIOFORMAT 				(WM_CAP_START + 36)
#DEFINE WM_CAP_DLG_VIDEOFORMAT 				(WM_CAP_START + 41)
#DEFINE WM_CAP_DLG_VIDEOSOURCE 				(WM_CAP_START + 42)
#DEFINE WM_CAP_DLG_VIDEODISPLAY 			(WM_CAP_START + 43)
#DEFINE WM_CAP_GET_VIDEOFORMAT 				(WM_CAP_START + 44)
#DEFINE WM_CAP_SET_VIDEOFORMAT 				(WM_CAP_START + 45)
#DEFINE WM_CAP_DLG_VIDEOCOMPRESSION 		(WM_CAP_START + 46)
#DEFINE WM_CAP_SET_PREVIEW 					(WM_CAP_START + 50)
#DEFINE WM_CAP_SET_OVERLAY 					(WM_CAP_START + 51)
#DEFINE WM_CAP_SET_PREVIEWRATE 				(WM_CAP_START + 52)
#DEFINE WM_CAP_SET_SCALE 					(WM_CAP_START + 53)
#DEFINE WM_CAP_GET_STATUS 					(WM_CAP_START + 54)
#DEFINE WM_CAP_SET_SCROLL 					(WM_CAP_START + 55)
#DEFINE WM_CAP_GRAB_FRAME 					(WM_CAP_START + 60)
#DEFINE WM_CAP_GRAB_FRAME_NOSTOP 			(WM_CAP_START + 61)
#DEFINE WM_CAP_SEQUENCE 					(WM_CAP_START + 62)
#DEFINE WM_CAP_SEQUENCE_NOFILE 				(WM_CAP_START + 63)
#DEFINE WM_CAP_SET_SEQUENCE_SETUP 			(WM_CAP_START + 64)
#DEFINE WM_CAP_GET_SEQUENCE_SETUP 			(WM_CAP_START + 65)
#DEFINE WM_CAP_SET_MCI_DEVICE 				(WM_CAP_START + 66)
#DEFINE WM_CAP_GET_MCI_DEVICE 				(WM_CAP_START + 67)
#DEFINE WM_CAP_STOP 						(WM_CAP_START + 68)
#DEFINE WM_CAP_ABORT 						(WM_CAP_START + 69)
#DEFINE WM_CAP_SINGLE_FRAME_OPEN 			(WM_CAP_START + 70)
#DEFINE WM_CAP_SINGLE_FRAME_CLOSE 			(WM_CAP_START + 71)
#DEFINE WM_CAP_SINGLE_FRAME 				(WM_CAP_START + 72)
#DEFINE WM_CAP_PAL_OPEN 					(WM_CAP_START + 80)
#DEFINE WM_CAP_PAL_SAVE 					(WM_CAP_START + 81)
#DEFINE WM_CAP_PAL_PASTE 					(WM_CAP_START + 82)
#DEFINE WM_CAP_PAL_AUTOCREATE 				(WM_CAP_START + 83)
#DEFINE WM_CAP_PAL_MANUALCREATE 			(WM_CAP_START + 84)
*
DEFINE CLASS frmphotocapture AS Form
	Height = 542
	Width = 676
	DoCreate = .T.
	ShowTips = .T.
	AutoCenter = .T.
	BorderStyle = 1
	Caption = "WebCam Sacfin"
	ControlBox = .F.
	Closable = .F.
	MaxButton = .F.
	MinButton = .F.
	ClipControls = .F.
	ContinuousScroll = .F.
	Movable = .t.
	showWindow=1
	
	hcapture = 0
	capwidth = 0
	capheight = 0
	capoverlay = 0
	lavicaploaded = .F.
	cfile = ""
	oreturn = .NULL.
	creturnproperty = ""
	nmaximumwidth = 0
	nmaximumheight = 0
	nameincaption = .F.
	windowtype=1
	Name = "frmphotocapture"
	DIMENSION adrivers[1]


	ADD OBJECT shpfoto AS shape WITH ;
		Top = 47, ;
		Left = 18, ;
		Height = 480, ;
		Width = 640, ;
		BackStyle = 0, ;
		ZOrderSet = 0, ;
		Name = "shpFoto"


	ADD OBJECT cmdgetframe AS CommandButton WITH ;
		Top = 2, ;
		Left = 8, ;
		Height = 27, ;
		Width = 84, ;
		Anchor = 3, ; &&6
		Caption = "\<Capturar", ;
		Enabled = .F., ;
		StatusBarText = "Toma una fotografía y la guarda en un archivo", ;
		ZOrderSet = 2, ;
		Name = "cmdGetFrame"


	ADD OBJECT cmdcancelar AS CommandButton WITH ;
		Top = 2, ;
		Left = 584, ;
		Height = 27, ;
		Width = 84, ;
		Anchor = 9, ; &&12
		Cancel = .T., ;
		Caption = "Cancelar", ;
		ZOrderSet = 3, ;
		Name = "cmdCancelar"


	ADD OBJECT cmdgetframeset AS CommandButton WITH ;
		Top = 2, ;
		Left = 92, ;
		Height = 27, ;
		Width = 17, ;
		FontName = "Webdings", ;
		Anchor = 3, ;  &&6
		Caption = "6", ;
		Enabled = .F., ;
		StatusBarText = "Despliega el menú de configuración de la camara", ;
		ZOrderSet = 4, ;
		Name = "cmdGetFrameSet"


	ADD OBJECT cntguias AS container WITH ;
		Anchor = 15, ;
		Top = 37, ;
		Left = 8, ;
		Width = 660, ;
		Height = 480, ;
		ZOrderSet = 5, ;
		Name = "cntGuias"


	PROCEDURE getframe
		WITH this
			.SendMessage(WM_CAP_GRAB_FRAME, 0,0)
			.SendMessage(WM_CAP_FILE_SAVEDIB, 0, .cFile,1)
			.cFile=.CreateCompressed(.cFile,'JPG',80,.nMaximumWidth, .nMaximumHeight)
			.StartPreview()
		ENDWITH 
	ENDPROC


	PROCEDURE createcapturewindow
		WITH this
			.hCapture = capCreateCaptureWindow("webcam Sacfin",WS_CHILD+WS_VISIBLE,.shpFoto.Left,.shpFoto.top,.shpFoto.Width,.shpFoto.Height,.HWnd,0)
		ENDWITH 
	ENDPROC


	PROCEDURE driverconnect
		LPARAMETERS tnAttempt
		*!* Las camaraas integradas con controlador Microsoft generico
		*!* puenden presentar problemas de conexión, la solucion es reintentar la conexion
		*!* el maximo de intentos es 30
		WITH this
			tnAttempt=IIF(VARTYPE(tnAttempt)=='N',tnAttempt,0)
			.SendMessage(WM_CAP_DRIVER_CONNECT,.aDrivers[ALEN(.aDrivers,1),1],0)
			IF .IsCaptureConnected()
				.SetCapturePos()
				.StartPreview()
				.cmdGetFrame.Enabled=.t.
				.cmdGetFrameSet.Enabled=.cmdGetFrame.Enabled
			ELSE
				IF tnAttempt<30
					.DriverConnect(tnAttempt+1)
				ENDIF 
			ENDIF 
		ENDWITH 
	ENDPROC


	PROCEDURE releasecapturewindow
		WITH this
			IF .hCapture <> 0
				.DriverDisconnect()
				= DestroyWindow(.hCapture)
				.hCapture = 0
			ENDIF
		ENDWITH 
	ENDPROC


	PROCEDURE sendmessage
		LPARAMETERS tcMessage, tvParameter, tlParameter, tnMode
		LOCAL lnResult
		WITH this
			tnMode=IIF(VARTYPE(tnMode)=='N',tnMode,0)
			IF .hCapture>0
				IF tnMode==0
					lnResult=SendMessageApiCap(.hCapture, tcMessage, tvParameter, tlParameter)
				ELSE
					lnResult=SendMessageApiCapR(.hCapture, tcMessage, tvParameter, @tlParameter)
				ENDIF
			ENDIF 
		ENDWITH 
		RETURN lnResult
	ENDPROC


	PROCEDURE iscaptureconnected
		LOCAL lcBuffer, lnResult
		WITH this
			lcBuffer = REPLICATE(CHR(0),CAPDRIVERCAPS_SIZE)
			.SendMessage(WM_CAP_DRIVER_GET_CAPS, LEN(lcBuffer), @lcBuffer, 1)
			.capOverlay = buf2dword(SUBSTR(lcBuffer,5,4))
			lnResult = ASC(SUBSTR(lcBuffer, 21,1))
		ENDWITH 

		RETURN (lnResult<>0)
	ENDPROC


	PROCEDURE getcapturedimensions
		LOCAL lcBuffer
		WITH this
			lcBuffer = REPLICATE(CHR(0), CAPSTATUS_SIZE)
			.SendMessage(WM_CAP_GET_STATUS, LEN(lcBuffer), @lcBuffer, 1)
			.capWidth = IIF(buf2dword(SUBSTR(lcBuffer,1,4))>640,640*1.25,buf2dword(SUBSTR(lcBuffer,1,4)))
			.capHeight =IIF(buf2dword(SUBSTR(lcBuffer,5,4))>480,480*1.25,buf2dword(SUBSTR(lcBuffer,5,4)))
		ENDWITH 
	ENDPROC


	PROCEDURE startpreview
		WITH this
			.SendMessage(WM_CAP_SET_PREVIEWRATE, 30,0)
			.SendMessage(WM_CAP_SET_PREVIEW, 1,0)
			IF .capOverlay <> 0
				.SendMessage(WM_CAP_SET_OVERLAY, 1,0)
			ENDIF
		ENDWITH 
	ENDPROC


	PROCEDURE stoppreview
		THIS.SendMessage(WM_CAP_SET_PREVIEW, 0,0)
	ENDPROC


	PROCEDURE setcapturepos
		LPARAMETERS tlShowSet
		WITH this
			IF tlShowSet==.t.
				.SendMessage(WM_CAP_DLG_VIDEOFORMAT, 0, 0)
			ENDIF 

			*!* Dimesnions de captura
			.getCaptureDimensions()

			*!* Nuevas dimensiones
			lnAnlto=.shpFoto.top+.CapHeight+46
			lnAncho=(.shpFoto.Left*2)+.CapWidth
			lnAncho=IIF(lnAncho<212,212,lnAncho)

			*!* Ajustando a nuevas dimensiones
			.Height=lnAnlto
			.Width=lnAncho
			.AutoCenter=.t.

			*!* Ajustando guia
			.shpFoto.Width=.CapWidth
			.shpFoto.Height=.CapHeight
			.shpFoto.left=(.Width/2)-(.shpFoto.Width/2)

			*!* Moviendo
			=SetWindowPos(.hCapture,HWND_BOTTOM,.shpFoto.Left,.shpFoto.top,.capwidth ,.Capheight,SWP_SHOWWINDOW)
		ENDWITH 
		
	ENDPROC


	PROCEDURE setcaptureproperty
		WITH this
			.SendMessage(WM_CAP_DLG_VIDEOSOURCE, 0, 0)
		ENDWITH 
	ENDPROC


	PROCEDURE showpropertymenu
		LOCAL lcShortcutName

		lcShortcutName="menFoto"+SYS(2015)

		DEFINE POPUP &lcShortcutName. SHORTCUT FROM MROW(),MCOL()RELATIVE
		DEFINE BAR 1 OF &lcShortcutName. PROMPT "Preliminar"
		DEFINE BAR 2 OF &lcShortcutName. PROMPT "Formato de vídeo" 
		DEFINE BAR 3 OF &lcShortcutName. PROMPT "Origen de vídeo"
		DEFINE BAR 4 OF &lcShortcutName. PROMPT "\-"
		DEFINE BAR 5 OF &lcShortcutName. PROMPT "Conectar al dispositivo"


		ON SELECTION BAR 1 OF &lcShortcutName. _screen.ActiveForm.StartPreview()
		ON SELECTION BAR 2 OF &lcShortcutName. _screen.ActiveForm.setCapturePos(.t.)
		ON SELECTION BAR 3 OF &lcShortcutName. _screen.ActiveForm.setCaptureProperty()
		ON SELECTION BAR 5 OF &lcShortcutName. _screen.ActiveForm.DriverConnect()

		ACTIVATE POPUP &lcShortcutName.
		RELEASE MENUS &lcShortcutName.
		RELEASE POPUPS &lcShortcutName. EXTENDED
	ENDPROC


	PROCEDURE oreturn_assign
		LPARAMETERS toReturn
		WITH THIS
			.oReturn = toReturn

			IF VARTYPE(.oReturn)<>'O'
				.SetAll("Enabled",.f.)
				.cmdCancelar.Enabled=.t.
			ENDIF 
		ENDWITH 
	ENDPROC


	PROCEDURE creturnproperty_assign
		LPARAMETERS tcReturnProperty
		WITH THIS
			IF VARTYPE(.oReturn)=='O' AND PEMSTATUS(.oReturn,tcReturnProperty,5)==.t.
				.cReturnProperty = tcReturnProperty
			ELSE
				.SetAll("Enabled",.f.)
				.cmdCancelar.Enabled=.t.
			ENDIF 
		ENDWITH 
	ENDPROC


	PROCEDURE aceptar
		LPARAMETERS tlAceptar
		WITH this
			IF VARTYPE(.oReturn)=='O' AND !EMPTY(.cReturnProperty)
				lcProperty=.cReturnProperty 
				.oReturn.&lcProperty. = IIF(FILE(.cFile),.cFile,'')
			ENDIF 
			.release()
		ENDWITH 
	ENDPROC


	PROCEDURE driverlist
		LOCAL lnIndex, lcDriver, lcVersion, lnResult

		WITH this
			DIMENSION .aDrivers[1,2]
			.aDrivers[1,1]=0
			.aDrivers[1,2]=""

			FOR lnIndex=0 TO 10
				STORE REPLICATE(CHR(0), 250) TO lcDriver, lcVersion
			 	lnResult = capGetDriverDescription(lnIndex,@lcDriver, LEN(lcDriver), @lcVersion, LEN(lcVersion))
		 
			 	IF lnResult <> 0
			        lcDriver = ALLTRIM(STRTRAN(lcDriver, CHR(0), ""))
			        lcVersion = ALLTRIM(STRTRAN(lcVersion, CHR(0), ""))
			        
			        IF !EMPTY(lcDriver)
			        	IF !EMPTY(.aDrivers[ALEN(.aDrivers,1),2])
			        		DIMENSION .aDrivers[ALEN(.aDrivers,1)+1,2]
			        	ENDIF 
			        	.aDrivers[ALEN(.aDrivers,1),1]=lnIndex
			        	.aDrivers[ALEN(.aDrivers,1),2]=ALLTRIM(lcDriver+" "+lcVersion)
			        ENDIF
				ENDIF
			ENDFOR
			lnResult=ALEN(.aDrivers,1)
		ENDWITH 

		RETURN lnResult
	ENDPROC


	PROCEDURE driverdisconnect
		LOCAL lnAttempt
		WITH this
			lnAttempt=0
			DO WHILE lnAttempt<10
				lnAttempt=IIF(.SendMessage(WM_CAP_DRIVER_DISCONNECT, 0,0)==1,10,lnAttempt+1)
			ENDDO 
		ENDWITH 
	ENDPROC


	PROCEDURE createcompressed
		LPARAMETERS tcFile,tcType,tnQuality, tnMaximumWidth, tnMaximumHeight
		LOCAL lcFileNew, loImageFile, ImageProcess, lcType

		*!* Ajustando parametros
		tcFile=IIF(VARTYPE(tcFile)=='C',IIF(FILE(tcFile),tcFile,''),'')
		tcType=IIF(VARTYPE(tcType)=='C',IIF(INLIST(ALLTRIM(UPPER(tcType)),"BMP","PNG","GIF","TIF","JPG","JPEG"),ALLTRIM(UPPER(tcType)),"JPG"),"JPG")
		tnQuality=IIF(VARTYPE(tnQuality)=='N',IIF(BETWEEN(tnQuality,1,100),INT(tnQuality),80),80)
		tnMaximumWidth=IIF(VARTYPE(tnMaximumWidth)=='N',tnMaximumWidth,0)
		tnMaximumHeight=IIF(VARTYPE(tnMaximumHeight)=='N',tnMaximumHeight,0)
		lcFileNew=ADDBS(JUSTPATH(tcFile))+JUSTSTEM(tcFile)+"."+LOWER(tcType) && En el nombre solo cambia la extension

		IF FILE(tcFile)
			*!* Obejos WIA
			loImageFile = CREATEOBJECT("WIA.ImageFile")
			loImageProcess = CreateObject("WIA.ImageProcess")
			loImageFile.LoadFile(tcFile)

			*!* Ajustando a un tamaño
			IF tnMaximumWidth>0 AND tnMaximumHeight>0

				lnFactor=(tnMaximumWidth*100)/tnMaximumHeight
				lnMaximumWidth=(loImageFile.Height*lnFactor)/100

				*!* Recortando
				loImageProcess.Filters.Add(loImageProcess.FilterInfos("Crop").FilterID)
				loImageProcess.Filters(1).Properties("Left") = (loImageFile.Width - lnMaximumWidth)/2
				loImageProcess.Filters(1).Properties("Top") = 0
				loImageProcess.Filters(1).Properties("Right") = (loImageFile.Width - lnMaximumWidth)/2
				loImageProcess.Filters(1).Properties("Bottom") = 0

				*!* Escalando
				loImageProcess.Filters.Add(loImageProcess.FilterInfos("Scale").FilterID)
				loImageProcess.Filters(2).Properties("MaximumWidth") = tnMaximumWidth
				loImageProcess.Filters(2).Properties("MaximumHeight") = tnMaximumHeight
			ENDIF 

			*!* Formato de salida
			loImageProcess.Filters.Add(loImageProcess.FilterInfos("Convert").FilterID)
			lcType=ICASE(tcType$"BMP","{B96B3CAB-0728-11D3-9D7B-0000F81EF32E}",;
						 tcType$"PNG","{B96B3CAF-0728-11D3-9D7B-0000F81EF32E}",;
						 tcType$"GIF","{B96B3CB0-0728-11D3-9D7B-0000F81EF32E}",;
						 tcType="TIF","{B96B3CB1-0728-11D3-9D7B-0000F81EF32E}",;
						 "{B96B3CAE-0728-11D3-9D7B-0000F81EF32E}") && Default JPG
			loImageProcess.Filters(loImageProcess.Filters.count).Properties("FormatID").Value = lcType
			loImageProcess.Filters(loImageProcess.Filters.count).Properties("Quality").Value = tnQuality

			*!* Aplicando cambios
			loImageFile = loImageProcess.Apply(loImageFile)


			*!* Eliminado archivos si existen
			IF FILE(lcFileNew)
				DELETE FILE (lcFileNew)
			ENDIF 
			IF FILE(tcFile)
				DELETE FILE (tcFile)
			ENDIF 

			*!* Para almacenar el nuevo archivo NO debe existir
			IF FILE(lcFileNew)==.f.
				loImageFile.SaveFile(lcFileNew)
				tcFile=IIF(FILE(lcFileNew),lcFileNew,IIF(FILE(tcFile),tcFile,''))
			ENDIF 

			STORE .NULL. TO loImageFile, loImageProcess && Limpiando

		ENDIF 

		RETURN tcFile
	ENDPROC


	PROCEDURE Load
		=DODEFAULT()

		DECLARE INTEGER capCreateCaptureWindow IN avicap32;
				STRING lpszWindowName, LONG dwStyle,;
				INTEGER x, INTEGER y,;
				INTEGER nWidth, INTEGER nHeight,;
				INTEGER hParent, INTEGER nID

		DECLARE INTEGER SendMessage IN user32 AS SendMessageApiCap ;
				INTEGER hWnd,;
				INTEGER tcMessage,;
				INTEGER tvParameter, INTEGER tlParameter

		DECLARE INTEGER SendMessage IN user32 AS SendMessageApiCapR ;
				INTEGER hWnd, INTEGER tcMessage,;
				INTEGER tvParameter, STRING @tlParameter

		DECLARE INTEGER DestroyWindow IN user32 INTEGER hWnd

		DECLARE INTEGER capGetDriverDescription IN avicap32;
			    INTEGER wDriverIndex, STRING @lpszName,;
			    INTEGER cbName, STRING @lpszVer, INTEGER cbVer
			 
		DECLARE INTEGER SetWindowPos IN WIN32API ;
				INTEGER nWnd, ;
				INTEGER nWndInsertAfter, ;
				INTEGER nTop, ;
				INTEGER nLeft, ;
				INTEGER nHeight, ;
				INTEGER nWidth, ;
				INTEGER nFlags
	ENDPROC


	PROCEDURE Destroy
		THIS.ReleaseCaptureWindow()
	ENDPROC


	PROCEDURE Activate
		WITH this
			IF .lAviCapLoaded==.f.
				.CreateCaptureWindow()
				.DriverConnect()
				.lAviCapLoaded=.t.
			
			ENDIF 
		ENDWITH 
	ENDPROC


	PROCEDURE Init
		LPARAMETERS tcPath, tcFileName, tnMaximumWidth, tnMaximumHeight, toObject, tcProperty
		WITH this
			tcPath=IIF(VARTYPE(tcPath)=='C',ALLTRIM(tcPath),'')
			tcPath=ADDBS(IIF(DIRECTORY(tcPath),tcPath,SYS(2023)))
			tcFileName=IIF(VARTYPE(tcFileName)=='C',IIF(!EMPTY(tcFileName),tcFileName,SYS(2015)+".jpg"),SYS(2015)+".jpg")

			.nMaximumWidth=IIF(VARTYPE(tnMaximumWidth)=='N',tnMaximumWidth,0)
			.nMaximumHeight=IIF(VARTYPE(tnMaximumHeight)=='N',tnMaximumHeight,0)

			.cFile=tcPath+tcFileName
			.oReturn = IIF(VARTYPE(toObject)=='O', toObject, .NULL.)
			.cReturnProperty=IIF(VARTYPE(tcProperty)=='C',ALLTRIM(tcProperty),"")

		ENDWITH 

	ENDPROC


	PROCEDURE cmdgetframe.Click
		WITH thisform
			.GetFrame()
			.Aceptar(.t.)
		ENDWITH 
	ENDPROC


	PROCEDURE cmdcancelar.Click
		thisform.Aceptar(.f.)
	ENDPROC


	PROCEDURE cmdgetframeset.Click
		thisform.showPropertyMenu()
	ENDPROC


ENDDEFINE
*
*-- EndDefine: frmphotocapture
**************************************************

**************************************************
*-- Funcion:	 buf2dword
*
FUNCTION buf2dword(lcBuffer)
	RETURN Asc(SUBSTR(lcBuffer, 1,1)) + ;
		BitLShift(Asc(SUBSTR(lcBuffer, 2,1)),  8) +;
		BitLShift(Asc(SUBSTR(lcBuffer, 3,1)), 16) +;
		BitLShift(Asc(SUBSTR(lcBuffer, 4,1)), 24)
ENDFUNC 
*
*-- EndFunction: buf2dword
**************************************************