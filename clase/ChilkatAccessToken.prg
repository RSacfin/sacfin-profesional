LOCAL loFac
LOCAL lcJsonKey
LOCAL loGAuth
LOCAL loTlsSock
LOCAL lnSuccess
loFac = CreateObject('Chilkat_9_5_0.FileAccess')
lcJsonKey = loFac.ReadEntireTextFile("qa_data/firebase/firebase-chilkat-firebase-adminsdk-n28n4-1b664ee163.json","utf-8")
IF (loFac.LastMethodSuccess <> 1) THEN
    ? loFac.LastErrorText
    RELEASE loFac
    CANCEL
ENDIF
loGAuth = CreateObject('Chilkat_9_5_0.AuthGoogle')
loGAuth.JsonKey = lcJsonKey

loGAuth.Scope = "https://www.googleapis.com/auth/firebase.database https://www.googleapis.com/auth/userinfo.email"

loGAuth.ExpireNumSeconds = 3600
loGAuth.SubEmailAddress = ""
loTlsSock = CreateObject('Chilkat_9_5_0.Socket')
lnSuccess = loTlsSock.Connect("www.googleapis.com",443,1,5000)
IF (lnSuccess <> 1) THEN
    ? loTlsSock.LastErrorText
    RELEASE loFac
    RELEASE loGAuth
    RELEASE loTlsSock
    CANCEL
ENDIF
lnSuccess = loGAuth.ObtainAccessToken(loTlsSock)
IF (lnSuccess <> 1) THEN
    ? loGAuth.LastErrorText
    RELEASE loFac
    RELEASE loGAuth
    RELEASE loTlsSock
    CANCEL
ENDIF

* Examine the access token:
? "Firebase Access Token: " + loGAuth.AccessToken

* Save the token to a file (or wherever desired).  This token is valid for 1 hour.
loFac.WriteEntireTextFile("qa_data/tokens/firebaseToken.txt",loGAuth.AccessToken,"utf-8",0)

RELEASE loFac
RELEASE loGAuth
RELEASE loTlsSock