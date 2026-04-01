LOCAL loHttp, lcUrl, lcResponse

* Crear el objeto HTTP
loHttp = CREATEOBJECT("MSXML2.ServerXMLHTTP.6.0")

* URL completa con JSON ya codificado
lcUrl = "http://190.12.150.117:8081/migracion-1/migracion/cabecera_2/%7B%22fechaini%22:%222025-05-27%2000:00:00%22,%22fechafin%22:%222025-05-27%2023:59:59%22,%22codigoturno%22:0%7D"

* Hacer la solicitud GET
loHttp.Open("GET", lcUrl, .F.)
loHttp.setRequestHeader("Content-Type", "application/json")
loHttp.Send()

* Leer la respuesta
lcResponse = loHttp.ResponseText

* Mostrarla o guardarla
? lcResponse
* o guardarla en archivo:
STRTOFILE(lcResponse, "respuesta.json")

RELEASE loHttp
