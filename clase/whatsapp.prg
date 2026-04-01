LOCAL loHttp
LOCAL lnSuccess
LOCAL loJson
LOCAL loResp
LOCAL loSbResponseBody
LOCAL loJResp
LOCAL lnRespStatusCode
LOCAL lcToken
LOCAL lcExpires_after
LOCAL i
LOCAL lnCount_i
loglob = CREATEOBJECT('Chilkat_9_5_0.Global')
lnsuccess = loglob.unlockbundle("CYBCMP.CB1042021_mPzNx4AR6npv")
IF (lnsuccess <> 1) THEN
	oApp.mensajebox(loglob.lasterrortext,"0+16",tastrade_loc)
	RELEASE loglob
	RETURN 
ENDIF

* This example assumes the Chilkat API to have been previously unlocked.
* See Global Unlock Sample for sample code.

loHttp = CreateObject('Chilkat_9_5_0.Http')

* Implements the following CURL command:

* curl -k -X POST https://your-webapp-hostname:your-webapp-port/v1/users/login \
*   -H 'Content-Type: application/json' \
*   --user 'admin:secret' \
*   -d '{"new_password" : "new-password"}'

loHttp.Login = "admin"
loHttp.Password = "secret"

* The following JSON is sent in the request body.

* {
*   "new_password": "new-password"
* }

loJson = CreateObject('Chilkat_9_5_0.JsonObject')
loJson.UpdateString("1712302510wA","1712302510wA")

loHttp.SetRequestHeader("Content-Type","application/json")

loResp = loHttp.PostJson3("https://your-webapp-hostname:your-webapp-port/v1/users/login","application/json",loJson)
IF (loHttp.LastMethodSuccess = 0) THEN
*    ? loHttp.LastErrorText
    ?"ffftftfty"
    RELEASE loHttp
    RELEASE loJson
    CANCEL
ENDIF

loSbResponseBody = CreateObject('Chilkat_9_5_0.StringBuilder')
loResp.GetBodySb(loSbResponseBody)
loJResp = CreateObject('Chilkat_9_5_0.JsonObject')
loJResp.LoadSb(loSbResponseBody)
loJResp.EmitCompact = 0

? "Response Body:"
? loJResp.Emit()

lnRespStatusCode = loResp.StatusCode
? "Response Status Code = " + STR(lnRespStatusCode)
IF (lnRespStatusCode >= 400) THEN
    ? "Response Header:"
    ? loResp.Header
    ? "Failed."
    RELEASE loResp
    RELEASE loHttp
    RELEASE loJson
    RELEASE loSbResponseBody
    RELEASE loJResp
    CANCEL
ENDIF

RELEASE loResp

* Sample JSON response:
* (Sample code for parsing the JSON response is shown below)

* {
*   "users": [
*     {
*       "token": "eyJhbGciOHlXVCJ9.eyJ1c2VyIjoNTIzMDE2Nn0.mEoF0COaO00Z1cANo",
*       "expires_after": "2018-03-01 15:29:26+00:00"
*     }
*   ]
* }

* Sample code for parsing the JSON response...

i = 0
lnCount_i = loJResp.SizeOfArray("users")
DO WHILE i < lnCount_i
    loJResp.I = i
    lcToken = loJResp.StringOf("users[i].token")
    lcExpires_after = loJResp.StringOf("users[i].expires_after")
    i = i + 1
ENDDO

RELEASE loHttp
RELEASE loJson
RELEASE loSbResponseBody
RELEASE loJResp