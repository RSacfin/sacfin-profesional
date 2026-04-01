? GenerateGUID()
FUNCTION GenerateGUID
    LOCAL loObj
    loObj = CREATEOBJECT("Scriptlet.TypeLib")
    * VFP 8.0 and later
    RETURN STREXTRACT(loObj.GUID, "{", "}")
    * Previous versions
    *RETURN CHRTRAN(loObj.GUID, "{}", "")
ENDFUNC