CLEAR 
LOCAL loFac
LOCAL lcJsonKey
LOCAL loGAuth
LOCAL loTlsSock
LOCAL lnSuccess

* This example requires the Chilkat API to have been previously unlocked.
* See Global Unlock Sample for sample code.
* This example requires the Chilkat API to have been previously unlocked.
* See Global Unlock Sample for sample code.
loglob = Createobject('Chilkat_9_5_0.Global')
	lnsuccess = loglob.unlockbundle("CYBCMP.CB1042021_mPzNx4AR6npv")
	If (lnsuccess <> 1) Then
		posystray.showballoontip("Error al activar el servicio... " +lofac.lasterrortext, tastrade_loc, icono_error, 0)
		Release loglob
		Cancel
	ENDIF
	
	
* First load the JSON key into a string.
loFac = CreateObject('Chilkat_9_5_0.FileAccess')
lcJsonKey = loFac.ReadEntireTextFile("C:\sacfin\tokens\client_secret_479988491269-rqp7897qoj9qbde2eksq85nitgca04ai.apps.googleusercontent.com.json","utf-8")
IF (loFac.LastMethodSuccess <> 1) THEN
    ? loFac.LastErrorText
    RELEASE loFac
    CANCEL
ENDIF
?'hhh'
loGAuth = CreateObject('Chilkat_9_5_0.AuthGoogle')
loGAuth.JsonKey = lcJsonKey

* Choose a scope.
loGAuth.Scope = "https://www.googleapis.com/auth/drive"

* Request an access token that is valid for this many seconds.
loGAuth.ExpireNumSeconds = 3600

* If the application is requesting delegated access:
* The email address of the user for which the application is requesting delegated access,
* then set the email address here. (Otherwise leave it empty.)
loGAuth.SubEmailAddress = ""

* Connect to www.googleapis.com using TLS (TLS 1.2 is the default.)
* The Chilkat socket object is used so that the connection can be established
* through proxies or an SSH tunnel if desired.
loTlsSock = CreateObject('Chilkat_9_5_0.Socket')
lnSuccess = loTlsSock.Connect("www.googleapis.com",443,1,5000)
IF (lnSuccess <> 1) THEN
    ? loTlsSock.LastErrorText
    RELEASE loFac
    RELEASE loGAuth
    RELEASE loTlsSock
    CANCEL
ENDIF
?'qqq'
* Send the request to obtain the access token.
lnSuccess = loGAuth.ObtainAccessToken(loTlsSock)
IF (lnSuccess <> 1) THEN
    ? loGAuth.LastErrorText
    RELEASE loFac
    RELEASE loGAuth
    RELEASE loTlsSock
    CANCEL
ENDIF
?'rrrr'
* Examine the access token:
? "Access Token: " + loGAuth.AccessToken

RELEASE loFac
RELEASE loGAuth
RELEASE loTlsSock