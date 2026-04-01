*--- Muestra un menú en la barra de tareas del Windows y un balloon-tip. El balloon-tip es mostrado múltiples veces. El icono del menú está siempre visible.
Clear
Close All
Clear All
Public conexint, ctacobros, ctacobrost, tcversion, responseserver, responseapp
Agetfileversion(afiles,"C:\SACFIN\SACFIN.EXE")
tcversion =Alltrim(afiles(4))
tcversion=Val(Strtran(tcversion, '.', '' ))
#include "CLASE\CLASE.H"
_Screen.Caption='Sacfin Web Pro'
Set Decimals To 4
Set Date To Mdy
*-----------------
*-- DECLARE DLL statements for reading/writing to private INI files
Declare Integer GetActiveWindow  In user32
Declare Integer GetPrivateProfileString In Win32API  As GetPrivStr ;
	String cSection, String cKey, String cDefault, String @cBuffer, ;
	Integer nBufferSize, String cINIFile

Declare Integer WritePrivateProfileString In Win32API As WritePrivStr ;
	String cSection, String cKey, String cValue, String cINIFile

Private pctextoballoon, posystray, potimer, handle_conexion_x, potimer1, potimer2, potimer3

responseserver=leer_ini()
If isinternetactive()
	conexint=1
Else
	conexint=0
Endif
posystray = Createobject("SACFIN_SYSTRAY")
Do sets_iniciales
Do declarar_funciones_api
TEXT TO pcTextoBalloon NOSHOW
    Sacfin Pro. Conectandose a Firebase
ENDTEXT



If Vartype(posystray) == "O" Then     && Si se pudo crear el objeto
	#Define icono_nada  0
	#Define icono_info  1
	#Define icono_aviso 2
	#Define icono_error 3
	*posystray.showballoontip("Cargando Servicio de Sacfin pro", "Sacfin Pro", icono_info, 0)
	*posystray.showballoontip(_screen.caption, "Sacfin Pro", icono_info, 0)
	potimer2   = Createobject("SACFIN_TIMER_INTERNET")
	If conexint=1
		Do conectar_base_datos
		potimer   = Createobject("SACFIN_TIMER_VENTAS")
		potimer1   = Createobject("SACFIN_TIMER_COBROS")
		potimer3   = Createobject("SACFIN_TIMER_ESTADO")

	Else
		posystray.showballoontip("Sin Servicio de internet", "Sacfin Pro", icono_info, 0)
	Endif
	Read Events                         && Procesa los eventos, o sea que le permite al usuario elegir opciones del menú
Endif

posystray = .Null.
potimer   = .Null.
potimer1   = .Null.
potimer2   = .Null.
potimer3   = .Null.
Release posystray, potimer, handle_conexion_x, potimer1, potimer2, potimer3
Return

*


*

Function leer_ini()
	Local lcentry, lcbuffer, lcolderror, lccommapos, lcval, llerror, lcvalue
	lcentry = 'disBase'
	lcbuffer = Space(300)
	* + CHR(0)
	lcolderror = On('ERROR')
	*-- Read the window position from the INI file
	lnval='no found x'
	If getprivstr("App", lcentry, "", ;
			@lcbuffer, Len(lcbuffer), ;
			CURDIR() + inifile) > 0
		*-- If an error occurs while parsing the string,
		*-- just ignore the string and use the form's
		*-- defaults
		On Error llerror = .T.
		lncommapos = At("=", lcbuffer)
		lnval = Alltrim(Substr(lcbuffer, lncommapos + 1))
		On Error &lcolderror
		If !llerror
			x=Len(lnval)
			lnval=Substr(lnval,1,x-1)
		Else
			lnval='no found'

		Endif
	Endif
	Return lnval
Endfunc

Procedure declarar_funciones_api

	Declare Integer ShellExecute In SHELL32.Dll ;
		INTEGER nWinHandle , ;
		STRING  cOperation , ;
		STRING  cFileName  , ;
		STRING  cParameters, ;
		STRING  cDirectory , ;
		INTEGER nShowWindow
	Declare Integer URLDownloadToFile In urlmon.Dll;
		INTEGER pCaller, String szURL, String szFileName,;
		INTEGER dwReserved, Integer lpfnCB


Endproc
*
*
Procedure conectar_base_datos
	Public handle_conexion_x, handle_identificador
	lccadenaconexion = "DRIVER={Firebird/Interbase(r) driver};" ;
		+ "USER=     " + "SYSDBA" + ";" ;
		+ "PASSWORD= " + "ismael1712302510" + ";" ;
		+ "DATABASE= " + "D:\BDSACFIN\SACFIN.FDB"+";" ;
		+ "OPTIONS= 131329;"
	handle_conexion_x= Sqlstringconnect(lccadenaconexion)
	If handle_conexion_x<0
		posystray.showballoontip("Servidor no pudo abrir la base de datos", "Sacfin Pro", icono_error, 0)
	Else
		lccadena="select razon, representa,ruc, cuctacob, cuctacobt from cempresa"
		lcresult=  SQLExec (handle_conexion_x, lccadena)
		If lcresult= 1
			SQLExec(handle_conexion_x,'IF @@TranCount > 0 COMMIT')
			Go Top
			handle_identificador=sqlresult.ruc
			ctacobros=sqlresult.cuctacob
			ctacobrost=sqlresult.cuctacobt
			responseapp=leer_app()
			If responseapp=.T.
				Do cargar_usuarios
			Else
				posystray.showballoontip("No existe una respuesta de la app", "Sacfin Pro", icono_error, 0)

			Endif
		Else
			SQLExec(handle_conexion_x,'IF @@TranCount > 0 ROLLBACK')
		Endif

	Endif
Endproc

Function leer_app
	Local lofac
	Local lcjsonkey
	Local logauth
	Local lotlssock
	Local lnsuccess
	Local lcaccesstoken
	Local lorest
	Local loauthgoogle
	Local lcjsonresponse
	Local lopiggypath
	Local loshallow
	Local lopiggydata
	Local lncount
	Local i
	Local lcpiggyjson
	Local lomes
	Local namebucket
	namebucket=handle_identificador
	loglob = Createobject('Chilkat_9_5_0.Global')
	lnsuccess = loglob.unlockbundle("CYBCMP.CB1042021_mPzNx4AR6npv")
	If (lnsuccess <> 1) Then
		posystray.showballoontip("Error al activar el servicio... " +lofac.lasterrortext, tastrade_loc, icono_error, 0)
		Release loglob
		Cancel
	Endif
	lninicio=0
	lnstatus = loglob.unlockstatus

	*Primero cargue la clave privada JSON de Firebase en una cadena.
	lofac = Createobject('Chilkat_9_5_0.FileAccess')
	lcjsonkey = lofac.readentiretextfile("sacfin-firebase-adminsdk-xifix-99f5a8ed39.json","utf-8")
	If (lofac.lastmethodsuccess <> 1) Then
		posystray.showballoontip("Error al cargar la clave privada... ", tastrade_loc, icono_error, 0)
		*? lofac.lasterrortext
		Release lofac
		Cancel
	Endif
	logauth = Createobject('Chilkat_9_5_0.AuthGoogle')
	logauth.jsonkey = lcjsonkey

	logauth.scope = "https://www.googleapis.com/auth/firebase.database https://www.googleapis.com/auth/userinfo.email"

	* Solicite un token de acceso que sea válido durante estos segundos.

	logauth.expirenumseconds = 3600

	logauth.subemailaddress = ""


	lotlssock = Createobject('Chilkat_9_5_0.Socket')
	lnsuccess = lotlssock.Connect("https://oauth2.googleapis.com",443,1,5000)
	If (lnsuccess <> 1) Then
		posystray.showballoontip("Error: No existe conexión Web " +lotlssock.lasterrortext, tastrade_loc, icono_error, 0)
		*	Release lofac
		*	Release logauth
		*	Release lotlssock
		*	Cancel
	Else
		* Enviar la solicitud para obtener el token de acceso.
		lnsuccess = logauth.obtainaccesstoken(lotlssock)
		If (lnsuccess <> 1) Then
			oapp.mensajebox("Error: Al obtener el token de acceso "+logauth.lasterrortext,"0+16",tastrade_loc)
			*Release lofac
			*Release logauth
			*Release lotlssock
			*Cancel
		Else
			lofac.writeentiretextfile("firebaseToken.txt",logauth.accesstoken,"utf-8",0)
			lofac = Createobject('Chilkat_9_5_0.FileAccess')
			lcaccesstoken = lofac.readentiretextfile("firebaseToken.txt","utf-8")
			If (lofac.lastmethodsuccess <> 1) Then
				posystray.showballoontip("Error: Al accedere al la BD el token de acceso " +lofac.lasterrortext, tastrade_loc, icono_error, 0)
			Else
				lorest = Createobject('Chilkat_9_5_0.Rest')
				lnsuccess = lorest.Connect("https://sacfin.firebaseio.com",443,1,1)
				If (lnsuccess <> 1) Then
					posystray.showballoontip("Error: al conectarse al servidor " +lorest.lasterrortext, tastrade_loc, icono_error, 0)
				Else
					loauthgoogle = Createobject('Chilkat_9_5_0.AuthGoogle')
					loauthgoogle.accesstoken = lcaccesstoken
					lorest.setauthgoogle(loauthgoogle)
					lopiggypath = Createobject('Chilkat_9_5_0.StringBuilder')
					lopiggypath.Append("/equipos/"+namebucket+".json")
					lcjsonresponse = lorest.fullrequestnobody("GET",lopiggypath.getasstring())
					If (lorest.lastmethodsuccess <> 1) Then
						? "a1 "+lorest.lasterrortext
						Release lofac
						Release lorest
						Release loauthgoogle
						Cancel
					Else
						lojson = Createobject('Chilkat_9_5_0.JsonObject')
						lojson.Load(lcjsonresponse)
						access_app=Strtran(lojson.stringof("appsacfin"), '"', '' )
						If access_app='T'
							Return .T.
						Else
							Return .F.
						Endif
					Endif
				Endif
			Endif
		Endif
	Endif
Endfunc





Procedure sets_iniciales

	Set Century On
	Set Date    Dmy
	Set Safety  Off
	Set Talk    Off

Endproc



Procedure leer_datos
	Local lofac
	Local lcjsonkey
	Local logauth
	Local lotlssock
	Local lnsuccess
	Local lcaccesstoken
	Local lorest
	Local loauthgoogle
	Local lcjsonresponse
	Local lopiggypath
	Local loshallow
	Local lopiggydata
	Local lncount
	Local i
	Local lcpiggyjson
	Local lomes
	Local namebucket
	*	Clear
	namebucket=handle_identificador
	*Crear un cursor de datos
	namebucket=Alltrim(namebucket)+'/VENTAS/'+Alltrim(Str(Year(Date())))+"/"+Alltrim(Str(Month(Date()))) &&ALLTRIM(sqlresult.bucketmovil)
	loglob = Createobject('Chilkat_9_5_0.Global')
	lnsuccess = loglob.unlockbundle("CYBCMP.CB1042021_mPzNx4AR6npv")
	If (lnsuccess <> 1) Then
		posystray.showballoontip("Error al activar el servicio... " +loglob.lasterrortext, tastrade_loc, icono_error, 0)
	Else
		lninicio=0
		lnstatus = loglob.unlockstatus
		*Primero cargue la clave privada JSON de Firebase en una cadena.
		lofac = Createobject('Chilkat_9_5_0.FileAccess')
		lcjsonkey = lofac.readentiretextfile("sacfincomercial-firebase-adminsdk-fxzk8-a46cc1aadb.json","utf-8")
		If (lofac.lastmethodsuccess <> 1) Then
			posystray.showballoontip("Error alcargar la clave privada... ", tastrade_loc, icono_error, 0)
		Else
			logauth = Createobject('Chilkat_9_5_0.AuthGoogle')
			logauth.jsonkey = lcjsonkey

			logauth.scope = "https://www.googleapis.com/auth/firebase.database https://www.googleapis.com/auth/userinfo.email"

			* Solicite un token de acceso que sea válido durante estos segundos.
			logauth.expirenumseconds = 3600
			logauth.subemailaddress = ""
			lotlssock = Createobject('Chilkat_9_5_0.Socket')
			lnsuccess = lotlssock.Connect("https://oauth2.googleapis.com",443,1,5000)
			If (lnsuccess <> 1) Then
				posystray.showballoontip("Error: No existe conexión Web " +lotlssock.lasterrortext, tastrade_loc, icono_error, 0)
			Else
				* Enviar la solicitud para obtener el token de acceso.
				lnsuccess = logauth.obtainaccesstoken(lotlssock)
				If (lnsuccess <> 1) Then
					posystray.showballoontip("Error: Al obtener el token de acceso ", tastrade_loc, icono_error, 0)
				Else
					lofac.writeentiretextfile("firebaseTokenApp.txt",logauth.accesstoken,"utf-8",0)
					lofac = Createobject('Chilkat_9_5_0.FileAccess')
					lcaccesstoken = lofac.readentiretextfile("firebaseTokenApp.txt","utf-8")
					If (lofac.lastmethodsuccess <> 1) Then
						posystray.showballoontip("Error: Token no válido ", tastrade_loc, icono_error, 0)
						*				Release lofac
						*				Cancel
					Else
						lorest = Createobject('Chilkat_9_5_0.Rest')

						* Realice la conexión inicial (sin enviar una solicitud todavía).
						* Una vez conectado, se puede enviar cualquier cantidad de solicitudes. No es necesario explícitamente
						* llame a Connect antes de cada solicitud.

						lnsuccess = lorest.Connect("https://sacfincomercial.firebaseio.com",443,1,1)
						If (lnsuccess <> 1) Then
							*	? "sssss"+lorest.lasterrortext
							posystray.showballoontip("Error: al conectarse al servidor " +lorest.lasterrortext, tastrade_loc, icono_error, 0)
							*	Release lofac
							*	Release lorest
							*	CANCEL
						Else

							* Si se requiere autenticación ...
							loauthgoogle = Createobject('Chilkat_9_5_0.AuthGoogle')
							loauthgoogle.accesstoken = lcaccesstoken
							lorest.setauthgoogle(loauthgoogle)

							*  Chilkat's sample data (pig-rescue data) is publicly readable at: https://sacfin.firebaseio.com/.json

							*  Let's get the animals with the shallow parameter so we can see how many pigs exist.
							lopiggypath = Createobject('Chilkat_9_5_0.StringBuilder')
							lopiggypath.Append("/"+namebucket+".json")
							lcjsonresponse = lorest.fullrequestnobody("GET",lopiggypath.getasstring())
							If (lorest.lastmethodsuccess <> 1) Then
								posystray.showballoontip("Error: Solicitud de bucket sin datos ", tastrade_loc, icono_error, 0)
								*? lorest.lasterrortext
								*Release lofac
								*Release lorest
								*Release loauthgoogle
								*CANCEL
							Else
								lojson = Createobject('Chilkat_9_5_0.JsonObject')
								lojson.Load(lcjsonresponse)
								lncount = lojson.Size
								**?'Elementos de la raiz '+Alltrim(Str(lncount))
								i=0

								Do While i < lncount
									&&loObj.IntOf devuelve un entero
									loobj = lojson.objectat(i)
									lncount1 = loobj.Size
									*?'--- '+Alltrim(Str(lnCount1))
									Y=0
									Do While Y < lncount1
										loobj1=loobj.objectat(Y)
										lncount2= loobj1.Size
										j=0
										Do While j<lncount2
											loobj2=loobj1.objectat(j)
											*	*	lncount3= loobj2.Size

											cci=Strtran(loobj2.stringof("CI"), '"', '' )
											cnombres=Strtran(loobj2.stringof("NOMBRES"), '"', '' )
											ctotal=Val(Strtran(loobj2.stringof("TOTAL"), '"', '' ))
											cpedido=Strtran(loobj2.stringof("PEDIDO"), '"', '' )
											cfpago=Strtran(loobj2.stringof("FPAGO"), '"', '' )
											cfechapedido=Strtran(loobj2.stringof("FECHAPEDIDO"), '"', '' )
											usuario_responsable=Strtran(loobj2.stringof("USUARIO"), '"', '' )
											Select datos_user
											Locate For Alltrim(idusuario)==Alltrim(usuario_responsable)
											If Found()
												cidcuenta=datos_user.idcuenta
												cncuenta=datos_user.ncuenta
												cuser=datos_user.cajero
											Endif
											lccadena="select IDPEDIDO from CAB_PEDIDO  where IDPEDIDO='"+cpedido+"'"
											Do mexecute With lccadena
											Select sqlresult
											Count To mcount
											guardadetalle=.F.
											If mcount=0
												guardadetalle=.T.
												lccadena="INSERT INTO CAB_PEDIDO (IDPEDIDO, CI, NOMBRES, TOTAL, FPAGO, FECHAPEDIDO, ESTADO, CAJERO)";
													+"VALUES ('"+cpedido+"', '"+cci+"', '"+cnombres+"', "+Str(ctotal,10,2)+", '"+cfpago+"', '"+cfechapedido+"', 'A', '"+cuser+"')"
												Do mexecute With lccadena

											Else
												guardadetalle=.F.
											Endif


											lojsonrecord = loobj1.objectat(j)

											*  Examine information for this record
											lnnumproductos = lojsonrecord.sizeofarray("DETALLES")
											*				? "Nº productos: " + Str(lnNumProductos )

											*-----
											jj = 1
											Do While jj < lnnumproductos
												lojsonrecord.j = jj
												cidprod= Strtran(lojsonrecord.stringof("DETALLES[jj].IDPROD"), '"', '' )
												cdescrip= Strtran(lojsonrecord.stringof("DETALLES[jj].DESCRIPCION"), '"', '' )
												ccant=Val(Strtran(lojsonrecord.stringof("DETALLES[jj].CANTIDAD"), '"', '' ))
												cpvp=Val(Strtran(lojsonrecord.stringof("DETALLES[jj].PVP"), '"', '' ))
												csubtotal= Val(Strtran(lojsonrecord.stringof("DETALLES[jj].SUBTOTAL"), '"', '' ))
												cidkey= Val(Strtran(lojsonrecord.stringof("DETALLES[jj].IDKEY"), '"', '' ))
												If guardadetalle=.T.

													lccadena="INSERT INTO CAB_PEDIDO_DETALLE (IDPEDIDO, IDPROD, DESCRIPCION, CANTIDAD, PVP, SUBTOTAL, IDKEY)";
														+" VALUES ('"+cpedido+"','"+cidprod+"', '"+cdescrip+"', "+Str(ccant,10,2)+", "+Str(cpvp,10,5)+", "+Str(csubtotal,10,2)+", "+Str(cidkey)+")"
													Do mexecute With lccadena
													posystray.showballoontip("Existe un pedido por facturar....", tastrade_loc, icono_info, 0)
												Endif
												jj = jj + 1
											Enddo

											j=j+1
											Release loobj2
										Enddo
										Y=Y+1
										Release loobj1
									Enddo
									Release loobj
									i = i + 1
								Enddo
								*	poSysTray.ShowBalloonTip("Proceso realizado correctamente....", "Sacfin pro Web Server", ICONO_INFO, 0)
								potimer.Enabled=.T.
							Endif
						Endif
					Endif
				Endif
				*--
			Endif


		Endif

	Endif
Endproc




*
*
Define Class sacfin_systray As systray Of "C:\SACFIN\CLASE\SYSTRAY.VCX"

	iconfile      = "C:\SACFIN\SACFIN.ICO"
	menutext      = "1;Cargar Productos;2;Cargar Cuentas por cobrar;3;Actualizar Fotos;4;Salir"
	menutextismpr = .T.
	tiptext       = "Sacfin Pro Web"
	Procedure processmenuevent     && Aquí se debe procesar la opción elegida por el usuario
		Lparameters tnmenuitemid

		Do Case
			Case tnmenuitemid = 0     && Salió sin elegir opcion, nada se debe hacer entonces

			Case tnmenuitemid = 1     && Eligió la primera opción
				If responseapp=.T. And responseserver='1'
					Do cargarproductos
				Else
					posystray.showballoontip("Opción no disponible en esta maquina.. ", tastrade_loc, icono_aviso, 0)
				Endif
			Case tnmenuitemid = 2     && Eligió la tercera opción
				If responseapp=.T. And responseserver='1'
					Do cargarcuentas
				Else
					posystray.showballoontip("Opción no disponible en esta maquina.. " , tastrade_loc, icono_aviso, 0)
				Endif

			Case tnmenuitemid = 3     && Eligió la cuarta opción
				If responseapp=.T. And responseserver='1'
					Do actualizafotos
				Else
					posystray.showballoontip("Opción no disponible en esta maquina.. " , tastrade_loc, icono_aviso, 0)
				Endif


			Case tnmenuitemid = 4     && Eligió la quinta opción
				This.removeiconfromsystray()
				Clear Events
		Endcase

	Endproc
Enddefine



Procedure cargarcuentas
	Local lofac
	Local lcaccesstoken
	Local lorest
	Local lnsuccess
	Local loauthgoogle
	Local loprng
	Local lcpushid
	Local lopigrecord
	Local lopath
	Local lcjsonresponse
	Local namebucket

	loglob = Createobject('Chilkat_9_5_0.Global')
	lnsuccess = loglob.unlockbundle("CYBCMP.CB1042021_mPzNx4AR6npv")
	If (lnsuccess <> 1) Then
		posystray.showballoontip("Error al activar el servicio", tastrade_loc, error_info, 0)
	Else
		lnstatus = loglob.unlockstatus
		lofac = Createobject('Chilkat_9_5_0.FileAccess')

		lcjsonkey = lofac.readentiretextfile("sacfincomercial-firebase-adminsdk-fxzk8-a46cc1aadb.json","utf-8")
		If (lofac.lastmethodsuccess <> 1) Then
			posystray.showballoontip("Error al cargar la clave de la API", tastrade_loc, error_info, 0)
			Cancel
		Else
			logauth = Createobject('Chilkat_9_5_0.AuthGoogle')
			logauth.jsonkey = lcjsonkey

			logauth.scope = "https://www.googleapis.com/auth/firebase.database https://www.googleapis.com/auth/userinfo.email"

			logauth.expirenumseconds = 3600

			logauth.subemailaddress = ""
			lotlssock = Createobject('Chilkat_9_5_0.Socket')
			lnsuccess = lotlssock.Connect("www.googleapis.com",443,1,5000)
			If (lnsuccess <> 1) Then
				posystray.showballoontip("Error al crear el socket..,", tastrade_loc, error_info, 0)
			Else

				*  Send the request to obtain the access token.
				lnsuccess = logauth.obtainaccesstoken(lotlssock)
				If (lnsuccess <> 1) Then
					posystray.showballoontip("Error obteniendo el socket..,", tastrade_loc, error_info, 0)
				Else
					lofac.writeentiretextfile("firebaseTokenApp.txt",logauth.accesstoken,"utf-8",0)

					********
					*  Load the previously obtained Firebase access token into a string.

					lofac = Createobject('Chilkat_9_5_0.FileAccess')
					lcaccesstoken = lofac.readentiretextfile("firebaseTokenApp.txt","utf-8")
					If (lofac.lastmethodsuccess <> 1) Then
						posystray.showballoontip("Error Cargando el Token..,", tastrade_loc, error_info, 0)
					Else
						lorest = Createobject('Chilkat_9_5_0.Rest')
						*Realice la conexión inicial (sin enviar una solicitud todavía).
						* Una vez conectado, se puede enviar cualquier cantidad de solicitudes. No es necesario explícitamente
						* llame a Connect antes de cada solicitud.

						lnsuccess = lorest.Connect("sacfincomercial.firebaseio.com",443,1,1)
						If (lnsuccess <> 1) Then
							posystray.showballoontip("Error al crear conexion inicial..,", tastrade_loc, error_info, 0)
						Else
							loauthgoogle = Createobject('Chilkat_9_5_0.AuthGoogle')
							loauthgoogle.accesstoken = lcaccesstoken
							lorest.setauthgoogle(loauthgoogle)

							* Los datos de muestra de Chilkat (datos de rescate de cerdos) se pueden leer públicamente en: https://chilkat.firebaseio.com/.json
							* Estos datos se pueden leer públicamente, pero no se pueden escribir. Necesitarás
							* Ejecutar contra su propia base de datos.
							* Genere una nueva ID de inserción.
							*loPrng = CreateObject('Chilkat_9_5_0.Prng')
							*lccadena="select BUCKETMOVIL from agconf"
							*oapp.mexecute(lccadena)

							namebucket=handle_identificador

							lcjsonresponse = lorest.fullrequestnobody("DELETE","/"+namebucket+"/COBROS/PENDIENTES.json")
							If (lorest.lastmethodsuccess <> 1) Then
								*  Something happened in the communications (either no request was sent, or no response was received.
								*  (The Chilkat REST API also has lower-level methods where an app can send the request in one call,
								*  and then receive the response in another call.)


							Endif

							*  Check the response status code.   A 200 response status indicates success.
							If (lorest.responsestatuscode <> 200) Then
								lcmesagge=lorest.responsestatustext+Chr(13)+lcjsonresponse+Chr(13)+"Failed."

							Endif

							lccadena="SELECT A.NVENTA, A.IDPROVEEDOR, A.NPROVEEDOR, B.CODIGO, A.NFACTURA, A.FECHA, B.FECPAGO, B.VLETRA, B.TOTAL, B.TOTALPAG FROM CGCXCO1 A ";
								+" INNER JOIN CGCXCO2 B ";
								+" ON A.NVENTA=B.NVENTA WHERE B.ESTADO<>'C' ORDER BY CAST(B.FECPAGO AS DATE) DESC"
							lresp=mexecute(lccadena)
							Go Top
							Do While Not Eof()

								lcpushid =Alltrim(Strtran(codigo,"/","-")) && loPrng.FirebasePushId()
								a1=Alltrim(nventa)
								a2=Alltrim(idproveedor)
								a3=Alltrim(nproveedor)
								a4=Alltrim(Strtran(codigo,"/","-"))
								a5=Alltrim(nfactura)
								a6=Alltrim(fecha)
								a7=Alltrim(fecpago)
								a8=Alltrim(Str(vletra,10,2))
								a9=Alltrim(Str(Total,10,2))
								a10=Alltrim(Str(totalpag,10,2))


								lopigrecord = Createobject('Chilkat_9_5_0.JsonObject')
								lopigrecord.appendstring("NVENTA",a1)
								lopigrecord.appendstring("IDPROVEEDOR",a2)
								lopigrecord.appendstring("NPROVEEDOR",a3)
								lopigrecord.appendstring("CODIGO",a4)
								lopigrecord.appendstring("NFACTURA",a5)
								lopigrecord.appendstring("FECHA",a6)
								lopigrecord.appendstring("FECPAGO",a7)
								lopigrecord.appendstring("VLETRA",a8)
								lopigrecord.appendstring("TOTAL",a9)
								lopigrecord.appendstring("TOTALPAG",a10)

								lopath = Createobject('Chilkat_9_5_0.StringBuilder')
								lopath.Append("/"+namebucket+"/COBROS/PENDIENTES/")
								lopath.Append(lcpushid)
								lopath.Append(".json")


								* El contenido de la cadena del último argumento aprobado es {"nombre": "William"}
								lcjsonresponse = lorest.fullrequeststring("PUT",lopath.getasstring(),lopigrecord.emit())
								If (lorest.lastmethodsuccess <> 1) Then
									*			? lorest.lasterrortext
									*			Release lofac
									*			Release lorest
									*			Release loauthgoogle
									*			Release loprng
									*			Release lopigrecord
									*			Release lopath
									*			Cancel
								Else
									If (lorest.responsestatuscode <> 200) Then

										*				? lorest.responsestatustext
										*				? lcjsonresponse
										*				? "Failed."

										*				Release lofac
										*				Release lorest
										*				Release loauthgoogle
										*				Release loprng
										*				Release lopigrecord
										*				Release lopath
										*				Cancel
									Endif
								Endif
								Select sqlresult
								Skip
							Enddo
							Release lofac
							Release lorest
							Release loauthgoogle
							Release loprng
							Release lopigrecord
							Release lopath
							posystray.showballoontip("El proceso de subir las cuentas por cobrar a la nube ha culminado,,", tastrade_loc, icono_info, 0)

						Endif


					Endif

				Endif


			Endif

		Endif

	Endif

Endproc





Procedure leer_cobros
	Local lofac
	Local lcjsonkey
	Local logauth
	Local lotlssock
	Local lnsuccess
	Local lcaccesstoken
	Local lorest
	Local loauthgoogle
	Local lcjsonresponse
	Local lopiggypath
	Local loshallow
	Local lopiggydata
	Local lncount
	Local i
	Local lcpiggyjson
	Local lomes
	Local namebucket
	*Clear
	namebucket=handle_identificador
	*Crear un cursor de datos
	namebucket=Alltrim(namebucket)+'/COBROS/PAGADOS/'+Alltrim(Str(Year(Date())))+"/"+Alltrim(Str(Month(Date()))) &&ALLTRIM(sqlresult.bucketmovil)
	loglob = Createobject('Chilkat_9_5_0.Global')
	lnsuccess = loglob.unlockbundle("CYBCMP.CB1042021_mPzNx4AR6npv")
	If (lnsuccess <> 1) Then
		posystray.showballoontip("Error al activar el servicio... " +loglob.lasterrortext, tastrade_loc, icono_error, 0)
		Release loglob
		Cancel
	Endif
	lninicio=0
	lnstatus = loglob.unlockstatus

	*Primero cargue la clave privada JSON de Firebase en una cadena.
	lofac = Createobject('Chilkat_9_5_0.FileAccess')
	lcjsonkey = lofac.readentiretextfile("sacfincomercial-firebase-adminsdk-fxzk8-a46cc1aadb.json","utf-8")
	If (lofac.lastmethodsuccess <> 1) Then
		? lofac.lasterrortext
		posystray.showballoontip("Error al cargar clave privada... ", tastrade_loc, icono_error, 0)
		Release lofac
		Cancel
	Endif
	logauth = Createobject('Chilkat_9_5_0.AuthGoogle')
	logauth.jsonkey = lcjsonkey

	logauth.scope = "https://www.googleapis.com/auth/firebase.database https://www.googleapis.com/auth/userinfo.email"

	* Solicite un token de acceso que sea válido durante estos segundos.

	logauth.expirenumseconds = 3600

	logauth.subemailaddress = ""


	lotlssock = Createobject('Chilkat_9_5_0.Socket')
	lnsuccess = lotlssock.Connect("https://oauth2.googleapis.com",443,1,5000)
	If (lnsuccess <> 1) Then
		posystray.showballoontip("Error: No existe conexión Web " +lotlssock.lasterrortext, tastrade_loc, icono_error, 0)
		*		Release lofac
		*		Release logauth
		*		Release lotlssock
		*		Cancel

	Else
		* Enviar la solicitud para obtener el token de acceso.

		lnsuccess = logauth.obtainaccesstoken(lotlssock)
		If (lnsuccess <> 1) Then
			posystray.showballoontip("Error: Al obtener el token de acceso " +lotlssock.lasterrortext, tastrade_loc, icono_error, 0)
			**			Release lofac
			*		Release logauth
			*		Release lotlssock
			*		Cancel
		Else
			lofac.writeentiretextfile("firebaseTokenApp.txt",logauth.accesstoken,"utf-8",0)
			lofac = Createobject('Chilkat_9_5_0.FileAccess')
			lcaccesstoken = lofac.readentiretextfile("firebaseTokenApp.txt","utf-8")
			If (lofac.lastmethodsuccess <> 1) Then
				posystray.showballoontip("Error: Token no válido " , tastrade_loc, icono_error, 0)
				*oapp.mensajebox("Error: Al accedere al la BD el token de acceso "+lofac.lasterrortext,"0+16",tastrade_loc)
				*Release lofac
				*Cancel
			Else
				lorest = Createobject('Chilkat_9_5_0.Rest')

				* Realice la conexión inicial (sin enviar una solicitud todavía).
				* Una vez conectado, se puede enviar cualquier cantidad de solicitudes. No es necesario explícitamente
				* llame a Connect antes de cada solicitud.

				lnsuccess = lorest.Connect("https://sacfincomercial.firebaseio.com",443,1,1)
				If (lnsuccess <> 1) Then
					*? "sssss"+lorest.lasterrortext
					posystray.showballoontip("Error: No existe conexión Web ", tastrade_loc, icono_error, 0)
					*R*elease lofac
					*Release lorest
					*CANCEL

				Else
					* Si se requiere autenticación ...
					loauthgoogle = Createobject('Chilkat_9_5_0.AuthGoogle')
					loauthgoogle.accesstoken = lcaccesstoken
					lorest.setauthgoogle(loauthgoogle)

					*  Chilkat's sample data (pig-rescue data) is publicly readable at: https://sacfin.firebaseio.com/.json

					*  Let's get the animals with the shallow parameter so we can see how many pigs exist.
					lopiggypath = Createobject('Chilkat_9_5_0.StringBuilder')
					lopiggypath.Append("/"+namebucket+".json")
					?namebucket
					lcjsonresponse = lorest.fullrequestnobody("GET",lopiggypath.getasstring())
					If (lorest.lastmethodsuccess <> 1) Then
						posystray.showballoontip("Error: Solicitud sin respuesta ", tastrade_loc, icono_error, 0)
						*		? lorest.lasterrortext
						*		Release lofac
						*		Release lorest
						*		Release loauthgoogle
						*		CANCEL
					Else
						lojson = Createobject('Chilkat_9_5_0.JsonObject')
						lojson.Load(lcjsonresponse)
						lncount = lojson.Size
						lojson.emit()
						*?'Elementos de la raiz '+Alltrim(Str(lncount))
						i=0

						Do While i < lncount
							&&loObj.IntOf devuelve un entero
							loobj = lojson.objectat(i)
							lncount1 = loobj.Size
							*?'--- '+Alltrim(Str(lnCount1))
							lcsvalue = lojson.stringat(i)
							lcnamedia = lojson.nameat(i)  &&nombre de la raiz en este caso del dia
							Y=0
							Do While Y < lncount1
								loobj1=loobj.objectat(Y)
								lcnametimestamp = loobj.nameat(Y)  &&nombre de la raiz en este caso del dia
								*?lcnametimestamp
								*?'--------------------- '+Alltrim(Str(lnCount2))
								ccodigo=Strtran(loobj1.stringof("CODIGO"), '"', '' )
								cidprov=Strtran(loobj1.stringof("IDPROVEEDOR"), '"', '' )
								cnproveedor=Strtran(loobj1.stringof("NPROVEEDOR"), '"', '' )
								cnfactura=Strtran(loobj1.stringof("NFACTURA"), '"', '' )
								cnventa=Strtran(loobj1.stringof("NVENTA"), '"', '' )
								cvalor=Val(Strtran(loobj1.stringof("VALOR"), '"', '' ))
								csaldo=Val(Strtran(loobj1.stringof("SALDO"), '"', '' ))
								ccodigo=Strtran(ccodigo, '-', '/', 2, 1)
								cestado=Strtran(loobj1.stringof("ESTADO"), '"', '' )
								usuario_responsable=Strtran(loobj1.stringof("USUARIO"), '"', '' )


								cvalorx=cvalor
								If cestado='F'
									Select datos_user
									Locate For Alltrim(idusuario)==Alltrim(usuario_responsable)
									If Found()
										cidcuenta=datos_user.idcuenta
										cncuenta=datos_user.ncuenta
										cuser=datos_user.cajero
										cnombre=datos_user.nombre
									Endif
									***establecer la caja activa
									lccadena="select codcaja from caja where vendedor='"+cuser+"' and estado='A'"
									lresp=mexecute(lccadena)
									Select sqlresult
									Count To mcount
									If mcount=0  &&no existe la caja hay que crear una


									Else
										Go Top
										ccaja=Alltrim(Str(sqlresult.codcaja))
									Endif


									If csaldo=0
										lccadena="UPDATE CGCXCO2 SET totalpag=totalpag+"+Str(cvalor,10,2)+", pagado=pagado+"+Str(cvalor,10,2);
											+", total=total-"+Str(cvalor,10,2)+", estado='C' where codigo='"+ccodigo+"'"
									Else
										lccadena="UPDATE CGCXCO2 SET totalpag=totalpag+"+Str(cvalor,10,2)+", pagado=pagado+"+Str(cvalor,10,2);
											+", total=total-"+Str(cvalor,10,2)+", estado='A' where codigo='"+ccodigo+"'"
									Endif
									lresp=mexecute(lccadena)
									**************
									If lresp=.T.

										lopignameupdate = Createobject('Chilkat_9_5_0.JsonObject')
										lopignameupdate.appendstring("ESTADO","T")
										lcjsonresponse = lorest.fullrequeststring("PATCH","/"+namebucket+"/"+lcnamedia+"/"+lcnametimestamp+".json",lopignameupdate.emit())
										If (lorest.lastmethodsuccess <> 1) Then
											? "ghggsadhgh"+lorest.lasterrortext
											Release lofac
											Release lorest
											Release loauthgoogle
											Release lopignameupdate
											Cancel
										Else
											If (lorest.responsestatuscode <> 200) Then
												? "qqqqq"+lorest.responsestatustext
												? lcjsonresponse
												? "Failed."
												Release lofac
												Release lorest
												Release loauthgoogle
												Release lopignameupdate
												Cancel
											Endif
										Endif
										***CREA EL ASIENTO CONTABLE
										lccadena="select dunico from cgseries"
										lresp=mexecute(lccadena)
										dutxt='D'+Replicate('0',6-Len(Alltrim(Str(dunico+1))))+Alltrim(Str(dunico+1))
										lccadena="update cgseries set dunico=dunico+1"
										lresp=mexecute(lccadena)
										cncheque=''
										cdetalle="Abono de :"+Upper(Alltrim(cnproveedor))+" x Fact. Nº: "+cnfactura
										chaber='0'
										cadmin='APP'
										cempresa='01'
										lccadena="INSERT INTO CGLIBRO (USERNAME, IDEMPRESA, ANIO, FECHA, DUNICO, DESCRIPCION, VALOR, NDOC, MES, IDPROYECTO, IDPRESUP)";
											+"VALUES ('";
											+cadmin+"', '";
											+cempresa+"', '";
											+Alltrim(Str(Year(Date())))+"', '";
											+cambiaformatofecha(Date())+"', '";
											+dutxt+"', '";
											+cdetalle+"', ";
											+Str(cvalorx,10,2)+", '";
											+cncheque+"', ";
											+Alltrim(Str(Month(Date())))+", '','')"
										lresp=mexecute(lccadena)
										lccadena="INSERT INTO CGLIBDIA (USERNAME, IDEMPRESA, DUNICO, IDCUENTA, DESCRIPCION, DEBE,";
											+" HABER, ACTIVIDAD, TIPO, REF, FILTRO, TPMOV, IDPRESUP, IDPROYECTO, IDPROCESO)";
											+ "VALUES ('";
											+cadmin+"', '";
											+cempresa+"', '";
											+dutxt+"', '";
											+cidcuenta+"', '";
											+cncuenta+"', ";
											+Str(cvalorx,10,2)+", ";
											+chaber+", '";
											+'A001'+"', '";
											+'DI'+"', '";
											+dutxt+"', '";
											+'VE'+"', ";
											+'1'++", '','',0)"

										lresp=mexecute(lccadena)

										lccadena="INSERT INTO CGLIBDIA (USERNAME, IDEMPRESA, DUNICO, IDCUENTA, DESCRIPCION, DEBE,";
											+" HABER, ACTIVIDAD, TIPO, REF, FILTRO, TPMOV, IDPRESUP, IDPROYECTO, IDPROCESO)";
											+ "VALUES ('";
											+cadmin+"', '";
											+cempresa+"', '";
											+dutxt+"', '";
											+ctacobros+"', '";
											+ctacobrost+"', ";
											+chaber+", ";
											+Str(cvalorx,10,2)+", '";
											+'A001'+"', '";
											+'DI'+"', '";
											+dutxt+"', '";
											+'VE'+"', ";
											+'1'++", '','',0)"

										lresp=mexecute(lccadena)






									Endif



									******



									cdiario=''
									cestado='A'
									ctipo='AB'
									cdescu='0'
									cinteres='0'






									ctipo1='DP'
									cconcil='N'
									cdet='Cuentas x Cobrar..'




									lccadena="INSERT INTO PCXCO (IDEMPRESA, USERNAME, CODIGO, VALOR, FECHA, NCHEQUE, ";
										+"NFACTURA, NCOMPRA, IDPROVEEDOR, IDCUENTA, DIARIO, ESTADO, TIPO, DESCU,INTERES)";
										+" VALUES ('";
										+cempresa+"', '";
										+cadmin+"', '";
										+ccodigo+"', ";
										+Str(cvalorx,10,2)+", '";
										+cambiaformatofecha(Date())+"', '";
										+cncheque+"', '";
										+cnfactura+"', '";
										+cnventa+"', '";
										+cidprov+"', '";
										+cidcuenta+"', '";
										+cdiario+"', '";
										+cestado+"', '";
										+ctipo+"', ";
										+cdescu+", ";
										+cinteres+")"


									lresp=mexecute(lccadena)


									lccadena1="INSERT INTO CGDETBA (IDEMPRESA, USERNAME, IDCUENTA, TIPODOC, FECHA, DEBE, HABER,";
										+" DETALLE, IDEXP, NOMBRE, DIARIO, NDOC, NCOMP, FECVEN, CONCIL, FECONCI, ORIGEN)";
										+" VALUES ('";
										+cempresa+"', '";
										+cadmin+"', '";
										+cidcuenta+"','";
										+ctipo1+"','";
										+cambiaformatofecha(Date())+"', ";
										+Str(cvalorx,10,2)+", ";
										+chaber+", '";
										+cdetalle+"', '";
										+cidprov+"', '";
										+cnproveedor+"', '";
										+cdiario+"', '";
										+cncheque+"', '";
										+cncheque+"', '";
										+cambiaformatofecha(Date())+"', '";
										+cconcil+"', '";
										+cambiaformatofecha(Date())+"', '";
										+cdet+"')"


									lresp=mexecute(lccadena1)

									lccadena2="INSERT INTO CGCAJA (IDEMPRESA, USERNAME, NVENTA, NFACTURA, FECHA, TOTAL,";
										+" RETEN, IDPAGO, IDPROVEEDOR, NPROVEEDOR, FECINI, ESTADO, TIPOTR, IDBOD, IDEMP, DIARIO, IDMAQ, SESION, CODCAJA)";
										+" VALUES ('";
										+cempresa+"', '";
										+cadmin+"', '";
										+cnventa+"', '";
										+cnfactura+"', '";
										+cambiaformatofecha(Date())+"', ";
										+Str(cvalorx,10,2)+", ";
										+chaber+", '";
										+cempresa+"', '";
										+cidprov+"', '";
										+cnproveedor+"', '";
										+cambiaformatofecha(Date())+"', 'A', 'C', '', '"+cuser;
										+"', '"+cdiario+"', 'APP', 'APP', "+ccaja+")"
									lresp=mexecute(lccadena2)
									posystray.showballoontip(Upper(cnombre)+"Recaudó la cantidad de:$"+Alltrim(Str(cvalorx,10,2))+" a "+cnproveedor, tastrade_loc, icono_info, 0)


								Endif
								*								Endif
								Y=Y+1
								Release loobj1
							Enddo
							Release loobj
							i = i + 1
						Enddo
						*
						potimer1.Enabled=.T.
					Endif
				Endif
			Endif
		Endif
	Endif
	Release lofacx
	Release logauthx
	Release lotlssockx
Endproc

Define Class sacfin_timer_ventas As Timer
	Enabled  = .T.
	Interval = 5000
	Procedure Timer
		If responseserver='1' And responseapp=.T.
			potimer.Enabled=.F.
			Do  leer_datos
		Endif
	Endproc
Enddefine


Define Class sacfin_timer_cobros As Timer
	Enabled  = .T.
	Interval = 2000
	Procedure Timer
		If responseserver='1' And  responseapp=.T.
			potimer1.Enabled=.F.
			Do  leer_cobros
		Endif
	Endproc
Enddefine

Define Class sacfin_timer_estado As Timer
	Enabled  = .T.
	Interval = 125500
	Procedure Timer
		potimer3.Enabled=.F.
		Do  leer_estado
	Endproc
Enddefine


Define Class sacfin_timer_internet As Timer
	Enabled  = .T.
	Interval = 1000
	Procedure Timer
		If isinternetactive()
			conexint=1
		Else
			conexint=0
		Endif
	Endproc
Enddefine

Function  mexecute
	Parameters lcstring
	filename=Curdir()+Substr(Cmonth(Date()),1,3)+Alltrim(Str(Day(Date())))+Alltrim(Str(Year(Date())))+".log"
	filename1=Curdir()+Substr(Cmonth(Date()),1,3)+Alltrim(Str(Day(Date())))+Alltrim(Str(Year(Date())))+".err"

	lcresult=  SQLExec (handle_conexion_x, lcstring)
	If File(filename)
		gncomfile = Fopen(filename,2)
	Else
		gncomfile = Fcreate(filename)
	Endif
	Fseek(gncomfile,0,2)
	If Lower(Substr(lcstring,1,6))<>'select'
		If lcresult=-1
			If File(filename1)
				gncomfile1 = Fopen(filename1,2)
			Else
				gncomfile1 = Fcreate(filename1)
			Endif
			Fseek(gncomfile1,0,2)
			linea="APP---"+Dtoc(Date())+"---"+Time()+"---Er_/_ "+lcstring
			Fputs(gncomfile1 ,linea)
			Fclose(gncomfile1 )
		Else
			linea="APP---"+Dtoc(Date())+"---"+Time()+"---Ok_/_ "+lcstring
			Fputs(gncomfile ,linea)
		Endif
	Endif
	Fclose(gncomfile )

	If lcresult= 1
		SQLExec(handle_conexion_x,'IF @@TranCount > 0 COMMIT')
		Return .T.
	Else
		SQLExec(handle_conexion_x,'IF @@TranCount > 0 ROLLBACK')
		Return .F.
	Endif



Endproc


***********************************
Function isinternetactive (tcurl)
	***********************************
	* PARAMETERS: URL, no olvidar pasar la URL completa, con http:// al inicio
	* Retorna .T. si hay una conexion a internet activa
	*Tekno
	*Wireless Toyz
	*Ypsilanti, Michigan
	***********************************
	tcurl = Iif(Type("tcURL")="C" And !Empty(tcurl),tcurl,"http://www.google.com")

	Declare Integer InternetCheckConnection In wininet;
		STRING lpszUrl,;
		INTEGER dwFlags,;
		INTEGER dwReserved

	Return ( internetcheckconnection(tcurl, 1, 0) == 1)

Endfunc
***********************************
Function cambiaformatofecha
	Parameters cfecha
	*tomar en cuenta el tipo de base de datos
	If Vartype(cfecha)='C'
		cfecha=Ctod(cfecha)
	Endif
	a=Dtoc(cfecha)
	dd=Left(a,2)
	mm=Substr(a,4,2)
	yy=Right(a,4)
	cvalor=dd+"."+mm+"."+yy
	Return(cvalor)
Endfunc

Procedure cargar_usuarios
	Local lofac
	Local lcjsonkey
	Local logauth
	Local lotlssock
	Local lnsuccess
	Local lcaccesstoken
	Local lorest
	Local loauthgoogle
	Local lcjsonresponse
	Local lopiggypath
	Local loshallow
	Local lopiggydata
	Local lncount
	Local i
	Local lcpiggyjson
	Local lomes
	Local namebucket
	Create Cursor datos_user(idusuario c(50), nombre c(60), email c(70), estado c(1), idcuenta c(20), ncuenta c(80), cajero c(15))
	namebucket=handle_identificador
	*Crear un cursor de datos
	namebucket=Alltrim(namebucket)+'/USUARIOS' &&ALLTRIM(sqlresult.bucketmovil)
	loglob = Createobject('Chilkat_9_5_0.Global')
	lnsuccess = loglob.unlockbundle("CYBCMP.CB1042021_mPzNx4AR6npv")
	If (lnsuccess <> 1) Then
		*	posystray.showballoontip("Error al activar el servicio... " +loglob.lasterrortext, tastrade_loc, icono_error, 0)
		*?
		Release loglob
		Cancel
	Endif
	lninicio=0
	lnstatus = loglob.unlockstatus
	*Primero cargue la clave privada JSON de Firebase en una cadena.
	lofac = Createobject('Chilkat_9_5_0.FileAccess')
	lcjsonkey = lofac.readentiretextfile("sacfincomercial-firebase-adminsdk-fxzk8-a46cc1aadb.json","utf-8")
	If (lofac.lastmethodsuccess <> 1) Then
		*	posystray.showballoontip("Error alcargar la clave privada... ", tastrade_loc, icono_error, 0)
		*	? lofac.lasterrortext
		Release lofac
		Cancel
	Endif
	logauth = Createobject('Chilkat_9_5_0.AuthGoogle')
	logauth.jsonkey = lcjsonkey

	logauth.scope = "https://www.googleapis.com/auth/firebase.database https://www.googleapis.com/auth/userinfo.email"

	* Solicite un token de acceso que sea válido durante estos segundos.

	logauth.expirenumseconds = 3600

	logauth.subemailaddress = ""


	lotlssock = Createobject('Chilkat_9_5_0.Socket')
	lnsuccess = lotlssock.Connect("https://oauth2.googleapis.com",443,1,5000)
	If (lnsuccess <> 1) Then
		*	posystray.showballoontip("Error: No existe conexión Web " +lotlssock.lasterrortext, tastrade_loc, icono_error, 0)
		*oapp.mensajebox("Error: al conectarse al servidor " +lotlssock.lasterrortext,"0+16",tastrade_loc)
		*Release lofac
		*Release logauth
		*Release lotlssock
		*CANCEL
	Else
		* Enviar la solicitud para obtener el token de acceso.
		lnsuccess = logauth.obtainaccesstoken(lotlssock)
		If (lnsuccess <> 1) Then
			*posystray.showballoontip("Error: Al obtener el token de acceso ", tastrade_loc, icono_error, 0)
			*	Release lofac
			*	Release logauth
			*	Release lotlssock
			*	Cancel
		Else
			lofac.writeentiretextfile("firebaseTokenApp.txt",logauth.accesstoken,"utf-8",0)
			lofac = Createobject('Chilkat_9_5_0.FileAccess')
			lcaccesstoken = lofac.readentiretextfile("firebaseTokenApp.txt","utf-8")
			If (lofac.lastmethodsuccess <> 1) Then
				*posystray.showballoontip("Error: Token no válido ", tastrade_loc, icono_error, 0)
				*				Release lofac
				*				Cancel
			Else
				lorest = Createobject('Chilkat_9_5_0.Rest')

				* Realice la conexión inicial (sin enviar una solicitud todavía).
				* Una vez conectado, se puede enviar cualquier cantidad de solicitudes. No es necesario explícitamente
				* llame a Connect antes de cada solicitud.

				lnsuccess = lorest.Connect("https://sacfincomercial.firebaseio.com",443,1,1)
				If (lnsuccess <> 1) Then
					*	? "sssss"+lorest.lasterrortext
					*posystray.showballoontip("Error: al conectarse al servidor " +lorest.lasterrortext, tastrade_loc, icono_error, 0)
					*	Release lofac
					*	Release lorest
					*	CANCEL
				Else

					* Si se requiere autenticación ...
					loauthgoogle = Createobject('Chilkat_9_5_0.AuthGoogle')
					loauthgoogle.accesstoken = lcaccesstoken
					lorest.setauthgoogle(loauthgoogle)

					*  Chilkat's sample data (pig-rescue data) is publicly readable at: https://sacfin.firebaseio.com/.json

					*  Let's get the animals with the shallow parameter so we can see how many pigs exist.
					lopiggypath = Createobject('Chilkat_9_5_0.StringBuilder')
					lopiggypath.Append("/"+namebucket+".json")

					lcjsonresponse = lorest.fullrequestnobody("GET",lopiggypath.getasstring())
					If (lorest.lastmethodsuccess <> 1) Then
						*posystray.showballoontip("Error: Solicitud de bucket sin datos ", tastrade_loc, icono_error, 0)
						*? lorest.lasterrortext
						*Release lofac
						*Release lorest
						*Release loauthgoogle
						*CANCEL
					Else
						lojson = Createobject('Chilkat_9_5_0.JsonObject')
						lojson.Load(lcjsonresponse)
						lncount = lojson.Size


						**?'Elementos de la raiz '+Alltrim(Str(lncount))
						i=0
						Do While i < lncount
							loobj = lojson.objectat(i)
							cnombres=Strtran(loobj.stringof("NOMBRE"), '"', '' )
							cemail=Strtran(loobj.stringof("EMAIL"), '"', '' )
							cestado=Strtran(loobj.stringof("ESTADO"), '"', '' )
							cidusuario=Strtran(loobj.stringof("IDUSUARIO"), '"', '' )
							cuser=Strtran(loobj.stringof("USER"), '"', '' )
							cidcuenta=Strtran(loobj.stringof("IDCUENTA"), '"', '' )
							cncuenta=Strtran(loobj.stringof("NCUENTA"), '"', '' )
							Select datos_user
							Append Blank
							Replace idusuario  With cidusuario
							Replace nombre  With cnombres
							Replace email With cemail
							Replace estado With cestado
							Replace idcuenta With cidcuenta
							Replace ncuenta With cncuenta
							Replace cajero With cuser

							Release loobj
							i = i + 1
						Enddo
						*posystray.showballoontip("Usuarios cargados correctamente....", "Sacfin pro Web Server", icono_info, 0)
					Endif
				Endif
			Endif
		Endif
		*--
	Endif
Endproc



Procedure leer_estado
	Local lofac
	Local lcjsonkey
	Local logauth
	Local lotlssock
	Local lnsuccess
	Local lcaccesstoken
	Local lorest
	Local loauthgoogle
	Local lcjsonresponse
	Local lopiggypath
	Local loshallow
	Local lopiggydata
	Local lncount
	Local i
	Local lcpiggyjson
	Local lomes
	Local namebucket
	namebucket=handle_identificador
	loglob = Createobject('Chilkat_9_5_0.Global')
	lnsuccess = loglob.unlockbundle("CYBCMP.CB1042021_mPzNx4AR6npv")
	If (lnsuccess <> 1) Then
		posystray.showballoontip("Error al activar el servicio... " +lofac.lasterrortext, tastrade_loc, icono_error, 0)
		Release loglob
		Cancel
	Endif
	lninicio=0
	lnstatus = loglob.unlockstatus

	*Primero cargue la clave privada JSON de Firebase en una cadena.
	lofac = Createobject('Chilkat_9_5_0.FileAccess')
	lcjsonkey = lofac.readentiretextfile("sacfin-firebase-adminsdk-xifix-99f5a8ed39.json","utf-8")
	If (lofac.lastmethodsuccess <> 1) Then
		posystray.showballoontip("Error al cargar la clave privada... ", tastrade_loc, icono_error, 0)
		*? lofac.lasterrortext
		Release lofac
		Cancel
	Endif
	logauth = Createobject('Chilkat_9_5_0.AuthGoogle')
	logauth.jsonkey = lcjsonkey

	logauth.scope = "https://www.googleapis.com/auth/firebase.database https://www.googleapis.com/auth/userinfo.email"

	* Solicite un token de acceso que sea válido durante estos segundos.

	logauth.expirenumseconds = 3600

	logauth.subemailaddress = ""


	lotlssock = Createobject('Chilkat_9_5_0.Socket')
	lnsuccess = lotlssock.Connect("https://oauth2.googleapis.com",443,1,5000)
	If (lnsuccess <> 1) Then
		posystray.showballoontip("Error: No existe conexión Web " +lotlssock.lasterrortext, tastrade_loc, icono_error, 0)
		*	Release lofac
		*	Release logauth
		*	Release lotlssock
		*	Cancel
	Else
		* Enviar la solicitud para obtener el token de acceso.
		lnsuccess = logauth.obtainaccesstoken(lotlssock)
		If (lnsuccess <> 1) Then
			oapp.mensajebox("Error: Al obtener el token de acceso "+logauth.lasterrortext,"0+16",tastrade_loc)
			*Release lofac
			*Release logauth
			*Release lotlssock
			*Cancel
		Else
			lofac.writeentiretextfile("firebaseToken.txt",logauth.accesstoken,"utf-8",0)
			lofac = Createobject('Chilkat_9_5_0.FileAccess')
			lcaccesstoken = lofac.readentiretextfile("firebaseToken.txt","utf-8")
			If (lofac.lastmethodsuccess <> 1) Then
				posystray.showballoontip("Error: Al accedere al la BD el token de acceso " +lofac.lasterrortext, tastrade_loc, icono_error, 0)
			Else
				lorest = Createobject('Chilkat_9_5_0.Rest')
				lnsuccess = lorest.Connect("https://sacfin.firebaseio.com",443,1,1)
				If (lnsuccess <> 1) Then
					posystray.showballoontip("Error: al conectarse al servidor " +lorest.lasterrortext, tastrade_loc, icono_error, 0)
				Else
					loauthgoogle = Createobject('Chilkat_9_5_0.AuthGoogle')
					loauthgoogle.accesstoken = lcaccesstoken
					lorest.setauthgoogle(loauthgoogle)
					lopiggypath = Createobject('Chilkat_9_5_0.StringBuilder')
					lopiggypath.Append("/equipos/"+namebucket+".json")
					lcjsonresponse = lorest.fullrequestnobody("GET",lopiggypath.getasstring())
					If (lorest.lastmethodsuccess <> 1) Then
						? "a1 "+lorest.lasterrortext
						Release lofac
						Release lorest
						Release loauthgoogle
						Cancel
					Else
						lojson = Createobject('Chilkat_9_5_0.JsonObject')
						lojson.Load(lcjsonresponse)
						loestado=Strtran(lojson.stringof("estado"), '"', '' )
						If loestado='F'
							posystray.showballoontip("Usted no tiene acceso al sistema  ", tastrade_loc, icono_aviso, 0)
							potimer3.Interval=5000
							Local lcvalue, ;
								lcentry
							lcentry = 'estado'
							lcvalue = '0'
							=writeprivstr("App", lcentry, ;
								lcvalue, Curdir() + inifile)
						Else
							Local lcvalue, ;
								lcentry
							lcentry = 'estado'
							lcvalue = '1'
							=writeprivstr("App", lcentry, ;
								lcvalue, Curdir() + inifile)

							potimer3.Interval=125500
							loauthgoogle = Createobject('Chilkat_9_5_0.AuthGoogle')
							loauthgoogle.accesstoken = lcaccesstoken
							lorest.setauthgoogle(loauthgoogle)
							lopiggypath = Createobject('Chilkat_9_5_0.StringBuilder')
							lopiggypath.Append("/USUARIOS/GENERAL"+".json")
							lcjsonresponse = lorest.fullrequestnobody("GET",lopiggypath.getasstring())
							If (lorest.lastmethodsuccess <> 1) Then
								? "a1 "+lorest.lasterrortext
								Release lofac
								Release lorest
								Release loauthgoogle
								Cancel
							Else
								lojson = Createobject('Chilkat_9_5_0.JsonObject')
								lojson.Load(lcjsonresponse)
								loversion=Strtran(lojson.stringof("VERSION"), '"', '' )
								lomensaje1=Strtran(lojson.stringof("AVISO1"), '"', '' )
								lomensaje2=Strtran(lojson.stringof("AVISO2"), '"', '' )
								loversion=Val(Strtran(loversion, '.', '' ))
								lncommapos = At("-", lomensaje2)
								versionobsoleta=Val(Left(lomensaje2,lncommapos +1))
								mensajeversionobsoleta=Substr(lomensaje2,lncommapos+1,Len(lomensaje2)-lncommapos+1)

								If Left(lomensaje1,2)='1-'
									posystray.showballoontip(Substr(lomensaje1,3,Len(lomensaje1)-2), tastrade_loc, icono_aviso, 0)
								Endif

								If loversion>tcversion
									posystray.showballoontip("Existe una nueva version de Sacfin Pro; Visite el sitio web y Descarguela", tastrade_loc, icono_aviso, 0)
								Endif
								If loversion<versionobsoleta
									posystray.showballoontip(mensajeversionobsoleta, tastrade_loc, icono_aviso, 0)
									Local lcvalue, ;
										lcentry
									lcentry = 'estado'
									lcvalue = '0'
									=writeprivstr("App", lcentry, ;
										lcvalue, Curdir() + inifile)

								Endif



							Endif

						Endif
					Endif





				Endif
			Endif
		Endif
	Endif
	potimer3.Enabled=.T.
Endproc


Procedure cargarproductos
	Local lofac
	Local lcaccesstoken
	Local lorest
	Local lnsuccess
	Local loauthgoogle
	Local loprng
	Local lcpushid
	Local lopigrecord
	Local lopath
	Local lcjsonresponse
	Local namebucket
	Local loprecio1
	Local loprecio2

	lcentry = 'PVP1'
	lcbuffer = Space(300)
	* + CHR(0)
	lcolderror = On('ERROR')
	*-- Read the window position from the INI file
	If getprivstr("App", lcentry, "", ;
			@lcbuffer, Len(lcbuffer), ;
			CURDIR() + inifile) > 0
		*-- If an error occurs while parsing the string,
		*-- just ignore the string and use the form's
		*-- defaults
		On Error llerror = .T.
		lncommapos = At("=", lcbuffer)
		lnval = Alltrim(Substr(lcbuffer, lncommapos + 1))
		On Error &lcolderror
		If !llerror
			x=Len(lnval)
			lnval=Substr(lnval,1,x-1)
			loprecio1 =Alltrim(lnval)
		Else
			loprecio1='PVP1'
		Endif
	Endif

	lcentry = 'PVP2'
	lcbuffer = Space(300)
	* + CHR(0)
	lcolderror = On('ERROR')
	*-- Read the window position from the INI file
	If getprivstr("App", lcentry, "", ;
			@lcbuffer, Len(lcbuffer), ;
			CURDIR() + inifile) > 0
		*-- If an error occurs while parsing the string,
		*-- just ignore the string and use the form's
		*-- defaults
		On Error llerror = .T.
		lncommapos = At("=", lcbuffer)
		lnval = Alltrim(Substr(lcbuffer, lncommapos + 1))
		On Error &lcolderror
		If !llerror
			x=Len(lnval)
			lnval=Substr(lnval,1,x-1)
			loprecio2 =Alltrim(lnval)
		Else
			loprecio2='PVP2'
		Endif
	Endif



	loglob = Createobject('Chilkat_9_5_0.Global')
	lnsuccess = loglob.unlockbundle("CYBCMP.CB1042021_mPzNx4AR6npv")
	If (lnsuccess <> 1) Then
		? loglob.lasterrortext
		Release loglob
		Cancel
	Endif
	lnstatus = loglob.unlockstatus
	lofac = Createobject('Chilkat_9_5_0.FileAccess')

	lcjsonkey = lofac.readentiretextfile("sacfincomercial-firebase-adminsdk-fxzk8-a46cc1aadb.json","utf-8")
	If (lofac.lastmethodsuccess <> 1) Then
		? lofac.lasterrortext
		Release lofac
		Cancel
	Endif
	logauth = Createobject('Chilkat_9_5_0.AuthGoogle')
	logauth.jsonkey = lcjsonkey

	logauth.scope = "https://www.googleapis.com/auth/firebase.database https://www.googleapis.com/auth/userinfo.email"

	logauth.expirenumseconds = 3600

	logauth.subemailaddress = ""
	lotlssock = Createobject('Chilkat_9_5_0.Socket')
	lnsuccess = lotlssock.Connect("www.googleapis.com",443,1,5000)
	If (lnsuccess <> 1) Then
		posystray.showballoontip("Error al conectar a la Web", tastrade_loc, icono_error, 0)
		*	? lotlssock.lasterrortext
		Release lofac
		Release logauth
		Release lotlssock
		Cancel
	Endif

	*  Send the request to obtain the access token.
	lnsuccess = logauth.obtainaccesstoken(lotlssock)
	If (lnsuccess <> 1) Then
		posystray.showballoontip("Error al obtener el Token de acceso", tastrade_loc, icono_error, 0)

		Release lofac
		Release logauth
		Release lotlssock
		Cancel
	Endif

	lofac.writeentiretextfile("firebaseTokenApp.txt",logauth.accesstoken,"utf-8",0)

	********
	*  Load the previously obtained Firebase access token into a string.

	lofac = Createobject('Chilkat_9_5_0.FileAccess')
	lcaccesstoken = lofac.readentiretextfile("firebaseTokenApp.txt","utf-8")
	If (lofac.lastmethodsuccess <> 1) Then
		? lofac.lasterrortext
		Release lofac
		Cancel
	Endif
	lorest = Createobject('Chilkat_9_5_0.Rest')
	*Realice la conexión inicial (sin enviar una solicitud todavía).
	* Una vez conectado, se puede enviar cualquier cantidad de solicitudes. No es necesario explícitamente
	* llame a Connect antes de cada solicitud.

	lnsuccess = lorest.Connect("sacfincomercial.firebaseio.com",443,1,1)
	If (lnsuccess <> 1) Then
		? lorest.lasterrortext
		Release lofac
		Release lorest
		Cancel
	Endif

	loauthgoogle = Createobject('Chilkat_9_5_0.AuthGoogle')
	loauthgoogle.accesstoken = lcaccesstoken
	lorest.setauthgoogle(loauthgoogle)

	* Los datos de muestra de Chilkat (datos de rescate de cerdos) se pueden leer públicamente en: https://chilkat.firebaseio.com/.json
	* Estos datos se pueden leer públicamente, pero no se pueden escribir. Necesitarás
	* Ejecutar contra su propia base de datos.
	* Genere una nueva ID de inserción.
	*loPrng = CreateObject('Chilkat_9_5_0.Prng')
	*lccadena="select BUCKETMOVIL from agconf"
	*oapp.mexecute(lccadena)

	namebucket=handle_identificador

	lcjsonresponse = lorest.fullrequestnobody("DELETE","/"+namebucket+"/PRODUCTOS.json")
	If (lorest.lastmethodsuccess <> 1) Then
		*  Something happened in the communications (either no request was sent, or no response was received.
		*  (The Chilkat REST API also has lower-level methods where an app can send the request in one call,
		*  and then receive the response in another call.)
		* oApp.mensajebox(loRest.LastErrorText,"0+16",tastrade_loc)

	Endif

	*  Check the response status code.   A 200 response status indicates success.
	If (lorest.responsestatuscode <> 200) Then
		*lcMesagge=loRest.ResponseStatusText+CHR(13)+lcJsonResponse+CHR(13)+"Failed."
		*oApp.mensajebox(lcMesagge,"0+16",tastrade_loc)
	Endif


	lccadena="select idprod, descrip, foto, costopro, ivaventa, saldo, esubprod "+loprecio1+", "+loprecio2+" from cgprod where sensor=1 order by descrip"
	lresp=mexecute(lccadena)
	Go Top
	Do While Not Eof()
		lcpushid =Alltrim(idprod) && loPrng.FirebasePushId()
		a1=Alltrim(idprod)
		a2=Alltrim(Descrip)
		a3=Alltrim(Str(costopro,10,4))
		a4=Alltrim(Str(&loprecio1,10,4))
		a4x=Alltrim(Str(&loprecio2,10,4))

		a5=Alltrim(Str(saldo,10,4))
		a6=Alltrim(ivaventa)
		a7=Iif(Empty(Alltrim(foto)),'https://www.pngix.com/pngfile/big/685-6857242_venta-de-productos-y-servicios-hd-png-download.png',Alltrim(foto))
		a8=Alltrim(Str(esubprod))
		lopigrecord = Createobject('Chilkat_9_5_0.JsonObject')
		lopigrecord.appendstring("IDPROD",a1)
		lopigrecord.appendstring("DESCRIP",a2)
		lopigrecord.appendstring("COSTO",a3)
		lopigrecord.appendstring("PVP1",a4)
		lopigrecord.appendstring("PVP2",a4x)
		lopigrecord.appendstring("STOCK",a5)
		lopigrecord.appendstring("IMPUESTO",a6)
		lopigrecord.appendstring("FOTO",a7)
		lopigrecord.appendstring("PROMOCION",a8)

		lopath = Createobject('Chilkat_9_5_0.StringBuilder')
		lopath.Append("/"+namebucket+"/PRODUCTOS/")
		lopath.Append(lcpushid)
		lopath.Append(".json")


		* El contenido de la cadena del último argumento aprobado es {"nombre": "William"}
		lcjsonresponse = lorest.fullrequeststring("PUT",lopath.getasstring(),lopigrecord.emit())
		If (lorest.lastmethodsuccess <> 1) Then
			? lorest.lasterrortext
			Release lofac
			Release lorest
			Release loauthgoogle
			Release loprng
			Release lopigrecord
			Release lopath
			Cancel
		Endif

		* Verifique el código de estado de respuesta. Un estado de respuesta 200 indica éxito.
		If (lorest.responsestatuscode <> 200) Then

			? lorest.responsestatustext
			? lcjsonresponse
			? "Failed."

			Release lofac
			Release lorest
			Release loauthgoogle
			Release loprng
			Release lopigrecord
			Release lopath
			Cancel
		Endif

		Select sqlresult
		Skip

	Enddo
	posystray.showballoontip("El proceso de subir los productos a la nube ha culminado,,", tastrade_loc, icono_info, 0)
	Release lofac
	Release lorest
	Release loauthgoogle
	Release loprng
	Release lopigrecord
	Release lopath

Endproc

Procedure actualizafotos
	Local lofac
	Local lcjsonkey
	Local logauth
	Local lotlssock
	Local lnsuccess
	Local lcaccesstoken
	Local lorest
	Local loauthgoogle
	Local lcjsonresponse
	Local lopiggypath
	Local loshallow
	Local lopiggydata
	Local lncount
	Local i
	Local lcpiggyjson
	Local lomes
	Local namebucket
	potimer.Enabled=.F.
	potimer1.Enabled=.F.
	Local lcremotefile, lclocalfile, lcresult
	namebucket=handle_identificador
	*Crear un cursor de datos
	namebucket=Alltrim(namebucket)+'/PRODUCTOS' &&ALLTRIM(sqlresult.bucketmovil)
	loglob = Createobject('Chilkat_9_5_0.Global')
	lnsuccess = loglob.unlockbundle("CYBCMP.CB1042021_mPzNx4AR6npv")
	If (lnsuccess <> 1) Then
		*	posystray.showballoontip("Error al activar el servicio... " +loglob.lasterrortext, tastrade_loc, icono_error, 0)
		*?
		Release loglob
		Cancel
	Endif
	lninicio=0
	lnstatus = loglob.unlockstatus
	*Primero cargue la clave privada JSON de Firebase en una cadena.
	lofac = Createobject('Chilkat_9_5_0.FileAccess')
	lcjsonkey = lofac.readentiretextfile("sacfincomercial-firebase-adminsdk-fxzk8-a46cc1aadb.json","utf-8")
	If (lofac.lastmethodsuccess <> 1) Then
		*	posystray.showballoontip("Error alcargar la clave privada... ", tastrade_loc, icono_error, 0)
		*	? lofac.lasterrortext
		Release lofac
		Cancel
	Endif
	logauth = Createobject('Chilkat_9_5_0.AuthGoogle')
	logauth.jsonkey = lcjsonkey

	logauth.scope = "https://www.googleapis.com/auth/firebase.database https://www.googleapis.com/auth/userinfo.email"

	* Solicite un token de acceso que sea válido durante estos segundos.

	logauth.expirenumseconds = 3600

	logauth.subemailaddress = ""


	lotlssock = Createobject('Chilkat_9_5_0.Socket')
	lnsuccess = lotlssock.Connect("https://oauth2.googleapis.com",443,1,5000)
	If (lnsuccess <> 1) Then
		*	posystray.showballoontip("Error: No existe conexión Web " +lotlssock.lasterrortext, tastrade_loc, icono_error, 0)
		*oapp.mensajebox("Error: al conectarse al servidor " +lotlssock.lasterrortext,"0+16",tastrade_loc)
		*Release lofac
		*Release logauth
		*Release lotlssock
		*CANCEL
	Else
		* Enviar la solicitud para obtener el token de acceso.
		lnsuccess = logauth.obtainaccesstoken(lotlssock)
		If (lnsuccess <> 1) Then
			*posystray.showballoontip("Error: Al obtener el token de acceso ", tastrade_loc, icono_error, 0)
			*	Release lofac
			*	Release logauth
			*	Release lotlssock
			*	Cancel
		Else
			lofac.writeentiretextfile("firebaseTokenApp.txt",logauth.accesstoken,"utf-8",0)
			lofac = Createobject('Chilkat_9_5_0.FileAccess')
			lcaccesstoken = lofac.readentiretextfile("firebaseTokenApp.txt","utf-8")
			If (lofac.lastmethodsuccess <> 1) Then
				*posystray.showballoontip("Error: Token no válido ", tastrade_loc, icono_error, 0)
				*				Release lofac
				*				Cancel
			Else
				lorest = Createobject('Chilkat_9_5_0.Rest')

				* Realice la conexión inicial (sin enviar una solicitud todavía).
				* Una vez conectado, se puede enviar cualquier cantidad de solicitudes. No es necesario explícitamente
				* llame a Connect antes de cada solicitud.

				lnsuccess = lorest.Connect("https://sacfincomercial.firebaseio.com",443,1,1)
				If (lnsuccess <> 1) Then
					*	? "sssss"+lorest.lasterrortext
					*posystray.showballoontip("Error: al conectarse al servidor " +lorest.lasterrortext, tastrade_loc, icono_error, 0)
					*	Release lofac
					*	Release lorest
					*	CANCEL
				Else

					* Si se requiere autenticación ...
					loauthgoogle = Createobject('Chilkat_9_5_0.AuthGoogle')
					loauthgoogle.accesstoken = lcaccesstoken
					lorest.setauthgoogle(loauthgoogle)

					*  Chilkat's sample data (pig-rescue data) is publicly readable at: https://sacfin.firebaseio.com/.json

					*  Let's get the animals with the shallow parameter so we can see how many pigs exist.
					lopiggypath = Createobject('Chilkat_9_5_0.StringBuilder')
					lopiggypath.Append("/"+namebucket+".json")

					lcjsonresponse = lorest.fullrequestnobody("GET",lopiggypath.getasstring())
					If (lorest.lastmethodsuccess <> 1) Then

					Else
						lojson = Createobject('Chilkat_9_5_0.JsonObject')
						lojson.Load(lcjsonresponse)
						lncount = lojson.Size


						**?'Elementos de la raiz '+Alltrim(Str(lncount))
						i=0
						Do While i < lncount
							loobj = lojson.objectat(i)
							cfoto=Strtran(loobj.stringof("FOTO"), '"', '' )
							cidprod=Strtran(loobj.stringof("IDPROD"), '"', '' )
							lcremotefile = Strtran(cfoto, '\', '' )
							lccomando = "UPDATE CGPROD  SET FOTO ='"+lcremotefile+"'  WHERE IDPROD = '"+cidprod+"'"
							lresp=mexecute(lccomando)
							lcpath=Curdir()
							lclocalfile =lcpath+Alltrim(cidprod)+'.jpg'
							lcresult = urldownloadtofile(0,lcremotefile,lclocalfile,0,0)

							If lcresult = 0 Then

								lcvalue =Alltrim(lclocalfile)
								If !Empty(lcvalue)
									Do guardafoto With cidprod, lcvalue
								Endif
								Delete File lcvalue

							Else
								*	Messagebox("Falló la descarga del archivo, código de error",64,"Descargar arvchivo")
							Endif
							Release loobj
							i = i + 1
						Enddo
						*	poSysTray.ShowBalloonTip("Proceso realizado correctamente....", "Sacfin pro Web Server", ICONO_INFO, 0)
					Endif
				Endif
			Endif
		Endif
		*--
	Endif
	potimer.Enabled=.T.
	potimer1.Enabled=.T.

Endproc

Procedure guardafoto
	Parameters cidprod,lclocalfile
	lnidenti     = cidprod
	lcfotografia = lclocalfile
	lcfotografia =Filetostr(Transform(lcfotografia))  && Fotografía convertida a texto

	lccadena="Select foto from fotos where identidad='"+lnidenti+"'"
	lresp=mexecute(lccadena)
	capp='APP'
	ccia='01'
	If Reccount("sqlresult")>0
		lccomando = "UPDATE FOTOS SET FOTO = ?lcFotografia WHERE IDENTIDAD = ?lnIdenti"
		lresp=mexecute(lccomando)
	Else
		lccomando ="INSERT INTO FOTOS (USERNAME, IDEMPRESA, IDENTIDAD)";
			+" VALUES ('";
			+capp;
			+"', '"+ccia;
			+"', '"+lnidenti+"')"
		lresp=mexecute(lccomando)
		lccomando = "UPDATE FOTOS SET FOTO = ?lcFotografia WHERE IDENTIDAD = ?lnIdenti"
		lresp=mexecute(lccomando)
	Endif
Endproc
