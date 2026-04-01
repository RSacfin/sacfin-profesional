LOCAL lofac
LOCAL lcjsonkey
LOCAL logauth
LOCAL lotlssock
LOCAL lnsuccess
LOCAL lcaccesstoken
LOCAL lorest
LOCAL loauthgoogle
LOCAL lcjsonresponse
LOCAL lopiggypath
LOCAL loshallow
LOCAL lopiggydata
LOCAL lncount
LOCAL i
LOCAL lcpiggyjson

loglob = CREATEOBJECT('Chilkat_9_5_0.Global')
lnsuccess = loglob.unlockbundle("Anything for 30-day trial")
IF (lnsuccess <> 1) THEN
	? lofac.lasterrortext
	RELEASE loglob
ELSE
	lnstatus = loglob.unlockstatus
	lofac = CREATEOBJECT('Chilkat_9_5_0.FileAccess')
	lcjsonkey = lofac.readentiretextfile("sacfin-firebase-adminsdk-xifix-99f5a8ed39.json","utf-8")
	IF (lofac.lastmethodsuccess <> 1) THEN
		? lofac.lasterrortext
		RELEASE lofac
	ELSE
		logauth = CREATEOBJECT('Chilkat_9_5_0.AuthGoogle')
		logauth.jsonkey = lcjsonkey
		logauth.scope = "https://www.googleapis.com/auth/firebase.database https://www.googleapis.com/auth/userinfo.email"
		logauth.expirenumseconds = 3600
		logauth.subemailaddress = ""
		lotlssock = CREATEOBJECT('Chilkat_9_5_0.Socket')
		lnsuccess = lotlssock.CONNECT("https://oauth2.googleapis.com",443,1,5000)
		IF (lnsuccess <> 1) THEN
			MESSAGEBOX("Error: al conectarse al servidor " +lotlssock.lasterrortext)
			RELEASE lofac
			RELEASE logauth
			RELEASE lotlssock
		ELSE

			* Enviar la solicitud para obtener el token de acceso.
			lnsuccess = logauth.obtainaccesstoken(lotlssock)
			IF (lnsuccess <> 1) THEN
				MESSAGEBOX("Error: Al obtener el token de acceso "+logauth.lasterrortext)
				RELEASE lofac
				RELEASE logauth
				RELEASE lotlssock
			ELSE
				lofac = CREATEOBJECT('Chilkat_9_5_0.FileAccess')
				lcaccesstoken = lofac.readentiretextfile("firebaseToken.txt","utf-8")
				IF (lofac.lastmethodsuccess <> 1) THEN
					? lofac.lasterrortext
					RELEASE lofac
				ELSE
					lorest = CREATEOBJECT('Chilkat_9_5_0.Rest')
					lnsuccess = lorest.CONNECT("https://sacfin.firebaseio.com",443,1,1)
					IF (lnsuccess <> 1) THEN
						? "sssss"+lorest.lasterrortext
						RELEASE lofac
						RELEASE lorest
					ELSE
						loauthgoogle = CREATEOBJECT('Chilkat_9_5_0.AuthGoogle')
						loauthgoogle.accesstoken = lcaccesstoken
						lorest.setauthgoogle(loauthgoogle)

						lcjsonresponse = lorest.fullrequestnobody("GET","/equipos.json?shallow=true")
						IF (lorest.lastmethodsuccess <> 1) THEN
							? lorest.lasterrortext
							RELEASE lofac
							RELEASE lorest
							RELEASE loauthgoogle
						ELSE
							lcjsonetiquetas=STRTRAN(lcjsonresponse, '"', '' )
							lcjsonetiquetas=STRTRAN(lcjsonetiquetas, 'true', '' )
							lcjsonetiquetas=STRTRAN(lcjsonetiquetas, '{', '' )
							lcjsonetiquetas=STRTRAN(lcjsonetiquetas, '}', '' )
							lcjsonetiquetas=STRTRAN(lcjsonetiquetas, ':', '' )
							ALINES(laarray, lcjsonetiquetas, 2, ',')

							* Analice la respuesta para que podamos iterar sobre cada cerdo en la base de datos.
							lopiggypath = CREATEOBJECT('Chilkat_9_5_0.StringBuilder')
							loshallow = CREATEOBJECT('Chilkat_9_5_0.JsonObject')
							lopiggydata = CREATEOBJECT('Chilkat_9_5_0.JsonObject')
							loshallow.LOAD(lcjsonresponse)
							lncount = loshallow.SIZE
							i = 0

							CREATE CURSOR equipos(agricola c(1), agua c(1), CONTA c(1),;
								direccion c(150), estado c(1), factel c(1), findemo c(10), hotel c(1),;
								minas c(1), nomina c(1), produccion c(1), razonsocial c(50), ruc c(13), ;
								telefono c(10), ultimoingreso c(20), usuario c(150), wsri c(1))
								
							DO WHILE i < lncount
								*  Get each individual pig's data.
								lopiggypath.CLEAR()
								lopiggypath.APPEND("/equipos/")
								lopiggypath.APPEND(loshallow.nameat(i))
								lopiggypath.APPEND("/.json")
								lcpiggyjson = lorest.fullrequestnobody("GET",lopiggypath.getasstring())
								IF (lorest.lastmethodsuccess <> 1) THEN
									? lorest.lasterrortext
									RELEASE lofac
									RELEASE lorest
									RELEASE loauthgoogle
									RELEASE lopiggypath
									RELEASE loshallow
									RELEASE lopiggydata
									CANCEL
								ENDIF
								lopiggydata.LOAD(lcpiggyjson)
								INSERT INTO equipos(agricola, agua, conta, direccion, estado, factel, findemo, hotel, minas, nomina, produccion, razonsocial, ruc, telefono, ultimoingreso, usuario, wsri) VALUES(;
								lopiggydata.stringof("agricola"),;
								lopiggydata.stringof("agua"),;
								lopiggydata.stringof("conta"),;
								lopiggydata.stringof("direccion"),;
								lopiggydata.stringof("estado"),;
								lopiggydata.stringof("factel"),;
								lopiggydata.stringof("factel"),;
								lopiggydata.stringof("hotel"),;
								lopiggydata.stringof("minas"),;
								lopiggydata.stringof("nomina"),;
								lopiggydata.stringof("produccion"),;
								lopiggydata.stringof("razonsocial"),;
								lopiggydata.stringof("ruc"),;
								lopiggydata.stringof("telefono"),;
								lopiggydata.stringof("ultimoingreso"),;
								lopiggydata.stringof("usuario"),;
								lopiggydata.stringof("wsri"))
								i = i + 1
							ENDDO
							RELEASE lofac
							RELEASE logauth
							RELEASE lotlssock
						ENDIF
					ENDIF
				ENDIF
			ENDIF
		ENDIF
	ENDIF
ENDIF
BROWSE 


