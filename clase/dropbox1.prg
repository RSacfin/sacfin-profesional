CLEAR 
LOCAL loRest
LOCAL lnSuccess
LOCAL lnBTls
LOCAL lnPort
LOCAL lnBAutoReconnect
LOCAL loJson
LOCAL loSbRequestBody
LOCAL loSbResponseBody
LOCAL lnRespStatusCode
LOCAL loJsonResponse
LOCAL i
LOCAL lnCount_i
LOCAL lcCursor
LOCAL lnHas_more
LOCAL lcTag
LOCAL lcName
LOCAL lcPath_lower
LOCAL lcPath_display
LOCAL lcId
LOCAL lcClient_modified
LOCAL lcServer_modified
LOCAL lcRev
LOCAL lnSize
LOCAL lcContent_hash

loRest = CreateObject('Chilkat_9_5_0.Rest')

*  URL: https://api.dropboxapi.com/2/files/list_folder
lnBTls = 1
lnPort = 443
lnBAutoReconnect = 1
lnSuccess = loRest.Connect("api.dropboxapi.com",lnPort,lnBTls,lnBAutoReconnect)
IF (lnSuccess <> 1) THEN
    ? "ConnectFailReason: " + STR(loRest.ConnectFailReason)
    ? loRest.LastErrorText
    RELEASE loRest
    CANCEL
ENDIF

*  See the Online Tool for Generating JSON Creation Code
loJson = CreateObject('Chilkat_9_5_0.JsonObject')
loJson.UpdateString("path","/nCloudSacfin/database")
loJson.UpdateBool("recursive",0)
loJson.UpdateBool("include_media_info",0)
loJson.UpdateBool("include_deleted",0)
loJson.UpdateBool("include_has_explicit_shared_members",0)
loJson.UpdateBool("include_mounted_folders",1)

loRest.AddHeader("Authorization","Bearer rv-1zX89iD0AAAAAAAAAAcDc1W-uTEzcZ14aPusXnyAHkBs1VexQqtj-6PJw5d7-")
loRest.AddHeader("Content-Type","application/json")

loSbRequestBody = CreateObject('Chilkat_9_5_0.StringBuilder')
loJson.EmitSb(loSbRequestBody)
loSbResponseBody = CreateObject('Chilkat_9_5_0.StringBuilder')
lnSuccess = loRest.FullRequestSb("POST","/2/files/list_folder",loSbRequestBody,loSbResponseBody)
IF (lnSuccess <> 1) THEN
    ? loRest.LastErrorText
    RELEASE loRest
    RELEASE loJson
    RELEASE loSbRequestBody
    RELEASE loSbResponseBody
    CANCEL
ENDIF

lnRespStatusCode = loRest.ResponseStatusCode
IF (lnRespStatusCode >= 400) THEN
    ? "Response Status Code = " + STR(lnRespStatusCode)
    ? "Response Header:"
    ? loRest.ResponseHeader
    ? "Response Body:"
    ? loSbResponseBody.GetAsString()
    RELEASE loRest
    RELEASE loJson
    RELEASE loSbRequestBody
    RELEASE loSbResponseBody
    CANCEL
ENDIF

loJsonResponse = CreateObject('Chilkat_9_5_0.JsonObject')
loJsonResponse.LoadSb(loSbResponseBody)

*  See the Online Tool for Generating JSON Parse Code

lcCursor = loJsonResponse.StringOf("cursor")
lnHas_more = loJsonResponse.BoolOf("has_more")
i = 0
lnCount_i = loJsonResponse.SizeOfArray("entries")
DO WHILE i < lnCount_i
    loJsonResponse.I = i
    lcTag = loJsonResponse.StringOf('entries[i].".tag"')
    lcName = loJsonResponse.StringOf("entries[i].name")
    lcPath_lower = loJsonResponse.StringOf("entries[i].path_lower")
    lcPath_display = loJsonResponse.StringOf("entries[i].path_display")
    lcId = loJsonResponse.StringOf("entries[i].id")
    lcClient_modified = loJsonResponse.StringOf("entries[i].client_modified")
    lcServer_modified = loJsonResponse.StringOf("entries[i].server_modified")
    lcRev = loJsonResponse.StringOf("entries[i].rev")
    lnSize = loJsonResponse.IntOf("entries[i].size")
    lcContent_hash = loJsonResponse.StringOf("entries[i].content_hash")
    ? "Tipo: "+lcTag 
    ?lcName 
    ?lcPath_lower
    ?lcPath_display
    ?lcId 
    ?lcClient_modified 
    ?lcServer_modified
    ?lcRev 
    ?lnSize 
    ?lcContent_hash
    i = i + 1
ENDDO

RELEASE loRest
RELEASE loJson
RELEASE loSbRequestBody
RELEASE loSbResponseBody
RELEASE loJsonResponse