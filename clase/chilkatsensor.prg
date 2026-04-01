Parameters loToken, losucursal, loRuc
Clear
Local lnSuccess
Local loFac
Local lcAccessToken
Local loRest
Local loAuthGoogle
Local lcJsonResponse
Local loPiggyPath
Local loShallow
Local loPiggyData
Local lnCount
Local i
Local lcPiggyJson
#DEFINE CRLF		CHR(13) + CHR(10)
loFac = Createobject('Chilkat_9_5_0.FileAccess')
lcAccessToken = loFac.ReadEntireTextFile("tokens/"+loToken+".txt","utf-8")
If (loFac.LastMethodSuccess <> 1) Then
	Messagebox(loFac.LastErrorText)
	Release loFac
	Cancel
Endif

loRest = Createobject('Chilkat_9_5_0.Rest')
lnSuccess = loRest.Connect("https://transferencias-7bee8-default-rtdb.firebaseio.com",443,1,1)
If (lnSuccess <> 1) Then
	? loRest.LastErrorText
	Release loFac
	Release loRest
	Cancel
Endif

*  If authentication is required...
loAuthGoogle = Createobject('Chilkat_9_5_0.AuthGoogle')
loAuthGoogle.AccessToken = lcAccessToken
loRest.SetAuthGoogle(loAuthGoogle)

*  Chilkat's sample data (pig-rescue data) is publicly readable at: https://chilkat.firebaseio.com/.json

*  Let's get the animals with the shallow parameter so we can see how many pigs exist.
lcJsonResponse = loRest.FullRequestNoBody("GET","/"+LORUC+"/"+LOSUCURSAL+".json?shallow=true")
If (loRest.LastMethodSuccess <> 1) Then
	? loRest.LastErrorText
	Release loFac
	Release loRest
	Release loAuthGoogle
	Cancel
Endif
loPiggyPath = Createobject('Chilkat_9_5_0.StringBuilder')
loProductoPath = Createobject('Chilkat_9_5_0.StringBuilder')
loSucursalPath = Createobject('Chilkat_9_5_0.StringBuilder')
loDatoPath = Createobject('Chilkat_9_5_0.StringBuilder')
loShallow = Createobject('Chilkat_9_5_0.JsonObject')
loPiggyData = Createobject('Chilkat_9_5_0.JsonObject')
loSucursalData = Createobject('Chilkat_9_5_0.JsonObject')
loRegistros = Createobject('Chilkat_9_5_0.JsonObject')
loDatos = Createobject('Chilkat_9_5_0.JsonObject')
loShallow.Load(lcJsonResponse)
lnCount = loShallow.Size
? lnCount 
Release loFac
Release loRest
Release loAuthGoogle
Release loPiggyPath
Release loShallow
Release loPiggyData
