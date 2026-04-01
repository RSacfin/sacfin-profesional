Parameters loToken, loRuc, losucursal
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
*loToken='LAFINCA'
*loRuc='1205734831001'
*loSucursal='LA MANA'
#Define CRLF		Chr(13) + Chr(10)
*  Demonstrates how to read parts of a Firebase JSON database.

*  This example requires the Chilkat API to have been previously unlocked.
*  See Global Unlock Sample for sample code.

*  This example assumes a JWT authentication token, if required, has been previously obtained.
*  See Get Firebase Access Token from JSON Service Account Private Key for sample code.

*  Load the previously obtained Firebase access token into a string.
loFac = Createobject('Chilkat_9_5_0.FileAccess')
lcAccessToken = loFac.ReadEntireTextFile("tokens/"+loToken+".txt","utf-8")
If (loFac.LastMethodSuccess <> 1) Then
	Messagebox(loFac.LastErrorText)
	Release loFac
	Cancel
Endif
loRest = Createobject('Chilkat_9_5_0.Rest')

*  Make the initial connection (without sending a request yet).
*  Once connected, any number of requests may be sent.  It is not necessary to explicitly
*  call Connect before each request.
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
lcJsonResponse = loRest.FullRequestNoBody("GET","/"+loruc+"/"+loSucursal+".json?shallow=true")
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
i = 0
CREATE CURSOR transferencias(numTrans c(15), idprod c(20), cant n(10,2), pvp1 n(10,5),;
pvp2 n(10,5),;
pvp3 n(10,5),;
pvp4 n(10,5),;
pvp5 n(10,5),;
por1 n(10,5),;
por2 n(10,5),;
por3 n(10,5),;
por4 n(10,5),;
por5 n(10,5),;
idbod c(10),;
fecha d(8),;
costo n(10,2))

Do While i < lnCount
	loPiggyPath.Clear()
	loPiggyPath.Append("/"+loRuc+"/"+loSucursal+"/")
	loPiggyPath.Append(loShallow.NameAt(i))
	loPiggyPath.Append("/.json")
	lcPiggyJson = loRest.FullRequestNoBody("GET",loPiggyPath.GetAsString())
	loTransferencia=loShallow.NameAt(i)
	
	If (loRest.LastMethodSuccess <> 1) Then
		? loRest.LastErrorText
		Release loFac
		Release loRest
		Release loAuthGoogle
		Release loPiggyPath
		Release loShallow
		Release loPiggyData
		Cancel
	Endif
	loPiggyData.Load(lcPiggyJson)
	lnCount_num_transfer = loPiggyData.Size
	contador_transferencias=0
	Do While contador_transferencias<lnCount_num_transfer
   		loProducto=loPiggyData.NameAt(contador_transferencias)
		loSucursalPath.Clear()
		loSucursalPath.Append("/"+loruc+"/"+loSucursal+"/"+loTransferencia+"/")
		loSucursalPath.Append(loPiggyData.NameAt(contador_transferencias))
		loSucursalPath.Append("/.json")
		lcPiggyJson1 = loRest.FullRequestNoBody("GET",loSucursalPath.GetAsString())
		loRegistros.Load(lcPiggyJson1)
		numero_registros = loRegistros.Size
		contador_transferencias=contador_transferencias+1
		contador_registros=0
		
		
		Do While contador_registros<numero_registros
			loProductoPath.Clear()
			loProductoPath.Append("/"+loRuc+"/"+loSucursal+"/"+loTransferencia+"/"+loRegistros.NameAt(contador_registros)+"/")
			loProductoPath.Append(loRegistros.NameAt(contador_registros))
			loProductoPath.Append("/.json")
			lcPiggyJson2 = loRest.FullRequestNoBody("GET",loProductoPath.GetAsString())
			loDatos.Load(lcPiggyJson2)
			numero_datos=loDatos.size
			contador_datos=0
			loNameproducto=loRegistros.NameAt(contador_registros)
			lcPiggyJson2=SUBSTR(ALLTRIM(lcPiggyJson2),2,LEN(ALLTRIM(lcPiggyJson2))-2)
			lcstring = [&loTransferencia,&lcPiggyJson2]
			lcstring = Strtran(lcstring, ",", crlf)+crlf
			Alines(astr, lcstring)
		    SELECT transferencias
			APPEND FROM array astr(1) 
			contador_registros=contador_registros+1
		Enddo
	Enddo
	i = i + 1
ENDDO
Release loFac
Release loRest
Release loAuthGoogle
Release loPiggyPath
Release loShallow
Release loPiggyData
