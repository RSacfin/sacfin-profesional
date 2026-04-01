Local loform, lbhaymodal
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
Local cmen
Local loruc
Local lorazon
Local louser
Local lodireccion
Local lofono
Local loprng
Local lcpushid
Local lopigrecord
Local lopath
Local loetiquetaplan
Local loetiquetaplan1
Local lomesg
loruc='1712302510001'
loglob = Createobject('Chilkat_9_5_0.Global')
lnsuccess = loglob.unlockbundle("CYBCMP.CB1042021_mPzNx4AR6npv") &&Anything for 30-day trial
If (lnsuccess <> 1) Then
   oapp.mensajebox("Se termino periodo de prueba DLL Chilkat","0+16",tastrade_loc)
   Release loglob
   *	CANCEL
Else
   lnstatus = loglob.unlockstatus
   *Primero cargue la clave privada JSON de Firebase en una cadena.
   lofac = Createobject('Chilkat_9_5_0.FileAccess')
   lcjsonkey = lofac.readentiretextfile("tokens/me28883e154.json","utf-8")
   If (lofac.lastmethodsuccess <> 1) Then
      oapp.mensajebox("Error cargando clave privada...","0+16",tastrade_loc) && loFac.LastErrorText
      Release lofac
      Thisform.cargasinconexion()
   Else
      logauth = Createobject('Chilkat_9_5_0.AuthGoogle')
      logauth.jsonkey = lcjsonkey
      logauth.scope = "https://www.googleapis.com/auth/firebase.database https://www.googleapis.com/auth/userinfo.email"
      logauth.expirenumseconds = 3600
      logauth.subemailaddress = ""
      lotlssock = Createobject('Chilkat_9_5_0.Socket')
      lnsuccess = lotlssock.Connect("https://oauth2.googleapis.com",443,1,5000)
      If (lnsuccess <> 1) Then
         oapp.mensajebox("Error: al conectarse al servidor Web, revise su conexion a internet  ","0+16",tastrade_loc) && +loTlsSock.LastErrorText)
         Thisform.cargasinconexion()
         Release lofac
         Release logauth
         Release lotlssock
         Return
      Else
         * Enviar la solicitud para obtener el token de acceso.
         lnsuccess = logauth.obtainaccesstoken(lotlssock)
         If (lnsuccess <> 1) Then
            oapp.mensajebox("Error: Al obtener el token de acceso ","0+16",tastrade_loc)&&+loGAuth.LastErrorText)
            Release lofac
            Release logauth
            Release lotlssock
            Thisform._scrolltimer1.Enabled=.T.
            Thisform.timer1.Enabled=.T.
         Else
            *  Examine the access token:
            *? "Firebase Access Token: " + loGAuth.AccessToken
            * Guarde el token en un archivo (o donde lo desee). Este token es válido por 1 hora.
            lofac.writeentiretextfile("tokens/msotes.txt",logauth.accesstoken,"utf-8",0)
            lofac = Createobject('Chilkat_9_5_0.FileAccess')
            lcaccesstoken = lofac.readentiretextfile("tokens/msotes.txt","utf-8")
            If (lofac.lastmethodsuccess <> 1) Then
               oapp.mensajebox("Error al instanciar DLL chilkat","0+16",tastrade_loc)
               * ? loFac.LastErrorText
               Release lofac
            Else
               lorest = Createobject('Chilkat_9_5_0.Rest')
               lnsuccess = lorest.Connect("https://mensual-e8e11-default-rtdb.firebaseio.com",443,1,1)
               If (lnsuccess <> 1) Then
                  oapp.mensajebox("Error en la conexion Inicial REST","0+16",tastrade_loc)
                  Release lofac
                  Release lorest
               Else
                  * Si se requiere autenticación ...
                  loauthgoogle = Createobject('Chilkat_9_5_0.AuthGoogle')
                  loauthgoogle.accesstoken = lcaccesstoken
                  lorest.setauthgoogle(loauthgoogle)

                  *  Chilkat's sample data (pig-rescue data) is publicly readable at: https://sacfin.firebaseio.com/.json
                  *  Let's get the animals with the shallow parameter so we can see how many pigs exist.

                  lcjsonresponse = lorest.fullrequestnobody("GET","/abonados/"+loruc+"/pagado.json?shallow=true")
                  If (lorest.lastmethodsuccess <> 1) Then
                     oapp.mensajebox("Error Obteniendo el Cadena Json del ProjectBucket","0+16",tastrade_loc)
                     Release lofac
                     Release lorest
                     Release loauthgoogle
                  Else
                     If lcjsonresponse<>'null'  &&USUARIO NO REGISTRADO******************************************************************************************
                        lofecha=Strtran(lcjsonresponse,'"','')
                        lofechapago=Ctod(lofecha)
                        lndiavence=Day(Date())
                        lnaniovence=Year(Date())
                        lnmesvence=Month(Date())
                        lndiapago=Day(lofechapago)
                        lnmespago=Month(lofechapago)
                        lnaniopago=Year(lofechapago)
                        If lnmesvence> lnmespago
                           Do Case
                              Case lndiavence>=10
                                * Thisform._scrolltimer1.Enabled=.T.
                                * Thisform.timer1.Enabled=.T.
                                 WAIT WINDOW "moroso"
                           Endcase
                        Else
                           If lnaniovence>lnaniopago
                              Do Case
                                 Case lndiavence<=10
                                 *   Thisform._scrolltimer1.Enabled=.T.
                                 *   Thisform.timer1.Enabled=.T.
                                 WAIT WINDOW "moroso"
                              Endcase
                           Endif


                        Endif

                     Endif ******************************************************************************************************************************************
                  Endif
               Endif
            Endif
         Endif
      Endif
   Endif
Endif
