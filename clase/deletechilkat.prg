LOCAL loFac
LOCAL lcAccessToken
LOCAL loRest
LOCAL lnSuccess
LOCAL loAuthGoogle
LOCAL lcJsonResponse
LOCAL lcJsonKey
LOCAL loGAuth
LOCAL loTlsSock
*  Uses the DELETE method to delete a Firebase record.

*  This example requires the Chilkat API to have been previously unlocked.
*  See Global Unlock Sample for sample code.
loglob = CREATEOBJECT('Chilkat_9_5_0.Global')
lnsuccess = loglob.unlockbundle("CYBCMP.CB1042021_mPzNx4AR6npv")
IF (lnsuccess <> 1) THEN
	oApp.mensajebox(loglob.lasterrortext,"0+16",tastrade_loc)
	RELEASE loglob
	RETURN 
ENDIF

*  This example assumes a JWT authentication token, if required, has been previously obtained.
*  See Get Firebase Access Token from JSON Service Account Private Key for sample code.
*  Load the previously obtained Firebase access token into a string.
loFac = CreateObject('Chilkat_9_5_0.FileAccess')
lcAccessToken = loFac.ReadEntireTextFile("lecturas-bullcay-firebase-adminsdk-d09ua-f4e0854641.json","utf-8")
IF (loFac.LastMethodSuccess <> 1) THEN
	oApp.mensajebox(loFac.lasterrortext,"0+16",tastrade_loc)
    RELEASE loFac
    RETURN 
ENDIF

loGAuth = CreateObject('Chilkat_9_5_0.AuthGoogle')
loGAuth.JsonKey = lcAccessToken 
loGAuth.Scope = "https://www.googleapis.com/auth/firebase.database https://www.googleapis.com/auth/userinfo.email"
loGAuth.ExpireNumSeconds = 3600
loGAuth.SubEmailAddress = ""
loGAuth.AccessToken = lcAccessToken


loTlsSock = CreateObject('Chilkat_9_5_0.Socket')
lnSuccess = loTlsSock.Connect("www.googleapis.com",443,1,5000)

IF (lnSuccess <> 1) THEN
    oApp.mensajebox(loTlsSock.LastErrorText,"0+16",tastrade_loc)
    RELEASE loFac
    RELEASE loGAuth
    RELEASE loTlsSock
    RETURN 
ENDIF

lnSuccess = loGAuth.ObtainAccessToken(loTlsSock)
IF (lnSuccess <> 1) THEN
oApp.mensajebox(loGAuth.LastErrorText,"0+16",tastrade_loc)
    RELEASE loFac
    RELEASE loGAuth
    RELEASE loTlsSock
    RETURN 
ENDIF

*  Examine the access token:
? "Firebase Access Token: " + loGAuth.AccessToken
*  Save the token to a file (or wherever desired).  This token is valid for 1 hour.
loFac.WriteEntireTextFile("firebaseToken.txt",loGAuth.AccessToken,"utf-8",0)
loRest = CreateObject('Chilkat_9_5_0.Rest')
loRest.SetAuthGoogle(loGAuth)
*  Make the initial connection (without sending a request yet).
*  Once connected, any number of requests may be sent.  It is not necessary to explicitly
*  call Connect before each request.
lnSuccess = loRest.Connect("lecturas-bullcay.firebaseio.com",443,1,1)
IF (lnSuccess <> 1) THEN
	oApp.mensajebox(loRest.LastErrorText,"0+16",tastrade_loc)
    RELEASE loFac
    RELEASE loRest
    RETURN 
ENDIF



*  Chilkat's sample data (pig-rescue data) is publicly readable at: https://chilkat.firebaseio.com/.json
*  This data is publicly readable, but not writable.  You'll need to
*  run against your own database..

*  We're going to delete a pig we previously added.  The push ID of that pig was -KI3pT33wKauiMxY4QTB,
*  so the path will be "/pig-rescue/animal/-KI3pT33wKauiMxY4QTB.json"

lcJsonResponse = loRest.FullRequestNoBody("DELETE","/A.json")
IF (loRest.LastMethodSuccess <> 1) THEN
    *  Something happened in the communications (either no request was sent, or no response was received.
    *  (The Chilkat REST API also has lower-level methods where an app can send the request in one call,
    *  and then receive the response in another call.)
    oApp.mensajebox(loRest.LastErrorText,"0+16",tastrade_loc)
    RELEASE loFac
    RELEASE loRest
    RELEASE loGAuth
    RETURN 
ENDIF

*  Check the response status code.   A 200 response status indicates success.
IF (loRest.ResponseStatusCode <> 200) THEN
  *  ? loRest.ResponseStatusText
   * ? lcJsonResponse
   * ? "Failed."
    oApp.mensajebox("El proceso ha fallado...","0+16",tastrade_loc)
    RELEASE loFac
    RELEASE loRest
    RELEASE loGAuth
    RETURN 
ENDIF
oApp.mensajebox("Pproceso realizado correctamente","0+16",tastrade_loc)
RELEASE loFac
RELEASE loRest
RELEASE loAuthGoogle