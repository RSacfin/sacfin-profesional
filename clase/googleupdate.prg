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


CLEAR 

* Muestra cómo PONER nuevos datos en una base de datos JSON de Firebase.

* Este ejemplo requiere que la API de Chilkat se haya desbloqueado previamente.
* Consulte Muestra de desbloqueo global para ver el código de muestra.

* Este ejemplo supone que se ha obtenido previamente un token de autenticación JWT, si es necesario.
* Consulte Obtener token de acceso de Firebase de la clave privada de la cuenta de servicio JSON para obtener un código de muestra


loGlob = CreateObject('Chilkat_9_5_0.Global')
lnSuccess = loGlob.UnlockBundle("Anything for 30-day trial")
IF (lnSuccess <> 1) THEN
    ? loGlob.LastErrorText
    RELEASE loGlob
    CANCEL
ENDIF


lnStatus = loGlob.UnlockStatus
*  Load the previously obtained Firebase access token into a string.
loFac = CreateObject('Chilkat_9_5_0.FileAccess')
lcAccessToken = loFac.ReadEntireTextFile("firebaseToken.txt","utf-8")
IF (loFac.LastMethodSuccess <> 1) THEN
    ? loFac.LastErrorText
    RELEASE loFac
    CANCEL
ENDIF
loRest = CreateObject('Chilkat_9_5_0.Rest')
*Realice la conexión inicial (sin enviar una solicitud todavía).
* Una vez conectado, se puede enviar cualquier cantidad de solicitudes. No es necesario explícitamente
* llame a Connect antes de cada solicitud.

lnSuccess = loRest.Connect("sacfin.firebaseio.com",443,1,1)
IF (lnSuccess <> 1) THEN
    ? loRest.LastErrorText
    RELEASE loFac
    RELEASE loRest
    CANCEL
ENDIF

loAuthGoogle = CreateObject('Chilkat_9_5_0.AuthGoogle')
loAuthGoogle.AccessToken = lcAccessToken
loRest.SetAuthGoogle(loAuthGoogle)

* Los datos de muestra de Chilkat (datos de rescate de cerdos) se pueden leer públicamente en: https://chilkat.firebaseio.com/.json
* Estos datos se pueden leer públicamente, pero no se pueden escribir. Necesitarás
* Ejecutar contra su propia base de datos.
* Genere una nueva ID de inserción.




loPigNameUpdate = CreateObject('Chilkat_9_5_0.JsonObject')
loPigNameUpdate.AppendString("agricola","Molly III")

*  The string content of the last arg passed is  {"name":"Molly III"}
lcJsonResponse = loRest.FullRequestString("PATCH","/equipos/1716094139001.json",loPigNameUpdate.Emit())


IF (loRest.LastMethodSuccess <> 1) THEN

* Algo sucedió en las comunicaciones (o no se envió ninguna solicitud o no se recibió respuesta.
    * (La API REST de Chilkat también tiene métodos de nivel inferior donde una aplicación puede enviar la solicitud en una sola llamada,
    * y luego recibe la respuesta en otra llamada.)
    ? loRest.LastErrorText
    RELEASE loFac
    RELEASE loRest
    RELEASE loAuthGoogle
    RELEASE loPrng
    RELEASE loPigRecord
    RELEASE loPath
    CANCEL
ENDIF

* Verifique el código de estado de respuesta. Un estado de respuesta 200 indica éxito.
IF (loRest.ResponseStatusCode <> 200) THEN
   
    ? loRest.ResponseStatusText
    ? lcJsonResponse
    ? "Failed."
    
    RELEASE loFac
    RELEASE loRest
    RELEASE loAuthGoogle
    RELEASE loPrng
    RELEASE loPigRecord
    RELEASE loPath
    CANCEL
ENDIF

? lcJsonResponse
? "Success."

RELEASE loFac
RELEASE loRest
RELEASE loAuthGoogle
RELEASE loPrng
RELEASE loPigRecord
RELEASE loPath
