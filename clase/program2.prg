CLEAR 
LOCAL lnSuccess
LOCAL lcJsonArrayStr
LOCAL loSbJson
LOCAL loJson
LOCAL loJArray
LOCAL loJObjId

* Imagine we want to load this JSON array for parsing:
TEXT TO lcJsonArrayStr TEXTMERGE NOSHOW PRETEXT 15
[{"numeroRuc":"0990006059001","razonSocial":"FRENOSEGURO CIA. LTDA.","estadoContribuyenteRuc":"ACTIVO",
"actividadEconomicaPrincipal":"VENTA AL POR MAYOR DE TODO TIPO DE PARTES, COMPONENTES, SUMINISTROS, HERRAMIENTAS Y ACCESORIOS PARA VEHÍCULOS AUTOMOTORES COMO: 
NEUMÁTICOS (LLANTAS), CÁMARAS DE AIRE PARA NEUMÁTICOS (TUBOS). INCLUYE BUJÍAS, BATERÍAS, EQUIPO DE ILUMINACIÓN PARTES Y PIEZAS ELÉCTRICAS. ","tipoContribuyente":"SOCIEDAD","regimen":"GENERAL",
"categoria":null,"obligadoLlevarContabilidad":"SI","agenteRetencion":"SI","contribuyenteEspecial":"SI",
"informacionFechasContribuyente":{"fechaInicioActividades":"1954-06-03 00:00:00.0",
"fechaCese":"","fechaReinicioActividades":"","fechaActualizacion":"2022-03-08 13:21:06.0"},
"representantesLegales":[{"identificacion":"0904406899","nombre":"AGUILAR MARZO RENATO JUAN MANUEL"},{"identificacion":"0912325032","nombre":"AGUILAR PEREIRA DANIELA MARIA"}],"motivoCancelacionSuspension":null,"contribuyenteFantasma":"NO","transaccionesInexistente":"NO"}]
ENDTEXT 

*lcJsonArrayStr = '[{"id":200},{"id":196}]'

* First wrap it in a JSON object by prepending "{ "array":" and appending "}"
loSbJson = CreateObject('Chilkat_9_5_0.StringBuilder')
loSbJson.Append('{"array":')
loSbJson.Append(lcJsonArrayStr)
loSbJson.Append("}")

loJson = CreateObject('Chilkat_9_5_0.JsonObject')
loJson.Load(loSbJson.GetAsString())

* Now we can get the JSON array
loJArray = loJson.ArrayAt(0)

* Do what you want with the JSON array...
* For example:
loJObjId = loJArray.ObjectAt(0)
? loJObjId.StringOf("numeroRuc")
? loJObjId.StringOf("razonSocial")
? loJObjId.StringOf("estadoContribuyenteRuc")
? loJObjId.StringOf("actividadEconomicaPrincipal")
? loJObjId.StringOf("tipoContribuyente")
? loJObjId.StringOf("regimen")
? loJObjId.StringOf("obligadoLlevarContabilidad")
? loJObjId.StringOf("agenteRetencion")
? loJObjId.StringOf("informacionFechasContribuyente.fechaInicioActividades")
? loJObjId.StringOf("informacionFechasContribuyente.fechaCese")
? loJObjId.StringOf("informacionFechasContribuyente.fechaReinicioActividades")
? loJObjId.StringOf("informacionFechasContribuyente.fechaActualizacion")



lnSuccess = loJson.Load(lcJsonArrayStr)
IF (lnSuccess <> 1) THEN
    ? loJson.LastErrorText
    RELEASE loJson
    CANCEL
ENDIF

* Get the "employees" array.
repLegal = loJson.ArrayOf("representantesLegales")
IF (loJson.LastMethodSuccess = 0) THEN
    ? "No se encuentran representantes legales."
    RELEASE loJson
    CANCEL
ENDIF

* Iterate over each employee, getting the JSON object at each index.
lnNumEmployees = repLegal.Size
i = 0
DO WHILE i < lnNumEmployees
    loEmpObj = repLegal.ObjectAt(i)
    ? "REPRESENTANTE[" + ALLTRIM(STR(i)) + "] = " + loEmpObj.StringOf("identificacion") + " " + loEmpObj.StringOf("nombre")
    RELEASE loEmpObj
    i = i + 1
ENDDO

* Get the "employees" array.
feclegal = loJson.ArrayOf("informacionFechasContribuyente")
IF (loJson.LastMethodSuccess = 0) THEN
    ? "No se encuentran FECHAS DE INICIO."
    RELEASE loJson
    CANCEL
ENDIF





RELEASE repLegal 


RELEASE loJObjId

RELEASE loJArray

RELEASE loSbJson
RELEASE loJson