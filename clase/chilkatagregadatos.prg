PARAMETERS loToken, loSucursal, loTransferencia,loProducto, locadena, loRuc, loHttps1 
LOCAL loFac
LOCAL lcAccessToken
LOCAL loRest
LOCAL lnSuccess
LOCAL loAuthGoogle
LOCAL loPrng
LOCAL lcPushId
LOCAL loPigRecord
LOCAL loPath
LOCAL lcJsonResponse
loglob = Createobject('Chilkat_9_5_0.Global')
lnsuccess = loglob.unlockbundle("CYBCMP.CB1042021_mPzNx4AR6npv") &&Anything for 30-day trial
If (lnsuccess <> 1) Then
	oapp.mensajebox("Se termino periodo de prueba DLL Chilkat","0+16",tastrade_loc)
	Release loglob
	RETURN
ENDIF 
*  Demonstrates how to PUT new data to a Firebase JSON database.

*  This example requires the Chilkat API to have been previously unlocked.
*  See Global Unlock Sample for sample code.

*  This example assumes a JWT authentication token, if required, has been previously obtained.
*  See Get Firebase Access Token from JSON Service Account Private Key for sample code.

*  Load the previously obtained Firebase access token into a string.

loFac = CreateObject('Chilkat_9_5_0.FileAccess')
lcAccessToken = loFac.ReadEntireTextFile("tokens/"+LOTOKEN+".txt","utf-8")
IF (loFac.LastMethodSuccess <> 1) THEN
	DO chilkatgeneratoken WITH LOTOKEN
	lcAccessToken = loFac.ReadEntireTextFile("tokens/"+LOTOKEN+".txt","utf-8")
	IF (loFac.LastMethodSuccess <> 1) THEN
    lcMessage='Error al leer el Token:'
    RETURN lcMessage
	ENDIF
ENDIF
loRest = CreateObject('Chilkat_9_5_0.Rest')
*  Make the initial connection (without sending a request yet).
*  Once connected, any number of requests may be sent.  It is not necessary to explicitly
*  call Connect before each request.
lnSuccess = loRest.Connect(loHttps1,443,1,1)  &&"https://transferencias-7bee8-default-rtdb.firebaseio.com"
IF (lnSuccess <> 1) THEN
   * MESSAGEBOX(loRest.LastErrorText)
    RELEASE loFac
    RELEASE loRest
    lcMessage='Error al conectarse a la base de datos:'+loHttps1
    RETURN lcMessage
ENDIF
loAuthGoogle = CreateObject('Chilkat_9_5_0.AuthGoogle')
loAuthGoogle.AccessToken = lcAccessToken
loRest.SetAuthGoogle(loAuthGoogle)

*  Chilkat's sample data (pig-rescue data) is publicly readable at: https://chilkat.firebaseio.com/.json
*  This data is publicly readable, but not writable.  You'll need to
*  run against your own database..

*  Generate a new push ID.
loPrng = CreateObject('Chilkat_9_5_0.Prng')
lcPushId = loProducto &&loPrng.FirebasePushId()

*  We're going to add a new pig with just the name.
loPigRecord = CreateObject('Chilkat_9_5_0.JsonObject')
loPigRecord.AppendString(loproducto,locadena)
loPath = CreateObject('Chilkat_9_5_0.StringBuilder')
loPath.Append("/"+loRuc+"/"+loSucursal+"/"+loTransferencia+"/" )
loPath.Append(lcPushId)
loPath.Append(".json")
lcJsonResponse = loRest.FullRequestString("PUT",loPath.GetAsString(),loPigRecord.Emit())
IF (loRest.LastMethodSuccess <> 1) THEN
    *  Something happened in the communications (either no request was sent, or no response was received.
    *  (The Chilkat REST API also has lower-level methods where an app can send the request in one call,
    *  and then receive the response in another call.)
*    MESSAGEBOX( loRest.LastErrorText)
    RELEASE loFac
    RELEASE loRest
    RELEASE loAuthGoogle
    RELEASE loPrng
    RELEASE loPigRecord
    RELEASE loPath
    lcMessage='Fallo el metodo PUT de Firebase'
    RETURN lcMessage
 ENDIF

*  Check the response status code.   A 200 response status indicates success.
IF (loRest.ResponseStatusCode <> 200) THEN
    RELEASE loFac
    RELEASE loRest
    RELEASE loAuthGoogle
    RELEASE loPrng
    RELEASE loPigRecord
    RELEASE loPath
    lcMessage='Status code <> 200'
    RETURN lcMessage
ENDIF
lcMessage="Registro agregado a la Nube..."
RELEASE loFac
RELEASE loRest
RELEASE loAuthGoogle
RELEASE loPrng
RELEASE loPigRecord
RELEASE loPath
RETURN lcMessage