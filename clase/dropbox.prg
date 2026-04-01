CLEAR 
LOCAL loRest
LOCAL lnBTls
LOCAL lnPort
LOCAL lnBAutoReconnect
LOCAL lnSuccess
LOCAL loJson
LOCAL lcResponseStr
LOCAL loJsonResponse
LOCAL lnNumEntries
LOCAL i
LOCAL loCkdt
LOCAL lnBLocalDateTime
LOCAL loDt

*  This example requires the Chilkat API to have been previously unlocked.
*  See Global Unlock Sample for sample code.

loglob = Createobject('Chilkat_9_5_0.Global')
	lnsuccess = loglob.unlockbundle("CYBCMP.CB1042021_mPzNx4AR6npv")
	If (lnsuccess <> 1) Then
		posystray.showballoontip("Error al activar el servicio... " +lofac.lasterrortext, tastrade_loc, icono_error, 0)
		Release loglob
		Cancel
	ENDIF
	
loRest = CreateObject('Chilkat_9_5_0.Rest')

*  Connect to the www.dropbox.com endpoint.
lnBTls = 1
lnPort = 443
lnBAutoReconnect = 1
lnSuccess = loRest.Connect("api.dropboxapi.com",lnPort,lnBTls,lnBAutoReconnect)
IF (lnSuccess <> 1) THEN
    ? loRest.LastErrorText
    RELEASE loRest
    CANCEL
ENDIF

loRest.AddHeader("Content-Type","application/json")
loRest.AddHeader("Authorization","Bearer rv-1zX89iD0AAAAAAAAAAcDc1W-uTEzcZ14aPusXnyAHkBs1VexQqtj-6PJw5d7-")

loJson = CreateObject('Chilkat_9_5_0.JsonObject')
*  The root folder should be an empty string, not "/"
loJson.AppendString("path","")
loJson.AppendBool("recursive",0)
loJson.AppendBool("include_media_info",0)
loJson.AppendBool("include_deleted",0)
loJson.AppendBool("include_has_explicit_shared_members",0)

lcResponseStr = loRest.FullRequestString("POST","/2/files/list_folder",loJson.Emit())
IF (loRest.LastMethodSuccess <> 1) THEN
    ? loRest.LastErrorText
    RELEASE loRest
    RELEASE loJson
    CANCEL
ENDIF
?"jhjhjhhh"
*  Success is indicated by a 200 response status code.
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
?"qqqqq"
loJsonResponse = CreateObject('Chilkat_9_5_0.JsonObject')
loJsonResponse.Load(lcResponseStr)

loJsonResponse.EmitCompact = 0
? loJsonResponse.Emit()

*  A sample JSON response is shown at the end of this example.
*  The following code iterates over the entries.
lnNumEntries = loJsonResponse.SizeOfArray("entries")
i = 0
DO WHILE i < lnNumEntries
    loJsonResponse.I = i
    ? "----"
    ? "name: " + loJsonResponse.StringOf("entries[i].name")
    ? "path_lower: " + loJsonResponse.StringOf("entries[i].path_lower")
    ? "path_display: " + loJsonResponse.StringOf("entries[i].path_display")
    IF (loJsonResponse.HasMember("entries[i].sharing_info") = 1) THEN
        ? "has sharing_info..."
        ? "read_only: " + loJsonResponse.StringOf("entries[i].sharing_info.read_only")
        ? "shared_folder_id: " + loJsonResponse.StringOf("entries[i].sharing_info.shared_folder_id")
    ENDIF

    IF (loJsonResponse.HasMember("entries[i].client_modified") = 1) THEN
        *  Demonstrate how to parse a date/time:
        loCkdt = CreateObject('Chilkat_9_5_0.CkDateTime')
        lnSuccess = loCkdt.SetFromTimestamp(loJsonResponse.StringOf("entries[i].client_modified"))
        *  The date/time can now be converted to many other formats, or the individual parts
        *  can be accessed.
        lnBLocalDateTime = 1
        loDt = loCkdt.GetDtObj(lnBLocalDateTime)
        ? STR(loDt.Year) + "-" + STR(loDt.Month) + "-" + STR(loDt.Day)
        RELEASE loDt
    ENDIF

    i = i + 1
ENDDO

? "Success."

RELEASE loRest
RELEASE loJson
RELEASE loJsonResponse
RELEASE loCkdt
