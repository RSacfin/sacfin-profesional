
*--- Muestra un menú en la barra de tareas del Windows y un balloon-tip. El balloon-tip es mostrado múltiples veces. El icono del menú está siempre visible.
Clear
Close All
Clear All
Set Default To c:\sacfin
Public conexint, ctacobros, ctacobrost, tcversion, responseserver, responseapp,;
   lohora,lorespalda, loidbot, namebot, nameempresa, lologoempresa, lodireccion,;
   losucursal, lorucmatriz, lotoken,lodatabase, loprinter1, loprinter2, lotermina
lotermina=.F.
nameempresa=''
namebot='1993712096:AAGaD3FCFnpwqc_AKRX4dpEsFwKQ2wrp1Y8'
lorespalda=0
lotoken=''
lodatabase=''

Agetfileversion(afiles,"C:\SACFIN\SACFIN.EXE")
tcversion =Alltrim(afiles(4))
tcversion=Val(Strtran(tcversion, '.', '' ))
#include "CLASE\CLASE.H"
Set Procedure To c:\sacfin\clase\base64helper Additive
Do (Locfile("System.app"))
_Screen.Caption='Sacfin Gourmet'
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

Private pctextoballoon, posystray,  handle_conexion_x,  potimer2,  potimer4,  potimer6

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
   *	#Define crlf Chr(13)+Chr(10)
   *posystray.showballoontip("Cargando Servicio de Sacfin pro", "Sacfin Pro", icono_info, 0)
   *posystray.showballoontip(_screen.caption, "Sacfin Pro", icono_info, 0)
   potimer2   = Createobject("SACFIN_TIMER_INTERNET")
   If conexint=1
      Do conectar_base_datos
      potimer4   = Createobject("VENTASAPP")
      potimer6   = Createobject("SACFIN_SALIR")
   Else
      posystray.showballoontip("Sin Servicio de internet", "Sacfin Pro", icono_info, 0)
   Endif
   Read Events                         && Procesa los eventos, o sea que le permite al usuario elegir opciones del menú
Endif

posystray  = .Null.
potimer2   = .Null.
potimer4   = .Null.
potimer6   = .Null.

Release posystray,  handle_conexion_x,  potimer2, potimer4, potimer6

Return

*


*

Procedure conectar_base_datos
   Public handle_conexion_x, handle_identificador, loempresa, lodireccion, lologoempresa
   Local lcentry, lcbuffer, lcolderror, lccommapos, lcval, llerror, lcvalue
   Local lofile As "base64Helper", xdoc As msxml2.domdocument, lchtml, loshell
   lofile = Createobject("base64Helper")
   lcentry = 'Folder'
   lcbuffer = Space(300)
   lcolderror = On('ERROR')
   If getprivstr("Data", lcentry, "", ;
         @lcbuffer, Len(lcbuffer), ;
         CURDIR() + inifile) > 0
      On Error llerror = .T.
      lncommapos = At("=", lcbuffer)
      lnval = Strconv(Alltrim(Substr(lcbuffer, lncommapos+1)),14)
      On Error &lcolderror
      If !llerror
         lofolder=Strtran(Left(Alltrim(lnval),Len(Alltrim(lnval))),'@','')
      Else
         ?"Hubo un error"
      Endif
   Endif


   lcentry = 'datosAct'
   lcbuffer = Space(300)
   lcolderror = On('ERROR')
   If getprivstr("Config", lcentry, "", ;
         @lcbuffer, Len(lcbuffer), ;
         CURDIR() + inifile) > 0
      On Error llerror = .T.
      lncommapos = At("=", lcbuffer)
      lnval =Alltrim(Substr(lcbuffer, lncommapos+1))
      On Error &lcolderror
      If !llerror
         lodata=Val(lnval)
      Else
         ?"Hubo un error"
      Endif
   Endif
   lcentry = 'rucTransfer'
   lcbuffer = Space(300)
   * + CHR(0)
   lcolderror = On('ERROR')
   *-- Read the window position from the INI file
   If getprivstr("Config", lcentry, "", ;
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
         lorucmatriz =Alltrim(lnval)
      Else
         lorucmatriz = handle_identificador
      Endif
   Endif

   ***
   *	lofolder='D:\BDSACFIN\SACFIN.FDB'
   lofolder=Alltrim(lofolder)


   ?lofolder
   ?lorucmatriz
   If !File[lofolder]
      ?"no existe base de datos"
   Endif

   If lodata=2
      lccadenaconexion = "DRIVER={Firebird/Interbase(r) driver};" ;
         + "USER=     " + "SYSDBA" + ";" ;
         + "PASSWORD= " + "ismael1712302510" + ";" ;
         + "DATABASE= " +lofolder+";" ;
         + "OPTIONS= 131329;"
   Else
      lccadenaconexion = "DRIVER={Firebird/Interbase(r) driver};" ;
         + "USER=     " + "SYSDBA" + ";" ;
         + "PASSWORD= " + "masterkey" + ";" ;
         + "DATABASE= " +lofolder+";" ;
         + "OPTIONS= 131329;"

   Endif
   handle_conexion_x= Sqlstringconnect(lccadenaconexion)
   Local lcentry, lcbuffer, lcolderror, lccommapos, lcval, llerror, lcvalue
   lcentry = 'nameSucursal'
   lcbuffer = Space(300)
   lcolderror = On('ERROR')
   If getprivstr("Config", lcentry, "", ;
         @lcbuffer, Len(lcbuffer), ;
         CURDIR() + inifile) > 0
      On Error llerror = .T.
      lncommapos = At("=", lcbuffer)
      lnval = Alltrim(Substr(lcbuffer, lncommapos + 1))
      On Error &lcolderror
      If !llerror
         x=Len(lnval)
         losucursal=Substr(lnval,1,x-1)
      Endif
   Endif

   If handle_conexion_x<0
      posystray.showballoontip("Servidor no pudo abrir la base de datos", "Sacfin Pro", icono_error, 0)
      handle_identificador=lorucmatriz

      Return
   Else
      lccadena="select a.razon, a.representa, a.ruc, a.cuctacob, a.cuctacobt, a.DIRECCION, b.LOGO from cempresa a ";
         +" inner join factel b on a.IDEMPRESA=b.IDEMPRESA"
      lcresult=  SQLExec (handle_conexion_x, lccadena)
      If lcresult= 1
         SQLExec(handle_conexion_x,'IF @@TranCount > 0 COMMIT')
         Go Top
         handle_identificador=sqlresult.ruc
         ctacobros=sqlresult.cuctacob
         ctacobrost=sqlresult.cuctacobt
         nameempresa=sqlresult.razon
         loempresa=sqlresult.razon
         lodireccion=sqlresult.direccion
         lologoempresa=sqlresult.Logo
         *			responseapp=.T.
         responseapp=leer_app()

         Local lcentry, lcbuffer, lcolderror, lccommapos, lcval, llerror, lcvalue




         If responseapp=.T.
            Do cargar_usuarios
         Else
            *				posystray.showballoontip("No existe una respuesta de la app", "Sacfin Pro", icono_error, 0)

         Endif
      Else
         SQLExec(handle_conexion_x,'IF @@TranCount > 0 ROLLBACK')
      Endif

   Endif
Endproc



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

Procedure sets_iniciales

   Set Century On
   Set Date    Dmy
   Set Safety  Off
   Set Talk    Off
   Set  Procedure  To  "C:\SACFIN\clase\foxbarcode" Additive
   Set  Procedure  To  "c:\sacfin\clase\gpimage2" Additive
   Set Procedure To "C:\sacfin\clase\nfJsonRead"  Additive
   _ReportBuilder = "REPORTBUILDER.APP"
   _ReportPreview = "REPORTPREVIEW.APP"
   _ReportOutput = "REPORTOUTPUT.APP"
   Do foxypreviewer.App
   _Screen.ofoxypreviewer.clanguage = "SPANISH"
   Do System.App

   Local lcbuffer, lcolderror, lccommapos, lcval, llerror, lcvalue
   Local lofile As "base64Helper", xdoc As msxml2.domdocument, lchtml, loshell
   lofile = Createobject("base64Helper")
   lcentry='hora'
   lcbuffer = Space(300)
   lcolderror = On('ERROR')
   If getprivstr("Config", lcentry, "", ;
         @lcbuffer, Len(lcbuffer), ;
         CURDIR() + inifile) > 0
      On Error llerror = .T.
      lncommapos = At("=", lcbuffer)
      lnval = Alltrim(Substr(lcbuffer, lncommapos + 1))
      On Error &lcolderror
      If !llerror
         x=Len(lnval)
         lnval=Substr(lnval,1,x-1)
         lohora=Val(lofile.decodestring(lnval))
      Endif
   Endif
   lcentry='Respaldo'
   lcbuffer = Space(300)
   lcolderror = On('ERROR')
   If getprivstr("Config", lcentry, "", ;
         @lcbuffer, Len(lcbuffer), ;
         CURDIR() + inifile) > 0
      On Error llerror = .T.
      lncommapos = At("=", lcbuffer)
      lnval = Alltrim(Substr(lcbuffer, lncommapos + 1))
      On Error &lcolderror
      If !llerror
         x=Len(lnval)
         lnval=Substr(lnval,1,x-1)
         lorespalda=Val(lnval)
      Endif
   Endif
   lcentry = 'COMANDA'
   lcbuffer = Space(300)
   * + CHR(0)
   lcolderror = On('ERROR')
   *-- Read the window position from the INI file
   If getprivstr("Config", lcentry, "", ;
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
         loprinter1=Alltrim(lnval)
      Else
         loprinter1=''
      Endif
   Endif


   lcentry = 'COMANDA2'
   lcbuffer = Space(300)
   * + CHR(0)
   lcolderror = On('ERROR')
   *-- Read the window position from the INI file
   If getprivstr("Config", lcentry, "", ;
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
         loprinter2 =Alltrim(lnval)
      Else
         loprinter2=''
      Endif
   Endif
Endproc




*
Define Class sacfin_systray As systray Of "C:\SACFIN\CLASE\SYSTRAY.VCX"

   iconfile      = "C:\SACFIN\SACFIN.ICO"
   menutext      = "1;Cargar Productos;2;Subir Mesas;3;Salir"
   menutextismpr = .T.
   tiptext       = "Sacfin Gourmet"
   Procedure processmenuevent     && Aquí se debe procesar la opción elegida por el usuario
      Lparameters tnmenuitemid
      Do Case
         Case tnmenuitemid = 0     && Salió sin elegir opcion, nada se debe hacer entonces

         Case tnmenuitemid = 1     && Eligió la primera opción

         Case tnmenuitemid = 2     && Eligió la tercera opción

         Case tnmenuitemid = 3     && Eligió la cuarta opción
            This.removeiconfromsystray()
            Clear Events
      Endcase
   Endproc
Enddefine






**

Define Class ventasapp As Timer
   ***lee las ventas realizadas con la app personalizada Sacfin Delivery
   *objeto poTimer4
   Enabled  = .T.
   Interval = 10000 &&lo ideal es realizar el proceso cada 60000 milisegundos
   Procedure Timer
      potimer4.Enabled=.F.
      ?"activando descarga comandas"
      Do  ventasapp_bucket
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

Define Class sacfin_salir As Timer
   Enabled  = .T.
   Interval = 5000
   Procedure Timer
      Do salir
   Endproc
Enddefine


Function   logfile
   Parameters lcstring
   filename=Curdir()+Substr(Cmonth(Date()),1,3)+Alltrim(Str(Day(Date())))+Alltrim(Str(Year(Date())))+"X.log"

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
         linea=Dtoc(Date())+"---"+Time()+"---Er_/_ "+lcstring
         Fputs(gncomfile1 ,linea)
         Fclose(gncomfile1 )
      Else
         linea=Dtoc(Date())+"---"+Time()+"---Ok_/_ "+lcstring
         Fputs(gncomfile ,linea)
      Endif
   Endif
   Fclose(gncomfile )

Endfunc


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
Endfunc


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
   ?'Cargando Usuarios.....'
   Create Cursor datos_user(idusuario c(50), nombre c(60), email c(70), estado c(1), idcuenta c(20), ncuenta c(80), cajero c(15))
   namebucket=handle_identificador
   *Crear un cursor de datos
   namebucket='/USUARIOS' &&ALLTRIM(sqlresult.bucketmovil)
   loglob = Createobject('Chilkat_9_5_0.Global')
   lnsuccess = loglob.unlockbundle("CYBCMP.CB1042021_mPzNx4AR6npv")
   If (lnsuccess <> 1) Then
      *	posystray.showballoontip("Error al activar el servicio... " +loglob.lasterrortext, tastrade_loc, icono_error, 0)
      *?
      Release loglob
      Cancel
   Endif
   ?'Cargando Usuarios.....  ggg'
   lninicio=0
   lnstatus = loglob.unlockstatus
   *Primero cargue la clave privada JSON de Firebase en una cadena.
   lofac = Createobject('Chilkat_9_5_0.FileAccess')
   lcjsonkey = lofac.readentiretextfile("tokens/"+lotoken+".json","utf-8")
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
   ?'Cargando Usuarios..... qwwwww'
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
         lofac.writeentiretextfile("tokens/"+lotoken+".txt",logauth.accesstoken,"utf-8",0)
         lofac = Createobject('Chilkat_9_5_0.FileAccess')
         lcaccesstoken = lofac.readentiretextfile("tokens/"+lotoken+".txt","utf-8")
         If (lofac.lastmethodsuccess <> 1) Then
            *posystray.showballoontip("Error: Token no válido ", tastrade_loc, icono_error, 0)
            *				Release lofac
            *				Cancel
         Else
            lorest = Createobject('Chilkat_9_5_0.Rest')

            * Realice la conexión inicial (sin enviar una solicitud todavía).
            * Una vez conectado, se puede enviar cualquier cantidad de solicitudes. No es necesario explícitamente
            * llame a Connect antes de cada solicitud.

            lnsuccess = lorest.Connect(lodatabase,443,1,1)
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
                  ?'Usuarios cargados correctamente...'
                  *posystray.showballoontip("Usuarios cargados correctamente....", "Sacfin pro Web Server", icono_info, 0)
               Endif
            Endif
         Endif
      Endif
      *--
   Endif
Endproc






Procedure cargarproductos
   **Aqui proceso para subir mesas y productos

Endproc


Procedure ventasapp_bucket
   Local lofacx
   Local lcjsonkeyx
   Local logauthx
   Local lotlssockx
   Local lnsuccessx
   Local lcaccesstokenx
   Local lorestx
   Local loauthgooglex
   Local lcjsonresponsex
   Local lopiggypathx
   Local loshallowx
   Local lopiggydatax
   Local lncountx
   Local ix
   Local lcpiggyjsonx
   Local lomesx
   Local namebucket
   Local loglob
   *	Clear
   namebucket=handle_identificador
   ?'Verificando ventas app BUCKET....'
   *Crear un cursor de datos
   namebucket='Comandas' &&"ventas/"+loSucursal
   ?namebucket
   ?'token='+loToken
   
   *Alltrim(namebucket)+'/VENTASAPP/'+Alltrim(Str(Year(Date())))+"/"+Alltrim(Str(Month(Date()))) +"/"+Alltrim(Str(Day(Date())))&&NOMBRE DEL BUCKET
   loglobx = Createobject('Chilkat_9_5_0.Global')
   lnsuccessx= loglobx.unlockbundle("CYBCMP.CB1042021_mPzNx4AR6npv")
   If (lnsuccessx <> 1) Then
      *posystray.showballoontip("Error al activar el servicio... " +loglob.lasterrortext, tastrade_loc, icono_error, 0)
   Else
      lninicio=0
      lnstatusx = loglobx.unlockstatus
      *Primero cargue la clave privada JSON de Firebase en una cadena.
      lofacx = Createobject('Chilkat_9_5_0.FileAccess')
      ?'Token:'+lotoken
      lcjsonkeyx = lofacx.readentiretextfile("tokens/"+lotoken+".json","utf-8") &&"ventasapp-e7cc0-firebase-adminsdk-t2bw8-f1f3a5ea9f
      If (lofacx.lastmethodsuccess <> 1) Then
         *posystray.showballoontip("Error alcargar la clave privada... ", tastrade_loc, icono_error, 0)
         *	? lofac.lasterrortext
         *			Release lofac
         *			Cancel
      Else
         logauthx = Createobject('Chilkat_9_5_0.AuthGoogle')
         logauthx.jsonkey = lcjsonkeyx

         logauthx.scope = "https://www.googleapis.com/auth/firebase.database https://www.googleapis.com/auth/userinfo.email"

         * Solicite un token de acceso que sea válido durante estos segundos.

         logauthx.expirenumseconds = 3600

         logauthx.subemailaddress = ""


         lotlssockx = Createobject('Chilkat_9_5_0.Socket')
         lnsuccessx = lotlssockx.Connect("https://oauth2.googleapis.com",443,1,5000)
         If (lnsuccessx <> 1) Then
            *posystray.showballoontip("Error: No existe conexión Web " +lotlssockx.lasterrortext, tastrade_loc, icono_error, 0)
            *oapp.mensajebox("Error: al conectarse al servidor " +lotlssock.lasterrortext,"0+16",tastrade_loc)
            *Release lofac
            *Release logauth
            *Release lotlssock
            *CANCEL
         Else
            * Enviar la solicitud para obtener el token de acceso.
            lnsuccessx = logauthx.obtainaccesstoken(lotlssockx)
            If (lnsuccessx <> 1) Then
               *posystray.showballoontip("Error: Al obtener el token de acceso ", tastrade_loc, icono_error, 0)
               *	Release lofac
               *	Release logauth
               *	Release lotlssock
               *	Cancel
            Else
               lofacx.writeentiretextfile("tokens/"+lotoken+".txt",logauthx.accesstoken,"utf-8",0)
               lofacx = Createobject('Chilkat_9_5_0.FileAccess')
               lcaccesstokenx = lofacx.readentiretextfile("tokens/"+lotoken+".txt","utf-8")
               If (lofacx.lastmethodsuccess <> 1) Then
                  *posystray.showballoontip("Error: Token no válido ", tastrade_loc, icono_error, 0)
                  *				Release lofac
                  *				Cancel
               Else
                  lorestx = Createobject('Chilkat_9_5_0.Rest')

                  * Realice la conexión inicial (sin enviar una solicitud todavía).
                  * Una vez conectado, se puede enviar cualquier cantidad de solicitudes. No es necesario explícitamente
                  * llame a Connect antes de cada solicitud.

                  lnsuccessx = lorestx.Connect(lodatabase,443,1,1) &&"https://ventasapp-e7cc0-default-rtdb.firebaseio.com"
                  If (lnsuccessx <> 1) Then
                     *	? "sssss"+lorest.lasterrortext
                     *posystray.showballoontip("Error: al conectarse al servidor " +lorestx.lasterrortext, tastrade_loc, icono_error, 0)
                     *	Release lofac
                     *	Release lorest
                     *	CANCEL
                  Else

                     * Si se requiere autenticación ...
                     loauthgooglex = Createobject('Chilkat_9_5_0.AuthGoogle')
                     loauthgooglex.accesstoken = lcaccesstokenx
                     lorestx.setauthgoogle(loauthgooglex)

                     *  Chilkat's sample data (pig-rescue data) is publicly readable at: https://sacfin.firebaseio.com/.json

                     *  Let's get the animals with the shallow parameter so we can see how many pigs exist.
                     lopiggypathx = Createobject('Chilkat_9_5_0.StringBuilder')
                     lopiggypathx.Append("/"+namebucket+".json")
                     ?"buket"+namebucket

                     lcjsonresponsex = lorestx.fullrequestnobody("GET",lopiggypathx.getasstring())
                     Strtofile(lcjsonresponsex,'texto1.txt')
                     If (lorestx.lastmethodsuccess <> 1) Then
                     Else
                        lojsonx = Createobject('Chilkat_9_5_0.JsonObject')
                        lojsonx.Load(lcjsonresponsex)
                        *								?lcjsonresponse
                        lncount = lojsonx.Size
                        *								?'Elementos de la raiz ventas app '+Alltrim(Str(lncount))
                        i=0
                        If lcjsonresponsex<>'null'
                           posystray.showballoontip("Existen preventas por despachar", "Sacfin Gourmet", icono_info, 0)
                        Endif

                        Do While i < lncount
                           nameventa=lojsonx.nameat(i)
                           lcjsonresponse = lorestx.fullrequestnobody("DELETE","/Comandas/"+nameventa+".json")
                           If (lorestx.lastmethodsuccess <> 1) Then
                              ? lorestx.lasterrortext
                           Else
                              *  Check the response status code.   A 200 response status indicates success.
                              If (lorestx.responsestatuscode <> 200) Then
                                 lcmesagge=lorestx.responsestatustext+Chr(13)+lcjsonresponse+Chr(13)+"Failed."
                                 ?lcmesagge
                              Else
                                 lojson = Createobject('Chilkat_9_5_0.JsonObject')
                                 lcjsonstr = '{ "items" : '+lojsonx.stringat(i)+'}'
                                 lnsuccess = lojson.Load(lcjsonstr)
                                 If (lnsuccess <> 1) Then
                                    ? lojson.lasterrortext
                                    Release lojson
                                    Cancel
                                 Endif

                                 * Get the value of the "numbers" object, which is an array that contains JSON arrays.
                                 loouterarray = lojson.arrayof("items")
                                 If (lojson.lastmethodsuccess = 0) Then
                                    ? "numbers array not found."
                                    Release lojson
                                    Cancel
                                 Endif

                                 lnnumarrays = loouterarray.Size
                                 For x = 0 To lnnumarrays - 1
                                    loinnerarray = loouterarray.arrayat(x)
                                    * The first item in the innerArray is a string
                                    lnnuminneritems = loinnerarray.Size
                                    Dimension arrayvalue(lnnuminneritems)
                                    For j = 0 To lnnuminneritems - 1
                                       arrayvalue(j+1)=loinnerarray.stringat(j)
                                    Next
                                    loreserva=Iif(Len(arrayvalue(2))=1,'0'+arrayvalue(2),arrayvalue(2))

                                    TEXT TO lcCadena TEXTMERGE NOSHOW PRETEXT 15
			                              INSERT INTO COMANDAS (USERNAME, IDEMPRESA, IDRESERVA, IDPROD, CANT, DESCRIPCION,
											    VALOR, IVA, ORIGEN, FACTURADO, FECHA, IDMESA, NOTA, ESTADO)
											VALUES (
											    '<<arrayValue(9)>>',
											    '01',
											    '<<IIF(LEN(arrayValue(2))=1,'0'+arrayValue(2),arrayValue(2))>>',
											    '<<arrayValue(3)>>',
											    <<arrayValue(6)>>,
											    '<<arrayValue(4)>>',
											    <<arrayValue(5)>>,
											    0,
											    'APK',
											    0,
											    '<<CAMBIAFORMATOFECHA(DATE())>>',
											    <<arrayValue(2)>>,
											    '<<arrayValue(7)>>',
											   0)
                                    ENDTEXT
                                    Do mexecute With lccadena

                                    ***verificar si hay pedidos en la mesa
                                    TEXT TO lcCadena TEXTMERGE NOSHOW PRETEXT 15
			                              SELECT a.IDPEDIDO
											FROM MESASCAB a
											WHERE
											    a.IDMESA = '<<IIF(LEN(arrayValue(2))=1,'0'+arrayValue(2),arrayValue(2))>>' AND
											    a.ESTADO = 'A'
                                    ENDTEXT
                                    Do mexecute With lccadena
                                    Select sqlresult
                                    If Reccount('SQLRESULT')=0
                                       TEXT TO lcCadena TEXTMERGE NOSHOW PRETEXT 15
				                             INSERT INTO MESASCAB (USERNAME, IDEMPRESA, IDMESA, FECHA, ESTADO)
												VALUES (
												    '<<arrayValue(9)>>',
												    '01',
												    '<<IIF(LEN(arrayValue(2))=1,'0'+arrayValue(2),arrayValue(2))>>',
												    '<<CAMBIAFORMATOFECHA(DATE())>>',
												    'A')
                                       ENDTEXT
                                       Do mexecute With lccadena
                                       TEXT TO lcCadena TEXTMERGE NOSHOW PRETEXT 15
			                             SELECT a.IDPEDIDO
											FROM MESASCAB a
											WHERE
											    a.IDMESA = '<<IIF(LEN(arrayValue(2))=1,'0'+arrayValue(2),arrayValue(2))>>' AND
											    a.ESTADO = 'A'
                                       ENDTEXT
                                       Do mexecute With lccadena
                                       Select sqlresult
                                       Go Top
                                       lopedido=sqlresult.idpedido
                                    Else
                                       Go Top
                                       lopedido=sqlresult.idpedido
                                    Endif
                                    ****INGRESAR EL PEDIDO
                                    loname='MESA Nº '+arrayvalue(2)
                                    locaja=arrayvalue(9)

                                    TEXT TO lcCadena TEXTMERGE NOSHOW PRETEXT 15
			                             INSERT INTO MESAPEDIDOS (USERNAME, IDEMPRESA, IDMESA, NCLIENTE, IDPROD,
											    DESCRIPCION, CANT, COSTO, ESTADO, FECHA, IDPEDIDO, NOTA)
											VALUES (
											    '<<arrayValue(9)>>',
											    '01',
											    '<<IIF(LEN(arrayValue(2))=1,'0'+arrayValue(2),arrayValue(2))>>',
											    '<<loName>>',
											    '<<arrayValue(3)>>',
											    '<<arrayValue(4)>>',
											    <<arrayValue(6)>>,
											    <<arrayValue(5)>>,
											    0,
											    '<<CAMBIAFORMATOFECHA(DATE())>>',
											    <<loPedido>>,
											    '<<arrayValue(7)>>')
                                    ENDTEXT
                                    Do mexecute With lccadena
                                    Release loinnerarray
                                 Next

                                 *//*****************IMPRIMIR COMANDAS
                                 loobserv='Pedido de:'+locaja
                                 TEXT TO lcCadena TEXTMERGE NOSHOW PRETEXT 15
										SELECT A.PISO, 'PISO-'||TRIM(A.PISO)||'-'||TRIM(a.DESCRIPCION) AS NCLIENTE, r.IDCOMANDA,r.IDRESERVA,
										    r.IDPROD, r.CANT, r.DESCRIPCION, TRIM(r.NOTA) AS NOTA,
										    CASE
										    WHEN C.DESCRIPCION<>'BEBIDAS' THEN ''
										    WHEN C.DESCRIPCION='BEBIDAS' THEN 'BEBIDAS'
										    END  AS GRUPO
											FROM COMANDAS r
											INNER JOIN MESAS a
											ON r.IDRESERVA=a.IDMESA
											INNER JOIN CGPROD b
											ON r.idprod=b.IDPROD
											INNER JOIN CGGROUP c
											ON B.IDGRUPO=C.IDGRUPO
											WHERE r.estado=0
											and R.IDRESERVA='<<ALLTRIM(loReserva)>>'
											ORDER BY B.IDGRUPO
                                 ENDTEXT
                                 Do mexecute With lccadena
                                 If Reccount('sqlresult')>0
                                    Select grupo, idprod, descripcion, Nota, Sum(cant) As cant From ;
                                       sqlresult Group By grupo, idprod, descripcion, Nota Into Cursor comandas
                                    Select comandas
                                    Go Top
                                    Try
                                       Set Printer To Name Alltrim(loprinter1)
                                       Report Form ..\reportes\comanda.frx To Printer &&PREVIEW
                                    Catch
                                       Do logfile With 'No se pudo imprimir'
                                    Endtry

                                    Try
                                       Set Printer To Name Alltrim(loprinter2)
                                       Report Form ..\reportes\comanda.frx To Printer &&PREVIEW
                                    Catch
                                       Do logfile With 'No se pudo imprimir'
                                    Endtry
                                    Select sqlresult
                                    Go Top
                                    Do While Not Eof()
                                       lopedido=idcomanda
                                       TEXT TO lcCadena TEXTMERGE NOSHOW PRETEXT 15
																	UPDATE COMANDAS SET estado=1
																	WHERE IDCOMANDA=<<loPedido>>
                                       ENDTEXT
                                       Do mexecute With lccadena
                                       Select sqlresult
                                       Skip
                                    Enddo
                                    Set Printer To
                                 Endif
                                 Release logetcomanda, loobserv
                                 *//****************************



                                 Release loouterarray
                                 Release lojson
                              Endif
                           Endif


                           i = i + 1
                        Enddo

                        potimer4.Enabled=.T.
                     Endif
                  Endif
               Endif
            Endif
            *--
         Endif
      Endif


   Endif
Endproc


Procedure salir
   Local lcmyapplicationname,lnhandle
   lcmyapplicationname = "Sacfin Pro "+Alltrim(Str(Year(Date())))
   Declare Integer FindWindow ;
      IN WIN32API String cNull, String cWinName
   Declare Integer SetForegroundWindow ;
      IN WIN32API Integer hWinHandle
   Declare Integer ShowWindow ;
      IN WIN32API Integer, Integer
   lnhandle = findwindow(0,lcmyapplicationname)
   If lnhandle =0
      posystray = .Null.
      potimer2   = .Null.
      potimer4   = .Null.
      potimer6   = .Null.
      Release posystray,  handle_conexion_x,  potimer2, potimer4, potimer6
      Cancel
   Endif
Endproc

Procedure showerror
   Lparameters toexcep , tlnotshow , tccaption

   tccaption=Evl(tccaption,"Mensaje del Sistema")
   Local lcmens
   lcmens="Fecha "+Transform(Datetime());
      +Chr(13)+"Mensaje: "+toexcep.Message;
      +Chr(13)+"ErrorNo: "+Transform(toexcep.ErrorNo);
      +Chr(13)+"Llamada: "+toexcep.UserValue
   If _vfp.StartMode=0
      lcmens=lcmens+Chr(13)+"linea "+Transform(toexcep.Lineno)
   Endif
   Do logfile With lcmens
   Strtofile(lcmens+Chr(13)+Chr(13),"Error_sys.log",1)
   lcmens="Se ha producido un error:"+Chr(13)+lcmens
   If Not tlnotshow
      posystray.showballoontip(lcmens, "Sacfin Pro", icono_info, 0)
   Endif

ENDPROC


Function leer_app
   Local lofile As "base64Helper"
   *   Set Console Off
   lofile = Createobject("base64Helper")
   IF FILE('c:\sacfin\services.mem')
   m.decodificado=Filetostr('c:\sacfin\services.mem')
   lofile.decodefile(m.decodificado,'services.xml')
   Xmltocursor('services.xml','services',512)
   If File('C:\SACFIN\services.xml')
      Delete File 'C:\SACFIN\services.xml'
   Endif
   Select services
   Go Top
   **CREAR LA ETIQUETA DE VENCIMIENTO
   *verificar permisos de apk
   lotoken=services.tk
   lodatabase=services.db
   ?lotoken
   ?lodatabase
   loapk=services.apk
   ELSE
   loapk=.F.
   lotoken=''
   lodatabase=''
   ENDIF 
   
   IF FILE('c:\sacfin\sacfin.mem')
   m.decodificado=Filetostr('c:\sacfin\sacfin.mem')
   lofile.decodefile(m.decodificado,'sacfin.xml')
   Xmltocursor('sacfin.xml','datauser',512)
   If File('C:\SACFIN\sacfin.xml')
      Delete File 'C:\SACFIN\sacfin.xml'
   Endif
   Select datauser
   Go Top
   locontrato=datauser.contrato
   ELSE
   locontrato='D'
   ENDIF 

   If File('c:\sacfin\MSOTES.mem')
      m.decodificado=Filetostr('c:\sacfin\msotes.mem')
      lofile.decodefile(m.decodificado,'msotes.xml')
      Xmltocursor('msotes.xml','msotes',512)
      If File('C:\SACFIN\msotes.xml')
         Delete File 'C:\SACFIN\msotes.xml'
      Endif
      Select msotes
      lofechapago=Ctod(msotes.pagado)
   Else
      lofechapago=Ctod('01/01/2000')
   Endif
   ? lofechapago
   If loapk =.F.	&&aplicacion telefonica
      Return .F.
   Else
      Return .T.
   Endif
Endfunc
