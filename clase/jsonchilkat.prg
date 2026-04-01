CLEAR 
LOCAL loJson
LOCAL lcJsonStr
LOCAL lnSuccess
LOCAL loEmployees
LOCAL lnNumEmployees
LOCAL i
LOCAL loEmpObj

loJson = CreateObject('Chilkat_9_5_0.JsonObject')

* This is the above JSON with whitespace chars removed (SPACE, TAB, CR, and LF chars).
* The presence of whitespace chars for pretty-printing makes no difference to the Load

* method. 
TEXT TO lcJsonStr  TEXTMERGE NOSHOW PRETEXT 15
[{"numeroRuc":"0990006059001","razonSocial":"FRENOSEGURO CIA. LTDA.","estadoContribuyenteRuc":"ACTIVO","actividadEconomicaPrincipal":"VENTA AL POR MAYOR DE TODO TIPO DE PARTES, COMPONENTES, SUMINISTROS, HERRAMIENTAS Y ACCESORIOS PARA VEHÍCULOS AUTOMOTORES COMO: NEUMÁTICOS (LLANTAS), CÁMARAS DE AIRE PARA NEUMÁTICOS (TUBOS). INCLUYE BUJÍAS, BATERÍAS, EQUIPO DE ILUMINACIÓN PARTES Y PIEZAS ELÉCTRICAS. ","tipoContribuyente":"SOCIEDAD","regimen":"GENERAL","categoria":null,"obligadoLlevarContabilidad":"SI","agenteRetencion":"SI","contribuyenteEspecial":"SI","informacionFechasContribuyente":{"fechaInicioActividades":"1954-06-03 00:00:00.0","fechaCese":"","fechaReinicioActividades":"","fechaActualizacion":"2022-03-08 13:21:06.0"},"representantesLegales":[{"identificacion":"0904406899","nombre":"AGUILAR MARZO RENATO JUAN MANUEL"},{"identificacion":"0912325032","nombre":"AGUILAR PEREIRA DANIELA MARIA"}],"motivoCancelacionSuspension":null,"contribuyenteFantasma":"NO","transaccionesInexistente":"NO"}]
ENDTEXT 

* '{"employees":[{"firstName":"John", "lastName":"Doe"},{"firstName":"Anna", "lastName":"Smith"},{"firstName":"Peter","lastName":"Jones"}]}'

lnSuccess = loJson.Load(lcJsonStr)
IF (lnSuccess <> 1) THEN
    ? loJson.LastErrorText
    RELEASE loJson
    CANCEL
ENDIF

* Get the "employees" array.
loEmployees = loJson.ArrayOf("representantesLegales")
IF (loJson.LastMethodSuccess = 0) THEN
    ? "employees member not found."
    RELEASE loJson
    CANCEL
ENDIF

* Iterate over each employee, getting the JSON object at each index.
lnNumEmployees = loEmployees.Size
i = 0
DO WHILE i < lnNumEmployees
    loEmpObj = loEmployees.ObjectAt(i)
    ? "employee[" + STR(i) + "] = " + loEmpObj.StringOf("identificacion") + " " + loEmpObj.StringOf("nombre")
    RELEASE loEmpObj
    i = i + 1
ENDDO

RELEASE loEmployees

RELEASE loJson
