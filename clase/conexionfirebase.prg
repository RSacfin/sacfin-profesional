
*--- Muestra un menú en la barra de tareas del Windows y un balloon-tip. El balloon-tip es mostrado múltiples veces. El icono del menú está siempre visible.
CLEAR
CLOSE ALL
CLEAR ALL

PUBLIC conexint, ctacobros, ctacobrost, tcversion, responseserver, responseapp,;
	lohora,lorespalda, loidbot, namebot, nameempresa, lologoempresa, lodireccion, losucursal, ;
	lorucmatriz, lotoken,lodatabase, loruc, tcversion1,tcversion2,tcversion3,lotimemax, locontrato, lofechapago, cpath
cpath=FULLPATH("")
*?cpath
SET DEFAULT TO &cpath
SET TALK OFF

nameempresa=''
namebot='1993712096:AAGaD3FCFnpwqc_AKRX4dpEsFwKQ2wrp1Y8'
lorespalda=0
lotoken=''
lodatabase=''
lorucmatriz=''
cpath=FULLPATH("")
cfile=cpath+'SACFIN.EXE'
AGETFILEVERSION(afiles,cfile)
tcversion =ALLTRIM(afiles(4))
tcversion1= GETWORDNUM(tcversion,1,".")
tcversion2= GETWORDNUM(tcversion,2,".")
tcversion3= GETWORDNUM(tcversion,3,".")
lotimemax=1

#include "CLASE\CLASE.H"

SET PROCEDURE TO clase\base64helper ADDITIVE
DO (LOCFILE("System.app"))
_SCREEN.CAPTION='Sacfin Web Pro'
SET DECIMALS TO 4
SET DATE TO MDY

*-----------------
*-- DECLARE DLL statements for reading/writing to private INI files
DECLARE INTEGER GetActiveWindow  IN user32

DECLARE INTEGER GetPrivateProfileString IN Win32API  AS GetPrivStr ;
	STRING cSection, STRING cKey, STRING cDefault, STRING @cBuffer, ;
	INTEGER nBufferSize, STRING cINIFile

DECLARE INTEGER WritePrivateProfileString IN Win32API AS WritePrivStr ;
	STRING cSection, STRING cKey, STRING cValue, STRING cINIFile

PRIVATE pctextoballoon, posystray, potimer, handle_conexion_x,;
	potimer1, potimer2, potimer3, potimer4, potimer5, potimer6, potimer7, potimer8, potimer9

responseserver=leer_ini()
IF isinternetactive()
	conexint=1
ELSE
	conexint=0
ENDIF
posystray = CREATEOBJECT("SACFIN_SYSTRAY")
DO sets_iniciales
DO declarar_funciones_api
TEXT TO pcTextoBalloon NOSHOW
    Sacfin Pro. Conectandose a Sacfinpro
ENDTEXT



IF VARTYPE(posystray) == "O" THEN     && Si se pudo crear el objeto
	#DEFINE icono_nada  0
	#DEFINE icono_info  1
	#DEFINE icono_aviso 2
	#DEFINE icono_error 3
	*posystray.showballoontip("Cargando Servicio de Sacfin pro", "Sacfin Pro", icono_info, 0)
	posystray.showballoontip(_screen.caption, "Sacfin Pro", icono_info, 0)
	potimer2   = CREATEOBJECT("SACFIN_TIMER_INTERNET")
	IF conexint=1
		DO conectar_base_datos
		potimer   = CREATEOBJECT("SACFIN_TIMER_VENTAS")
		potimer1   = CREATEOBJECT("SACFIN_TIMER_COBROS")
		potimer3   = CREATEOBJECT("SACFIN_TIMER_ESTADO")
		potimer4   = CREATEOBJECT("VENTASAPP")
		potimer5   = CREATEOBJECT("TIMER_CEDULA")
		potimer6   = CREATEOBJECT("SACFIN_SALIR")
		potimer7   = CREATEOBJECT("SACFIN_CHAT")
		potimer8   = CREATEOBJECT("SACFIN_BACKUPS")
		potimer9   =CREATEOBJECT("SACFIN_TRANSFER")
	ELSE
		posystray.showballoontip("Sin Servicio de internet", "Sacfin Pro", icono_info, 0)
	ENDIF
	READ EVENTS                         && Procesa los eventos, o sea que le permite al usuario elegir opciones del menú
ENDIF

posystray  = .NULL.
potimer    = .NULL.
potimer1   = .NULL.
potimer2   = .NULL.
potimer3   = .NULL.
potimer4   = .NULL.
potimer5   = .NULL.
potimer6   = .NULL.
potimer7   = .NULL.
potimer8   = .NULL.
potimer9   = .NULL.

RELEASE posystray, potimer, handle_conexion_x, potimer1, potimer2, potimer3,potimer4,potimer5, potimer6, potimer7, potimer8

RETURN

*


*

PROCEDURE conectar_base_datos
	PUBLIC handle_conexion_x, handle_identificador, loempresa, lodireccion, lologoempresa,lorucmatriz
	LOCAL lcentry, lcbuffer, lcolderror, lccommapos, lcval, llerror, lcvalue
	LOCAL lofile AS "base64Helper", xdoc AS msxml2.domdocument, lchtml, loshell
	lofile = CREATEOBJECT("base64Helper")
	lorucmatriz=''
	lcentry = 'Folder'
	lcbuffer = SPACE(300)
	lcolderror = ON('ERROR')
	lofolder=''
	IF getprivstr("Data", lcentry, "", ;
			@lcbuffer, LEN(lcbuffer), ;
			CURDIR() + inifile) > 0
		ON ERROR llerror = .T.
		lncommapos = AT("=", lcbuffer)
		lnval = STRCONV(ALLTRIM(SUBSTR(lcbuffer, lncommapos+1)),14)
		ON ERROR &lcolderror
		IF !llerror
			lofolder=ALLTRIM(STRTRAN(LEFT(ALLTRIM(lnval),LEN(ALLTRIM(lnval))),'@',''))
		ELSE
			?"Hubo un error"
		ENDIF
	ENDIF
	lcentry = 'datosAct'
	lcbuffer = SPACE(300)
	lcolderror = ON('ERROR')
	IF getprivstr("Config", lcentry, "", ;
			@lcbuffer, LEN(lcbuffer), ;
			CURDIR() + inifile) > 0
		ON ERROR llerror = .T.
		lncommapos = AT("=", lcbuffer)
		lnval =ALLTRIM(SUBSTR(lcbuffer, lncommapos+1))
		ON ERROR &lcolderror
		IF !llerror
			lodata=VAL(lnval)
		ELSE
			?"Hubo un error"
		ENDIF
	ENDIF
	lofolder=ALLTRIM(lofolder)
	lccadenaconexion =	"Driver={ODBC Driver 18 for SQL Server};" + ;
		"Server="+lofolder+";" + ;
		"Database=SACFINPRO;" +;
		"Uid=sa;" + ;
		"Pwd=Ismael1712302510;" + ;
		"Encrypt=yes;" + ;
		"TrustServerCertificate=yes;"
	handle_conexion_x= SQLSTRINGCONNECT(lccadenaconexion)
	IF handle_conexion_x<0
		posystray.showballoontip("Servidor no pudo abrir la base de datos", "Sacfin Pro", icono_error, 0)
		handle_identificador=lorucmatriz
		RETURN
	ELSE
		?'Conectado...'
		TEXT TO lcCadena TEXTMERGE NOSHOW PRETEXT 15
      select a.razon, a.representa, a.ruc, a.cuctacob, a.cuctacobt, a.DIRECCION, b.LOGO from cempresa a
          inner join factel b on a.IDEMPRESA=b.IDEMPRESA
		ENDTEXT
		lcresult=  SQLEXEC (handle_conexion_x, lccadena)
		IF lcresult= 1
			SQLEXEC(handle_conexion_x,'IF @@TranCount > 0 COMMIT')
			GO TOP
			handle_identificador=sqlresult.ruc
			ctacobros=sqlresult.cuctacob
			ctacobrost=sqlresult.cuctacobt
			nameempresa=sqlresult.razon
			loempresa=sqlresult.razon
			lodireccion=sqlresult.direccion
			lologoempresa=sqlresult.LOGO
			DO CASE
				CASE VARTYPE(lorucmatriz)="L"
					lorucmatriz =handle_identificador
					loruc=lorucmatriz

				CASE lorucmatriz=''
					lorucmatriz =handle_identificador
					loruc=lorucmatriz
			ENDCASE
			LOCAL lcentry, lcbuffer, lcolderror, lccommapos, lcval, llerror, lcvalue
			responseapp=leer_app()
			IF responseapp=.T.
				DO cargar_usuarios
			ELSE
				*				posystray.showballoontip("No existe una respuesta de la app", "Sacfin Pro", icono_error, 0)
			ENDIF
		ELSE
			SQLEXEC(handle_conexion_x,'IF @@TranCount > 0 ROLLBACK')
		ENDIF
	ENDIF




ENDPROC



FUNCTION leer_ini()
	LOCAL lcentry, lcbuffer, lcolderror, lccommapos, lcval, llerror, lcvalue
	lcentry = 'disBase'
	lcbuffer = SPACE(300)
	* + CHR(0)
	lcolderror = ON('ERROR')
	*-- Read the window position from the INI file
	lnval='no found x'
	IF getprivstr("App", lcentry, "", ;
			@lcbuffer, LEN(lcbuffer), ;
			CURDIR() + inifile) > 0
		*-- If an error occurs while parsing the string,
		*-- just ignore the string and use the form's
		*-- defaults
		ON ERROR llerror = .T.
		lncommapos = AT("=", lcbuffer)
		lnval = ALLTRIM(SUBSTR(lcbuffer, lncommapos + 1))
		ON ERROR &lcolderror
		IF !llerror
			x=LEN(lnval)
			lnval=SUBSTR(lnval,1,x-1)
		ELSE
			lnval='no found'
		ENDIF
	ENDIF
	RETURN lnval
ENDFUNC

PROCEDURE declarar_funciones_api

	DECLARE INTEGER ShellExecute IN SHELL32.DLL ;
		INTEGER nWinHandle , ;
		STRING  cOperation , ;
		STRING  cFileName  , ;
		STRING  cParameters, ;
		STRING  cDirectory , ;
		INTEGER nShowWindow
	DECLARE INTEGER URLDownloadToFile IN urlmon.DLL;
		INTEGER pCaller, STRING szURL, STRING szFileName,;
		INTEGER dwReserved, INTEGER lpfnCB


ENDPROC
*
*

FUNCTION leer_app
	LOCAL lofile AS "base64Helper"
	*   Set Console Off
	lofile = CREATEOBJECT("base64Helper")
	cpath=FULLPATH("")
	cfile=cpath+"sacfin.mem"
	IF FILE(cfile)
		m.decodificado=FILETOSTR(cfile)
		lofile.decodefile(m.decodificado,'sacfin.xml')
		XMLTOCURSOR('sacfin.xml','datauser',512)
		cpath=FULLPATH("")
		cfile=cpath+"sacfin.xml"

		IF FILE(cfile)
			* Delete File cFile
		ENDIF
		SELECT datauser
		GO TOP
		locontrato=datauser.contrato
	ELSE
		locontrato='D'
	ENDIF


	?'contrato '+datauser.contrato
	?'Plan '+datauser.plan
	* ? lofechapago
	? datauser.estado

*!*		IF datauser.apptelefonica=.T.	&&aplicacion telefonica
*!*			RETURN .T.
*!*		ELSE
*!*			RETURN .F.
*!*		ENDIF
ENDFUNC





PROCEDURE sets_iniciales

	SET CENTURY ON
	SET DATE    DMY
	SET SAFETY  OFF
	SET TALK    OFF
	cpath=FULLPATH("")
	SET PATH TO ADDBS((cpath)+"CLASE") ADDITIVE
	SET PATH TO ADDBS((cpath)+"REPORTES") ADDITIVE
	SET PATH TO ADDBS((cpath)+"FORMS") ADDITIVE
	SET PATH TO ADDBS((cpath)+"images") ADDITIVE
	SET PATH TO ADDBS((cpath)+"STYLES") ADDITIVE
	SET PATH TO ADDBS((cpath)+"PIC") ADDITIVE
	SET PATH TO ADDBS((cpath)+"BMP") ADDITIVE
	SET PATH TO ADDBS((cpath)+"FORMAS") ADDITIVE
	SET PATH TO ADDBS((cpath)+"TOKENS") ADDITIVE
	SET PATH TO ADDBS((cpath)+"DATA") ADDITIVE



	SET CLASSLIB TO ADDBS((cpath)+"CLASE")+'SYSTRAY.VCX'

	SET  PROCEDURE  TO  cpath+"clase\foxbarcode" ADDITIVE
	SET  PROCEDURE  TO  cpath+"clase\gpimage2" ADDITIVE
	SET PROCEDURE   TO  cpath+"clase\nfJsonRead"  ADDITIVE



	_REPORTBUILDER = "REPORTBUILDER.APP"
	_REPORTPREVIEW = "REPORTPREVIEW.APP"
	_REPORTOUTPUT = "REPORTOUTPUT.APP"
	DO foxypreviewer.APP
	_SCREEN.ofoxypreviewer.clanguage = "SPANISH"
	DO SYSTEM.APP

	LOCAL lcbuffer, lcolderror, lccommapos, lcval, llerror, lcvalue
	LOCAL lofile AS "base64Helper", xdoc AS msxml2.domdocument, lchtml, loshell
	lofile = CREATEOBJECT("base64Helper")
	lcentry='hora'
	lcbuffer = SPACE(300)
	lcolderror = ON('ERROR')
	IF getprivstr("Config", lcentry, "", ;
			@lcbuffer, LEN(lcbuffer), ;
			CURDIR() + inifile) > 0
		ON ERROR llerror = .T.
		lncommapos = AT("=", lcbuffer)
		lnval = ALLTRIM(SUBSTR(lcbuffer, lncommapos + 1))
		ON ERROR &lcolderror
		IF !llerror
			x=LEN(lnval)
			lnval=SUBSTR(lnval,1,x-1)
			lohora=VAL(lofile.decodestring(lnval))
		ENDIF
	ENDIF
	lcentry='Respaldo'
	lcbuffer = SPACE(300)
	lcolderror = ON('ERROR')
	IF getprivstr("Config", lcentry, "", ;
			@lcbuffer, LEN(lcbuffer), ;
			CURDIR() + inifile) > 0
		ON ERROR llerror = .T.
		lncommapos = AT("=", lcbuffer)
		lnval = ALLTRIM(SUBSTR(lcbuffer, lncommapos + 1))
		ON ERROR &lcolderror
		IF !llerror
			x=LEN(lnval)
			lnval=SUBSTR(lnval,1,x-1)
			lorespalda=VAL(lnval)
		ENDIF
	ENDIF

ENDPROC



PROCEDURE leer_datos

ENDPROC

DEFINE CLASS sacfin_systray AS systray OF "SYSTRAY.VCX"

	iconfile      = "SACFIN.ICO"
	menutext      = "1;Cargar Productos;2;Cargar Cuentas por cobrar;3;Actualizar Fotos;4;Salir"
	menutextismpr = .T.
	tiptext       = "Sacfin Pro Web"
	PROCEDURE processmenuevent     && Aquí se debe procesar la opción elegida por el usuario
		LPARAMETERS tnmenuitemid

		DO CASE
			CASE tnmenuitemid = 0     && Salió sin elegir opcion, nada se debe hacer entonces

			CASE tnmenuitemid = 1     && Eligió la primera opción
				*If responseserver='1'
				*Do cargarproductos
				*Else
				*posystray.showballoontip("Opción no disponible en esta maquina.. ", tastrade_loc, icono_aviso, 0)
				*Endif
			CASE tnmenuitemid = 2     && Eligió la tercera opción
				IF responseapp=.T. AND responseserver='1'
					* Do cargarcuentas
				ELSE
					posystray.showballoontip("Opción no disponible en esta maquina.. " , tastrade_loc, icono_aviso, 0)
				ENDIF
			CASE tnmenuitemid = 3     && Eligió la cuarta opción
				IF responseapp=.T. AND responseserver='1'
					* Do actualizafotos
				ELSE
					posystray.showballoontip("Opción no disponible en esta maquina.. " , tastrade_loc, icono_aviso, 0)
				ENDIF
			CASE tnmenuitemid = 4     && Eligió la quinta opción
				THIS.removeiconfromsystray()
				CLEAR EVENTS
		ENDCASE
	ENDPROC
ENDDEFINE

PROCEDURE cargarcuentas


ENDPROC





PROCEDURE leer_cobros

ENDPROC

DEFINE CLASS sacfin_timer_ventas AS TIMER
	***lee las ventas realizadas con la app de cobertura
	ENABLED  = .T.
	INTERVAL = 65000
	PROCEDURE TIMER
		IF responseserver='1' AND responseapp=.T.
			potimer.ENABLED=.F.
			*Do  leer_datos
		ENDIF
	ENDPROC
ENDDEFINE

**

DEFINE CLASS sacfin_timer_cobros AS TIMER
	***lee los cobros realizadas con la app de cobertura
	ENABLED  = .T.
	INTERVAL = 600000
	PROCEDURE TIMER
		IF responseserver='1' AND  responseapp=.T.
			potimer1.ENABLED=.F.
			DO  leer_cobros
		ENDIF
	ENDPROC
ENDDEFINE

DEFINE CLASS sacfin_timer_estado AS TIMER
	ENABLED  = .T.
	INTERVAL = 300000
	PROCEDURE TIMER
		potimer3.ENABLED=.F.
		DO  leer_estado
	ENDPROC
ENDDEFINE

DEFINE CLASS ventasapp AS TIMER
	***lee las ventas realizadas con la app personalizada Sacfin Delivery
	*objeto poTimer4
	ENABLED  = .T.
	INTERVAL = 120000 &&lo ideal es realizar el proceso cada 60000 milisegundos
	PROCEDURE TIMER
		potimer4.ENABLED=.F.
		DO  ventasapp_bucket
	ENDPROC
ENDDEFINE

DEFINE CLASS timer_cedula AS TIMER
	***lee las ventas realizadas con la app personalizada Sacfin Delivery
	*objeto poTimer4
	ENABLED  = .T.
	INTERVAL = 60000 &&lo ideal es realizar el proceso cada 60000 milisegundos
	PROCEDURE TIMER
		potimer5.ENABLED=.F.
		*Do  webServicesData
	ENDPROC
ENDDEFINE


DEFINE CLASS sacfin_timer_internet AS TIMER
	ENABLED  = .T.
	INTERVAL = 1000
	PROCEDURE TIMER
		IF isinternetactive()
			conexint=1
		ELSE
			conexint=0
		ENDIF
	ENDPROC
ENDDEFINE

DEFINE CLASS sacfin_salir AS TIMER
	ENABLED  = .T.
	INTERVAL = 5000
	PROCEDURE TIMER
		DO salir
	ENDPROC
ENDDEFINE

DEFINE CLASS sacfin_chat AS TIMER
	ENABLED  = .T.
	INTERVAL = 15000
	PROCEDURE TIMER
		potimer7.ENABLED=.F.
		DO getchat
	ENDPROC
ENDDEFINE

DEFINE CLASS sacfin_transfer AS TIMER
	ENABLED=.T.
	INTERVAL=600000
	PROCEDURE TIMER

	ENDPROC
ENDDEFINE

DEFINE CLASS sacfin_backups AS TIMER
	ENABLED  = .T.
	INTERVAL = 1000
	PROCEDURE TIMER

	ENDPROC
ENDDEFINE





FUNCTION  mexecute
	PARAMETERS lcstring
	filename=CURDIR()+SUBSTR(CMONTH(DATE()),1,3)+ALLTRIM(STR(DAY(DATE())))+ALLTRIM(STR(YEAR(DATE())))+".log"
	filename1=CURDIR()+SUBSTR(CMONTH(DATE()),1,3)+ALLTRIM(STR(DAY(DATE())))+ALLTRIM(STR(YEAR(DATE())))+".err"
	?lcstring

	lcresult=  SQLEXEC (handle_conexion_x, lcstring)
	IF FILE(filename)
		gncomfile = FOPEN(filename,2)
	ELSE
		gncomfile = FCREATE(filename)
	ENDIF
	FSEEK(gncomfile,0,2)
	IF LOWER(SUBSTR(lcstring,1,6))<>'select'
		IF lcresult=-1
			IF FILE(filename1)
				gncomfile1 = FOPEN(filename1,2)
			ELSE
				gncomfile1 = FCREATE(filename1)
			ENDIF
			FSEEK(gncomfile1,0,2)
			linea="APP---"+DTOC(DATE())+"---"+TIME()+"---Er_/_ "+lcstring
			FPUTS(gncomfile1 ,linea)
			FCLOSE(gncomfile1 )
		ELSE
			linea="APP---"+DTOC(DATE())+"---"+TIME()+"---Ok_/_ "+lcstring
			FPUTS(gncomfile ,linea)
		ENDIF
	ENDIF
	FCLOSE(gncomfile )
	IF lcresult= 1
		SQLEXEC(handle_conexion_x,'IF @@TranCount > 0 COMMIT')
		RETURN .T.
	ELSE
		SQLEXEC(handle_conexion_x,'IF @@TranCount > 0 ROLLBACK')
		RETURN .F.
	ENDIF
ENDPROC


***********************************
FUNCTION isinternetactive (tcurl)
	***********************************
	* PARAMETERS: URL, no olvidar pasar la URL completa, con http:// al inicio
	* Retorna .T. si hay una conexion a internet activa
	*Tekno
	*Wireless Toyz
	*Ypsilanti, Michigan
	***********************************
	tcurl = IIF(TYPE("tcURL")="C" AND !EMPTY(tcurl),tcurl,"http://www.google.com")

	DECLARE INTEGER InternetCheckConnection IN wininet;
		STRING lpszUrl,;
		INTEGER dwFlags,;
		INTEGER dwReserved

	RETURN ( internetcheckconnection(tcurl, 1, 0) == 1)

ENDFUNC
***********************************
FUNCTION cambiaformatofecha
	PARAMETERS cfecha
	*tomar en cuenta el tipo de base de datos
	IF VARTYPE(cfecha)='C'
		cfecha=CTOD(cfecha)
	ENDIF
	a=DTOC(cfecha)
	dd=LEFT(a,2)
	mm=SUBSTR(a,4,2)
	yy=RIGHT(a,4)
	cvalor=dd+"."+mm+"."+yy
	RETURN(cvalor)
ENDFUNC

PROCEDURE cargar_usuarios

ENDPROC



PROCEDURE leer_estado
	***VERIFICAR EL ESTADO DEL CLIENTE Y EL EQUIPO


ENDPROC


PROCEDURE cargarproductos
	*****

ENDPROC

PROCEDURE actualizafotos


ENDPROC

PROCEDURE guardafoto
	PARAMETERS cidprod,lclocalfile
	lnidenti     = cidprod
	lcfotografia = lclocalfile
	lcfotografia =FILETOSTR(TRANSFORM(lcfotografia))  && Fotografía convertida a texto

	lccadena="Select foto from fotos where identidad='"+lnidenti+"'"
	lresp=mexecute(lccadena)
	capp='APP'
	ccia='01'
	IF RECCOUNT("sqlresult")>0
		lccomando = "UPDATE FOTOS SET FOTO = ?lcFotografia WHERE IDENTIDAD = ?lnIdenti"
		lresp=mexecute(lccomando)
	ELSE
		lccomando ="INSERT INTO FOTOS (USERNAME, IDEMPRESA, IDENTIDAD)";
			+" VALUES ('";
			+capp;
			+"', '"+ccia;
			+"', '"+lnidenti+"')"
		lresp=mexecute(lccomando)
		lccomando = "UPDATE FOTOS SET FOTO = ?lcFotografia WHERE IDENTIDAD = ?lnIdenti"
		lresp=mexecute(lccomando)
	ENDIF
ENDPROC


***PROCEDIMIENTO PARA CARGAR LAS VENTAS
*REALIZADAS CON LA APP PERSONALIZADA SACFINDELIVERY
FUNCTION  ventasapp
	PARAMETERS a1, a2

ENDFUNC



PROCEDURE ventasapp_bucket

ENDPROC

PROCEDURE cedula
	PARAMETERS cedula
	ows = CREATEOBJECT( "VFP_WebService","http://datosec.com/app/datosfiscales/consultaDeDatos.php?wsdl")
	lcrespuesta = ows.consultadedatos(cedula, "999", "1001", "1001", "Leonidas", "002", "procelec33e9af2eb1f284d69278fd93be588f86")
	IF ows.istatus != 0
		*oapp.mensajebox(ows.serror,"0+16","Error al consultar al registro civil")
	ELSE
	ENDIF




DEFINE CLASS vfp_webservice AS CUSTOM


	* --- Definimos las propiedades ---
	serror = ""
	istatus = 0
	surl_ws = ""


	* --- Definimos la función del WebService ---
	FUNCTION consultadedatos(arg1,arg2,arg3,arg4,arg5,arg6,arg7)


		* --- Paso 1. Creo el XML Request ---
		sxmlrequest = THIS.crearequest(arg1,arg2,arg3,arg4,arg5,arg6,arg7)

		pxmlresponse = ADDBS(SYS(2023)) + SYS(2015) + [.xml]

		* --- Paso 2. Ejecuto el WS | Paso 3. Obtengo el Response ---
		THIS.istatus =  THIS.ejecutaws( THIS.surl_ws, sxmlrequest , pxmlresponse )


		IF THIS.istatus != 0  && Ocurrió un error el cual está especificado en sError.
			RETURN ""
		ENDIF
		*oapp.wsri(pxmlresponse)
		sxmlresponse = FILETOSTR(pxmlresponse)

		* --- Parseamos el XML Response ---
		* --- Para el ejemplo está así, manejando texto, ustedes deben manejar XML (falta de tiempo, perdón) ---
		*Create Cursor rCivil(campo1 c(13), campo2 c(80), campo3 c(1), campo4 c(80))

		*sRespuestaWS = "insert into rcivil(campo1, campo2, campo3, campo4) values('"+Alltrim(Strextract(sXMLResponse ,'<identificacion xsi:type="xsd:string">','</identificacion>'))+"', '"
		*sRespuestaWS =sRespuestaWS + Alltrim(Strextract(sXMLResponse ,'<razonsocial xsi:type="xsd:string">','</razonsocial>'))+"', '"
		*sRespuestaWS =sRespuestaWS + Alltrim(Strextract(sXMLResponse ,'<tipo xsi:type="xsd:string">','</tipo>'))+"', '"
		*sRespuestaWS =sRespuestaWS + Alltrim(Strextract(sXMLResponse ,'<mensaje xsi:type="xsd:string">','</mensaje>'))+"')"
		*&sRespuestaWS
		THIS.borraarchivo(pxmlresponse)
		*Return sRespuestaWS

	ENDFUNC


	*---------------------------------------------------
	FUNCTION ejecutaws(purl_wsdl, pfilerequest , pfileresponse )
		*---------------------------------------------------
		TRY
			ohttp = CREATEOBJECT('Msxml2.ServerXMLHTTP.6.0')
			ohttp.OPEN("POST", purl_wsdl, .F.)
			ohttp.setrequestheader("User-Agent", "EjecutandoWS desde VFP - Sacfin Pro")
			ohttp.setrequestheader("Content-Type", "text/xml;charset=utf-8")
			ohttp.SEND(pfilerequest)
		CATCH TO loerr
			THIS.serror = "Error: " + TRANSFORM(loerr.ERRORNO) +  " Mensaje: " + loerr.MESSAGE
			THIS.istatus = -1
		ENDTRY
		IF THIS.istatus != 0
			RETURN -1
		ENDIF
		* --- Si el status es diferente a 200, ocurrió algún error de conectividad con el WS ---
		IF ohttp.STATUS = 200
			respuestaws = ohttp.responsetext
			* --- Se genera el XML del response | Este es el paso 3!! ---
			STRTOFILE(ALLTRIM(respuestaws),pxmlresponse,4) &&STRCONV(RespuestaWS,8)
			THIS.istatus = 0
			THIS.serror = ""
			RETURN 0
		ELSE
			THIS.serror = "Error: No se logró la conexión con el Web Service."
			THIS.istatus = -1
			RETURN -1
		ENDIF
	ENDFUNC
	*---------------------------------------------------


	*---------------------------------------------------
	FUNCTION crearequest(arg1, arg2, arg3, arg4, arg5, arg6, arg7)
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
		RETURN sxmlrequest
	ENDFUNC
	*---------------------------------------------------


	*---------------------------------------------------
	FUNCTION borraarchivo(pfile)
		*---------------------------------------------------
		IF FILE(pfile)
			*	Delete File (pFile)
		ENDIF
	ENDFUNC
	*---------------------------------------------------


	*---------------------------------------------------
	* Evento constructor
	PROCEDURE INIT
		*---------------------------------------------------
		LPARAMETERS tcurlws
		THIS.surl_ws = tcurlws
		THIS.istatus = 0
		THIS.serror = ""
	ENDPROC
	*---------------------------------------------------


ENDDEFINE

PROCEDURE salir
	LOCAL lcmyapplicationname,lnhandle
	lcmyapplicationname = "Sacfin Pro "+ALLTRIM(STR(YEAR(DATE())))
	DECLARE INTEGER FindWindow ;
		IN WIN32API STRING cNull, STRING cWinName
	DECLARE INTEGER SetForegroundWindow ;
		IN WIN32API INTEGER hWinHandle
*!*		DECLARE INTEGER SHOWWINDOW ;
*!*			IN WIN32API INTEGER, INTEGER
   DECLARE INTEGER ShowWindow IN WIN32API ;
  			INTEGER nHWND, ;
  			INTEGER nCmdShow
  
	lnhandle = findwindow(0,lcmyapplicationname)
	IF lnhandle =0
		posystray = .NULL.
		potimer   = .NULL.
		potimer1   = .NULL.
		potimer2   = .NULL.
		potimer3   = .NULL.
		potimer4   = .NULL.
		potimer5   = .NULL.
		potimer6   = .NULL.
		RELEASE posystray, potimer, handle_conexion_x, potimer1, potimer2, potimer3,potimer4,potimer5, potimer6
		CANCEL
	ENDIF
ENDPROC
PROCEDURE getchat
	lcurl='https://api.telegram.org/bot1993712096:AAGaD3FCFnpwqc_AKRX4dpEsFwKQ2wrp1Y8/getUpdates'
	ohttp = CREATEOBJECT("WinHTTP.WinHTTPRequest.5.1")
	ohttp.OPEN("POST", lcurl, .F.)
	TRY

		ohttp.SEND()
		ohttp.STATUS
		lcrespons = ohttp.responsetext
		STRTOFILE(lcrespons,'mibot.txt')
		cjson =nfjsonread(m.lcrespons)
		loruc=''
		*	?loIdbot
		IF cjson.ok = .T. AND !ISNULL(cjson.result(1))
			FOR EACH varchat IN cjson.result(1)
				IF VARTYPE(varchat.MESSAGE(1)) ="O"
					lid = varchat.MESSAGE(1).message_id
					lnid = varchat.MESSAGE(1).FROM.ID
					lnfec =DATETIME(1970, 1, 1, 0, 0, 0) + varchat.MESSAGE(1).DATE
					lcnama = varchat.MESSAGE(1).FROM.first_name
					lcmime_type=''
					lcimg1=''
					lcimg2=''
					lclink=''
					lcmime=''
					lcepochdate=TTOC(lnfec)
					filenamec=''
					IF VARTYPE(varchat.MESSAGE(1).TEXT)='C'
						lomessage = varchat.MESSAGE(1).TEXT
						lcpesan=RIGHT(lomessage ,LEN(lomessage )-AT("|",lomessage ))
						loruc=SUBSTR(lomessage ,1,AT("|",lomessage)-1)
					ELSE
						DO CASE
							CASE VARTYPE(varchat.MESSAGE(1).DOCUMENT) <>"U"
								filenamec=varchat.MESSAGE(1).DOCUMENT.file_name
								lofileid=varchat.MESSAGE(1).DOCUMENT.file_id
								lofile_unique_id=varchat.MESSAGE(1).DOCUMENT.file_unique_id
								lofile_size=varchat.MESSAGE(1).DOCUMENT.file_size
								lcpesan="File: "+filenamec+" Size: "+ALLTRIM(STR(lofile_size))
								lcmime=varchat.MESSAGE(1).DOCUMENT.mime_type
								IF VARTYPE(varchat.MESSAGE(1).CAPTION)<>"U"
									lomessage = varchat.MESSAGE(1).CAPTION
									lcpesan=RIGHT(lomessage ,LEN(lomessage )-AT("|",lomessage ))+" "+"File: "+filenamec+" Size: "+ALLTRIM(STR(lofile_size))
									loruc=SUBSTR(lomessage ,1,AT("|",lomessage)-1)
								ENDIF
								lcurl="https://api.telegram.org/bot1993712096:AAGaD3FCFnpwqc_AKRX4dpEsFwKQ2wrp1Y8/getFile?file_id="+lofileid
								ohttp.OPEN("POST", lcurl, .F.)
								ohttp.SEND()
								ohttp.STATUS
								lcrespons1 = ohttp.responsetext
								cjson1 =nfjsonread(m.lcrespons1)
								lofilepath=cjson1.result.file_path
								lclink="https://api.telegram.org/file/bot1993712096:AAGaD3FCFnpwqc_AKRX4dpEsFwKQ2wrp1Y8/"+lofilepath
							CASE VARTYPE(varchat.MESSAGE(1).photo) <>"U"
								lcpesan= varchat.MESSAGE(1).photo(1).file_id
								IF VARTYPE(varchat.MESSAGE(1).CAPTION)<>"U"
									lomessage = varchat.MESSAGE(1).CAPTION
									lcpesan=RIGHT(lomessage ,LEN(lomessage )-AT("|",lomessage ))+" "+"File: "+filenamec
									loruc=SUBSTR(lomessage ,1,AT("|",lomessage)-1)
								ENDIF
								lcurl="https://api.telegram.org/bot1993712096:AAGaD3FCFnpwqc_AKRX4dpEsFwKQ2wrp1Y8/getFile?file_id="+lcpesan
								ohttp.OPEN("POST", lcurl, .F.)
								ohttp.SEND()
								ohttp.STATUS
								lcrespons1 = ohttp.responsetext
								cjson1 =nfjsonread(m.lcrespons1)
						ENDCASE

					ENDIF
					*If ALLTRIM(handle_identificador)=ALLTRIM(loruc)
					lccadena="select * from mchat where ID1="+ALLTRIM(STR(lid))
					lcresult=mexecute(lccadena)
					lcstring = [&loidbot]
					lcstring = STRTRAN(lcstring, ",", crlf)+crlf
					ALINES(astr, lcstring)
					FOR i= 1 TO ALINES(astr,lcstring)
						IF astr(i)==ALLTRIM(STR(lnid))
							IF RECCOUNT('sqlresult')=0
								?ALLTRIM(STR(lid))
								c=''
								d='0'
								lcstring="INSERT INTO MCHAT (ID1, USER1, PESAN1, PESAN2, USER2, SERIE, ID2, IMG1, IMG2,";
									+"  MIMETYPE, CLINK, EPOCHDATE, NAMEFILE, IDMESSAGE, IDEMPRESA) VALUES (";
									+ALLTRIM(STR(lid));
									+", '"+lcnama;
									+"', '"+lcpesan;
									+"', '"+c;
									+"', '"+c;
									+"', '"+c;
									+"', "+d;
									+", '"+lcimg1;
									+"', '"+lcimg2;
									+"', '"+lclink;
									+"', '"+lcmime;
									+"', '"+lcepochdate;
									+"', '"+filenamec ;
									+"', "+ALLTRIM(STR(lnid));
									+", '"+loruc+"')"

								lcresult=mexecute(lcstring)
								posystray.showballoontip(lcpesan+"...", "Sacfin pro Web Server", icono_info, 0)
								DO CASE
									CASE LOWER(lcpesan)='/compras'
										PUBLIC campo1, campo2, campo3, campo4, campo5
										campo1='Total Mercaderia'
										campo2='Total Servicios'
										campo3='Base Imponible'
										campo4='Base Cero'
										campo5='Iva Pagado'

										lcstring = [&loidbot]
										lcstring = STRTRAN(lcstring, ",", crlf)+crlf
										ALINES(astr, lcstring)
										FOR i= 1 TO ALINES(astr,lcstring)
											IF astr(i)==ALLTRIM(STR(lnid))
												CREATE CURSOR sales( ;
													chart1 N (8,2) NULL , ;
													chart2 N (8,2) NULL , ;
													chart3 N (8,2) NULL , ;
													chart4 N (8,2) NULL , ;
													chart5 N (8,2) NULL , ;
													legend c (30) NULL , ;
													detach l  NULL , ;
													COLOR i  NULL , ;
													hide_slice l  NULL )

												lccadena="SELECT SUM(COALESCE(MTCONIVA,0)) AS BASEIMPONIBLE, SUM(COALESCE(MTSINIVA,0)) AS BASECERO,SUM(COALESCE(IVA,0)) AS IVAPAGADO,";
													+" SUM(COALESCE(SBTPROD,0)) AS MERCADERIA, SUM(COALESCE(SBTSERV,0)) AS SERVICIOS,";
													+"    CASE EXTRACT(MONTH FROM CAST(FECCOMPRA AS DATE))";
													+"        WHEN 1 THEN 'ENE' || ' ' || EXTRACT(YEAR FROM CAST(FECCOMPRA AS DATE))";
													+"        WHEN 2 THEN 'FEB' || ' ' || EXTRACT(YEAR FROM CAST(FECCOMPRA AS DATE))";
													+"        WHEN 3 THEN 'MAR' || ' ' || EXTRACT(YEAR FROM CAST(FECCOMPRA AS DATE))";
													+"        WHEN 4 THEN 'ABR' || ' ' || EXTRACT(YEAR FROM CAST(FECCOMPRA AS DATE))";
													+"        WHEN 5 THEN 'MAY' || ' ' || EXTRACT(YEAR FROM CAST(FECCOMPRA AS DATE))";
													+"        WHEN 6 THEN 'JUN' || ' ' || EXTRACT(YEAR FROM CAST(FECCOMPRA AS DATE))";
													+"        WHEN 7 THEN 'JUL' || ' ' || EXTRACT(YEAR FROM CAST(FECCOMPRA AS DATE))";
													+"        WHEN 8 THEN 'AGO' || ' ' || EXTRACT(YEAR FROM CAST(FECCOMPRA AS DATE))";
													+"        WHEN 9 THEN 'SEP' || ' ' || EXTRACT(YEAR FROM CAST(FECCOMPRA AS DATE))";
													+"        WHEN 10 THEN 'OCT' || ' ' || EXTRACT(YEAR FROM CAST(FECCOMPRA AS DATE))";
													+"        WHEN 11 THEN 'NOV' || ' ' || EXTRACT(YEAR FROM CAST(FECCOMPRA AS DATE))";
													+"        WHEN 12 THEN 'DIC' || ' ' || EXTRACT(YEAR FROM CAST(FECCOMPRA AS DATE))";
													+"    END AS fecha";
													+" FROM cgcomprac  ";
													+" WHERE CAST(FECCOMPRA AS DATE) BETWEEN dateadd(MONTH,-12,CURRENT_DATE) AND dateadd(MONTH,-1,CURRENT_DATE) AND estado <> 'X' AND TIPODOC<>'99' and EXTRACT(YEAR FROM CAST(FECCOMPRA AS DATE))="+ALLTRIM(STR(YEAR(DATE())));
													+" GROUP BY EXTRACT(MONTH FROM CAST(FECCOMPRA AS DATE)), EXTRACT(YEAR FROM CAST(FECCOMPRA AS DATE) ) ";
													+" ORDER BY EXTRACT(YEAR FROM CAST(FECCOMPRA AS DATE)) desc , EXTRACT(MONTH FROM CAST(FECCOMPRA AS DATE))"
												lcresult=mexecute(lccadena)
												GO TOP
												DO WHILE NOT EOF()
													INSERT INTO sales VALUES (sqlresult.mercaderia, sqlresult.servicios, sqlresult.baseimponible, sqlresult.basecero, sqlresult.ivapagado,sqlresult.fecha, .F., 10076365, .F.)
													SELECT sqlresult
													SKIP
												ENDDO
												SELECT sales
												DO c:\sacfin\clase\generagrafica WITH 'COMPRAS',8, nameempresa, 'RESUMEN DE COMPRAS POR MESES AÑO ACTUAL'
												lnidchat= ALLTRIM(STR(lnid)) && Id del destinatario, perteneciente al bot
												lcinforme= "C:\sacfin\"+"COMPRAS.png"       &&Ubicación y nombre del archivo
												cchat= 'curl --fail -F chat_id="'+lnidchat+'" -F document=@"'+lcinforme+'" "https://api.telegram.org/bot1993712096:AAGaD3FCFnpwqc_AKRX4dpEsFwKQ2wrp1Y8/sendDocument" -X POST connect-timeout'
												RUN /n7 &cchat
											ENDIF
										ENDFOR

									CASE LOWER(lcpesan)='/cobros'
										PUBLIC campo1, campo2, campo3, campo4, campo5
										campo1='Total Credito'
										campo2='Total Recaudado'
										campo3=''
										campo4=''
										campo5=''

										lcstring = [&loidbot]
										lcstring = STRTRAN(lcstring, ",", crlf)+crlf
										ALINES(astr, lcstring)
										FOR i= 1 TO ALINES(astr,lcstring)
											IF astr(i)==ALLTRIM(STR(lnid))
												CREATE CURSOR sales( ;
													chart1 N (8,2) NULL , ;
													chart2 N (8,2) NULL , ;
													chart3 N (8,2) NULL , ;
													chart4 N (8,2) NULL , ;
													chart5 N (8,2) NULL , ;
													legend c (30) NULL , ;
													detach l  NULL , ;
													COLOR i  NULL , ;
													hide_slice l  NULL )
												?astr(i)+" id chat autorizado"
												lccadena="SELECT  SUM(COALESCE(B.VLETRA,0)) AS CREDITOMES, ";
													+"CASE EXTRACT(MONTH FROM CAST(B.FECPAGO AS DATE))";
													+"        WHEN 1 THEN 'ENE' || ' ' || EXTRACT(YEAR FROM CAST(B.FECPAGO AS DATE))";
													+"        WHEN 2 THEN 'FEB' || ' ' || EXTRACT(YEAR FROM CAST(B.FECPAGO AS DATE))";
													+"        WHEN 3 THEN 'MAR' || ' ' || EXTRACT(YEAR FROM CAST(B.FECPAGO AS DATE))";
													+"        WHEN 4 THEN 'ABR' || ' ' || EXTRACT(YEAR FROM CAST(B.FECPAGO AS DATE))";
													+"        WHEN 5 THEN 'MAY' || ' ' || EXTRACT(YEAR FROM CAST(B.FECPAGO AS DATE))";
													+"        WHEN 6 THEN 'JUN' || ' ' || EXTRACT(YEAR FROM CAST(B.FECPAGO AS DATE))";
													+"        WHEN 7 THEN 'JUL' || ' ' || EXTRACT(YEAR FROM CAST(B.FECPAGO AS DATE))";
													+"        WHEN 8 THEN 'AGO' || ' ' || EXTRACT(YEAR FROM CAST(B.FECPAGO AS DATE))";
													+"        WHEN 9 THEN 'SEP' || ' ' || EXTRACT(YEAR FROM CAST(B.FECPAGO AS DATE))";
													+"        WHEN 10 THEN 'OCT' || ' ' || EXTRACT(YEAR FROM CAST(B.FECPAGO AS DATE))";
													+"        WHEN 11 THEN 'NOV' || ' ' || EXTRACT(YEAR FROM CAST(B.FECPAGO AS DATE))";
													+"        WHEN 12 THEN 'DIC' || ' ' || EXTRACT(YEAR FROM CAST(B.FECPAGO AS DATE))";
													+"    END AS fecha ";
													+"    FROM CGCXCO2 B ";
													+"WHERE CAST(B.FECPAGO AS DATE) BETWEEN dateadd(MONTH,-12,CURRENT_DATE) AND dateadd(MONTH,1,CURRENT_DATE) AND B.ESTADO <> 'X'";
													+"GROUP BY EXTRACT(MONTH FROM CAST(B.FECPAGO AS DATE)), EXTRACT(YEAR FROM CAST(B.FECPAGO AS DATE) ) ";
													+"ORDER BY EXTRACT(YEAR FROM CAST(B.FECPAGO AS DATE)) desc , EXTRACT(MONTH FROM CAST(B.FECPAGO AS DATE)) "

												lcresult=mexecute(lccadena)

												SELECT sqlresult
												GO TOP
												DO WHILE NOT EOF()
													a1=creditomes
													a2=ALLTRIM(fecha)
													SELECT sales
													APPEND BLANK
													REPLACE chart1 WITH a1  &&&credito generado en el mes
													REPLACE chart2 WITH 0
													REPLACE chart3 WITH 0
													REPLACE chart4 WITH 0
													REPLACE chart5 WITH 0
													REPLACE legend WITH a2
													REPLACE detach WITH .F.
													REPLACE COLOR  WITH 10076365
													REPLACE hide_slice  WITH .F.
													SELECT sqlresult
													SKIP
												ENDDO
												lccadena="SELECT  SUM(COALESCE(B.VALOR,0)) AS COBRADO, ";
													+" CASE EXTRACT(MONTH FROM CAST(B.FECHA AS DATE))";
													+"     WHEN 1 THEN 'ENE' || ' ' || EXTRACT(YEAR FROM CAST(B.FECHA AS DATE))";
													+"     WHEN 2 THEN 'FEB' || ' ' || EXTRACT(YEAR FROM CAST(B.FECHA AS DATE))";
													+"      WHEN 3 THEN 'MAR' || ' ' || EXTRACT(YEAR FROM CAST(B.FECHA AS DATE))";
													+"     WHEN 4 THEN 'ABR' || ' ' || EXTRACT(YEAR FROM CAST(B.FECHA AS DATE))";
													+"    WHEN 5 THEN 'MAY' || ' ' || EXTRACT(YEAR FROM CAST(B.FECHA AS DATE))";
													+"     WHEN 6 THEN 'JUN' || ' ' || EXTRACT(YEAR FROM CAST(B.FECHA AS DATE))";
													+"     WHEN 7 THEN 'JUL' || ' ' || EXTRACT(YEAR FROM CAST(B.FECHA AS DATE))";
													+"     WHEN 8 THEN 'AGO' || ' ' || EXTRACT(YEAR FROM CAST(B.FECHA AS DATE))";
													+"     WHEN 9 THEN 'SEP' || ' ' || EXTRACT(YEAR FROM CAST(B.FECHA AS DATE))";
													+"     WHEN 10 THEN 'OCT' || ' ' || EXTRACT(YEAR FROM CAST(B.FECHA AS DATE))";
													+"     WHEN 11 THEN 'NOV' || ' ' || EXTRACT(YEAR FROM CAST(B.FECHA AS DATE))";
													+"     WHEN 12 THEN 'DIC' || ' ' || EXTRACT(YEAR FROM CAST(B.FECHA AS DATE))";
													+" END AS fecha ";
													+" FROM PCXCO B ";
													+" WHERE CAST(B.FECHA AS DATE) BETWEEN dateadd(MONTH,-12,CURRENT_DATE) AND dateadd(MONTH,1,CURRENT_DATE) AND B.ESTADO <> 'X' ";
													+" GROUP BY EXTRACT(MONTH FROM CAST(B.FECHA AS DATE)), EXTRACT(YEAR FROM CAST(B.FECHA AS DATE) ) ";
													+" ORDER BY EXTRACT(YEAR FROM CAST(B.FECHA AS DATE)) desc , EXTRACT(MONTH FROM CAST(B.FECHA AS DATE))"

												lcresult=mexecute(lccadena)
												SELECT sqlresult
												GO TOP
												DO WHILE NOT EOF()
													a1=cobrado
													a2=ALLTRIM(fecha)
													SELECT sales
													LOCATE FOR ALLTRIM(legend)==a2
													IF FOUND()
														REPLACE chart2 WITH a1
													ELSE
														APPEND BLANK
														REPLACE chart1 WITH 0  &&&credito generado en el mes
														REPLACE chart2 WITH a1
														REPLACE chart3 WITH 0
														REPLACE chart4 WITH 0
														REPLACE chart5 WITH 0
														REPLACE legend WITH a2
														REPLACE detach WITH .F.
														REPLACE COLOR  WITH 10076365
														REPLACE hide_slice  WITH .F.
													ENDIF
													SELECT sqlresult
													SKIP
												ENDDO
												SELECT sales
												?'------------------------'
												?"Registros: "+STR(RECCOUNT('sales'))
												?'----------------------'
												**generar grafico y enviar
												DO c:\sacfin\clase\generagrafica WITH 'COBROS',8, nameempresa, 'RESUMEN DE COBROS POR MESES AÑO ACTUAL'
												lnidchat= ALLTRIM(STR(lnid)) && Id del destinatario, perteneciente al bot
												lcinforme= "C:\sacfin\"+"cobros.png"       &&Ubicación y nombre del archivo
												cchat= 'curl --fail -F chat_id="'+lnidchat+'" -F document=@"'+lcinforme+'" "https://api.telegram.org/bot1993712096:AAGaD3FCFnpwqc_AKRX4dpEsFwKQ2wrp1Y8/sendDocument" -X POST connect-timeout'
												RUN /n7 &cchat

											ENDIF
										ENDFOR
									CASE LOWER(lcpesan)='/id'
										TEXT TO lcparam NOSHOW TEXTMERGE PRETEXT 7
								chat_id=<<ALLTRIM(STR(lnid))>>&text=Hola tu Chat Id es: <<ALLTRIM(STR(lnid))>>
										ENDTEXT
										?ALLTRIM(STR(lnid))+" peticion"+lcpesan
										?lcparam +' Yo Respuesta'
										lcurl='https://api.telegram.org/bot1993712096:AAGaD3FCFnpwqc_AKRX4dpEsFwKQ2wrp1Y8/sendMessage'
										ohttp = CREATEOBJECT("WinHTTP.WinHTTPRequest.5.1")
										ohttp.OPEN("POST", lcurl, .F.)
										ohttp.setrequestheader('Content-Type', 'application/x-www-form-urlencoded;')
										ohttp.SEND(lcparam)
										ohttp.STATUS
										lcrespons = ohttp.responsetext

									CASE LOWER(lcpesan)='/ventas'
										PUBLIC campo1, campo2, campo3, campo4, campo5
										campo1='Total Ventas'
										campo2='Costo'
										campo3='Margen'
										campo4='Porcentaje'
										campo5=''

										lcstring = [&loidbot]
										lcstring = STRTRAN(lcstring, ",", crlf)+crlf
										ALINES(astr, lcstring)
										? ALINES(astr,lcstring)
										FOR i= 1 TO ALINES(astr,lcstring)
											IF astr(i)==ALLTRIM(STR(lnid))
												?astr(i)+" id chat autorizado"
												lccadena="SELECT SUM(COALESCE(MSINIMP,0)) AS total, SUM(COALESCE(COSTOTOT,0)) AS COSTO,SUM(COALESCE(MSINIMP-COSTOTOT,0)) AS MARGEN,";
													+" SUM(COALESCE(MSINIMP-COSTOTOT,0))*100/SUM(COALESCE(COSTOTOT,0)) AS PORCENTAJE,";
													+"    CASE EXTRACT(MONTH FROM CAST(FECVENTA AS DATE))";
													+"        WHEN 1  THEN 'ENE' || ' ' || EXTRACT(YEAR FROM CAST(FECVENTA AS DATE))";
													+"        WHEN 2  THEN 'FEB' || ' ' || EXTRACT(YEAR FROM CAST(FECVENTA AS DATE))";
													+"        WHEN 3  THEN 'MAR' || ' ' || EXTRACT(YEAR FROM CAST(FECVENTA AS DATE))";
													+"        WHEN 4  THEN 'ABR' || ' ' || EXTRACT(YEAR FROM CAST(FECVENTA AS DATE))";
													+"        WHEN 5  THEN 'MAY' || ' ' || EXTRACT(YEAR FROM CAST(FECVENTA AS DATE))";
													+"        WHEN 6  THEN 'JUN' || ' ' || EXTRACT(YEAR FROM CAST(FECVENTA AS DATE))";
													+"        WHEN 7  THEN 'JUL' || ' ' || EXTRACT(YEAR FROM CAST(FECVENTA AS DATE))";
													+"        WHEN 8  THEN 'AGO' || ' ' || EXTRACT(YEAR FROM CAST(FECVENTA AS DATE))";
													+"        WHEN 9  THEN 'SEP' || ' ' || EXTRACT(YEAR FROM CAST(FECVENTA AS DATE))";
													+"        WHEN 10 THEN 'OCT' || ' ' || EXTRACT(YEAR FROM CAST(FECVENTA AS DATE))";
													+"        WHEN 11 THEN 'NOV' || ' ' || EXTRACT(YEAR FROM CAST(FECVENTA AS DATE))";
													+"        WHEN 12 THEN 'DIC' || ' ' || EXTRACT(YEAR FROM CAST(FECVENTA AS DATE))";
													+"    END AS fecha";
													+" FROM cgventac  ";
													+" WHERE CAST(FECVENTA AS DATE) BETWEEN dateadd(MONTH,-12,CURRENT_DATE) AND dateadd(MONTH,-1,CURRENT_DATE) AND estado <> 'X' AND TIPODOC<>'99' and EXTRACT(YEAR FROM CAST(FECVENTA AS DATE))="+ALLTRIM(STR(YEAR(DATE())));
													+" GROUP BY EXTRACT(MONTH FROM CAST(FECVENTA AS DATE)), EXTRACT(YEAR FROM CAST(FECVENTA AS DATE) ) ";
													+" ORDER BY EXTRACT(YEAR FROM CAST(FECVENTA AS DATE)) desc , EXTRACT(MONTH FROM CAST(FECVENTA AS DATE))"
												lcresult=mexecute(lccadena)

												CREATE CURSOR sales( ;
													chart1 N (8,2) NULL , ;
													chart2 N (8,2) NULL , ;
													chart3 N (8,2) NULL , ;
													chart4 N (8,2) NULL , ;
													chart5 N (8,2) NULL , ;
													legend c (30) NULL , ;
													detach l  NULL , ;
													COLOR i  NULL , ;
													hide_slice l  NULL )
												SELECT sqlresult
												GO TOP
												DO WHILE NOT EOF()
													INSERT INTO sales VALUES (sqlresult.TOTAL, sqlresult.costo, sqlresult.margen, sqlresult.porcentaje, 0 ,sqlresult.fecha, .F., 10076365, .F.)
													SELECT sqlresult
													SKIP
												ENDDO
												SELECT sales
												GO TOP
												DO c:\sacfin\clase\generagrafica WITH 'VENTAS',8, nameempresa, 'RESUMEN DE VENTAS POR MESES AÑO ACTUAL'
												lnidchat= ALLTRIM(STR(lnid)) && Id del destinatario, perteneciente al bot
												lcinforme= "C:\sacfin\"+"ventas.png"       &&Ubicación y nombre del archivo
												cchat= 'curl --fail -F chat_id="'+lnidchat+'" -F document=@"'+lcinforme+'" "https://api.telegram.org/bot1993712096:AAGaD3FCFnpwqc_AKRX4dpEsFwKQ2wrp1Y8/sendDocument" -X POST connect-timeout'
												RUN /n7 &cchat
											ENDIF
										ENDFOR

									CASE LOWER(lcpesan)='/star'
										TEXT TO lcparam NOSHOW TEXTMERGE PRETEXT 7
									chat_id=<<ALLTRIM(STR(lnid))>>&text=Hola. Sacfinpro te da la bienvenida espero poder responder todas tus inquietudes
										ENDTEXT
										?ALLTRIM(STR(lnid))+" peticion"+lcpesan
										?lcparam +' Yo Respuesta'
										lcurl='https://api.telegram.org/bot1993712096:AAGaD3FCFnpwqc_AKRX4dpEsFwKQ2wrp1Y8/sendMessage'
										ohttp = CREATEOBJECT("WinHTTP.WinHTTPRequest.5.1")
										ohttp.OPEN("POST", lcurl, .F.)
										ohttp.setrequestheader('Content-Type', 'application/x-www-form-urlencoded;')
										ohttp.SEND(lcparam)
										ohttp.STATUS
										lcrespons = ohttp.responsetext

									CASE LOWER(lcpesan)='/diario'
										**resumen de ventas dia
										lccadena="select case fpago";
											+" when '01' then 'EFECTIVO'";
											+" WHEN '02' THEN 'CREDITO'";
											+" else 'OTRAS FORMAS DE PAGO'";
											+" END AS FPAGO, sum(gtotal) ";
											+" from cgventac WHERE CAST(FECVENTA AS DATE)='"+cambiaformatofecha(DATE())+"' group by fpago"
										*resumen de cobros
										lccadena="SELECT SUM(B.VALOR) AS VALOR ";
											+" FROM CGCXCO2 A ";
											+" INNER JOIN PCXCO B ON A.CODIGO=B.CODIGO WHERE B.FECHA='"+cambiaformatofecha(DATE())+"1' AND B.ESTADO='C' GROUP BY A.FECHA	"

										*resumen de PAGOS
										lccadena="SELECT SUM(B.VALOR) AS VALOR ";
											+" FROM CGCXPA2 A ";
											+" INNER JOIN PCXPA B ON A.CODIGO=B.CODIGO WHERE B.FECHA='"+cambiaformatofecha(DATE())+"1' AND B.ESTADO='C' GROUP BY A.FECHA	"





								ENDCASE

							ENDIF
						ENDIF
					ENDFOR
					lcparamx =''
				ELSE
				ENDIF
				loruc=''
			ENDFOR
		ELSE
			*  ?'Sin datos....'
		ENDIF
		potimer7.INTERVAL=1500
		potimer7.ENABLED=.T.
	CATCH
		*--- Aquí hay que poner el manejo de errores
		*oApp.mensajebox("error","0+16",tastrade_loc)
		?'Sin conexión...'
	ENDTRY

ENDPROC

PROCEDURE backups
	*procedimiento pára hacer un backup


ENDPROC



