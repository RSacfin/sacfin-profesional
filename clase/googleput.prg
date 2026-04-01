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

loPrng = CreateObject('Chilkat_9_5_0.Prng')
lcPushId ='1712302510001' && loPrng.FirebasePushId()


* Vamos a agregar un nuevo cerdo con solo el nombre.

loPigRecord = CreateObject('Chilkat_9_5_0.JsonObject')
loPigRecord.AppendString("usuario","Pazmiño Valencia Richard Oswaldo")
loPigRecord.AppendString("ruc",lcPushId)
loPigRecord.AppendString("razonsocial",'sacfin profesional')
loPigRecord.AppendString("ultimoingreso",DATETIME())
loPigRecord.AppendString("wsri",'F')
loPigRecord.AppendString("factel",'F')
loPigRecord.AppendString("conta",'F')
loPigRecord.AppendString("nomina",'F')
loPigRecord.AppendString("agua",'F')
loPigRecord.AppendString("agricola",'F')
loPigRecord.AppendString("minas",'F')
loPigRecord.AppendString("estado",'F')
loPigRecord.AppendString("telefono",'0969694496')
loPigRecord.AppendString("direccion",'La concordia San carlos')
loPigRecord.AppendString("findemo",DATE()+15)
loPigRecord.AppendString("produccion",'F')
loPigRecord.AppendString("hotel",'F')

loPath = CreateObject('Chilkat_9_5_0.StringBuilder')
loPath.Append("/equipos/")
loPath.Append(lcPushId)
loPath.Append(".json")


* El contenido de la cadena del último argumento aprobado es {"nombre": "William"}
lcJsonResponse = loRest.FullRequestString("PUT",loPath.GetAsString(),loPigRecord.Emit())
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

* Nota: en muchos de los ejemplos de Chilkat, puede notar formas extrañas
* de hacer algo que debería ser más simple y más corto. Por ejemplo,
* construir el camino (arriba) podría haberse escrito de manera diferente,
* con una simple concatenación de cadenas.
* *
* La razón es que los ejemplos de Chilkat están escritos en un
* lenguaje de scripting patentado de "código de ejemplo",
* y luego generado automáticamente a cada una de las diferentes programaciones
* idiomas que ves en example-code.com. La generación del código es
* limitado en lo que puede hacer. Por ejemplo, concatenación de cadenas
* aún no es una característica del lenguaje de script "código de ejemplo" (a partir de mayo de 2016),
* y, por lo tanto, no verá el uso de la cadena de un lenguaje de programación
* operadores de concatenación en cualquier ejemplo.
* *
RELEASE loFac
RELEASE loRest
RELEASE loAuthGoogle
RELEASE loPrng
RELEASE loPigRecord
RELEASE loPath
