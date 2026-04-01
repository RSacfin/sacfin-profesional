LOCAL loxml
LOCAL lnsuccess
LOCAL losbstate
loxml = CREATEOBJECT('Chilkat_9_5_0.Xml')
lnsuccess = loxml.loadxmlfile("sri.xml")
CREATE CURSOR websri(identificacion c(13), razonsocial c(100), tipo c(1), fechanacimiento c(10),;
	nacionalidad c(30), ciudad c(70), direccion c(100), email c(100), mensaje  c(50),;
	estadocontribuyente  c(20), modo c(1), numero_ruc c(13), razon_social c(100),;
	nombre_comercial c(100),  estado_contribuyente c(30), obligado c(1),;
	tipo_contribuyente c(30), codigo_ciiu c(10), actividad_economica m)
losbstate = CREATEOBJECT('Chilkat_9_5_0.StringBuilder')
APPEND BLANK
DO WHILE loxml.nextintraversal2(losbstate) <> 0
	DO CASE
		CASE loxml.TAG='identificacion'
			REPLACE identificacion WITH loxml.content
		CASE loxml.TAG='razonsocial'
			REPLACE razonsocial WITH loxml.content
		CASE loxml.TAG='tipo'
			REPLACE tipo WITH loxml.content
		CASE loxml.TAG='fechanacimiento'
			REPLACE fechanacimiento WITH loxml.content
		CASE loxml.TAG='nacionalidad'
			REPLACE nacionalidad WITH loxml.content
		CASE loxml.TAG='ciudad'
			REPLACE ciudad WITH loxml.content
		CASE loxml.TAG='direccion'
			REPLACE direccion WITH loxml.content
		CASE loxml.TAG='email'
			REPLACE email WITH loxml.content
		CASE loxml.TAG='nacionalidad'
			REPLACE nacionalidad WITH loxml.content
		CASE loxml.TAG='mensaje'
			REPLACE mensaje WITH loxml.content
		CASE loxml.TAG='estadoContribuyente'
			REPLACE estadocontribuyente WITH loxml.content
		CASE loxml.TAG='mensaje'
			REPLACE mensaje WITH loxml.content
		CASE loxml.TAG='modo'
			REPLACE modo WITH loxml.content
		CASE loxml.TAG='mensaje'
			REPLACE mensaje WITH loxml.content
	CASE loxml.TAG=UPPER('numero_ruc')
			REPLACE numero_ruc WITH loxml.content
	CASE loxml.TAG=UPPER('razon_social')
			REPLACE razon_social WITH loxml.content
	CASE loxml.TAG=UPPER('obligado')
			REPLACE obligado WITH loxml.content
CASE loxml.TAG=UPPER('nombre_comercial')
			REPLACE nombre_comercial WITH loxml.content
CASE loxml.TAG=UPPER('estado_contribuyente')
			REPLACE estado_contribuyente WITH loxml.content
CASE loxml.TAG=UPPER('tipo_contribuyente')
			REPLACE tipo_contribuyente WITH loxml.content
CASE loxml.TAG=UPPER('codigo_ciiu')
			REPLACE codigo_ciiu WITH loxml.content
CASE loxml.TAG=UPPER('actividad_economica')
			REPLACE actividad_economica WITH loxml.content
	ENDCASE
ENDDO

