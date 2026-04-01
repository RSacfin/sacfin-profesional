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
LOCAL j
LOCAL lnCount_j
LOCAL lcMetadataName
LOCAL lcMetadataId
LOCAL lcMetadataPath_lower
LOCAL lcMetadataPath_display
LOCAL lnMetadataSharing_infoRead_only
LOCAL lcMetadataSharing_infoParent_shared_folder_id
LOCAL lnMetadataSharing_infoTraverse_only
LOCAL lnMetadataSharing_infoNo_access
LOCAL lcTemplate_id
LOCAL lcName
LOCAL lcValue

loRest = CreateObject('Chilkat_9_5_0.Rest')

*  URL: https://api.dropboxapi.com/2/files/create_folder_v2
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
loJson.UpdateString("path","/nCloudSacfin/Database")
loJson.UpdateBool("autorename",0)

loRest.AddHeader("Authorization","Bearer rv-1zX89iD0AAAAAAAAAAcDc1W-uTEzcZ14aPusXnyAHkBs1VexQqtj-6PJw5d7-")
loRest.AddHeader("Content-Type","application/json")

loSbRequestBody = CreateObject('Chilkat_9_5_0.StringBuilder')
loJson.EmitSb(loSbRequestBody)
loSbResponseBody = CreateObject('Chilkat_9_5_0.StringBuilder')
lnSuccess = loRest.FullRequestSb("POST","/2/files/create_folder_v2",loSbRequestBody,loSbResponseBody)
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

lcMetadataName = loJsonResponse.StringOf("metadata.name")
lcMetadataId = loJsonResponse.StringOf("metadata.id")
lcMetadataPath_lower = loJsonResponse.StringOf("metadata.path_lower")
lcMetadataPath_display = loJsonResponse.StringOf("metadata.path_display")
lnMetadataSharing_infoRead_only = loJsonResponse.BoolOf("metadata.sharing_info.read_only")
lcMetadataSharing_infoParent_shared_folder_id = loJsonResponse.StringOf("metadata.sharing_info.parent_shared_folder_id")
lnMetadataSharing_infoTraverse_only = loJsonResponse.BoolOf("metadata.sharing_info.traverse_only")
lnMetadataSharing_infoNo_access = loJsonResponse.BoolOf("metadata.sharing_info.no_access")
i = 0
lnCount_i = loJsonResponse.SizeOfArray("metadata.property_groups")
DO WHILE i < lnCount_i
    loJsonResponse.I = i
    lcTemplate_id = loJsonResponse.StringOf("metadata.property_groups[i].template_id")
    j = 0
    lnCount_j = loJsonResponse.SizeOfArray("metadata.property_groups[i].fields")
    DO WHILE j < lnCount_j
        loJsonResponse.J = j
        lcName = loJsonResponse.StringOf("metadata.property_groups[i].fields[j].name")
        lcValue = loJsonResponse.StringOf("metadata.property_groups[i].fields[j].value")
        ?lcName 
        ?lcValue 
        j = j + 1
    ENDDO
    i = i + 1
ENDDO

RELEASE loRest
RELEASE loJson
RELEASE loSbRequestBody
RELEASE loSbResponseBody
RELEASE loJsonResponse