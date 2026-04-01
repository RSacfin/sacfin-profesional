Lparameters lodatabase
*--- Muestra un men˙ en la barra de tareas del Windows y un balloon-tip. El balloon-tip es mostrado m˙ltiples veces. El icono del men˙ est· siempre visible.
Clear
*Close All
*Clear All
*loDatabase='187.61.92.76,8005'
Set Default To c:\sacfin
_Screen.Caption='Sacfin Sign['+Alltrim(lodatabase)+']'
Set Decimals To 4
Set Date To Mdy
*-----------------
*-- DECLARE DLL statements for reading/writing to private INI files
Declare Integer GetActiveWindow  In user32

Declare Integer GetPrivateProfileString In Win32API  As GetPrivStr ;
   String cSection, String cKey, String cDefault, String @cBuffer, ;
   Integer nBufferSize, String cINIFile

Declare Integer WritePrivateProfileString In Win32API As WritePrivStr ;
   String cSection, String cKey, S tring cValue, String cINIFile

Private pctextoballoon, posystray, potimer, lodll
#include "CLASE\CLASE.H"
Set Procedure To c:\sacfin\clase\base64helper Additive

oapp = Createobject("SRI_SYSTRAY",ALLTRIM(lodatabase))
Do sets_iniciales
Do declarar_funciones_api
TEXT TO pcTextoBalloon NOSHOW
    Sacfin Pro. Conectandose a Firebase
ENDTEXT



If Vartype(oapp) == "O" Then     && Si se pudo crear el objeto
   #Define icono_nada  0
   #Define icono_info  1
   #Define icono_aviso 2
   #Define icono_error 3
   potimer1   = Createobject("SACFIN_INI")  &&este timer dispara el potimer
   potimer   = Createobject("SACFIN_SRI")  &&este timer realiza el proceso de firma
   potimer2   = Createobject("SACFIN_SHE")  &&DISPARA LAS ALERTAS DE LA AGENDA
      *oapp.showballoontip(oapp.lodatabase, '', icono_aviso, 0)

   Read Events                         && Procesa los eventos, o sea que le permite al usuario elegir opciones del men˙
Endif

oapp       = .Null.
potimer    = .Null.
potimer1   = .Null.
potimer2   = .Null.
Release oapp, potimer, potimer1, potimer2

Return

Define Class sri_systray As systray Of "C:\SACFIN\CLASE\SYSTRAY.VCX"
   iconfile      = "C:\SACFIN\SACFIN.ICO"
   menutext      = "1;Salir"
   menutextismpr = .T.
   tiptext       = "Sacfin Sign"
   losign        = ''
   ruc           = ''
   razonsocial   = ''
   empresa       = ''
   email         = ''
   siconta       = ''
   codigocontribuyente= ''
   resolucion    = ''
   resolucion2   = ''
   leyenda1      = ''
   direccion     = ''
   fono          = ''
   fono3         = ''
   ambiente      = ''
   web           = ''
   representa    = ''
   logoempresa   = ''
   lodatabase    = ''
   tasaiva2		 = ''
   ubicanota     = 0
   codagenteretension=''


   Procedure Init
      Parameters ldata
      If Type("THIS.IconFile")="C" .And. Len(This.iconfile)>0
         This.addicontoiconlist(This.iconfile)
      Endif
      If This.addicontosystrayatinit
         This.addicontosystray
      Endif
      This.lodatabase=ldata
      this.tiptext='Sacfin Sign'
      If Vartype(ldata)="L"
         This.removeiconfromsystray()
         Clear Events
         Return
      Endif



   Endproc

   Procedure processmenuevent     && AquÌ se debe procesar la opciÛn elegida por el usuario
      Lparameters tnmenuitemid
      If tnmenuitemid = 1     && EligiÛ la quinta opciÛn
         TRY 
         SQLDisconnect(handle_conexion_x)
         CATCH
         ENDTRY 
         
         This.removeiconfromsystray()
         Clear Events
      Endif
   Endproc


Enddefine

Define Class sacfin_ini As Timer
   ***lee las ventas realizadas con la app de cobertura
   Enabled  = .T.
   Interval = 60000
   Procedure Timer
      Local lcentry, lcbuffer, lcolderror, lccommapos, lcval, llerror, lcvalue
      * lcentry = 'DATABASE'
      ** lcbuffer = Space(300)
      * * + CHR(0)
      * lcolderror = On('ERROR')
      * *-- Read the window position from the INI file
      * If getprivstr("SIGNED", lcentry, "", ;
      *       @lcbuffer, Len(lcbuffer), ;
      *       CURDIR() + inifile) > 0
      *    *-- If an error occurs while parsing the string,
      *    *-- just ignore the string and use the form's
      *    *-- defaults
      *    On Error llerror = .T.
      *    lncommapos = At("=", lcbuffer)
      *    lnval = Alltrim(Substr(lcbuffer, lncommapos + 1))
      *    On Error &lcolderror
      *    If !llerror
      *      x=Len(lnval)
      *       lnval=Substr(lnval,1,x-1)
      *       lofolder =Alltrim(lnval)
      *    Else
      *       lofolder =''
      *    Endif
      * ENDIF
      *?'---------SACFIN INI'



      lcentry = 'horaEnvio'
      lcbuffer = Space(300)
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
            lohora =Alltrim(lnval)
         Else
            lohora='180000'
         Endif
      Endif

      *?oapp.lodatabase
      If !Empty(oapp.lodatabase)
           	lccadenaconexion =	"Driver={ODBC Driver 18 for SQL Server};" + ;
                    "Server="+oapp.lodatabase+";" + ;
                    "Database=SACFINPRO;" +;
                    "Uid=sa;" + ;
                    "Pwd=Ismael1712302510;" + ;
                    "Encrypt=yes;" + ;
                    "TrustServerCertificate=yes;"
                    
         handle_conexion_x= Sqlstringconnect(lccadenaconexion)
         
         
         
         
         If handle_conexion_x>0
            *obatener datos de empresa
            TEXT TO lcCadena TEXTMERGE NOSHOW PRETEXT 15
	       		select COALESCE(ENVIOAUTOMATICO,0) AS ENVIO
			 from factel
            ENDTEXT
            lcresult=  SQLExec (handle_conexion_x, lccadena)
            If lcresult= 1
               SQLExec(handle_conexion_x,'IF @@TranCount > 0 COMMIT')
               If sqlresult.envio=1
                  potimer1.Enabled=.F.
                  potimer.Enabled=.T.
                  
               ELSE
                  lotime=Strtran(Time(),':','')
                  If Val(lotime)>=Val(lohora)
                     potimer1.Enabled=.F.
                     potimer.Enabled=.T.
                  Endif
               Endif
            Else
               SQLExec(handle_conexion_x,'IF @@TranCount > 0 ROLLBACK')
            Endif
            SQLDisconnect(handle_conexion_x)
         Endif
      Endif
   Endproc
Enddefine

Define Class sacfin_sri As Timer
   ***lee las ventas realizadas con la app de cobertura
   Enabled  = .F.
   Interval = 60000
   Procedure Timer
      This.Enabled = .F.
      Do sendfiles
   Endproc
Enddefine

Define Class sacfin_she As Timer
   ***lee las ventas realizadas con la app de cobertura
   Enabled  = .F.
   Interval = 60000
   Procedure Timer
      This.Enabled = .F.
   Endproc
Enddefine


Procedure sendfiles
   Public handle_conexion_x, handle_identificador, loempresa, lodireccion, lologoempresa,lorucmatriz
   Local lcentry, lcbuffer, lcolderror, lccommapos, lcval, llerror, lcvalue

  
 
   If !Empty(oapp.lodatabase)

         
  	lccadenaconexion =	"Driver={ODBC Driver 18 for SQL Server};" + ;
                    "Server="+oapp.lodatabase+";" + ;
                    "Database=SACFINPRO;" +;
                    "Uid=sa;" + ;
                    "Pwd=Ismael1712302510;" + ;
                    "Encrypt=yes;" + ;
                    "TrustServerCertificate=yes;"
                           
         
      
      handle_conexion_x= Sqlstringconnect(lccadenaconexion)
      If handle_conexion_x>0
      *oapp.showballoontip("Conectado a la base de datos...", '', icono_error, 0)
         
         *obatener datos de empresa
         TEXT TO lcCadena TEXTMERGE NOSHOW PRETEXT 15
	         select a.*, b.*
			 from cempresa a
			  inner join factel b
			  on a.IDEMPRESA=b.IDEMPRESA
         ENDTEXT
         lcresult=  SQLExec (handle_conexion_x, lccadena)
         If lcresult= 1
            SQLExec(handle_conexion_x,'IF @@TranCount > 0 COMMIT')
            Go Top
            oapp.losign.lcambiente     = Alltrim(Str(sqlresult.ambiente))
            oapp.losign.lctipoemision  = '1'
            oapp.losign.lcpathgen      = Alltrim(sqlresult.docgenerados)
            oapp.losign.lcpathsign     = Alltrim(sqlresult.firmados)
            oapp.losign.lcpasssignature= Alltrim(sqlresult.claveaccesso)
            oapp.losign.lcfirma        = Alltrim(sqlresult.bibliotecaexterna)
            oapp.losign.lcmail         = Alltrim(Lower(sqlresult.correoenvio))
            oapp.losign.lcpassemail    = Alltrim(sqlresult.passwordemail)
            oapp.losign.lcfono         = ''
            oapp.losign.lcformatfac	   = Alltrim(sqlresult.formatofactura)
            oapp.losign.lcformatret    = Alltrim(sqlresult.formatoretencion)
            oapp.losign.lcformatgui    = Alltrim(sqlresult.formatoguia)
            oapp.losign.lcformatncr    = Alltrim(sqlresult.formatonotacredito)
            oapp.losign.lcformatnde    = Alltrim(sqlresult.formatonotadebito)
            oapp.losign.lcformatliq	   = Alltrim(sqlresult.formatoliquida)
            oapp.losign.lcdocpdfs	   = Alltrim(sqlresult.rides)
            oapp.losign.lcrechaza	   = Alltrim(sqlresult.noautorizados)
            oapp.losign.lcautoriza	   = Alltrim(sqlresult.autorizados)
            oapp.losign.lcsmtpserver   = Alltrim(sqlresult.servidorsmtp)
            oapp.losign.lcsmtpport	   = sqlresult.puertostp
            oapp.losign.leyenda1 = Iif(Isnull(wsdpruebas2),'',Alltrim(wsdpruebas2))
            oapp.losign.preciosventasiniva= Iif(Isnull(sqlresult.preciosventasiniva),0,sqlresult.preciosventasiniva)
            oapp.losign.agenteretencion = sqlresult.redes
            oapp.losign.codigocontribuyente = Iif(Empty(Alltrim(sqlresult.repfac)),'0000',Alltrim(sqlresult.repfac))
            oapp.losign.siconta= Iif(sqlresult.siconta=1,'SI','NO')
            oapp.losign.resolucion =Iif(Empty(Alltrim(sqlresult.resolucion)),'',Alltrim(sqlresult.resolucion))
            oapp.losign.resolucion2 =Iif(Isnull(sqlresult.resolucion2),'',Iif(Empty(Alltrim(sqlresult.resolucion2)),'',Alltrim(sqlresult.resolucion2)))
            oapp.losign.lcempresa=Alltrim(sqlresult.razon)
            oapp.losign.lcruc=Alltrim(sqlresult.ruc)
            oapp.losign.lcdireccion=Alltrim(sqlresult.direccion)
            DO CASE 
			CASE SUBSTR(oapp.losign.lcruc,3,1)='9'
			oapp.losign.lcrazon=Alltrim(sqlresult.razon)
			CASE SUBSTR(oapp.losign.lcruc,3,1)='6'
			oapp.losign.lcrazon=Alltrim(sqlresult.razon)
			OTHERWISE
			oapp.losign.lcrazon=Alltrim(sqlresult.representa)
			ENDCASE 
            oapp.ruc           =  oapp.losign.lcruc
            oapp.razonsocial   = oapp.losign.lcrazon
            oapp.empresa       = oapp.losign.lcempresa
            oapp.email         = oapp.losign.lcmail
            oapp.siconta       = oapp.losign.siconta
            oapp.codigocontribuyente= oapp.losign.codigocontribuyente
            oapp.resolucion2= oapp.losign.resolucion2
            oapp.resolucion= oapp.losign.resolucion
            oapp.leyenda1=oapp.losign.leyenda1
            oapp.direccion=oapp.losign.lcdireccion
            oapp.fono=Alltrim(sqlresult.fono1)
            oapp.fono3=Alltrim(sqlresult.fono3)
            oapp.ambiente =  oapp.losign.lcambiente
            oapp.web = Alltrim(sqlresult.fono3)
            oapp.representa = oapp.losign.lcrazon
            oapp.logoempresa = Alltrim(sqlresult.Logo)
            oApp.codagenteretension=Iif(Isnull(sqlresult.codretension ),'00000000',Alltrim(sqlresult.codretension))
            loclientexdefecto= Alltrim(sqlresult.clidefe)
            lowhatsapp=Iif(Isnull(sqlresult.whatsapp),0,sqlresult.whatsapp)
            
            oApp.ubicaNota=0
            
            lofecha=Date()  &&-4
            *?oapp.direccion 
            TEXT TO lcCadena TEXTMERGE NOSHOW PRETEXT 15
       	     exec FindDocumentos '<<cambiaformatofecha(lofecha)>>'
	        ENDTEXT
	        *?lcCadena 
            lcresult=  SQLExec (handle_conexion_x, lccadena,'documentos')
            If lcresult= 1
               
               SQLExec(handle_conexion_x,'IF @@TranCount > 0 COMMIT')
               Select documentos
               Go Top
               lncount=0
               Do While Not Eof()
                  codigonumerico=Right(Alltrim(nfactura),8)
                  cclaveacceso=Left(Dtoc(fecventa),2)+Substr(Dtoc(fecventa),4,2)+Right(Dtoc(fecventa),4)+'01'+oapp.losign.lcruc;
                     +oapp.losign.lcambiente+Alltrim(serie1)+Alltrim(serie2)+Alltrim(nfactura)+codigonumerico+'1'
                  xclave=modulo11(cclaveacceso)
                  xcclaveacceso=cclaveacceso+Alltrim(Str(xclave))
                

                  Do Case
                     Case tipo='FA'
                        If tipocomp='R'
                           Do creaxml_r With codigonumerico, xcclaveacceso, idventa, email, idexp, tpidprov,autorizado,claveacceso
                        ELSE
                           ?xcclaveacceso
                           Do xmlfactura With codigonumerico, xcclaveacceso, idventa, email, idexp, tpidprov,autorizado,claveacceso
                           Select documentos
                           IF sendpdf='DESPACHADO'
                           lcSend='0'
                           ELSE
                           lcSend=sendpdf
                           endif
                           If  Alltrim(idexp)<>loclientexdefecto
                              If oapp.losign.lcestado='AUTORIZADO' Or oapp.losign.lcestado='EN PROCESO'
                                 If Lower(Alltrim(oapp.email)) <> Lower(Alltrim(email)) And lcSend='0' 
                                    Do pdffactura With idventa,xcclaveacceso, telefono, email
                                 Else
                                    If !Empty(Alltrim(telefono)) And lcSend='0' 
                                       Do pdffactura With idventa,xcclaveacceso, telefono, email
                                    Endif
                                 Endif
                              Endif
                           Endif
                        Endif
                     Case tipo='RE'

                  Endcase
                  Select documentos
                  lncount=lncount+1
                  Skip
               Enddo
            Else
               SQLExec(handle_conexion_x,'IF @@TranCount > 0 ROLLBACK')
            Endif

         Else
            SQLExec(handle_conexion_x,'IF @@TranCount > 0 ROLLBACK')
         Endif
      Else
         oapp.showballoontip("No se pudo conectar a la base de datos...", '', icono_error, 0)
      Endif
   Else
      oapp.showballoontip("No se ha configurado la opcion de envios automaticos..", '', icono_error, 0)
   Endif
   SQLDisconnect(handle_conexion_x)
   potimer.Enabled=.T.
Endproc

Function modulo11
   Parameter ail
   * *
   * --------------------------------------------------------------------------------------------- *
   * ESTE PROGRAMA SE ENCARGA DE RECIBIR UNA CADENA DE 48 DIGITOS Y DEVOLVER EL DIGITO VERIFICADOR *
   * CON EL MODULO 11 CON UN CHEQUE PONDERADO DE 2 *
   * SE UTILIZA PARA LA FACTUACION ELECTRONICA *
   * --------------------------------------------------------------------------------------------- *
   * *
   Local fea01,fea02,fea03,fea04,i,pivote,cantidadtotal,cadenainvertida
   *
   fea01=Alltrim(ail)
   fea02=Len(fea01)
   *
   cadenainvertida=''
   For i=fea02 To 1 Step -1
      cadenainvertida=cadenainvertida+Substr(fea01,i,1)
   Endfor

   pivote=2
   cantidadtotal=0
   For i=1 To fea02
      If pivote=8
         pivote=2
      Endif
      fea03=Int(Val(Substr(cadenainvertida,i,1)))*pivote
      cantidadtotal=cantidadtotal+fea03
      pivote=pivote+1
   Endfor
   cantidadtotal=11-Mod(cantidadtotal,11)
   If cantidadtotal=11
      cantidadtotal=0
   Else
      If cantidadtotal=10
         cantidadtotal=1
      Endif
   Endif
   Return(cantidadtotal)



Procedure sets_iniciales
   Set Century On
   Set Date    Dmy
   Set Safety  Off
   Set Talk    Off
   Set  Procedure  To  c:\sacfin\clase\foxbarcode Additive
   Set  Procedure  To  c:\sacfin\clase\gpimage2 Additive
   Set Procedure To   "C:\sacfin\clase\nfJsonRead"  Additive
   _ReportBuilder = "REPORTBUILDER.APP"
   _ReportPreview = "REPORTPREVIEW.APP"
   _ReportOutput = "REPORTOUTPUT.APP"
   Do foxypreviewer.App
   _Screen.ofoxypreviewer.clanguage = "SPANISH"
   Do System.App
   Try
      oapp.losign=Createobject("eSignature.SIGNATURESRI")
      oapp.showballoontip("eSignature se cargo con exito", '', icono_aviso, 0)
   Catch To oerrors
      oapp.showballoontip('Error al cargar biblioteca de firmas', '', , 0)
   Endtry

Endproc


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


Procedure xmlfactura
   Parameters xcodigonumerico, xclaveacceso, xnumeroventa, xcmail, xcodigocliente, xtpidprov, loautoriz, loclaveacceso
   If Empty(Alltrim(loautoriz))
*      Return
   ENDIF
   ?'estamos aqui..'
   If loautoriz='EN PROCESO'
      oapp.losign.lcclave=xclaveacceso
      ?'aqui'+ oapp.losign.lcclave
      oapp.losign.autorizacioncomprobante( oapp.losign.lcclave)
      If oapp.losign.lcestado='AUTORIZADO' Or oapp.losign.lcestado='EN PROCESO'
         oapp.showballoontip(oapp.losign.loresp, '', icono_info, 0)
      Else
         oapp.showballoontip(oapp.losign.loresp, '', icono_error, 0)
      Endif

      lcaut=oapp.losign.lcestado
      lcfec=oapp.losign.lcfechaaut
      lcerr=oapp.losign.lcinfo

      If oapp.losign.istatus=0
         TEXT TO lcCadenax TEXTMERGE NOSHOW PRETEXT 15
           exec spActualizaAuth  '<<lcAut>>','<<lcfec>>', '<<lcErr>>', '<<xclaveacceso>>', '<<xnumeroventa>>'
         ENDTEXT
         ?lcCadenax
         lcresult=  SQLExec (handle_conexion_x, lccadenax)
         If lcresult= 1
            SQLExec(handle_conexion_x,'IF @@TranCount > 0 COMMIT')

         Else
            SQLExec(handle_conexion_x,'IF @@TranCount > 0 ROLLBACK')
         Endif
      Endif
      Return
   Else
      filename=oapp.losign.lcpathgen+xclaveacceso+".XML"
   ENDIF
*   oapp.showballoontip(filename, '', icono_error, 0)
   
   If File(filename)
      Delete File filename
      gncomfile = Fcreate(filename)
   Else
      gncomfile = Fcreate(filename)
      
   ENDIF
   
   Fseek(gncomfile,0,2)
   
   Select documentos
   lodescadicional=descadicional
   Do Case
      Case tpidprov='06'
         ctpidprov='06'
         cdocfiscal=Alltrim(docfiscal)
         cncliente=Alltrim(ncliente)
      Case tpidprov='07'
         ctpidprov='07'
         cdocfiscal='9999999999999'
         cncliente='CONSUMIDOR FINAL'
      Otherwise
         Resp=valdigito(Alltrim(docfiscal))
         If Resp=.F.
            Do Case
               Case Len(Alltrim(docfiscal))=13 And Right(docfiscal,3)='001'
                  ctpidprov='04'
                  cdocfiscal=Alltrim(docfiscal)
                  cncliente=Alltrim(ncliente)
               Case Len(Alltrim(docfiscal))=10
                  ctpidprov='05'
                  cdocfiscal=Alltrim(docfiscal)
                  cncliente=Alltrim(ncliente)
               Otherwise
                  cncliente=Alltrim(ncliente)
                  ctpidprov='06'
                  cdocfiscal=Alltrim(docfiscal)
            Endcase
         Else
            cncliente=Alltrim(ncliente)
            If Len(Alltrim(docfiscal))=10
               ctpidprov='05'
               cdocfiscal=Alltrim(docfiscal)
            Else
               ctpidprov='04'
               cdocfiscal=Alltrim(docfiscal)
            Endif
         Endif
   Endcase
   If Empty(Alltrim(oapp.losign.leyenda1))
      oapp.losign.leyenda1='CONTRIBUYENTE REGIMEN GENERAL'
   Endif




   If oapp.losign.preciosventasiniva=1
      TEXT TO lcCadena TEXTMERGE NOSHOW PRETEXT 15
        exec findDetallesXml '<<Alltrim(xnumeroventa)>>', <<loDescAdicional>>, 1
	  ENDTEXT
   Else

      TEXT TO lcCadena TEXTMERGE NOSHOW PRETEXT 15
              exec findDetallesXml '<<Alltrim(xnumeroventa)>>', <<loDescAdicional>>, 2
	  ENDTEXT
   Endif

   lcresult=  SQLExec (handle_conexion_x, lccadena,'detalle')
   If lcresult= 1
      SQLExec(handle_conexion_x,'IF @@TranCount > 0 COMMIT')

   Else
      SQLExec(handle_conexion_x,'IF @@TranCount > 0 ROLLBACK')
   Endif

   Select detalle
   Sum ivaproducto To loiva
   Sum Round(pvpsiniva*cantx,2) To lomtconiva For ivaproducto>0
   Sum Round(pvpsiniva*cantx,2) To lomtsiniva For ivaproducto=0
   Sum vdesc*cantx To lodescuento

   Select codsri, tasa, Sum(pvpsiniva*cantx) baseimp, Sum(ivaproducto) As ivap From detalle Group By codsri, tasa Into Cursor impuestos

   *If sqlresult.descu>0
   *   Sum Round(((pvpsiniva/(1-(descu/100))*cant)*(descu/100)),2) To lodescuento
   *Else
   *   lodescuento=0
   *Endif



   loiva=Round(loiva,2)
   lomtconiva =Round(lomtconiva ,2)
   lomtsiniva =Round(lomtsiniva ,2)
   Select documentos
   codigocliente=idexp
   nat= At('RIMPE',Alltrim(oapp.losign.leyenda1),1)

   If nat>0
      nat1=At('POPULAR',Alltrim(oapp.leyenda1),1)
      If oapp.losign.agenteretencion=1
         xcadena='<?xml version="1.0" encoding="UTF-8"?>';
            +'<factura version="1.1.0" id="comprobante">';
            +'<infoTributaria>';
            +'<ambiente>'+oapp.losign.lcambiente+'</ambiente>';
            +'<tipoEmision>'+oapp.losign.lctipoemision+'</tipoEmision>';
            +'<razonSocial>'+quitaracentos(oapp.losign.lcrazon)+'</razonSocial>';
            +'<nombreComercial>'+Alltrim(quitaracentos(oapp.losign.lcempresa))+'</nombreComercial>';
            +'<ruc>'+oapp.losign.lcruc+'</ruc>';
            +'<claveAcceso>'+xclaveacceso+'</claveAcceso>';
            +'<codDoc>'+'01'+'</codDoc>';
            +'<estab>'+Alltrim(serie1)+'</estab>';
            +'<ptoEmi>'+Alltrim(serie2)+'</ptoEmi>';
            +'<secuencial>'+Alltrim(nfactura)+'</secuencial>';
            +'<dirMatriz>'+quitaracentos(oapp.losign.lcdireccion)+'</dirMatriz>';
            +'<agenteRetencion>'+oApp.codagenteretension+'</agenteRetencion>';
            +'<contribuyenteRimpe>'+IIF(NAT1>0,'CONTRIBUYENTE NEGOCIO POPULAR - R…GIMEN RIMPE','CONTRIBUYENTE R…GIMEN RIMPE')+'</contribuyenteRimpe>';
            +'</infoTributaria>';
            +'<infoFactura>';
            +'<fechaEmision>'+Dtoc(fecventa)+'</fechaEmision>'
      Else
         xcadena='<?xml version="1.0" encoding="UTF-8"?>';
            +'<factura version="1.1.0" id="comprobante">';
            +'<infoTributaria>';
            +'<ambiente>'+oapp.losign.lcambiente+'</ambiente>';
            +'<tipoEmision>'+oapp.losign.lctipoemision+'</tipoEmision>';
            +'<razonSocial>'+quitaracentos(oapp.losign.lcrazon)+'</razonSocial>';
            +'<nombreComercial>'+Alltrim(quitaracentos(oapp.losign.lcempresa))+'</nombreComercial>';
            +'<ruc>'+oapp.losign.lcruc+'</ruc>';
            +'<claveAcceso>'+xclaveacceso+'</claveAcceso>';
            +'<codDoc>'+'01'+'</codDoc>';
            +'<estab>'+Alltrim(serie1)+'</estab>';
            +'<ptoEmi>'+Alltrim(serie2)+'</ptoEmi>';
            +'<secuencial>'+Alltrim(nfactura)+'</secuencial>';
            +'<dirMatriz>'+quitaracentos(oapp.losign.lcdireccion)+'</dirMatriz>';
			+'<contribuyenteRimpe>'+IIF(NAT1>0,'CONTRIBUYENTE NEGOCIO POPULAR - R…GIMEN RIMPE','CONTRIBUYENTE R…GIMEN RIMPE')+'</contribuyenteRimpe>';
            +'</infoTributaria>';
            +'<infoFactura>';
            +'<fechaEmision>'+Dtoc(fecventa)+'</fechaEmision>'
      Endif
   Else
      If oapp.losign.agenteretencion=1
         xcadena='<?xml version="1.0" encoding="UTF-8"?>';
            +'<factura version="1.1.0" id="comprobante">';
            +'<infoTributaria>';
            +'<ambiente>'+oapp.losign.lcambiente+'</ambiente>';
            +'<tipoEmision>'+oapp.losign.lctipoemision+'</tipoEmision>';
            +'<razonSocial>'+quitaracentos(oapp.losign.lcrazon)+'</razonSocial>';
            +'<nombreComercial>'+Alltrim(quitaracentos(oapp.losign.lcempresa))+'</nombreComercial>';
            +'<ruc>'+oapp.losign.lcruc+'</ruc>';
            +'<claveAcceso>'+xclaveacceso+'</claveAcceso>';
            +'<codDoc>'+'01'+'</codDoc>';
            +'<estab>'+Alltrim(serie1)+'</estab>';
            +'<ptoEmi>'+Alltrim(serie2)+'</ptoEmi>';
            +'<secuencial>'+Alltrim(nfactura)+'</secuencial>';
            +'<dirMatriz>'+quitaracentos(oapp.losign.lcdireccion)+'</dirMatriz>';
            +'<agenteRetencion>'+oApp.codagenteretension+'</agenteRetencion>';
            +'</infoTributaria>';
            +'<infoFactura>';
            +'<fechaEmision>'+Dtoc(fecventa)+'</fechaEmision>'
      Else
         xcadena='<?xml version="1.0" encoding="UTF-8"?>';
            +'<factura version="1.1.0" id="comprobante">';
            +'<infoTributaria>';
            +'<ambiente>'+oapp.losign.lcambiente+'</ambiente>';
            +'<tipoEmision>'+oapp.losign.lctipoemision+'</tipoEmision>';
            +'<razonSocial>'+quitaracentos(oapp.losign.lcrazon)+'</razonSocial>';
            +'<nombreComercial>'+Alltrim(quitaracentos(oapp.losign.lcempresa))+'</nombreComercial>';
            +'<ruc>'+oapp.losign.lcruc+'</ruc>';
            +'<claveAcceso>'+xclaveacceso+'</claveAcceso>';
            +'<codDoc>'+'01'+'</codDoc>';
            +'<estab>'+Alltrim(serie1)+'</estab>';
            +'<ptoEmi>'+Alltrim(serie2)+'</ptoEmi>';
            +'<secuencial>'+Alltrim(nfactura)+'</secuencial>';
            +'<dirMatriz>'+quitaracentos(oapp.losign.lcdireccion)+'</dirMatriz>';
            +'</infoTributaria>';
            +'<infoFactura>';
            +'<fechaEmision>'+Dtoc(fecventa)+'</fechaEmision>'
      Endif
   Endif
   xcadena=Strconv(xcadena,9)

   =Fputs(gncomfile ,xcadena)
   If Val(oapp.losign.codigocontribuyente)>0
      xcadena='<contribuyenteEspecial>'+oapp.losign.codigocontribuyente+'</contribuyenteEspecial>'
      =Fputs(gncomfile ,xcadena)
   Endif

   xcadena='<obligadoContabilidad>'+oapp.losign.siconta+'</obligadoContabilidad>';
      +'<tipoIdentificacionComprador>'+tpidprov+'</tipoIdentificacionComprador>';
      +'<razonSocialComprador>'+quitaracentos(Alltrim(ncliente))+'</razonSocialComprador>';
      +'<identificacionComprador>'+Alltrim(docfiscal)+'</identificacionComprador>';
      +'<direccionComprador>'+quitaracentos(Alltrim(direccion))+'</direccionComprador>';
      +'<totalSinImpuestos>'+Alltrim(Str(lomtsiniva+lomtconiva,10,2))+'</totalSinImpuestos>';
      +'<totalDescuento>'+Alltrim(Str(lodescuento,10,2))+'</totalDescuento>';
      +'<totalConImpuestos>';
      +'<totalImpuesto>';
      +'<codigo>'+'3'+'</codigo>';
      +'<codigoPorcentaje>'+'3111'+'</codigoPorcentaje>';
      +'<baseImponible>'+'0.00'+'</baseImponible>';
      +'<tarifa>'+'0.00'+'</tarifa>';
      +'<valor>'+'0.00'+'</valor>';
      +'</totalImpuesto>'
   =Fputs(gncomfile ,xcadena)
   Select impuestos
   Go Top
   Do While Not Eof()
      xcadena='<totalImpuesto>';
         +'<codigo>'+'2'+'</codigo>';
         +'<codigoPorcentaje>'+Alltrim(Str(codsri))+'</codigoPorcentaje>';
         +'<descuentoAdicional>'+'0.00'+'</descuentoAdicional>';
         +'<baseImponible>'+Alltrim(Str(baseimp,10,2))+'</baseImponible>';
         +'<tarifa>'+Alltrim(Str(tasa,10,2))+'</tarifa>';
         +'<valor>'+Alltrim(Str(Round(ivap,2),10,2))+'</valor>';
         +'</totalImpuesto>'
      =Fputs(gncomfile ,xcadena)
      Select impuestos
      Skip
   Enddo
   Select documentos
   xcadena='</totalConImpuestos>';
      +'<propina>'+'0.00'+'</propina>';
      +'<importeTotal>'+Alltrim(Str(lomtconiva+lomtsiniva+loiva,10,2))+'</importeTotal>';
      +'<moneda>'+'DOLAR'+'</moneda>';
      +'<pagos>';
      +'<pago>';
      +'<formaPago>'+Iif(gtotal>=1000,'20',Iif(fpago<>'01','20','01'))+'</formaPago>';
      +'<total>'+Alltrim(Str(lomtconiva+lomtsiniva+loiva,10,2))+'</total>';
      +'</pago>';
      +'</pagos>';
      +'</infoFactura>';
      +'<detalles>'
   =Fputs(gncomfile,xcadena)
   Select detalle
   Go Top
   Do While Not Eof()
      loidprod=idprod
      locodigoiva=Alltrim(iva)
      loprecioventa=costo
      loporcentaje=descu/100
      Do Case
         Case tpbul='B'
            ccant=cantx  &&/unbul
         Case tpbul='D'
            ccant=cantx  &&/udisp
         Case tpbul='U'
            ccant=cantx
         Case tpbul='P'
            ccant=cantx
         Otherwise
            ccant=cantx
      Endcase
      mrec=Recno()
      lodetaadicional=''
      lccadena="select nombre, valor from DETADICIONAL where idprod='"+loidprod+"'"
      *      oapp.mejecuta(lccadena,'adicional')

      lcresult=  SQLExec (handle_conexion_x, lccadena,'adicional')
      If lcresult= 1
         SQLExec(handle_conexion_x,'IF @@TranCount > 0 COMMIT')

      Else
         SQLExec(handle_conexion_x,'IF @@TranCount > 0 ROLLBACK')
      Endif



      If Reccount('adicional')>0
         Go Top
         xcadenay=''
         Do While Not Eof()
            lodetaadicional=lodetaadicional+'<detAdicional nombre="'+quitaracentos(Alltrim(nombre))+'" valor="'+escapeXml(Alltrim(valor))+'"/>'+Chr(10)
            Select adicional
            Skip
         Enddo
      Endif

      Select detalle
      Go mrec
      If cant>0
         If Empty(Nota) Or Isnull(Nota)
            If   Empty(lodetaadicional)
               xcadena='<detalle>';
                  +'<codigoPrincipal>'+quitaracentos(Alltrim(idprod))+'</codigoPrincipal>';
                  +'<codigoAuxiliar>'+quitaracentos(Alltrim(IIF(EMPTY(AUXILIAR),IDPROD,AUXILIAR)))+'</codigoAuxiliar>';
                  +'<descripcion>'+ALLTRIM(STRCONV(escapeXml(descripcion),11))+'</descripcion>';
                  +'<unidadMedida>'+Iif(Len(Alltrim(exptxt))=0,'UN',Alltrim(exptxt))+'</unidadMedida>';
                  +'<cantidad>'+Alltrim(Str(ccant,12,6))+'</cantidad>';
                  +'<precioUnitario>'+Str(preciounitario,12,6)+'</precioUnitario>';
                  +'<descuento>'+Alltrim(Str(vdesc*ccant,14,2))+'</descuento>';
                  +'<precioTotalSinImpuesto>'+Alltrim(Str(Round(((preciounitario-vdesc)*ccant),2),12,2))+'</precioTotalSinImpuesto>';
                  +'<impuestos>';
                  +'<impuesto>';
                  +'<codigo>2</codigo>';
                  +'<codigoPorcentaje>'+Alltrim(Str(codsri))+'</codigoPorcentaje>';
                  +'<tarifa>'+Alltrim(Str(tasa,10,2))+'</tarifa>';
                  +'<baseImponible>'+Alltrim(Str((Round(pvpsiniva*ccant,2)),10,2))+'</baseImponible>';
                  +'<valor>'+Iif(ivaproducto>0,Alltrim(Str(Round(ivaproducto,2),10,2)),'0.00')+'</valor>';
                  +'</impuesto>';
                  +'</impuestos>';
                  +'</detalle>'
               =Fputs(gncomfile ,xcadena)
            Else
               xcadena='<detalle>';
                  +'<codigoPrincipal>'+quitaracentos(Alltrim(idprod))+'</codigoPrincipal>';
                  +'<codigoAuxiliar>'+quitaracentos(Alltrim(IIF(EMPTY(AUXILIAR),IDPROD,AUXILIAR)))+'</codigoAuxiliar>';
                  +'<descripcion>'+ALLTRIM(STRCONV(escapeXml(descripcion),11))+'</descripcion>';
                  +'<unidadMedida>'+Iif(Len(Alltrim(exptxt))=0,'UN',Alltrim(exptxt))+'</unidadMedida>';
                  +'<cantidad>'+Alltrim(Str(ccant,12,6))+'</cantidad>';
                  +'<precioUnitario>'+Str(preciounitario,12,6)+'</precioUnitario>';
                  +'<descuento>'+Alltrim(Str(vdesc*ccant,14,2))+'</descuento>';
                  +'<precioTotalSinImpuesto>'+Alltrim(Str(Round(((preciounitario-vdesc)*ccant),2),12,2))+'</precioTotalSinImpuesto>';
                  +'<detallesAdicionales>';
                  +lodetaadicional;
                  ++'</detallesAdicionales>';
                  +'<impuestos>';
                  +'<impuesto>';
                  +'<codigo>2</codigo>';
                  +'<codigoPorcentaje>'+Alltrim(Str(codsri))+'</codigoPorcentaje>';
                  +'<tarifa>'+Alltrim(Str(tasa,10,2))+'</tarifa>';
                  +'<baseImponible>'+Alltrim(Str((Round(pvpsiniva*ccant,2)),10,2))+'</baseImponible>';
                  +'<valor>'+Iif(ivaproducto>0,Alltrim(Str(Round(ivaproducto,2),10,2)),'0.00')+'</valor>';
                  +'</impuesto>';
                  +'</impuestos>';
                  +'</detalle>'
               =Fputs(gncomfile ,xcadena)

            Endif
         Else
            xcadena='<detalle>';
               +'<codigoPrincipal>'+quitaracentos(Alltrim(idprod))+'</codigoPrincipal>';
               +'<codigoAuxiliar>'+quitaracentos(Alltrim(IIF(EMPTY(AUXILIAR),IDPROD,AUXILIAR)))+'</codigoAuxiliar>';
               +'<descripcion>'+ALLTRIM(STRCONV(escapeXml(descripcion),11))+'</descripcion>';
               +'<unidadMedida>'+Iif(Len(Alltrim(exptxt))=0,'UN',Alltrim(exptxt))+'</unidadMedida>';
               +'<cantidad>'+Alltrim(Str(ccant,12,6))+'</cantidad>';
               +'<precioUnitario>'+Str(preciounitario,12,6)+'</precioUnitario>';
               +'<descuento>'+Alltrim(Str(vdesc*ccant,14,2))+'</descuento>';
               +'<precioTotalSinImpuesto>'+Alltrim(Str(Round(((preciounitario-vdesc)*ccant),2),12,2))+'</precioTotalSinImpuesto>';
               +'<detallesAdicionales>';
               +'<detAdicional nombre="NOTA" valor="'+ALLTRIM(STRCONV(escapeXml(Nota),11))+'"/>';
               +'</detallesAdicionales>';
               +'<impuestos>';
               +'<impuesto>';
               +'<codigo>2</codigo>';
               +'<codigoPorcentaje>'+Alltrim(Str(codsri))+'</codigoPorcentaje>';
               +'<tarifa>'+Alltrim(Str(tasa,10,2))+'</tarifa>';
               +'<baseImponible>'+Alltrim(Str((Round(pvpsiniva*ccant,2)),10,2))+'</baseImponible>';
               +'<valor>'+Iif(ivaproducto>0,Alltrim(Str(Round(ivaproducto,2),10,2)),'0.00')+'</valor>';
               +'</impuesto>';
               +'</impuestos>';
               +'</detalle>'
            =Fputs(gncomfile ,xcadena)
         Endif
      Endif
      Skip
   Enddo




   *+'<precioSinSubsidio>'+'0.00'+'</precioSinSubsidio>'
   If Used("detalle")
      Select detalle
      Use
   Endif
   xcadena='</detalles>'
   Fputs(gncomfile,xcadena)
   lccadena="select * from infoadicional where idventa='"+xnumeroventa+"'"
   lcresult=  SQLExec (handle_conexion_x, lccadena,'infoadicional')
   If lcresult= 1
      SQLExec(handle_conexion_x,'IF @@TranCount > 0 COMMIT')

   Else
      SQLExec(handle_conexion_x,'IF @@TranCount > 0 ROLLBACK')
   Endif

   *   oapp.mejecuta(lccadena,'infoadicional')
   If Reccount('infoadicional')>0
      Select infoadicional
      xcadena='<infoAdicional>'
      Fputs(gncomfile,xcadena)
      Go Top
      Do While Not Eof()
         xcadena='<campoAdicional nombre="'+Alltrim(quitaracentos(nombre))+'">'+quitaracentos(valor)+'</campoAdicional>'
         Fputs(gncomfile,xcadena)
         Skip
      Enddo
      If !Empty(Alltrim(oapp.losign.leyenda1))
         xcadena='<campoAdicional nombre="CONTRIBUYENTE:">'+STRCONV(Alltrim(oapp.losign.leyenda1),9)+'</campoAdicional>'
         Fputs(gncomfile,xcadena)
      Endif
      If !Empty(oapp.losign.resolucion)
         xcadena='<campoAdicional nombre="RESOLUCION:">'+oapp.losign.resolucion+'</campoAdicional>'
         Fputs(gncomfile,xcadena)
      Endif
      If !Empty(oapp.losign.resolucion2)
         xcadena='<campoAdicional nombre="CALIFICACION:">'+Alltrim(oapp.losign.resolucion2)+'</campoAdicional>'
         Fputs(gncomfile,xcadena)
      Endif
      xcadena='</infoAdicional>';
         +'</factura>'
      Fputs(gncomfile,xcadena)
      If Used("infoadicional")
         Select infoadicional
         Use
      Endif


   Else
      xcadena='<infoAdicional>'
      Fputs(gncomfile,xcadena)
      If !Empty(Alltrim(oapp.losign.leyenda1))
         xcadena='<campoAdicional nombre="CONTRIBUYENTE:">'+STRCONV(Alltrim(oapp.losign.leyenda1),9)+'</campoAdicional>'
         Fputs(gncomfile,xcadena)
      Endif
      If !Empty(oapp.losign.resolucion)
         xcadena='<campoAdicional nombre="RESOLUCION:">'+oapp.losign.resolucion+'</campoAdicional>'
         Fputs(gncomfile,xcadena)
      Endif
      If !Empty(oapp.losign.resolucion2)
         xcadena='<campoAdicional nombre="CALIFICACION:">'+Alltrim(oapp.losign.resolucion2)+'</campoAdicional>'
         Fputs(gncomfile,xcadena)
      Endif
      xcadena='</infoAdicional>';
         +'</factura>'
      Fputs(gncomfile,xcadena)
   ENDIF
   =Fclose(gncomfile)

   oapp.losign.lcclave=xclaveacceso
   oapp.losign.signature_send
   If oapp.losign.lcestado='AUTORIZADO' Or oapp.losign.lcestado='EN PROCESO'
      oapp.showballoontip(oapp.losign.loresp, '', icono_info, 0)
   Else
      oapp.showballoontip(oapp.losign.loresp, '', icono_error, 0)
   Endif

   lcaut=oapp.losign.lcestado
   lcfec=oapp.losign.lcfechaaut
   lcerr=oapp.losign.lcinfo

   If oapp.losign.istatus=0
      TEXT TO lcCadenax TEXTMERGE NOSHOW PRETEXT 15
       exec spActualizaAuth  '<<lcAut>>','<<lcfec>>', '<<lcErr>>', '<<xclaveacceso>>', '<<xnumeroventa>>'
      ENDTEXT

      lcresult=  SQLExec (handle_conexion_x, lccadenax)
      If lcresult= 1
         SQLExec(handle_conexion_x,'IF @@TranCount > 0 COMMIT')

      Else
         SQLExec(handle_conexion_x,'IF @@TranCount > 0 ROLLBACK')
      Endif
   Endif

Endproc

Function quitaracentos(tccadena)
   Return Chrtran(tccadena, 'ü·ÈÌÛ˙¿¡…Õ”⁄—Òˇ“‡ËÏÚ˘¿»Ã“Ÿ".?°#&®∞Ω∫™¥∫/\–',"NaeiouAAEIOUNnNOaeiouAEIOUN")
Endfunc


FUNCTION EscapeXML(tcString)
    tcString = STRTRAN(tcString, "&", "&amp;")
    tcString = STRTRAN(tcString, "<", "&lt;")
    tcString = STRTRAN(tcString, ">", "&gt;")
    tcString = STRTRAN(tcString, '"', "&quot;")
    tcString = STRTRAN(tcString, "'", "&apos;")
    RETURN tcString
ENDFUNC


Function valdigito()
   Parameters lcvalue

   digval=Substr(lcvalue,3,1)
   Do Case
      Case digval='9'
         Dimension N(9), r(9), nx(9)
         nx(1)=4
         nx(2)=3
         nx(3)=2
         nx(4)=7
         nx(5)=6
         nx(6)=5
         nx(7)=4
         nx(8)=3
         nx(9)=2
         lstring=Substr(lcvalue,1,9)
         cod=Substr(lcvalue,10,1)
         For i=1 To 9
            lxs=Substr(lcvalue,i,1)
            N(i)=Val(lxs)
            r(i)=N(i)*nx(i)
         Endfor
         tx=0
         For i=1 To 9
            tx=tx+r(i)
         Endfor
         x=(tx % 11)
         If x>0
            x=11-x
         Endif
      Case digval='6'
         Dimension N(8), r(8), nx(8)
         nx(1)=3
         nx(2)=2
         nx(3)=7
         nx(4)=6
         nx(5)=5
         nx(6)=4
         nx(7)=3
         nx(8)=2
         lstring=Substr(lcvalue,1,9)
         cod=Substr(lcvalue,9,1)
         For i=1 To 8
            lxs=Substr(lcvalue,i,1)
            N(i)=Val(lxs)
            r(i)=N(i)*nx(i)
         Endfor
         tx=0
         For i=1 To 8
            tx=tx+r(i)
         Endfor
         x=(tx % 11)
         If x>0
            x=11-x
         Endif
      Otherwise
         Dimension N(9), r(9), nx(9)
         nx(1)=2
         nx(2)=1
         nx(3)=2
         nx(4)=1
         nx(5)=2
         nx(6)=1
         nx(7)=2
         nx(8)=1
         nx(9)=2
         lstring=Substr(lcvalue,1,9)
         cod=Substr(lcvalue,10,1)
         For i=1 To 9
            lxs=Substr(lcvalue,i,1)
            N(i)=Val(lxs)
            r(i)=N(i)*nx(i)
         Endfor
         tx=0
         For i=1 To 9
            If r(i)>9
               ty=Alltrim(Str(r(i)))
               ty1=Val(Substr(ty,1,1))
               ty2=Val(Substr(ty,2,1))
               tx=tx+ty1+ty2
            Else
               tx=tx+r(i)
            Endif
         Endfor
         vx=Val(Substr(Alltrim(Str(tx)),1,1))
         vx=(vx+1)*10
         x=vx-tx
         If x=10
            x=0
         Endif

   Endcase

   *StringValida=SUBSTR(lcvalue,1,3)


   cod2=Alltrim(Str(x))

   If cod<>cod2
      If digval='9' Or digval='6'
         Return .T.
      Else
         Return .F.
      Endif
   Else
      Return .T.
   Endif
Endfunc

Procedure creaxml_r


Endproc


Procedure pdffactura
   Parameters num_venta,lcclaveacceso,lcfono, lcmail
   _ReportBuilder = "REPORTBUILDER.APP"
   _ReportPreview = "REPORTPREVIEW.APP"
   _ReportOutput = "REPORTOUTPUT.APP"
   Do foxypreviewer.App
   Select documentos
   *,cFlag, smsmensaje
   Public xv6,xv12,xv7, xv15, xv14, xv16, xv17, xv18, xv26, xv6, xv27, xv28, ov1, xdir, xv8, vahorro, zfactu, zauto, zruc, xnumerofacura, ;
      xprec1, xfon, xfax, xtpag, xtpag, idclie, xob, vas, ov2, cidcliente, sante, zguia, zchof, zplac, ztra, xvend, xabono, xncuota, xvcuota, xage,;
      zpart, zlleg, zttra, xclaveacceso, xnumerofactura, xestado, xfechahora,detfpago, info1, info2, info3, info4, info5, info6, info7, info8, info9, codigocliente,;
      totalbase12, totalbase0, xhora, lograntotal, totaldescuento, ivacobrado,totalbase5,totalbase13,totalbase15,totaliva5,totaliva12,totaliva13,totaliva15,totaliva,totalsinimpuestos



   *


   xclaveacceso=lcclaveacceso
   info1=''
   info2=''
   info3=''
   info4=''
   info5=''
   info6=''
   info7=''
   info8=''
   info9=''
   totalbase0=0
   totalbase5=0
   totalbase12=0
   totalbase13=0
   totalbase15=0
   totaliva5=0
   totaliva12=0
   totaliva13=0
   totaliva15=0
   totaliva=0
   totalsinimpuestos=0
  
   TEXT TO lcCadena TEXTMERGE NOSHOW PRETEXT 15
   exec findItemsFacturaAuth '<<num_venta>>'
   ENDTEXT
*   oapp.mexecute(lccadena)
   lcresult=  SQLExec (handle_conexion_x, lccadena,'detVenta')
   If lcresult= 1
      SQLExec(handle_conexion_x,'IF @@TranCount > 0 COMMIT')

   Else
      SQLExec(handle_conexion_x,'IF @@TranCount > 0 ROLLBACK')
   Endif
   Select codsri, tasa, Sum(pvpsiniva*cantx) baseimp, Sum(ivaproducto) As ivap From detVenta Group By codsri, tasa Into Cursor impuestos
   
   If Reccount('impuestos')>0
      Go Top
      cbase='totalbase'
      civa='totalIva'
      Do While Not Eof()
         Do Case
            Case tasa=0
               totalbase0=Round(baseimp,2)
            Case tasa=5
               totalbase5=Round(baseimp,2)
               totaliva5=Round(ivap,2)
            Case tasa=12
               totalbase12=Round(baseimp,2)
               totaliva12=Round(ivap,2)
            Case tasa=13
               totalbase13=Round(baseimp,2)
               totaliva13=Round(ivap,2)
            Case tasa=15
               totalbase15=Round(baseimp,2)
               totaliva15=Round(ivap,2)
         Endcase
         Select impuestos
         Skip
      Enddo
      Sum baseimp To totalsinimpuestos
      Sum ivap To totaliva
      lograntotal=Round(totalsinimpuestos+totaliva,2)
   Endif
  Select documentos

   detfpago='SIN UTILIZACION DEL SISTEMA FINANCIERO'
   ztra=flete
   nidventa=idventa
   ov1=idventa			&&Sucuencial de venta
   xv6=ncliente
   cnombre=Alltrim(ncliente)	&&nombre del proveedor
   xv12=docfiscal		&&docuento fiscal del proveedor
   xv7=Alltrim(Dtoc(fecventa))		&&fecha de la compra
   cidcliente=idexp
   codigocliente=Alltrim(idexp)
   idclie=idexp
   xdir=Alltrim(direccion)
   xmail=email
   xfon=''
   xclaveacceso=lcclaveacceso
   xestado=Alltrim(autorizado)
   xfechahora=Alltrim(fechahora)
   xfecha=xv7
   xv15=0
   cfile= oapp.losign.lcdocpdfs+Alltrim(claveacceso)+'.pdf'
   cdoc=Alltrim(serie1+serie2+nfactura)

   xnumerofactura=Alltrim(serie1)+"-"+Alltrim(serie2)+"-"+Alltrim(nfactura)

   Create Cursor detalle(idbod c(3), burb N(8) , idcompra c(9), idproducto c(20), descripcion c(150), cant N(12,5), costo N(10,6), descu N(8,4),;
      importe N(12,4), iva c(1), ice int DEFAULT 0, v_iva N(12,6), v_ice N(12,4), vtot N(12,4), vdesc N(12,4),;
      idcuenta c(20), ncuenta c(80), tserie N(8), pcosto N(12,4), tcosto N(12,4), ctacosto c(20),;
      nctacosto c(80), ctaventa c(20), nctaventa c(80), esservi N(8), tpbul c(1), unbul N(8,2), udisp N(8,2), pvp1 N(12,5), pvp2 N(12,5), pvp3 N(12,5),;
      pvp4 N(12,5), pvp5 N(12,5),  pvp6 N(12,5), cantx N(12,5), exptxt c(15), deducible N(8,2), ;
      promo N(8,2), lista c(1), creal N(10,4), pvpprod N(10,4), serie c(80), pvpsiniva F(12,6),;
      ivaproducto N(14,8), marca c(15), idmarca c(3), reporte c(60), idgrupo c(3), campo1 c(60), Nota c(190) Default '', alterno c(20) DEFAULT '', auxiliar c(20) DEFAULT '' )






   Select detVenta
   Go Top
   contador=1
   Do While Not Eof()
      x1=detVenta.idventa
      x2=detVenta.idprod
      x3=detVenta.descripcion
      Do Case
         Case detVenta.tpbul='U'
            x4=detVenta.cant
         Case detVenta.tpbul='D'
            x4=detVenta.cant/detVenta.udisp
         Case detVenta.tpbul='B'
            x4=detVenta.cant/detVenta.unbul
         Otherwise
            x4=detVenta.cant
      Endcase

      x5=detVenta.costo
      x6=Round(detVenta.descu,2)
      x7=detVenta.iva
      x8=detVenta.ice
      x9=detVenta.importe
      x10=detVenta.tpbul
      x11=detVenta.unbul
      x12=detVenta.udisp
      x13=detVenta.cantx
      x14=Iif(Isnull(detVenta.exptxt),'',detVenta.exptxt)
      x15=detVenta.pvp1
      x16=detVenta.vtot
      d1=detVenta.v_iva
      p1=detVenta.pvp2
      p2=detVenta.pvp3
      p3=detVenta.pvp4
      p4=detVenta.pvp5
      p5=detVenta.pcosto
      p6=detVenta.tcosto
      p7=detVenta.tserie
      p8=detVenta.v_ice
      p9=detVenta.vdesc
      p10=detVenta.idcuenta
      p11=detVenta.ncuenta
      p12=detVenta.ctacosto
      p13=detVenta.ctaventa
      q6=Iif(Isnull(detVenta.pvp6),detVenta.costo,detVenta.pvp6)
      xd=Iif(Isnull(detVenta.deducible),0,detVenta.deducible)
      sq=Iif(Isnull(detVenta.pvpsiniva),0,detVenta.pvpsiniva)
      sr=Iif(Isnull(detVenta.ivaproducto),0,detVenta.ivaproducto)
      mr=Iif(Isnull(detVenta.marca),'',detVenta.marca)
      v31=Iif(Isnull(detVenta.idbod),'001',detVenta.idbod)
      v32=Iif(Isnull(detVenta.campo5),'',detVenta.campo5)
      v33=Iif(Isnull(detVenta.campo6),'',detVenta.campo6)
      xl=Iif(Isnull(detVenta.lista),'1',detVenta.lista)
      lomarca=Alltrim(marca)
      lomodelo=Alltrim(campo6)
      lonota=Iif(Isnull(detVenta.Nota),'',detVenta.Nota)
      loAlterno=IIF(EMPTY(auxiliar),detVenta.idprod,detVenta.auxiliar)
      Select detalle
      Append Blank
      Replace idcompra With x1;
         idproducto With x2;
         descripcion With x3;
         cant With x4;
         costo With x5;
         descu With x6;
         iva With x7;
         ice With x8;
         importe With x9;
         tpbul With x10;
         unbul With x11;
         udisp With x12;
         cantx With x13;
         exptxt With x14;
         pvp1 With x15;
         vtot With x16;
         v_iva With d1;
         deducible With xd;
         burb With contador;
         lista With xl;
         pvp2 With p1;
         pvp3 With p2;
         pvp4 With p3;
         pvp5 With p4;
         pcosto With p5;
         tcosto With p6;
         tserie With p7;
         v_ice With p8;
         vdesc With p9;
         idcuenta With p10;
         ncuenta With p11;
         ctacosto With p12;
         ctaventa With p13;
         pvp6 With q6;
         pvpprod With q6*x13;
         pvpsiniva With sq;
         ivaproducto With sr;
         marca With mr;
         idbod With v31;
         idgrupo With v32;
         campo1 With v33;
         nota With lonota;
         alterno WITH loAlterno;
         auxiliar with loAlterno
      If p7=1  &&&TIENE SERIE
         a5="MARCA   :"+Alltrim(lomarca)
         a6="MODELO  :"+Alltrim(lomodelo)

         lccadena="select * from dseries where idprod='"+x2+"' and idventa='"+x1+"'"
         lcresult=  SQLExec (handle_conexion_x, lccadena,'listaser')
         If lcresult= 1
            SQLExec(handle_conexion_x,'IF @@TranCount > 0 COMMIT')

         Else
            SQLExec(handle_conexion_x,'IF @@TranCount > 0 ROLLBACK')
         Endif
         If Reccount("listaser")>0
            Go Top
            Do While Not Eof()
               q1=Alltrim(serie)
               q2=Alltrim(motor)
               a1="MOTOR   :"+Alltrim(motor)
               a2="CHASIS  :"+Alltrim(chasis)
               a3="COLOR   :"+Alltrim(ncolor)
               a7="A—O MODELO :"+Alltrim(campo1)
               a4="CAMV    :"+Alltrim(rank)
               If q1==q2   &&Para las motos

                  If !Empty(lomarca)
                     Insert Into detalle(idcompra, idproducto, descripcion, cant, costo, descu, importe) Values('', '', a5, 0,0,0,0)
                  Endif
                  If !Empty(lomodelo)
                     Insert Into detalle(idcompra, idproducto, descripcion, cant, costo, descu, importe) Values('', '', a6, 0,0,0,0)
                  Endif
                  If !Empty(Alltrim(motor))
                     Insert Into detalle(idcompra, idproducto, descripcion, cant, costo, descu, importe) Values('', '', a1, 0,0,0,0)
                  Endif
                  If !Empty(Alltrim(chasis))
                     Insert Into detalle(idcompra, idproducto, descripcion, cant, costo, descu, importe) Values('', '', a2, 0,0,0,0)
                  Endif
                  If !Empty(Alltrim(ncolor))
                     Insert Into detalle(idcompra, idproducto, descripcion, cant, costo, descu, importe) Values('', '', a3, 0,0,0,0)
                  Endif
                  If !Empty(Alltrim(campo1))
                     Insert Into detalle(idcompra, idproducto, descripcion, cant, costo, descu, importe) Values('', '', a7, 0,0,0,0)
                  Endif
                  If !Empty(Alltrim(rank))
                     Insert Into detalle(idcompra, idproducto, descripcion, cant, costo, descu, importe) Values('', '', a4, 0,0,0,0)
                  Endif
               Else  &&Para los otros productos
                  a1="SERIE  :"+Alltrim(serie)
                  If !Empty(lomarca)
                     Insert Into detalle(idcompra, idproducto, descripcion, cant, costo, descu, importe) Values('', '', a5, 0,0,0,0)
                  Endif
                  If !Empty(lomodelo)
                     Insert Into detalle(idcompra, idproducto, descripcion, cant, costo, descu, importe) Values('', '', a6, 0,0,0,0)
                  Endif
                  If !Empty(Alltrim(serie))
                     Insert Into detalle(idcompra, idproducto, descripcion, cant, costo, descu, importe) Values('', '', a1, 0,0,0,0)
                  Endif
                  If !Empty(Alltrim(chasis))
                     Insert Into detalle(idcompra, idproducto, descripcion, cant, costo, descu, importe) Values('', '', a2, 0,0,0,0)
                  Endif
                  If !Empty(Alltrim(ncolor))
                     Insert Into detalle(idcompra, idproducto, descripcion, cant, costo, descu, importe) Values('', '', a3, 0,0,0,0)
                  Endif
                  If !Empty(Alltrim(campo1))
                     Insert Into detalle(idcompra, idproducto, descripcion, cant, costo, descu, importe) Values('', '', a7, 0,0,0,0)
                  Endif
                  If !Empty(Alltrim(rank))
                     Insert Into detalle(idcompra, idproducto, descripcion, cant, costo, descu, importe) Values('', '', a4, 0,0,0,0)
                  Endif
               Endif
               Select listaser
               Skip
            Enddo
         Endif
      Endif
      *	IF !EMPTY(loNota)
      *	INSERT INTO DETALLE(IDCOMPRA, IDPRODUCTO, DESCRIPCION, CANT, COSTO, DESCU, IMPORTE) VALUES('', '', loNota, 0,0,0,0)
      *	ENDIF

      Select detVenta
      contador=contador+1
      Skip
   Enddo
   Select detalle
   Go Top
   Sum ivaproducto To xv17
   Sum vdesc To totaldescuento
   Sum ivaproducto To ivacobrado
   Go Top
   loean13 = Createobject("FoxBarCode")
   loean13.nbarcodetype = 110 && Code 128
   loean13.nfactor = 1
   loean13.nimageheight = 110 && in pixels
   loean13.nfontsize = 10
   *loEAN13.lFontBold = .T.
   loean13.naligntext = 1
   loean13.cimagetype = Iif(Version(5) > 600, "PNG", "JPG")

   loitfcode = Createobject("FoxBarCode")
   loitfcode.nbarcodetype = 152 && ITF-14
   loitfcode.nbearerbar = 1
   loitfcode.nfactor = 1
   loitfcode.nratio = 3
   loitfcode.nimageheight = 80 && in pixels
   loitfcode.nrotation = 3
   loitfcode.cimagetype = Iif(Version(5) > 600, "PNG", "JPG")

   loinstock = Createobject("FoxBarCode")
   loinstock.nbarcodetype = 110 && Code 128
   loinstock.nfactor = 1
   loinstock.nimageheight = 80 && in pixels
   loinstock.nfontsize = 16
   loinstock.lfontbold = .T.
   loinstock.naligntext = 2
   loinstock.cimagetype = Iif(Version(5) > 600, "PNG", "JPG")



   lccadena="Select * from infoadicional where idventa='"+nidventa+"'"

   lcresult=  SQLExec (handle_conexion_x, lccadena)
   If lcresult= 1
      SQLExec(handle_conexion_x,'IF @@TranCount > 0 COMMIT')

   Else
      SQLExec(handle_conexion_x,'IF @@TranCount > 0 ROLLBACK')
   Endif
   If Reccount("sqlresult")>0
      cname='INFO'
      For i=1 To  Reccount("sqlresult")
         cname='INFO'+Alltrim(Str(i))
         &cname=Alltrim(nombre)+" : "+Alltrim(valor)
         Select sqlresult
         Skip
      Endfor
   Else
      info1=''
      info2=''
      info3=''
      info4=''
      info5=''
      info6=''
      info7=''
      info8=''
      info9=''
   Endif
   lccadena="select claveacceso, fechahora, autorizado, descuen, fpago, hora, idven from cgventac where idventa='"+num_venta+"'"
   lcresult=  SQLExec (handle_conexion_x, lccadena)
   If lcresult= 1
      SQLExec(handle_conexion_x,'IF @@TranCount > 0 COMMIT')

   Else
      SQLExec(handle_conexion_x,'IF @@TranCount > 0 ROLLBACK')
   Endif


   xhora=Alltrim(sqlresult.hora)+"["+Alltrim(sqlresult.idven)+"]"
   xautorizacion=Iif(Isnull(claveacceso),xclaveacceso,claveacceso)
   xfechahora=Iif(Isnull(fechahora),Datetime(),fechahora)
   xv15=descuen

   * AND sqlresult.fpago<>'02'
   If sqlresult.fpago<>'01'
      detfpago='OTROS CON UTILIZACION DEL SISTEMA FINANCIERO'
   Else
      detfpago='OTROS SIN UTILIZACION DEL SISTEMA FINANCIERO'
   Endif
   lccadena="select telefono from cgexped where idexp='"+idclie+"'"
   lcresult=  SQLExec (handle_conexion_x, lccadena)
   If lcresult= 1
      SQLExec(handle_conexion_x,'IF @@TranCount > 0 COMMIT')
   Else
      SQLExec(handle_conexion_x,'IF @@TranCount > 0 ROLLBACK')
   Endif


   xfon=Iif(Isnull(telefono),'',telefono)
   If !Empty(xfon)
      smstelefono='593'+Alltrim(Str(Val(xfon)))
   Else
      smstelefono=''
   Endif
   Select detalle
   If Reccount('detalle')>0
      Go Top
      nombrearchivo=oapp.losign.lcformatfac
      ?nombrearchivo
      ?oapp.losign.lcdocpdfs
      xarchivo=oapp.losign.lcdocpdfs+Alltrim(lcclaveacceso)+".PDF"
      SELECT detalle
      Report Form Alltrim(oapp.losign.lcformatfac) Object Type 10 To File &xarchivo Nodialog
      If lcmail<>oapp.email
         cxmlfile=oapp.losign.lcpathsign+Alltrim(lcclaveacceso)+".XML"
         *enviar por correo
         With _Screen.ofoxypreviewer
            .lsilent=.T.
            .lquietmode = .T.
            .lemailauto     = .T.
            .cemailtype     = "PDF"
            .nemailmode     = 2
            .cemailto       =    lcmail
            .csmtpserver =  oapp.losign.lcsmtpserver  &&"smtp.gmail.com"
            .cemailfrom=oapp.losign.lcmail  &&"facturaselectronicassacfinpro@gmail.com"
            .cemailsubject = "Sacfin Pro" && Aqui va el Asunto del correo
            .cemailbody ='<HTML>'+;
               '<div style="color: blue"><h1>Sacfin Profesional</h1></div>'+;
               '<img src="https://firebasestorage.googleapis.com/v0/b/appsacfin.appspot.com/o/logosApp%2Fsacfin.ico?alt=media&token=6aef4a54-9146-47ae-8d13-0fb1cc959c86"  alt="Logo Sacfin Pro" height="80" width="80">'+;
               '<h5>Estimado:'+Upper(cnombre)+':<br>'+;
               '<h5>Reciba un cordial saludo de '+Upper(oapp.empresa)+'<br>'+;
               '<h5>Adjunto encontrar· su Documento ElectrÛnico N∫ : '+Transform(cdoc)+' con AutorizaciÛn N∫'+Transform(lcclaveacceso)+'<br>'+;
               '<h5>Por los bienes y/o servicios brindados; en formato XML y PDF para su mejor visualizacion,'+;
               'cualquier duda tambien puede descargar el presente documento del portal del SRI </h5></HTML>'
            .nsmtpport      = oapp.losign.lcsmtpport && 465
            .lsmtpusessl    = .T.
            .csmtpusername  =oapp.losign.lcmail  &&"facturaselectronicassacfinpro@gmail.com"
            .csmtppassword  =oapp.losign.lcpassemail &&"Sacfin2018Sacfin2018"
            .lreadreceipt   = .T.
            .lpriority      = .T.
            Try
               .sendemailusingcdo(xarchivo+";"+cxmlfile)  && aqui pongo los archivos adjuntos
               cenviado ='OK'
               TEXT TO lcCadena TEXTMERGE NOSHOW PRETEXT 15
			   		UPDATE CGVENTAC SET IDWSSALES='DESPACHADO' where idventa='<<nidventa>>'
               ENDTEXT

               lcresult=  SQLExec (handle_conexion_x, lccadena)
               If lcresult= 1
                  SQLExec(handle_conexion_x,'IF @@TranCount > 0 COMMIT')

               Else
                  SQLExec(handle_conexion_x,'IF @@TranCount > 0 ROLLBACK')
               Endif

            Catch To loerror
               lcerr = [Error: ] + Alltrim(Str(loerror.ErrorNo)) + ' ' + ;
                  [Mensaje: ] + Alltrim(loerror.Message)
               cenviado = lcerr
            Endtry
         Endwith
      Endif
      *          If !Empty(smstelefono)
      *              lconwhatsapp=oapp.onwhatsapp(smstelefono)
      *              If lconwhatsapp='false'
      *                 Report Form Alltrim(oapp.formatofacturaelectronica) Object Type 10 To File &xarchivo Nodialog
      *                 oapp.verifica ()
      *                 oapp.lodll.enviarmensaje(smstelefono,smsmensaje)
      *                 lores = oapp.lodll.resultado
      *                 Wait Window lores Timeout 0.5
      *
      *                 oapp.verifica()
      *                 oapp.lodll.enviafile(smstelefono,Alltrim(xarchivo))
      *                 lores = oapp.lodll.resultado
      *                 Wait Window lores Timeout 0.5
      *
      *               Endif

      *            Endif
   Else
      *.MsgBox("AtenciÛn", "Factura sin detalles...", 3000, .T.)
   Endif

   loean13 = Null
   loitfcode = Null
   loinstock = Null
Endproc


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
   cvalor=yy+"-"+mm+"-"+dd
   Return(cvalor)
Endfunc
