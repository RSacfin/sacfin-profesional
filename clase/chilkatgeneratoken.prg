PARAMETERS loClavejson
LOCAL loFac
LOCAL lcJsonKey
LOCAL loGAuth
LOCAL loTlsSock
LOCAL lnSuccess
loFac = CreateObject('Chilkat_9_5_0.FileAccess')
lcJsonKey = loFac.ReadEntireTextFile("TOKENS/"+loClavejson+".json","utf-8")
IF (loFac.LastMethodSuccess <> 1) THEN
    *? loFac.LastErrorText
    RELEASE loFac
    RETURN 
ENDIF
loGAuth = CreateObject('Chilkat_9_5_0.AuthGoogle')
loGAuth.JsonKey = lcJsonKey
loGAuth.Scope = "https://www.googleapis.com/auth/firebase.database https://www.googleapis.com/auth/userinfo.email"
loGAuth.ExpireNumSeconds = 3600
loGAuth.SubEmailAddress = ""
loTlsSock = CreateObject('Chilkat_9_5_0.Socket')
lnSuccess = loTlsSock.Connect("www.googleapis.com",443,1,5000)
IF (lnSuccess <> 1) THEN
    RELEASE loFac
    RELEASE loGAuth
    RELEASE loTlsSock
    lcmes="No se pudo conectar a Google API"
   RETURN lcmes
ENDIF
lnSuccess = loGAuth.ObtainAccessToken(loTlsSock)
IF (lnSuccess <> 1) THEN
    ? loGAuth.LastErrorText
    RELEASE loFac
    RELEASE loGAuth
    RELEASE loTlsSock
    lcmes="No se pudo obtener el Token, verifique la hora del sistema"
    RETURN lcMes
ENDIF
lcMes='Ok'
loFac.WriteEntireTextFile("TOKENS/"+loClavejson+".txt",loGAuth.AccessToken,"utf-8",0)
RELEASE loFac
RELEASE loGAuth
RELEASE loTlsSock
RETURN lcmes