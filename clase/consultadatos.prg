*PRUEBAS DLL CONSULTA DE DATOS
CLEAR 
	loDLL = CreateObject("flexdllconsultas.sriapi1")
*!*	?"CONSULTA RUC"
*!*	?lodll.consultasri1("1712302530001")  &&&este metodo puede pasar solo RUC
*!*	?lodll.lcalrazonsocial
*!*	?lodll.ODIRECCION
*!*	?'**********************************************'
*!*	?
*!*	RETURN

*!*	?LODLL.consrilaternativo("0924830995001") &&aqui se puede pasar cedula o ruc devuelve un json 
*!*	?"CONSULTA RUC ALTERNATIVO"
*!*	?lodll.lcalrazonsocial
*!*	?lodll.lcalnombreComercial
*!*	?lodll.lcaldireccioncompleta
*!*	?lodll.lcalobligado
*!*	?lodll.lcalnumerorucced
*!*	?'**********************************************'
*!*	?
*!*	RETURN

*!*	?lodll.cedula("1712302510")
*!*	?"CONSULTA CEDULA"
*!*	?lodll.lcfechanacimiento
*!*	?lodll.LCNOMBRES
*!*	?lodll.lccedula 
*!*	?lodll.lcsexo
*!*	?lodll.lcciudadania
*!*	?lodll.lclugarnacimiento
*!*	?lodll.lcnacionalidad
*!*	?lodll.lcestadocivil
*!*	?lodll.lcestudios
*!*	?lodll.lcprofesion
*!*	?lodll.lcconyuge
*!*	?lodll.lccedulaconyuge
*!*	?lodll.lcfechamatrimonio
*!*	?lodll.lclugarmatrimonio
*!*	?lodll.lcnombrepadre
*!*	?lodll.lcnacionalidadpadre
*!*	?lodll.lccedulapadre
*!*	?lodll.lcnombremadre
*!*	?lodll.lcnacionalidadmadre 
*!*	?lodll.lccedulamadre
*!*	?lodll.lcfechadefuncion  
*!*	?lodll.lclugardefuncion 
*!*	?lodll.lclugarinscripcion 
*!*	?lodll.lcdomicilio
*!*	?lodll.lccalles
*!*	?lodll.lcnumcasa
*!*	?'**********************************************'
*!*	?
*!*	return

?lodll.srirest("1712302510001")
?"CONSULTA RUC ALTERNATIVO"
?STRCONV(lodll.lcalrazonsocial,11)
?lodll.lcActividadEconomicaPrincipal
?lodll.lcEstadoContribuyenteRuc
?lodll.lcRegimen
?lodll.lcAgenteRetencion
?lodll.lcContribuyenteEspecial
?lodll.lcalobligado


