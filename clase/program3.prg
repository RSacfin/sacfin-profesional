CLEAR 
LOCAL loJson
LOCAL lcJsonStr
LOCAL lnSuccess
LOCAL loEmployees
LOCAL lnNumEmployees
LOCAL i
LOCAL loEmpObj
loJson = CreateObject('Chilkat_9_5_0.JsonObject')

TEXT TO lcJsonStr TEXTMERGE NOSHOW PRETEXT 15
[{"nombreFantasiaComercial":"FRENOSEGURO LLANTAS-AUTOPARTES-SERVICIOS","tipoEstablecimiento":"MAT","direccionCompleta":"GUAYAS / GUAYAQUIL / TARQUI / AV. JUAN TANCA MARENGO SL 1 Y 2 Y 7TO CALLEJON 18E NO","estado":"ABIERTO","numeroEstablecimiento":"001","matriz":"SI"},{"nombreFantasiaComercial":"FRENOSEGURO","tipoEstablecimiento":"OFI","direccionCompleta":"PICHINCHA / QUITO / LA CONCEPCIÓN / AV. LA PRENSA 346 Y MARIANO ECHEVERRIA","estado":"CERRADO","numeroEstablecimiento":"002","matriz":"NO"},{"nombreFantasiaComercial":"FRENOSEGURO","tipoEstablecimiento":"OFI","direccionCompleta":"GUAYAS / GUAYAQUIL / NUEVE DE OCTUBRE / MACHALA 1200","estado":"CERRADO","numeroEstablecimiento":"003","matriz":"NO"},{"nombreFantasiaComercial":"FRENOSEGURO LLANTAS-AUTOPARTES-SERVICIOS","tipoEstablecimiento":"OFI","direccionCompleta":"GUAYAS / GUAYAQUIL / TARQUI / AV. JUAN TANCA MARENGO SOLAR 3","estado":"ABIERTO","numeroEstablecimiento":"004","matriz":"NO"},{"nombreFantasiaComercial":"FRENOSEGURO LLANTAS-AUTOPARTES-SERVICIOS","tipoEstablecimiento":"OFI","direccionCompleta":"GUAYAS / GUAYAQUIL / NUEVE DE OCTUBRE / MACHALA 1200 Y LUQUE","estado":"ABIERTO","numeroEstablecimiento":"005","matriz":"NO"},{"nombreFantasiaComercial":"CAREXPRESS","tipoEstablecimiento":"OFI","direccionCompleta":"GUAYAS / GUAYAQUIL / TARQUI / AV. DEL BOMBERO S/N Y LEOPOLDO CARRERA","estado":"CERRADO","numeroEstablecimiento":"006","matriz":"NO"},{"nombreFantasiaComercial":"FRENOSEGURO LLANTAS-AUTOPARTES-SERVICIOS","tipoEstablecimiento":"OFI","direccionCompleta":"SANTA ELENA / LA LIBERTAD / LA LIBERTAD / AVDA. 12 S/N Y ELEODORO SOLORZNO-ENRIQUE GALL","estado":"ABIERTO","numeroEstablecimiento":"007","matriz":"NO"},{"nombreFantasiaComercial":"FRENOSEGURO LLANTAS-AUTOPARTES-SERVICIOS","tipoEstablecimiento":"OFI","direccionCompleta":"GUAYAS / GUAYAQUIL / LETAMENDI / PORTETE 3527 Y CALLE NOVENA","estado":"CERRADO","numeroEstablecimiento":"008","matriz":"NO"},{"nombreFantasiaComercial":"FRENOSEGURO LLANTAS-AUTOPARTES-SERVICIOS","tipoEstablecimiento":"OFI","direccionCompleta":"GUAYAS / DURAN / ELOY ALFARO (DURAN) / AV. NICOLAS LAPENTTI S/N Y AUTOPISTA DURAN MILAGRO","estado":"ABIERTO","numeroEstablecimiento":"009","matriz":"NO"},{"nombreFantasiaComercial":"FRENOSEGURO LLANTAS-AUTOPARTES-SERVICIOS","tipoEstablecimiento":"OFI","direccionCompleta":"PICHINCHA / QUITO / CARCELÉN / AV. ELOY ALFARO N 72-346 Y CALLE 40 AVA.","estado":"ABIERTO","numeroEstablecimiento":"010","matriz":"NO"},{"nombreFantasiaComercial":"FRENOSEGURO","tipoEstablecimiento":"OFI","direccionCompleta":"AZUAY / CUENCA / CUENCA / AVENIDA DE LAS AMERICAS S/N Y DEL TORIL","estado":"CERRADO","numeroEstablecimiento":"011","matriz":"NO"},{"nombreFantasiaComercial":"FRENOSEGURO","tipoEstablecimiento":"OFI","direccionCompleta":"PICHINCHA / QUITO / MARISCAL SUCRE / EL CORAZON 299 Y SALCEDO","estado":"CERRADO","numeroEstablecimiento":"012","matriz":"NO"},{"nombreFantasiaComercial":"FRENOSEGURO LLANTAS-AUTOPARTES-SERVICIOS","tipoEstablecimiento":"OFI","direccionCompleta":"GUAYAS / GUAYAQUIL / TARQUI /  SOLAR 1-C","estado":"ABIERTO","numeroEstablecimiento":"013","matriz":"NO"},{"nombreFantasiaComercial":"FRENOSEGURO CIA. LTDA.","tipoEstablecimiento":"OFI","direccionCompleta":"GUAYAS / GUAYAQUIL / TARQUI / AV. CARLOS JULIO AROSEMENA SOLAR 4","estado":"CERRADO","numeroEstablecimiento":"014","matriz":"NO"},{"nombreFantasiaComercial":"FRENOSEGURO LLANTAS-AUTOPARTES-SERVICIOS","tipoEstablecimiento":"OFI","direccionCompleta":"PICHINCHA / QUITO / CHILLOGALLO / AV. MALDONADO 423 Y SUSANA LETOR","estado":"ABIERTO","numeroEstablecimiento":"015","matriz":"NO"},{"nombreFantasiaComercial":"FRENOSEGURO LLANTAS-AUTOPARTES-SERVICIOS","tipoEstablecimiento":"OFI","direccionCompleta":"AZUAY / CUENCA / CUENCA / FEDERICO GONZALEZ SUAREZ 1-43 Y CALLE 40","estado":"CERRADO","numeroEstablecimiento":"016","matriz":"NO"},{"nombreFantasiaComercial":"FRENOSEGURO CIA.LTDA.","tipoEstablecimiento":"OFI","direccionCompleta":"COTOPAXI / LATACUNGA / IGNACIO FLORES (PARQUE FLORES) / AV. UNIDAD NACIONAL 62-100 Y EMILIO SANDOVAL","estado":"CERRADO","numeroEstablecimiento":"017","matriz":"NO"},{"nombreFantasiaComercial":"FRENOSEGURO LLANTAS-AUTOPARTES-SERVICIOS","tipoEstablecimiento":"OFI","direccionCompleta":"GUAYAS / GUAYAQUIL / XIMENA / AV. JOSE VICENTE TRUJILLO SOLAR 4 Y CALLEJON F - AV. DOMINGO COMIN","estado":"ABIERTO","numeroEstablecimiento":"018","matriz":"NO"},{"nombreFantasiaComercial":"FRENOSEGURO LLANTAS-AUTOPARTES-SERVICIOS","tipoEstablecimiento":"OFI","direccionCompleta":"GUAYAS / PLAYAS / GENERAL VILLAMIL (PLAYAS) / AV. PAQUISHA S/N Y AV. SIXTO CHANG","estado":"ABIERTO","numeroEstablecimiento":"019","matriz":"NO"}]
ENDTEXT 
lcJsonArrayStr=lcJsonStr
loSbJson = CreateObject('Chilkat_9_5_0.StringBuilder')
loSbJson.Append('{"establecimientos":')
loSbJson.Append(lcJsonArrayStr)
loSbJson.Append("}")
loJson = CreateObject('Chilkat_9_5_0.JsonObject')
lnSuccess =loJson.Load(loSbJson.GetAsString())
IF (lnSuccess <> 1) THEN
    ? loJson.LastErrorText
    RELEASE loJson
    CANCEL
ENDIF

* Get the "employees" array.
loEmployees = loJson.ArrayOf("establecimientos")
IF (loJson.LastMethodSuccess = 0) THEN
    ? "No se encuentran establecimientos"
    RELEASE loJson
    CANCEL
    RETURN 
ENDIF

* Iterate over each employee, getting the JSON object at each index.
lnNumEmployees = loEmployees.Size
i = 0
DO WHILE i < lnNumEmployees
    loEmpObj = loEmployees.ObjectAt(i)
    ? "Establecimiento[" + ALLTRIM(STR(i)) + "] = " + loEmpObj.StringOf("numeroEstablecimiento") + " " + loEmpObj.StringOf("nombreFantasiaComercial")
    RELEASE loEmpObj
    i = i + 1
ENDDO
 
RELEASE  loJson
RELEASE  lcJsonStr
RELEASE  lnSuccess
RELEASE  loEmployees
RELEASE  lnNumEmployees
RELEASE  i
RELEASE  loEmpObj

 
