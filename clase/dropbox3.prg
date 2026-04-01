CLEAR 
LOCAL loRest
LOCAL lnSuccess
LOCAL lcContent
LOCAL loJson
LOCAL lcResponseStr
LOCAL loJsonResp
LOCAL lnSize
LOCAL lcRev
LOCAL lcClientModified
LOCAL loCkdt
LOCAL lnBLocalTime
LOCAL loDt

*  This example requires the Chilkat API to have been previously unlocked.
*  See Global Unlock Sample for sample code.

*  A Dropbox access token should have been previously obtained.
*  Dropbox access tokens do not expire.
*  See Dropbox Access Token.
loglob = Createobject('Chilkat_9_5_0.Global')
	lnsuccess = loglob.unlockbundle("CYBCMP.CB1042021_mPzNx4AR6npv")
	If (lnsuccess <> 1) Then
		posystray.showballoontip("Error al activar el servicio... " +lofac.lasterrortext, tastrade_loc, icono_error, 0)
		Release loglob
		Cancel
	ENDIF
	
loRest = CreateObject('Chilkat_9_5_0.Rest')

*  Connect to Dropbox
lnSuccess = loRest.Connect("content.dropboxapi.com",443,1,1)
IF (lnSuccess <> 1) THEN
    ? loRest.LastErrorText
    RELEASE loRest
    CANCEL
ENDIF

*  Add request headers.
loRest.AddHeader("Content-Type","application/octet-stream")
loRest.AddHeader("Authorization","Bearer rv-1zX89iD0AAAAAAAAAAcDc1W-uTEzcZ14aPusXnyAHkBs1VexQqtj-6PJw5d7-")

*  The upload "parameters" contained in JSON passed in an HTTP request header.
*  This is the JSON to be added in this example:
*  {
*     "path": "/jack.txt",
*     "mode": "add",
*     "autorename": true,
*     "mute": false
*  }

*  This will be the content of the file created in Dropbox.
lcContent = "Base de Datos"
CFILE="/BDSACFIN/SACFIN.FDB"
loJson = CreateObject('Chilkat_9_5_0.JsonObject')
loJson.AppendString("path",CFILE)
loJson.AppendString("mode","add")
loJson.AppendBool("autorename",1)
loJson.AppendBool("mute",0)
loRest.AddHeader("Dropbox-API-Arg",loJson.Emit())

*  Do the upload.  The URL is https://content.dropboxapi.com/2/files/upload.
*  We already connected to content.dropboxapi.com using TLS (i.e. HTTPS),
*  so now we only need to specify the path "/2/files/upload".

lcResponseStr = loRest.FullRequestString("POST","/2/files/upload",lcContent)
IF (loRest.LastMethodSuccess <> 1) THEN
    ? loRest.LastErrorText
    RELEASE loRest
    RELEASE loJson
    CANCEL
ENDIF

*  When successful, Dropbox responds with a 200 response code.
IF (loRest.ResponseStatusCode <> 200) THEN
    *  Examine the request/response to see what happened.
    ? "response status code = " + STR(loRest.ResponseStatusCode)
    ? "response status text = " + loRest.ResponseStatusText
    ? "response header: " + loRest.ResponseHeader
    ? "response body (if any): " + lcResponseStr
    ? "---"
    ? "LastRequestStartLine: " + loRest.LastRequestStartLine
    ? "LastRequestHeader: " + loRest.LastRequestHeader
    RELEASE loRest
    RELEASE loJson
    CANCEL
ENDIF

? "LastRequestHeader: " + loRest.LastRequestHeader

*  The response is JSON.
loJsonResp = CreateObject('Chilkat_9_5_0.JsonObject')
loJsonResp.EmitCompact = 0
loJsonResp.Load(lcResponseStr)

*  Show the JSON response.
? loJsonResp.Emit()

*  Returns JSON that looks like this:
* {
*   "name": "jack.txt",
*   "path_lower": "/jack.txt",
*   "path_display": "/jack.txt",
*   "id": "id:yqx4-tE_NKAAAAAAAAAAAQ",
*   "client_modified": "2016-06-02T20:42:11Z",
*   "server_modified": "2016-06-02T20:42:11Z",
*   "rev": "8482db15f",
*   "size": 42
* }

*  Sample code to get data from the JSON response:
lnSize = loJsonResp.IntOf("size")
? "size = " + STR(lnSize)

lcRev = loJsonResp.StringOf("rev")
? "rev = " + lcRev

lcClientModified = loJsonResp.StringOf("client_modified")
loCkdt = CreateObject('Chilkat_9_5_0.CkDateTime')
loCkdt.SetFromTimestamp(lcClientModified)
lnBLocalTime = 1
loDt = loCkdt.GetDtObj(lnBLocalTime)
? STR(loDt.Day) + "/" + STR(loDt.Month) + "/" + STR(loDt.Year) + " " + STR(loDt.Hour) + ":" + STR(loDt.Minute)
RELEASE loDt

RELEASE loRest
RELEASE loJson
RELEASE loJsonResp
RELEASE loCkdt