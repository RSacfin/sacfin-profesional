PARAMETERS oRuc
oRuc='0924830995'
LOCAL loXMLHTTP as "MSXML2.XMLHTTP",mirucced,edi,edi2
loXmlHttp = CREATEOBJECT("MSXML2.XMLHTTP")
url='http://rucced.microplussql.com/consultaSRI'
mirucced='rucced='+oRuc
variables = mirucced
WITH loXmlHttp
 .OPEN("POST",url,.F.)
 .setRequestHeader("Content-Type", "application/x-www-form-urlencoded")
 .SEND(variables)
 jsonString=.responseText
ENDWITH
do c:\sacfin\clase\json.prg
TEXT TO cjsonString NOSHOW TEXTMERGE
<<jsonString>>
ENDTEXT
Resp = JSON.Parse(cJSONString)

IF Resp.Success = .F.



ELSE 
?Resp.Consolidado.NumeroRucCed  
?Resp.Consolidado.RazonSocial
?Resp.Consolidado.direccionCompleta
?Resp.Consolidado.nombreComercial
?Resp.Consolidado.obligado
?Resp.Consolidado.actividadContribuyente
?Resp.Consolidado.direccionCompleta
ENDIF 