 
*:******************************************************************************
*:
*: Archivo de procedimientoC:\sacfin\clase\UTILITY.PRG
*:
*:	
*:	
*:	
*:	
*:	                                                               
*:
*: Documentado mediante la versión del Asistente para formato de Visual FoxPro  .09
*:******************************************************************************
*:   UTILITY
*:   IsTag
*:   NotYet
*:   FileSize
*:   FormIsObject
*:   OnShutDown

*-- Funciones de utilidad de propósito general independientes de cualquier clase
*-- para un mejor rendimiento y facilidad de acceso

#INCLUDE "CLASE\CLASE.H"

DEFINE CLASS miHeaderCheck AS Header
    lAllChecked = 0
    Caption = "Sel..."
    FontName = "Segoe UI"
    FontSize = 9
    Alignment = 2

PROCEDURE Click
    LOCAL lcAlias, lnRecActual, loCol, loGrid, lcCampo

    loCol  = THIS.Parent
    loGrid = loCol.Parent
    lcAlias = loGrid.RecordSource

    IF EMPTY(lcAlias) OR !USED(lcAlias)
        RETURN
    ENDIF

    * ?? Obtener SOLO el nombre del campo (sin alias)
    lcCampo = THIS.ObtenerNombreCampo(loCol.ControlSource)

    IF EMPTY(lcCampo)
        RETURN
    ENDIF

    SELECT (lcAlias)
    lnRecActual = RECNO()

    * Bloquear pantalla (sin parpadeo)
    IF TYPE("THISFORM") = "O"
        THISFORM.LockScreen = .T.
    ENDIF

    * Alternar estado
    THIS.lAllChecked = IIF(THIS.lAllChecked = 0, 1, 0)

    * ?? ACTUALIZACIÓN MASIVA (SIN ERROR)
    UPDATE (lcAlias) SET &lcCampo = THIS.lAllChecked

    * ?? Ejecutar lógica global (si la tienes por BINDEVENT)
    IF TYPE("THISFORM.ProcesarSeleccionMasiva") = "P"
        THISFORM.ProcesarSeleccionMasiva(THIS.lAllChecked)
    ENDIF

    * Volver al registro original
    IF BETWEEN(lnRecActual, 1, RECCOUNT())
        GO lnRecActual
    ENDIF

    THIS.ActualizarIconoVisual()

    IF TYPE("THISFORM") = "O"
        THISFORM.LockScreen = .F.
    ENDIF

    GO TOP IN (lcAlias)
    loGrid.Refresh()

ENDPROC


PROCEDURE VerificarEstado
    LOCAL lcAlias, loCol, lnTotal, lnMarcados, lcCampo

    loCol = THIS.Parent
    lcAlias = loCol.Parent.RecordSource

    IF EMPTY(lcAlias) OR !USED(lcAlias)
        RETURN
    ENDIF

    lcCampo = THIS.ObtenerNombreCampo(loCol.ControlSource)

    IF EMPTY(lcCampo)
        RETURN
    ENDIF

    SELECT (lcAlias)

    lnTotal = RECCOUNT()

    SELECT COUNT(*) ;
        FROM (lcAlias) ;
        WHERE &lcCampo = 1 ;
        INTO ARRAY laMarcados

    lnMarcados = IIF(_TALLY > 0, laMarcados[1], 0)

    DO CASE
        CASE lnMarcados = 0
            THIS.lAllChecked = 0
        CASE lnMarcados = lnTotal
            THIS.lAllChecked = 1
        OTHERWISE
            THIS.lAllChecked = -1
    ENDCASE

    THIS.ActualizarIconoVisual()
ENDPROC


PROCEDURE ActualizarIconoVisual
    LOCAL lcIcono

    DO CASE
        CASE THIS.lAllChecked = 1
            lcIcono = "..\images\chk1.png"
        CASE THIS.lAllChecked = 0
            lcIcono = "..\images\chk2.png"
        OTHERWISE
            lcIcono = "..\images\chk3.png"
    ENDCASE

    THIS.Picture = lcIcono
ENDPROC


PROCEDURE Init
    THIS.ActualizarIconoVisual()
ENDPROC


* ?? FUNCIÓN CLAVE (NO LA QUITES)
FUNCTION ObtenerNombreCampo(tcSource)
    IF EMPTY(tcSource)
        RETURN ""
    ENDIF

    IF "." $ tcSource
        RETURN SUBSTR(tcSource, AT(".", tcSource) + 1)
    ELSE
        RETURN tcSource
    ENDIF
ENDFUNC

ENDDEFINE


*!*	DEFINE CLASS miHeaderCheck AS Header
*!*	    lAllChecked = 0
*!*	    Caption = "Sel..."
*!*	    FontName = "Segoe UI"
*!*	    FontSize = 9
*!*	    Alignment = 2

*!*	PROCEDURE Click
*!*	    LOCAL lcAlias, lnRecActual, loCol, loGrid, loCheckbox
*!*	    
*!*	    loCol = THIS.Parent
*!*	    loGrid = loCol.Parent
*!*	    lcAlias = loGrid.RecordSource

*!*	    
*!*	    * Referencia al checkbox
*!*	    IF PEMSTATUS(loCol, "check1", 5)
*!*	        loCheckbox = loCol.check1
*!*	    ELSE
*!*	        loCheckbox = loCol.Controls(2) 
*!*	    ENDIF

*!*	    SELECT (lcAlias)
*!*	    lnRecActual = RECNO()

*!*	    * IMPORTANTE: Desactivar el refresco del formulario
*!*	    IF TYPE("THISFORM") = "O"
*!*	        THISFORM.LockScreen = .T.
*!*	    ENDIF
*!*	    
*!*	    THIS.lAllChecked = IIF(THIS.lAllChecked = 0, 1, 0)
*!*	    
*!*	    *--- PROCESO DE DATOS ---

*!*	    SCAN ALL
*!*	        * Usamos REPLACE directamente sobre el alias para asegurar puntería
*!*	        REPLACE (loCol.ControlSource) WITH THIS.lAllChecked IN (lcAlias)
*!*	        
*!*	        * Disparar el evento del checkbox (BINDEVENT)
*!*	        IF VARTYPE(loCheckbox) = "O"
*!*	            loCheckbox.Click()
*!*	        ENDIF
*!*	    ENDSCAN
*!*	    
*!*	    * Volver al registro original
*!*	    IF BETWEEN(lnRecActual, 1, RECCOUNT())
*!*	        GO lnRecActual
*!*	    ENDIF
*!*	    
*!*	    *--- REFRESCO VISUAL AGRESIVO ---
*!*	    THIS.ActualizarIconoVisual()
*!*	    
*!*	    IF TYPE("THISFORM") = "O"
*!*	        THISFORM.LockScreen = .F.
*!*	    ENDIF

*!*	    * TRUCO MAESTRO: Forzar al Grid a "re-mirar" la tabla
*!*	    loGrid.Visible = .T. 
*!*	    loGrid.Refresh()
*!*	    
*!*	    * Si aun así no refresca, obligamos a la columna a redibujarse
*!*	    WITH loCol
*!*	        .Visible = .F.
*!*	        .Visible = .T.
*!*	    ENDWITH
*!*	    
*!*	    DOEVENTS
*!*	ENDPROC
*!*	PROCEDURE VerificarEstado
*!*	    LOCAL lcAlias, loCol, lnTotal, lnMarcados, lnRecActual
*!*	    loCol = THIS.Parent
*!*	    lcAlias = loCol.Parent.RecordSource
*!*	    
*!*	    IF EMPTY(lcAlias) OR !USED(lcAlias)
*!*	        RETURN
*!*	    ENDIF
*!*	    
*!*	    * Contar el total de registros
*!*	    lnTotal = RECCOUNT(lcAlias)
*!*	    
*!*	    * Contar marcados usando SQL para no mover el puntero del registro
*!*	    * Suponiendo que el campo es numérico (1/0) o lógico
*!*	    SELECT COUNT(*) FROM (lcAlias) ;
*!*	        WHERE EVALUATE(loCol.ControlSource) = 1 ;
*!*	        INTO ARRAY laMarcados
*!*	    
*!*	    lnMarcados = IIF(_TALLY > 0, laMarcados[1], 0)
*!*	    
*!*	    * Lógica de iconos
*!*	    DO CASE
*!*	        CASE lnMarcados = 0
*!*	            THIS.lAllChecked = 0
*!*	        CASE lnMarcados = lnTotal
*!*	            THIS.lAllChecked = 1
*!*	        OTHERWISE
*!*	            THIS.lAllChecked = 0 
*!*	    ENDCASE
*!*	    
*!*	    THIS.ActualizarIconoVisual()
*!*	ENDPROC

*!*	    

*!*	    PROCEDURE ActualizarIconoVisual
*!*	        LOCAL lcIcono
*!*	        * Asegúrate de que las rutas a las imágenes sean correctas
*!*	        IF THIS.lAllChecked = 1
*!*	            lcIcono = "..\images\chk1.png"
*!*	        ELSE
*!*	            lcIcono = "..\images\chk2.png"
*!*	        ENDIF
*!*	        
*!*	        THIS.Picture = lcIcono
*!*	    ENDPROC

*!*	    PROCEDURE Init
*!*	        THIS.ActualizarIconoVisual()
*!*	    ENDPROC
*!*	ENDDEFINE



****************************************************************
* CLASE: miHeaderSQL
* Creado para: Ordenamiento, Iconos y Filtros sobre cursores SQL
****************************************************************
DEFINE CLASS miHeaderSQL AS Header
    FontName = "Segoe UI"
    FontSize = 9
    Alignment = 2
    
 PROCEDURE Click
    LOCAL lcField, lcAlias, lcTag, loCol, lcUp, lcDn
    *lcUp = " " + CHR(30) && ?
    *lcDn = " " + CHR(31) && ?
    
	lcUp = " " + CHR(30) && Flecha Arriba estandar
	lcDn = " " + CHR(31) && Flecha Abajo estandar

    
    lcAlias = THIS.Parent.Parent.RecordSource
    lcField = THIS.ObtenerNombreCampo(THIS.Parent.ControlSource)
    
    IF !EMPTY(lcField)
        SELECT (lcAlias)
        lcTag = LEFT(ALLTRIM(lcField), 10)
        
        IF !THIS.ExisteTag(lcTag)
            INDEX ON &lcField TAG &lcTag
        ENDIF
        
	* Limpiar imágenes de todos los headers del Grid
		LOCAL loObj
		FOR EACH loCol IN THIS.Parent.Parent.Columns
		    FOR EACH loObj IN loCol.Objects
		        IF UPPER(loObj.Class) == "MIHEADERSQL"
		            loObj.Picture = "" 
		        ENDIF
		    NEXT
		NEXT

    * Al asignar el Caption, usa esto para asegurar visibilidad:
    
        * Aplicar orden e icono
        THIS.Alignment = 2 && Forzar alineación izquierda para ver el icono
        IF TAG() == UPPER(lcTag) AND !DESCENDING()
            SET ORDER TO &lcTag DESCENDING
			THIS.Picture = "..\images\abajo.png"
        ELSE
            SET ORDER TO &lcTag ASCENDING
            THIS.Picture = "..\images\arriba.png"
        ENDIF
        
        GO TOP
        THIS.Parent.Parent.Refresh()
    ENDIF
ENDPROC





PROCEDURE RightClick
    LOCAL lcField, lcAlias, lcSeleccion, i, lcComando
    lcAlias = THIS.Parent.Parent.RecordSource
    lcField = THIS.ObtenerNombreCampo(THIS.Parent.ControlSource)
    
    IF EMPTY(lcField) OR EMPTY(lcAlias)
     RETURN
    ENDIF

    * 1. Obtener valores únicos (VFP crea el array 'laValores' automáticamente)
    SELECT DISTINCT TRANSFORM(&lcField) FROM (lcAlias) ;
        WHERE !EMPTY(&lcField) ;
        ORDER BY 1 ;
        INTO ARRAY laValores 
    
    * 2. Crear Menú
    DEFINE POPUP menuFiltro SHORTCUT RELATIVE FROM MROW(), MCOL()
    DEFINE BAR 1 OF menuFiltro PROMPT "QUITAR FILTROS" STYLE "B" Picture "..\images\delete16.png"
    DEFINE BAR 2 OF menuFiltro PROMPT "\-" SKIP
    
    * Solo llenamos si el SELECT devolvió datos (_TALLY contiene el número de filas)
    IF _TALLY > 0
        FOR i = 1 TO MIN(ALEN(laValores, 1), 100)
            DEFINE BAR (i + 2) OF menuFiltro PROMPT ALLTRIM(TRANSFORM(laValores[i])) Picture "..\images\exportar16.png"  
        NEXT i
    ENDIF
    
    lcSeleccion = ""
    ON SELECTION POPUP menuFiltro lcSeleccion = PROMPT()
    ACTIVATE POPUP menuFiltro
    
    * 3. Aplicar Filtro con Valor Literal (Quema el valor en el comando)
    SELECT (lcAlias)
    IF lcSeleccion == "QUITAR FILTROS"
        SET FILTER TO
        THIS.ForeColor = _SCREEN.oRibbon.FontColor
        This.backcolor = _SCREEN.oRibbon.BackColor2
        THIS.FontBold = .F.
    ELSE
    IF !EMPTY(lcSeleccion)
        * Convertimos ambos lados a UPPER para evitar fallos por mayúsculas
        lcComando = "UPPER(ALLTRIM(TRANSFORM(" + lcField + "))) == [" + UPPER(ALLTRIM(lcSeleccion)) + "]"
        SET FILTER TO &lcComando
        THIS.ForeColor = RGB(255, 0, 0)
        THIS.FontBold = .T.
    ENDIF
    ENDIF 
    GO TOP
    THIS.Parent.Parent.Refresh()
ENDPROC


    *--- Funciones de Soporte ---
    
    FUNCTION ObtenerNombreCampo(tcSource)
        IF EMPTY(tcSource)
            RETURN ""
        ENDIF
        RETURN ALLTRIM(IIF("." $ tcSource, SUBSTR(tcSource, AT(".", tcSource) + 1), tcSource))
    ENDFUNC

    FUNCTION PrepararValor(tvValue, tcTipo)
        DO CASE
            CASE tcTipo $ "NI"
                RETURN TRANSFORM(tvValue)
            CASE tcTipo == "D"
                RETURN "CTOD(['" + DTOC(tvValue) + "'])"
            CASE tcTipo == "T"
                RETURN "CTOT(['" + TTOC(tvValue) + "'])"
            OTHERWISE
                RETURN "[" + TRANSFORM(tvValue) + "]"
        ENDCASE
    ENDFUNC

    FUNCTION ExisteTag(tcTag)
        LOCAL lnI
        FOR lnI = 1 TO TAGCOUNT()
            IF UPPER(TAG(lnI)) == UPPER(tcTag)
                RETURN .T.
            ENDIF
        ENDFOR
        RETURN .F.
    ENDFUNC
ENDDEFINE

****************************************************************
* FUNCIÓN GLOBAL PARA LLAMAR DESPUÉS DE CARGAR SQL
****************************************************************
FUNCTION IndexarCursorSQL(tcAlias)
    LOCAL i, lcFieldName, lcTagName
    
    IF !USED(tcAlias)
        RETURN .F.
    ENDIF
    
    SELECT (tcAlias)
    * Asegurarnos de que el cursor sea READWRITE
    IF ISREADONLY()
        RETURN .F.
    ENDIF

    AFIELDS(laCampos)
    
    WAIT WINDOW "Indexando columnas..." NOWAIT
    
    FOR i = 1 TO ALEN(laCampos, 1)
        lcFieldName = laCampos[i, 1]
        
        * Evitar campos no indexables (Memo, General, Blob)
        IF !laCampos[i, 2] $ "MGQ" 
            * REGLA DE ORO: El nombre del TAG no puede exceder 10 caracteres.
            * Tomamos los primeros 10 caracteres del nombre del campo.
            lcTagName = LEFT(ALLTRIM(lcFieldName), 10)
            
            TRY
                INDEX ON &lcFieldName TAG &lcTagName
            CATCH
                * Si falla por caracteres especiales en el nombre, lo ignoramos
            ENDTRY
        ENDIF
    NEXT
    
    WAIT CLEAR
    GO TOP
    RETURN .T.
ENDFUNC







*==================================================================
* NOMBRE: fnColorPrecioNuevo
* DEVUELVE: color de fondo para columnas _NUEVO
*==================================================================
FUNCTION fnColorPrecioNuevo(tcCampo)
LOCAL lnNuevo, lnActual
lnNuevo  = EVL(EVALUATE("curPreciosEdit." + tcCampo), 0)
lnActual = EVL(EVALUATE("curPreciosEdit." + STRTRAN(tcCampo, "_NUEVO", "_ACTUAL")), 0)
IF lnNuevo > 0 AND lnActual > 0 AND lnNuevo < lnActual
   RETURN RGB(255,180,100)  && naranja alerta
ELSE
   RETURN RGB(255,255,220)  && amarillo normal
ENDIF
ENDFUNC

*==================================================================
* NOMBRE: fnColorMargen
* DEVUELVE: color de fondo para columnas MARGEN_*
*==================================================================
FUNCTION fnColorMargen(tcCampo)
LOCAL lnMargen
lnMargen = EVL(EVALUATE("curPreciosEdit." + tcCampo), 0)
IF lnMargen < (oApp.utilMinima-1)
   RETURN RGB(255,100,100)  && rojo fuerte
ELSE
   RETURN RGB(220,255,220)  && verde suave
ENDIF
ENDFUNC

FUNCTION CargarPrendas(tcIdVenta)
    TEXT TO lcCadena TEXTMERGE NOSHOW PRETEXT 15
        SELECT A.IDPROD, a.DETALLE, a.CANTIDAD, a.PRENDA
        FROM PRENDAS a
        WHERE a.idventa = '<<tcIdVenta>>'
    ENDTEXT
    oApp.mexecute(lcCadena)
    SELECT * FROM sqlresult INTO CURSOR prendas READWRITE
ENDFUNC
*=====================================================================
* AgregarItemDesdeSQL() ? Copia 1 ítem de sqlresult a detalle
*=====================================================================
FUNCTION AgregarItemDesdeSQL(toReg, toForm)

    LOCAL lcIdVenta, lcIdProducto, lcDescripcion
    LOCAL lnCantidadUnidades, lnCostoUnitario, lnDescuentoPorcentaje
    LOCAL lnIvaPorcentaje, lnIcePorcentaje, lnImporteTotal
    LOCAL lcPresentacion, lnUnidadesPorBul, lnUnidadesPorDisp
    LOCAL lnCajasVendidas, lcExptxt, lnPvp1, lnVtot
    LOCAL lnVIva, lnPvp2, lnPvp3, lnPvp4, lnPvp5
    LOCAL lnPCosto, lnTcosto, lcTserie, lnVIce, lnVdesc
    LOCAL lcIdCuenta, lcNCuenta, lcCtaCosto, lcCtaVenta
    LOCAL lnPvp6, lnDeducible, lnPvpSinIva, lnIvaProducto
    LOCAL lcMarca, lcIdBod, lnIdGrupo, lcCampo1
    LOCAL lnTieneLote, lcNota, lnTieneReceta
    LOCAL lcLote, lnTipoPromo, lcCodRegalo, lcDesRegalo
    LOCAL lnDescuentoPromo, lnCantPromo, lnMontoPromo
    LOCAL ldInicioPromo, ldFinPromo, lnTopePromo, lnPercha
    LOCAL lnFactor, lnTasa, lcIdSec, lcAuxiliar, lcCodCanal
    LOCAL lnReglasPrecio, lcCaracteristica, lcBrochure
    LOCAL lcListaPrecio

    *--- 1. DATOS BÁSICOS DEL PRODUCTO
    lcIdVenta      = toReg.idventa
    lcIdProducto   = toReg.idprod
    lcDescripcion  = toReg.descripcion

    *--- 2. CANTIDAD EN UNIDADES (según presentación)
    DO CASE
        CASE toReg.tpbul $ 'PU'  && 'P' o 'U'
            lnCantidadUnidades = toReg.cant
        CASE toReg.tpbul = 'D'
            lnCantidadUnidades = toReg.cant / IIF(toReg.udisp > 0, toReg.udisp, 1)
        CASE toReg.tpbul = 'B'
            lnCantidadUnidades = toReg.cant / IIF(toReg.unbul > 0, toReg.unbul, 1)
        OTHERWISE
            lnCantidadUnidades = toReg.cant
    ENDCASE

    *--- 3. PRECIOS Y DESCUENTOS
    lnCostoUnitario     = toReg.costo
    lnDescuentoPorcentaje = ROUND(toReg.descu, 2)
    lnIvaPorcentaje     = toReg.iva
    lnIcePorcentaje     = toReg.ice
    lnImporteTotal      = toReg.importe
    lcPresentacion      = toReg.tpbul
    lnUnidadesPorBul    = toReg.unbul
    lnUnidadesPorDisp   = toReg.udisp
    lnCajasVendidas     = toReg.cantx
    lcExptxt            = IIF(ISNULL(toReg.exptxt), '', toReg.exptxt)
    lnPvp1              = toReg.pvp1
    lnVtot              = toReg.vtot

    *--- 4. IMPUESTOS Y TOTALES
    lnVIva              = toReg.v_iva
    lnPvp2              = toReg.pvp2
    lnPvp3              = toReg.pvp3
    lnPvp4              = toReg.pvp4
    lnPvp5              = toReg.pvp5
    lnPCosto            = toReg.pcosto
    lnTcosto            = toReg.tcosto
    lcTserie            = toReg.tserie
    lnVIce              = toReg.v_ice
    lnVdesc             = toReg.vdesc
    lcIdCuenta          = toReg.idcuenta
    lcNCuenta           = toReg.ncuenta
    lcCtaCosto          = toReg.ctacosto
    lcCtaVenta          = toReg.ctaventa

    *--- 5. CAMPOS ESPECIALES
    lnTieneLote         = IIF(ISNULL(toReg.tlote), 0, toReg.tlote)
    lnPvp6              = IIF(ISNULL(toReg.pvp6), lnCostoUnitario, toReg.pvp6)
    lnDeducible         = IIF(ISNULL(toReg.deducible), 0, toReg.deducible)
    lnPvpSinIva         = IIF(ISNULL(toReg.pvpsiniva), 0, toReg.pvpsiniva)
    lnIvaProducto       = IIF(ISNULL(toReg.ivaproducto), 0, toReg.ivaproducto)
    lcMarca             = IIF(ISNULL(toReg.marca), '', toReg.marca)
    lcIdBod             = IIF(ISNULL(toReg.idbod), '001', toReg.idbod)
    lnIdGrupo           = IIF(oapp.Source = 1, ;
                             IIF(ISNULL(toReg.campo5), '', toReg.campo5), ;
                             IIF(ISNULL(toReg.campo5), 0, VAL(toReg.campo5)))
    lcCampo1            = IIF(ISNULL(toReg.campo6), '', toReg.campo6)

    lcNota              = IIF(ISNULL(toReg.Nota), '', toReg.Nota)
    lnTieneReceta       = IIF(ISNULL(toReg.treceta), 0, toReg.treceta)

    *--- 6. PROMOCIONES
    lcLote              = IIF(ISNULL(toReg.lote), '', toReg.lote)
    lnTipoPromo         = IIF(ISNULL(toReg.tipopromo), 0, toReg.tipopromo)
    lcCodRegalo         = IIF(ISNULL(toReg.codregalo), '', toReg.codregalo)
    lcDesRegalo         = IIF(ISNULL(toReg.desregalo), '', toReg.desregalo)
    lnDescuentoPromo    = IIF(ISNULL(toReg.descupromo), 0, toReg.descupromo)
    lnCantPromo         = IIF(ISNULL(toReg.promocant), 0, toReg.promocant)
    lnMontoPromo        = IIF(ISNULL(toReg.promomonto), 0, toReg.promomonto)
    ldInicioPromo       = IIF(ISNULL(toReg.iniciopromo), DATE(), toReg.iniciopromo)
    ldFinPromo          = IIF(ISNULL(toReg.finpromo), DATE(), toReg.finpromo)
    lnTopePromo         = IIF(ISNULL(toReg.topepromo), 0, toReg.topepromo)
    lnPercha            = IIF(ISNULL(toReg.percha), 0, toReg.percha)
    lnFactor            = IIF(ISNULL(toReg.factor), 1, toReg.factor)
    lnTasa              = IIF(ISNULL(toReg.tasa), 0, toReg.tasa)
    lcIdSec             = toForm.lnregistros+1
    lcAuxiliar          = IIF(ISNULL(toReg.AUXILIAR), lcIdProducto, toReg.AUXILIAR)
    lcCodCanal          = IIF(ISNULL(toReg.CODIGOCANAL), '', toReg.CODIGOCANAL)
    lnReglasPrecio      = IIF(ISNULL(toReg.REGLASPRECIO), 1, toReg.REGLASPRECIO)
    lcCaracteristica    = IIF(ISNULL(toReg.CARACTERISTICA), '', toReg.CARACTERISTICA)
    lcBrochure          = IIF(ISNULL(toReg.BROCHURE), '', toReg.BROCHURE)
    toForm.lnregistros=toForm.lnregistros+1
    *--- 7. AJUSTE PARA FACTURAS ANTIGUAS (IVA)
    IF toForm.text21.ribbontextbox1.Value < CTOD('24/01/2015')
        lnIvaProducto = lnIvaProducto * lnCantidadUnidades
    ENDIF

    *--- 8. LISTA DE PRECIOS
    lcListaPrecio = IIF(ISNULL(toReg.lista), ALLTRIM(STR(toForm.inprec)), toReg.lista)
    lcListaPrecio = IIF(EMPTY(lcListaPrecio),ALLTRIM(STR(toForm.inprec)),lcListaPrecio)

    *--- 9. INSERTAR EN EL CURSOR DETALLE
    SELECT detalle
    APPEND BLANK

    REPLACE ;
        idcompra        WITH lcIdVenta,;
        idproducto      WITH lcIdProducto,;
        descripcion     WITH lcDescripcion,;
        cant            WITH lnCantidadUnidades,;
        costo           WITH lnCostoUnitario,;
        descu           WITH lnDescuentoPorcentaje,;
        iva             WITH lnIvaPorcentaje,;
        ice             WITH lnIcePorcentaje,;
        importe         WITH lnImporteTotal,;
        tpbul           WITH lcPresentacion,;
        unbul           WITH lnUnidadesPorBul,;
        udisp           WITH lnUnidadesPorDisp,;
        cantx           WITH lnCajasVendidas,;
        exptxt          WITH lcExptxt,;
        pvp1            WITH lnPvp1,;
        vtot            WITH lnVtot,;
        v_iva           WITH lnVIva,;
        deducible       WITH lnDeducible,;
        burb            WITH toForm.burbuja,;
        lista           WITH lcListaPrecio,;
        pvp2            WITH lnPvp2,;
        pvp3            WITH lnPvp3,;
        pvp4            WITH lnPvp4,;
        pvp5            WITH lnPvp5,;
        pcosto          WITH lnPCosto,;
        tcosto          WITH lnTcosto,;
        tserie          WITH lcTserie,;
        v_ice           WITH lnVIce,;
        vdesc           WITH lnVdesc,;
        idcuenta        WITH lcIdCuenta,;
        ncuenta         WITH lcNCuenta,;
        ctacosto        WITH lcCtaCosto,;
        ctaventa        WITH lcCtaVenta,;
        pvp6            WITH lnPvp6,;
        pvpprod         WITH lnPvp6 * lnCajasVendidas,;
        pvpsiniva       WITH lnPvpSinIva,;
        ivaproducto     WITH lnIvaProducto,;
        marca           WITH lcMarca,;
        idbod           WITH lcIdBod,;
        idgrupo         WITH lnIdGrupo,;
        campo1          WITH lcCampo1,;
        tlote           WITH lnTieneLote,;
        Nota            WITH lcNota,;
        treceta         WITH lnTieneReceta,;
        lote            WITH lcLote,;
        tipopromo       WITH lnTipoPromo,;
        codregalo       WITH lcCodRegalo,;
        desregalo       WITH lcDesRegalo,;
        descupromo      WITH lnDescuentoPromo,;
        promocant       WITH lnCantPromo,;
        promomonto      WITH lnMontoPromo,;
        iniciopromo     WITH IIF(oapp.Source = 1, ldInicioPromo, CTOD(ldInicioPromo)),;
        finpromo        WITH IIF(oapp.Source = 1, ldFinPromo, CTOD(ldFinPromo)),;
        topepromo       WITH lnTopePromo,;
        percha          WITH lnPercha,;
        factor          WITH lnFactor,;
        tasa            WITH lnTasa,;
        idsec           WITH lcIdSec,;
        AUXILIAR        WITH lcAuxiliar,;
        CODIGOCANAL     WITH lcCodCanal,;
        REGLASPRECIO    WITH lnReglasPrecio,;
        CARACTERISTICA  WITH lcCaracteristica,;
        BROCHURE        WITH lcBrochure

    *--- 10. RECALCULAR TOTALES INCREMENTALES
    toForm.calinterno(RECCOUNT())  && ¡IMPORTANTE!

ENDFUNC

*=====================================================================
* CalcularValores()
* AHORA INCLUYE: descuento adicional del cliente (txtdescadicional)
*=====================================================================
*=====================================================================
* SISTEMA DE FACTURACIÓN - CÁLCULOS UNIFICADOS
* Autor: Tú + Grok
* Fecha: 02/11/2025
* Versión: FINAL - 100% consistente
*=====================================================================

*=====================================================================
* 1. CalcularValores() ? ÚNICA FUNCIÓN DE CÁLCULO
*=====================================================================
FUNCTION CalcularValores(toForm, tnValorDesc, tcIdprod, tcCantidad, tnPrecioSinIVA, tnIVAProd, tnXIVA, ;
                         tnPrecioConIVA, tnSubtotal, tnSubtotalCosto, tnTotal, tnDesc, tnXice)

    LOCAL lnTasaIVA, llNoCalcularIVA
    LOCAL lnDescProducto, lnDescAdicional, lnPrecioConDescuentos

    *--- 1. Tiket sin IVA?
    llNoCalcularIVA = (oApp.ivaTiket = 1) AND (toForm.csri = '99')

    *--- 2. Tasa IVA
    lnTasaIVA = toForm.tasaiva

    *--- 3. Combo5 = 'P' ? precio mínimo
    IF toForm.combo5.Value = 'P'
        tnValorDesc = 0.01
    ENDIF
    
    *--- 4. DESCUENTOS: producto + cliente
    lnDescProducto  = toForm.text5.Value / 100
    lnDescAdicional = toForm.txtdescadicional.Value / 100
    lnPrecioConDescuentos = tnValorDesc * (1 - lnDescProducto) * (1 - lnDescAdicional)
   
    IF llNoCalcularIVA
        tnPrecioSinIVA = IIF(toForm.desglosaiva, ;
                            lnPrecioConDescuentos, ;
                            lnPrecioConDescuentos / (1 + lnTasaIVA/100))
        tnIVAProd      = 0
        tnXIVA         = 0
        tnPrecioConIVA = tnPrecioSinIVA
        tnXice		   = 0
    ELSE
        tnXice = calculaIce(tcIdprod,tcCantidad,1)
    *--- 5. CÁLCULO CON/SIN IVA
        tnPrecioSinIVA = IIF(toForm.desglosaiva, ;
                            lnPrecioConDescuentos, ;
                            lnPrecioConDescuentos / (1 + lnTasaIVA/100))
        
      *  tnPrecioSinIVA = tnPrecioSinIVA + tnXice   &&&valor base producto + ICE 
                            
        tnIVAProd      = ROUND((tnPrecioSinIVA + tnXice) * (lnTasaIVA/100), 6)
        tnXIVA         = tnIVAProd * tcCantidad
        tnPrecioConIVA = tnPrecioSinIVA * (1 + lnTasaIVA/100)

    ENDIF

    *--- 6. Subtotales
    tnSubtotal      = ROUND((tnPrecioSinIVA + tnXice) * tcCantidad, 4)
    tnSubtotalCosto = ROUND(toForm.pcosto * tcCantidad, 4)
    tnTotal         = ROUND(tnSubtotal  + tnXiva, 4)

    *--- 7. Descuento total
    tnDesc = tnValorDesc * (lnDescProducto + lnDescAdicional - lnDescProducto * lnDescAdicional)

ENDFUNC

*============================================================
FUNCTION IngresarSeries(toForm)
*============================================================
LOCAL llContinue, loGetInvoice
DO FORM tseries NAME loGetInvoice LINKED WITH toForm.text3.Value, toForm.text1.Value, 'DV'
llContinue = loGetInvoice.iRetVal
IF !llContinue
    loGetInvoice.Release()
    oapp.mensajebox("No se ha ingresado la serie de un producto... no puede continuar", "0+16", tastrade_loc)
    RETURN .F.
ENDIF

SELECT * FROM dseries WHERE selecciona = 1 INTO CURSOR seriesi
IF RECCOUNT('seriesi') = 0
    loGetInvoice.Release()
    oapp.mensajebox("No se ha ingresado la serie de un producto... no puede continuar", "0+16", tastrade_loc)
    toForm.text1.SetFocus()
    RETURN .F.
ENDIF

SELECT seriesi
SCAN
    IF !BuscaSerie(ALLTRIM(toForm.text1.Value), serie)
        SELECT series
        APPEND BLANK
        REPLACE idprod WITH ALLTRIM(toForm.text1.Value), nserie WITH seriesi.serie
    ENDIF
ENDSCAN

loGetInvoice.Release()
RETURN .T.

*============================================================
FUNCTION BuscaSerie(tcProd, tcSerie)
*============================================================
SELECT series
LOCATE FOR ALLTRIM(idprod) == tcProd AND nserie = tcSerie
RETURN FOUND()

*============================================================
FUNCTION ObtenerLote(tcProd)
*============================================================
LOCAL lcSQL, lcLote
lcSQL = "EXEC FindsaldosLote @Idprod = '" + tcProd + "'"
oapp.mexecute(lcSQL)
lcLote = IIF(RECCOUNT('sqlresult') > 0, sqlresult.lote, '')
RETURN lcLote

*============================================================
FUNCTION ObtenerFactorUnidad(toForm)
*============================================================
LOCAL lnFac
IF toForm.combo5.Value <> 'P'
    TEXT TO lcSQL TEXTMERGE NOSHOW
    SELECT DISTINCT r.UNIDAD, r.FACTOR, r.PVP
    FROM FRACCIONAMIENTO r
    WHERE IDPROD='<<ALLTRIM(toForm.text1.Value)>>'
    ORDER BY FACTOR DESC
    ENDTEXT
    oapp.mexecute(lcSQL)
    IF RECCOUNT('sqlresult') > 0
        toForm.combo5.Value = sqlresult.unidad
        lnFac = sqlresult.factor
    ELSE
        toForm.combo5.Value = 'UND'
        lnFac = 1
    ENDIF
ELSE
    lnFac = 1
ENDIF
RETURN lnFac

*============================================================
FUNCTION ObtenerNotasAdicionales(tcProd)
*============================================================
LOCAL lcNota
TEXT TO lcSQL TEXTMERGE NOSHOW
SELECT nombre, valor FROM DETADICIONAL WHERE idprod='<<tcProd>>'
ENDTEXT
oapp.mexecute(lcSQL)
lcNota = ""
IF RECCOUNT('sqlresult') > 0
    SELECT sqlresult
    SCAN
        lcNota = lcNota + ALLTRIM(valor) + CHR(13) + CHR(10)
    ENDSCAN
ENDIF
RETURN lcNota


*============================================================
FUNCTION AgregarDetalle(toForm, tnSubtotal, tnXIVA, tnXice, tnTotal, tnDesc, ;
                        tnSubtotalCosto, tnFac, tcLote, tcNota, ;
                        tnPrecioSinIVA, tnPrecioConIVA, tnIdRequiere, ;
                        tcListaPrecio)
*============================================================
    LOCAL lcAlias
    lcAlias = toForm.namealias + '.dbf'
    SELECT (lcAlias)
    toForm.lockScreen=.t.
    toForm.idrequiere = IIF(VARTYPE(tnIdRequiere)='N', tnIdRequiere, tnIdRequiere)
    tcListaPrecio = IIF(VARTYPE(tcListaPrecio)='C', ALLTRIM(tcListaPrecio), '')

    IF oapp.acprod = 0
        LOCATE FOR ALLTRIM(idproducto) == ALLTRIM(toForm.text1.Value)
        IF FOUND()
            =ActualizarRegistroExistente(toForm, tnSubtotal, tnXIVA, tnXice, tnTotal, tnDesc, ;
                                          tnSubtotalCosto, tnFac, tnPrecioConIVA, tcListaPrecio)
        ELSE
            =InsertarNuevoRegistro(toForm, tnSubtotal, tnXIVA, tnXice, tnTotal, tnDesc, ;
                                   tnSubtotalCosto, tnFac, tcLote, tcNota, ;
                                   tnPrecioSinIVA, tnPrecioConIVA, tcListaPrecio)
        ENDIF
    ELSE
        SELECT detalle
        IF toForm.combo5.Value <> 'P'
            =InsertarNuevoRegistro(toForm, tnSubtotal, tnXIVA,tnXice,  tnTotal, tnDesc, ;
                                   tnSubtotalCosto, tnFac, tcLote, tcNota, ;
                                   tnPrecioSinIVA, tnPrecioConIVA, tcListaPrecio)
        ELSE
            LOCATE FOR ALLTRIM(idproducto) == ALLTRIM(toForm.text1.Value) AND tpbul='P'
            IF FOUND()
                =ActualizarRegistroExistente(toForm, tnSubtotal, tnXIVA, tnXice, tnTotal, tnDesc, ;
                                              tnSubtotalCosto, tnFac, tnPrecioConIVA, tcListaPrecio)
            ELSE
                =InsertarNuevoRegistro(toForm, tnSubtotal, tnXIVA, tnXice, tnTotal, tnDesc, ;
                                       tnSubtotalCosto, tnFac, tcLote, tcNota, ;
                                       tnPrecioSinIVA, tnPrecioConIVA, tcListaPrecio)
            ENDIF
        ENDIF
    ENDIF

    toForm.COMMAND2.enabled = .F.
    toForm.text1.enabled = .t.
    toForm.text3.enabled = .F.
    toForm.text4.enabled = .F.
    toForm.text5.enabled = .F.
    =SetTimerFocus(toForm, "text1")

    COUNT TO toForm.burbuja FOR !DELETED()
    toForm.lockScreen=.f.
   
*============================================================
FUNCTION InsertarNuevoRegistro(toForm, tnSubtotal, tnXIVA, tnXice, tnTotal, tnDesc, ;
                               tnSubtotalCosto, tnFac, tcLote, tcNota, ;
                               tnPrecioSinIVA, tnPrecioConIVA, tcListaPrecio)
*============================================================
LOCAL tcDescripcion

IF toForm.combo5.Value='P'
    tcDescripcion = ALLTRIM(toForm.text2.Value) + IIF(toForm.masdetalle=0, '', " ["+toForm.despres+"]") + ' [Promocion]'
ELSE
    tcDescripcion = ALLTRIM(toForm.text2.Value) + IIF(toForm.masdetalle=0, '', " ["+toForm.despres+"]")
ENDIF

APPEND BLANK

REPLACE ;
    idproducto WITH toForm.text1.Value, ;
    descripcion WITH tcDescripcion, ;
    cant WITH toForm.text3.Value, ;
    costo WITH IIF(toForm.combo5.Value='P',0.01,toForm.text4.Value), ;
    descu WITH IIF(toForm.combo5.Value='P',0,toForm.text5.Value), ;
    importe WITH IIF(toForm.combo5.Value='P',0.01,tnSubtotal), ;
    idcuenta WITH toForm.ctainv, ;
    ncuenta WITH toForm.dctainv, ;
    iva WITH toForm.niva, ;
    ice WITH toForm.nice, ;
    v_iva WITH IIF(toForm.combo5.Value='P',0,ROUND(tnXIVA,2)), ;
    v_ice WITH tnXice, ;
    vtot WITH IIF(toForm.combo5.Value='P',0.01,tnTotal), ;
    vdesc WITH IIF(toForm.combo5.Value='P',0,tnDesc), ;
    tserie WITH toForm.tserie, ;
    pcosto WITH toForm.pcosto, ;
    tcosto WITH tnSubtotalCosto, ;
    ctacosto WITH toForm.ctacosto, ;
    nctacosto WITH toForm.nctacosto, ;
    ctaventa WITH toForm.ctavent, ;
    nctaventa WITH toForm.dctavent, ;
    esservi WITH toForm.esservice, ;
    tpbul WITH toForm.combo5.Value, ;
    unbul WITH toForm.unxbul, ;
    udisp WITH toForm.unxdisp, ;
    cantx WITH toForm.text3.Value/tnFac, ;
    pvp1 WITH IIF(toForm.pvp1=0,toForm.text4.Value,toForm.pvp1), ;
    pvp2 WITH toForm.pvp2, ;
    pvp3 WITH toForm.pvp3, ;
    pvp4 WITH toForm.pvp4, ;
    pvp5 WITH toForm.pvp5, ;
    pvp6 WITH toForm.pvp6, ;
    pvpprod WITH (toForm.text3.Value/tnFac)*toForm.pvp6, ;
    exptxt WITH toForm.combo5.Value, ;
    burb WITH toForm.burbuja, ;
    deducible WITH toForm.txdeducible, ;
    lista WITH tcListaPrecio, ;  && AQUÍ SE GUARDA LA LISTA DE LA REGLA
    creal WITH IIF(toForm.desglosaiva=.F., tnPrecioConIVA, tnPrecioSinIVA), ;
    serie WITH toForm.cfoto, ;
    pvpsiniva WITH tnPrecioSinIVA, ;
    ivaproducto WITH tnXIVA, ;
    marca WITH toForm.marca, ;
    idbod WITH toForm.text34.Value, ;
    idmarca WITH toForm.idmarca, ;
    reporte WITH toForm.reporte, ;
    idgrupo WITH toForm.grupo, ;
    campo1 WITH toForm.tipoproducto, ;
    foto WITH toForm.cfoto, ;
    tlote WITH toForm.tlote, ;
    NOTA WITH tcNota, ;
    descu1 WITH toForm.descu1, ;
    descu2 WITH toForm.descu2, ;
    descu3 WITH toForm.descu3, ;
    descu4 WITH toForm.descu4, ;
    descu5 WITH toForm.descu5, ;
    descu6 WITH toForm.descu6, ;
    medcontinuo WITH toForm.medcontinuo, ;
    metodopvpventa WITH toForm.metodopvpventa, ;
    cantpromo WITH toForm.cantpromo, ;
    cantvendido WITH toForm.cantvendido, ;
    consumido WITH toForm.productosconsumidos, ;
    treceta WITH toForm.treceta, ;
    lote WITH tcLote, ;
    tipopromo WITH toForm.tipopromo, ;
    codregalo WITH toForm.codregalo, ;
    desregalo WITH toForm.desregalo, ;
    descupromo WITH toForm.descupromo, ;
    promocant WITH toForm.promocant, ;
    promomonto WITH toForm.promomonto, ;
    iniciopromo WITH toForm.iniciopromocion, ;
    finpromo WITH toForm.finpromocion, ;
    topepromo WITH toForm.tope, ;
    idpromo WITH toForm.idpromo, ;
    percha WITH toForm.percha, ;
    cantregalo WITH toForm.cantregalo, ;
    factor WITH tnFac, ;
    descproducto WITH toForm.descprod, ;
    tasa WITH toForm.tasaiva, ;
    auxiliar WITH toForm.codigoauxiliar, ;
    codigocanal WITH toForm.codigocanal, ;
    promo WITH toForm.espromo, ;
    idrequiere WITH toForm.idrequiere, ;
    REGLASPRECIO WITH toForm.REGLASPRECIO, ;
    CARACTERISTICA WITH toForm.CARACTERISTICAS, ;
    BROCHURE WITH toForm.BROCHURE, ;
    NOTEDIT WITH IIF(toForm.combo5.Value='P',1,0), ;
    idsec WITH toForm.lnregistros+1

toForm.lnregistros = toForm.lnregistros + 1
toForm.calinterno(RECCOUNT())

    

*============================================================
FUNCTION ActualizarRegistroExistente(toForm, tnSubtotal, tnXIVA, tnXice, tnTotal, tnDesc, ;
                                     tnSubtotalCosto, tnFac, tnPrecioConIVA, tcListaPrecio)
*============================================================
REPLACE ;
    cant WITH IIF(toForm.combo5.Value='P',toForm.text3.Value,cant + toForm.text3.Value), ;
    importe WITH importe + tnSubtotal, ;
    v_iva WITH v_iva + tnXIVA, ;
    v_ice WITH v_ice + tnXice, ;
    vtot WITH vtot + tnTotal, ;
    vdesc WITH vdesc + tnDesc, ;
    cantx WITH cantx + (toForm.text3.Value/tnFac), ;
    tcosto WITH tcosto + tnSubtotalCosto, ;
    pvpprod WITH pvpprod + ((toForm.text3.Value/tnFac)*toForm.pvp6), ;
    ivaproducto WITH ivaproducto + tnXIVA, ;
    lista WITH tcListaPrecio  && ACTUALIZA LA LISTA DE PRECIO
    
    
*============================================================
FUNCTION ActualizarTotales(toForm, tnValorRealPVP, tnTotal)
*============================================================



SELECT detalle
COUNT TO xcount FOR !DELETED()
SUM vtot TO tnTotal
SUM vdesc TO toForm.text8.Value
SUM ivaproducto TO toForm.text10.Value
SUM v_ice TO toForm.text11.Value
SUM tcosto TO toForm.text36.Value
SUM pvpsiniva*cant TO toForm.text37.Value FOR v_iva = 0
SUM pvpsiniva*cant TO toForm.text38.Value FOR v_iva > 0
SUM pvpsiniva*cant TO toForm.text39.Value FOR esservi = 0
SUM pvpsiniva*cant TO toForm.text40.Value FOR esservi = 1
SUM pvpsiniva*cant TO toForm.text49.Value FOR deducible = 1
SUM pvpprod*cantx TO tnValorRealPVP

WITH toForm
    .text49.Value = ROUND(.text49.Value, 3)
    .text7.Value  = ROUND(.text7.Value + .text8.Value, 4)
    .text8.Value  = ROUND(.text8.Value, 4)
    .text9.Value  = ROUND(.text7.Value - .text8.Value, 4)
    .text10.Value = ROUND(.text10.Value, 4)
    .text11.Value = ROUND(.text11.Value, 4)
    .text37.Value = ROUND(.text37.Value, 4)
    .text38.Value = ROUND(.text38.Value, 4)
    .text39.Value = ROUND(.text39.Value, 4)
    .text40.Value = ROUND(.text40.Value, 4)
    .text12.Value = .text37.Value + .text38.Value + .text10.Value + .text11.Value
    .text14.Value = .text12.Value + .text13.Value
    .text16.Value = .text14.Value - .text15.Value
    .text18.Value = ROUND(tnTotal, 2)
    .text61.Value = tnValorRealPVP - .text18.Value
    .text64.Value = (.text18.Value - .text10.Value) - .text36.Value
    .visortotal1.label2.caption=TRANSFORM(ROUND(tnTotal, 2), "$ 999,999,999.99")     
    .visortotal1.label3.caption= "PVP Normal: " + TRANSFORM(tnValorRealPVP, "999,999.99") + ;
               " | Precio " + UPPER(oapp.namehandle) + ": " + TRANSFORM(tnTotal, "999,999.99")+" | Items: " + TRANSFORM(.burbuja)

ENDWITH



FUNCTION ActualizarTotalesIncremental(toForm, ;
    tnDiffImporte, tnDiffVdesc, tnDiffIVAProd, tnDiffV_ice, tnDiffTcosto, tnDiffVtot, ;
    tnV_iva, tnEsservi, tnDeducible, tnValorRealPVP)

LOCAL lnPvpNormal, lnCostoTotal, lnMargenBruto, lnPorcMargen, lnItemCount, lcAlias
LOCAL lnTotalBaseReal, lnTotalIvaReal   && <-- NUEVAS VARIABLES LOCALES

WITH toForm
    *--- 1. ACTUALIZAR TOTALES INCREMENTALES (TU LÓGICA ORIGINAL)
    .text7.Value = .text7.Value + tnDiffImporte
    .text8.Value = .text8.Value + tnDiffVdesc
    .text11.Value = .text11.Value + tnDiffV_ice
    .text36.Value = .text36.Value + tnDiffTcosto
    .text37.Value = .text37.Value + IIF(tnV_iva = 0, tnDiffImporte, 0)
    .text38.Value = .text38.Value + IIF(tnV_iva > 0, tnDiffImporte, 0)
    .text39.Value = .text39.Value + IIF(tnEsservi = 0, tnDiffImporte, 0)
    .text40.Value = .text40.Value + IIF(tnEsservi = 1, tnDiffImporte, 0)
    .text49.Value = .text49.Value + IIF(tnDeducible = 1, tnDiffImporte, 0)
    .text12.Value = .text37.Value + .text38.Value + .text10.Value + .text11.Value
    .text14.Value = .text12.Value + .text13.Value
    .text16.Value = .text14.Value - .text15.Value
    .text18.Value = .text18.Value + tnDiffVtot

    *==================================================================
    * AQUÍ SOLO AGREGO EL RECÁLCULO REAL DE BASE E IVA (sin tocar nada más)
    *==================================================================
    lnTotalBaseReal = 0
    lnTotalIvaReal  = 0
    lcAlias = ALIAS()

    IF USED("detalle")
        SELECT detalle
        SUM importe, ivaproducto TO lnTotalBaseReal, lnTotalIvaReal
    ENDIF

    IF !EMPTY(lcAlias)
        SELECT (lcAlias)
    ENDIF

    *--- ASIGNAR LOS VALORES REALES ACUMULADOS (esto es lo que faltaba)
    .text9.Value  = ROUND(lnTotalBaseReal, 2)    && Base imponible real
    .text10.Value = ROUND(lnTotalIvaReal, 2)     && IVA real

    *==================================================================
    * 2. OBTENER PVP NORMAL, COSTO TOTAL Y MARGEN (TU CÓDIGO 100% INTACTO)
    *==================================================================
    lnPvpNormal = 0
    lnCostoTotal = 0
    lnMargenBruto = 0
    lnPorcMargen = 0
    lnItemCount = 0

    IF USED("detalle")
        SELECT detalle
        SCAN
            LOCAL lnCalculoPVP, lnCalculoCosto, lntasa
            *--- PVP Normal (con o sin IVA)
            IF toForm.desglosaiva
                lntasa = IIF(NVL(tasa, 0) = 0, 1, 1 + (NVL(tasa, 0) / 100))
                lnCalculoPVP = (NVL(costo, 0) * NVL(cantx, 0)) * lntasa
            ELSE
                lnCalculoPVP = NVL(costo, 0) * NVL(cantx, 0)
            ENDIF
            *--- Costo Real
            lnCalculoCosto = NVL(pcosto, 0) * NVL(cantx, 0)
            *--- Acumular
            lnPvpNormal = lnPvpNormal + lnCalculoPVP
            lnCostoTotal = lnCostoTotal + lnCalculoCosto
            lnItemCount = lnItemCount + 1
        ENDSCAN
    ENDIF

    *--- Restaurar alias
    IF !EMPTY(lcAlias)
        SELECT (lcAlias)
    ENDIF

    *--- 3. CALCULAR MARGEN BRUTO Y % DE UTILIDAD
    lnMargenBruto = lnPvpNormal - lnCostoTotal
    lnPorcMargen = IIF(lnPvpNormal > 0, ROUND((lnMargenBruto / lnPvpNormal) * 100, 2), 0)

    *--- 4. ASIGNAR A CONTROLES
    .text61.Value = .text61.Value + (lnPvpNormal - tnDiffVtot)
    .text64.Value = ROUND(lnMargenBruto ,2)
    .text66.Value = lnPorcMargen

    *--- 5. VISOR TOTAL (mejorado)
    .visortotal1.label2.caption = TRANSFORM(ROUND(.text18.Value, 2), "$ 999,999,999.99")
    .visortotal1.label3.caption = ;
        "PVP Normal: " + TRANSFORM(ROUND(lnPvpNormal, 2), "999,999.99") + ;
        " | Precio: " + UPPER(oapp.namehandle)+" | "+ TRANSFORM(ROUND(.text18.Value, 2), "999,999.99") + ;
        " | Items: " + TRANSFORM(lnItemCount)
        
       
ENDWITH
ENDFUNC

*============================================================
FUNCTION LimpiarCamposEntrada(toForm)
*============================================================
WITH toForm
    .text1.Value = ''
    .text2.Value = ''
    .text3.Value = 0
    .text4.Value = 0
    .text5.Value = 0
    .text6.Value = 0
    .pedidoinicial = 0
    .inprec = VAL(.label50.Caption)
    .espromo = 0
   * .idrequiere = 0
    .combo5.value='U'
    .grid1.refresh()
ENDWITH

*============================================================
FUNCTION SetTimerFocus(toForm, tcControl)
*============================================================
WITH toForm.timer3
    .Tag = tcControl
    .Interval = 10
    .Enabled = .T.
ENDWITH

*============================================================
FUNCTION GuardarBackupXML()
*============================================================
TRY
    =CURSORTOXML("DETALLE", "lcXML", 1, 8, 0, "BACKUP.XSD")
    =STRTOFILE(lcXML, "BACKUP.XML")
CATCH
ENDTRY


**************
***********
FUNCTION GenerarReporteFlexiblePlus
LPARAMETERS ;
    tcCursor, ;
    taTotales, ;
    taFilasTD, ;
    taColumnasTD, ;
    taValoresTD, ;
    taFuncionesTD, ;
    taFiltrosTD, ;
    tcNombreArchivo, ;
    tcTitulo, ;
    tlIncluirReporte, ;
    tlIncluirTD, ;
    tlIncluirGrafico, ;
    tnTipoGrafico  && NUEVO PARÁMETRO

*-- === VARIABLES LOCALES ===
LOCAL lnI, lnFila, lnCols, lcCampo, lcTipo, lcValor, lcFormula
LOCAL loExcel, loLibro, loHojaDatos, loHojaReporte, loHojaTD, loChart
LOCAL loPivot, loCache, loField, loRango
LOCAL laEstruct[1,6]

*-- === PARÁMETROS ===
tlIncluirReporte = IIF(TYPE('tlIncluirReporte') = 'L', tlIncluirReporte, .T.)
tlIncluirTD      = IIF(TYPE('tlIncluirTD') = 'L', tlIncluirTD, .T.)
tlIncluirGrafico = IIF(TYPE('tlIncluirGrafico') = 'L', tlIncluirGrafico, .F.)
tnTipoGrafico    = IIF(TYPE('tnTipoGrafico') = 'N', tnTipoGrafico, 51)  && Barras por defecto

*-- Validar tipo de gráfico
IF NOT INLIST(tnTipoGrafico, 51, 4, 5, 1, -4169)
    tnTipoGrafico = 51  && Fallback a barras
ENDIF

*-- === VALIDACIONES ===
IF !USED(tcCursor)
    MESSAGEBOX("Cursor no existe: " + tcCursor, 16, "Error")
    RETURN .F.
ENDIF

*-- Normalizar arreglos
IF TYPE('taTotales[1]') <> 'C'
    DIMENSION taTotales[1]
    taTotales[1] = ""
ENDIF
IF TYPE('taFilasTD[1]') <> 'C'
    DIMENSION taFilasTD[1]
    taFilasTD[1] = ""
ENDIF
IF TYPE('taColumnasTD[1]') <> 'C'
    DIMENSION taColumnasTD[1]
    taColumnasTD[1] = ""
ENDIF
IF TYPE('taValoresTD[1]') <> 'C'
    DIMENSION taValoresTD[1]
    taValoresTD[1] = ""
ENDIF
IF TYPE('taFiltrosTD[1]') <> 'C'
    DIMENSION taFiltrosTD[1]
    taFiltrosTD[1] = ""
ENDIF

*-- Normalizar taFuncionesTD
IF TYPE('taFuncionesTD[1]') <> 'N'
    DIMENSION taFuncionesTD[ALEN(taValoresTD)]
    FOR lnI = 1 TO ALEN(taFuncionesTD)
        taFuncionesTD[lnI] = -4157  && SUMA por defecto
    ENDFOR
ENDIF

IF EMPTY(tcTitulo)
    tcTitulo = "REPORTE"
ENDIF

*-- === RUTA Y ARCHIVO ===
LOCAL lcRuta, tcArchivo
lcRuta = GETENV("USERPROFILE") + "\Documents\Reportes sacfin\"
IF !DIRECTORY(lcRuta)
    MD (lcRuta)
ENDIF

IF EMPTY(tcNombreArchivo)
    tcNombreArchivo = "Reporte_" + DTOC(DATE()) + "_" + STRTRAN(TIME(), ":", "-") + ".xlsx"
    tcNombreArchivo = STRTRAN(tcNombreArchivo, "/", "-")
ELSE
    IF ATC(".", tcNombreArchivo) = 0
        tcNombreArchivo = tcNombreArchivo + ".xlsx"
    ENDIF
ENDIF

tcArchivo = lcRuta + tcNombreArchivo
LOCAL lnCont, lcBase, lcExt
lcBase = SUBSTR(tcNombreArchivo, 1, ATC(".", tcNombreArchivo)-1)
lcExt  = SUBSTR(tcNombreArchivo, ATC(".", tcNombreArchivo))
lnCont = 1
DO WHILE FILE(tcArchivo)
    tcArchivo = lcRuta + lcBase + "_" + TRANSFORM(lnCont) + lcExt
    lnCont = lnCont + 1
ENDDO

*-- === EXCEL ===
loExcel = CREATEOBJECT("Excel.Application")
loLibro = loExcel.Workbooks.Add()
loExcel.Visible = .T.
loExcel.DisplayAlerts = .F.
loExcel.WindowState = 1  && MAXIMIZADO

lnCols = FCOUNT(tcCursor)
AFIELDS(laEstruct, tcCursor)

*-- === LIMPIAR HOJAS DE GRÁFICO EXISTENTES ===
LOCAL lnSheetCount, lnJ
lnSheetCount = loLibro.Charts.Count
FOR lnJ = lnSheetCount TO 1 STEP -1
    TRY
        loLibro.Charts(lnJ).Delete()
    CATCH
    ENDTRY
ENDFOR
DOEvents

*-- === HOJA 1: DATOS ===
loHojaDatos = loLibro.Worksheets(1)
loHojaDatos.Name = "Datos"

FOR lnI = 1 TO lnCols
    lcCampo = FIELD(lnI, tcCursor)
    loHojaDatos.Cells(1, lnI).Value = ALLTRIM(lcCampo)  && SIN STRTRAN
    loHojaDatos.Cells(1, lnI).Font.Bold = .T.
    loHojaDatos.Cells(1, lnI).Interior.Color = RGB(200, 220, 255)
ENDFOR

SELECT (tcCursor)
GO TOP
lnFila = 2
SCAN
    FOR lnI = 1 TO lnCols
        lcCampo = FIELD(lnI, tcCursor)
        lcTipo = TYPE(lcCampo)
        lcValor = &lcCampo

        *-- Establecer formato primero para tipos de texto para evitar interpretación numérica
        IF INLIST(lcTipo, "C", "V")
            loHojaDatos.Cells(lnFila, lnI).NumberFormat = "@"
            loHojaDatos.Cells(lnFila, lnI).Value = IIF(ISNULL(lcValor), "", ALLTRIM(TRANSFORM(lcValor)))
        ELSE
            DO CASE
                CASE lcTipo = "D"
                    loHojaDatos.Cells(lnFila, lnI).Value = lcValor
                    loHojaDatos.Cells(lnFila, lnI).NumberFormat = "dd/mm/yyyy"
                CASE lcTipo = "T"
                    loHojaDatos.Cells(lnFila, lnI).Value = lcValor
                    loHojaDatos.Cells(lnFila, lnI).NumberFormat = "dd/mm/yyyy hh:mm:ss"
                CASE lcTipo = "L"
                    loHojaDatos.Cells(lnFila, lnI).Value = IIF(lcValor, "Sí", "No")
                OTHERWISE
                    loHojaDatos.Cells(lnFila, lnI).Value = lcValor
                    loHojaDatos.Cells(lnFila, lnI).NumberFormat = "#,##0.00"
            ENDCASE
        ENDIF
    ENDFOR
    lnFila = lnFila + 1
ENDSCAN
loHojaDatos.Columns.AutoFit()

*-- === FORZAR RANGO ===
loRango = loHojaDatos.Range("A1").CurrentRegion
DOEvents

*-- === HOJA 2: REPORTE ===
IF tlIncluirReporte
    loHojaReporte = loLibro.Worksheets.Add()
    loHojaReporte.Name = "Reporte"

    WITH loHojaReporte.PageSetup
        .CenterHeader = "&14&K0000FF" + tcTitulo + "&R&10&K808080Generado: " + DTOC(DATE()) + " " + TIME()
    ENDWITH

    loRango.Copy(loHojaReporte.Range("A1"))

    lnFila = loRango.Rows.Count + 2
    loHojaReporte.Cells(lnFila, 1).Value = "TOTALES"
    loHojaReporte.Cells(lnFila, 1).Font.Bold = .T.

    *-- Fondo amarillo en TODA la fila
    LOCAL lcColLetter
    lcColLetter = ColToLetter(lnCols)
    loHojaReporte.Range("A" + TRANSFORM(lnFila) + ":" + lcColLetter + TRANSFORM(lnFila)).Interior.Color = RGB(255, 255, 150)

    FOR lnI = 1 TO lnCols
        lcCampo = UPPER(ALLTRIM(FIELD(lnI, tcCursor)))
        IF ASCAN(taTotales, lcCampo) > 0
            lcColLetter = ColToLetter(lnI)
            lcFormula = "=SUM(" + lcColLetter + "2:" + lcColLetter + TRANSFORM(lnFila - 1) + ")"
            loHojaReporte.Cells(lnFila, lnI).Formula = lcFormula
            loHojaReporte.Cells(lnFila, lnI).Font.Bold = .T.
            loHojaReporte.Cells(lnFila, lnI).NumberFormat = "#,##0.00"
        ENDIF
    ENDFOR

    *-- Filtro y otros
    lcColLetter = ColToLetter(lnCols)
    loHojaReporte.Range("A1:" + lcColLetter + "1").AutoFilter()
    loHojaReporte.Rows("2:2").Select()
    loExcel.ActiveWindow.FreezePanes = .T.
    loHojaReporte.Columns.AutoFit()
ENDIF

*-- === HOJA 3: TABLA DINÁMICA ===
IF tlIncluirTD AND ALEN(taValoresTD) > 0
    loHojaTD = loLibro.Worksheets.Add()
    loHojaTD.Name = "Tabla Dinámica"

    loRango = loHojaDatos.Range("A1").CurrentRegion
    loCache = loLibro.PivotCaches.Create(1, loRango)
    loPivot = loCache.CreatePivotTable(loHojaTD.Range("A5"), "TD_Inventario")

    WITH loPivot
        *-- FILTROS
        FOR lnI = 1 TO ALEN(taFiltrosTD)
            IF !EMPTY(taFiltrosTD[lnI]) AND ASCAN(laEstruct, UPPER(taFiltrosTD[lnI]), 1, -1, 1, 15) > 0
                TRY
                    .PivotFields(taFiltrosTD[lnI]).Orientation = 3
                CATCH
                    *-- Ignorar error
                ENDTRY
            ENDIF
        ENDFOR

        *-- FILAS
        FOR lnI = 1 TO ALEN(taFilasTD)
            IF !EMPTY(taFilasTD[lnI]) AND ASCAN(laEstruct, UPPER(taFilasTD[lnI]), 1, -1, 1, 15) > 0
                TRY
                    .PivotFields(taFilasTD[lnI]).Orientation = 1
                CATCH
                    *-- Ignorar error
                ENDTRY
            ENDIF
        ENDFOR

        *-- COLUMNAS
        FOR lnI = 1 TO ALEN(taColumnasTD)
            IF !EMPTY(taColumnasTD[lnI]) AND ASCAN(laEstruct, UPPER(taColumnasTD[lnI]), 1, -1, 1, 15) > 0
                TRY
                    .PivotFields(taColumnasTD[lnI]).Orientation = 2
                CATCH
                    *-- Ignorar error
                ENDTRY
            ENDIF
        ENDFOR

        *-- VALORES
        FOR lnI = 1 TO ALEN(taValoresTD)
            IF !EMPTY(taValoresTD[lnI]) AND ASCAN(laEstruct, UPPER(taValoresTD[lnI]), 1, -1, 1, 15) > 0
                TRY
                    loField = .AddDataField(.PivotFields(taValoresTD[lnI]))
                    DO CASE
                        CASE taFuncionesTD[lnI] = -4176  && Promedio
                            loField.Function = -4106  && xlAverage
                            loField.NumberFormat = "0.00"
                            loField.Name = "Promedio " + taValoresTD[lnI]
                        CASE taFuncionesTD[lnI] = -4136  && Último
                            loField.Function = -4107  && xlMax
                            loField.NumberFormat = "#,##0.00"
                            loField.Name = "Último " + taValoresTD[lnI]
                        OTHERWISE  && Suma
                            loField.Function = -4157  && xlSum
                            loField.NumberFormat = "#,##0.00"
                            loField.Name = "Total " + taValoresTD[lnI]
                    ENDCASE
                CATCH
                    *-- Ignorar error
                ENDTRY
            ENDIF
        ENDFOR

        .TableStyle2 = "PivotStyleMedium9"
        TRY
            .PivotCache.Refresh()
            .RefreshTable()
            .Update()
        CATCH
        ENDTRY
    ENDWITH

    DOEvents

    loHojaTD.Cells(1, 1).Value = "ANÁLISIS POR BODEGA"
    loHojaTD.Cells(1, 1).Font.Size = 14
    loHojaTD.Cells(1, 1).Font.Bold = .T.
    loHojaTD.Range("A1:F1").Merge()
    loHojaTD.Cells(1, 1).HorizontalAlignment = -4108
    loHojaTD.Columns.AutoFit()
ENDIF

*-- === HOJA 4: GRÁFICO ===
IF tlIncluirGrafico AND tlIncluirTD AND ALEN(taValoresTD) > 0
    DOEvents
    loChart = loLibro.Charts.Add()
    loChart.Name = "Gráfico"
    TRY
        loChart.SetSourceData(loPivot.TableRange1)  && Usar TableRange1 para datos más consistentes
        loChart.ChartType = tnTipoGrafico  && APLICAR TIPO DE GRÁFICO
        loChart.HasTitle = .T.
        loChart.ChartTitle.Text = tcTitulo
        loChart.ChartTitle.Font.Size = 14
        loChart.HasLegend = .T.
        loChart.ApplyLayout(2)
        loChart.Refresh()
    CATCH
        *-- Ignorar error en gráfico
    ENDTRY
    DOEvents
ENDIF

*-- === ACTIVAR HOJA REPORTE ===
IF tlIncluirReporte
    loHojaReporte.Activate()
ELSE
    loHojaDatos.Activate()
ENDIF

*-- === GUARDAR ===
loLibro.SaveAs(tcArchivo)
MESSAGEBOX("REPORTE GENERADO:" + CHR(13) + JUSTFNAME(tcArchivo), 64, "ÉXITO")

*-- LIMPIAR
*loExcel.Quit()
RELEASE loExcel

RETURN .T.

ENDFUNC



FUNCTION ExportarCursorAExcel
LPARAMETERS tcCursor, taTotales, tcNombreArchivo, tcTituloReporte

LOCAL lcRutaDocumentos, lcCarpetaDestino, tcArchivo
LOCAL lnCols, lcCampo, lnI, lcTipo, lnLongitud, laEstruct[1,6]
LOCAL loExcel, loLibro, loHoja, lnFila, lnCol, lcValor, lcFormula
LOCAL lnTotalFilas, lnTotalCols, loRange

*-- Validaciones
IF !USED(tcCursor)
    MESSAGEBOX("El cursor '" + tcCursor + "' no existe.", 48, "Error")
    RETURN .F.
ENDIF

*-- Normalizar taTotales
IF TYPE('taTotales[1]') <> 'C' AND TYPE('taTotales') <> 'A'
    DIMENSION taTotales[1]
    taTotales[1] = ""
ENDIF

*-- Título del reporte
IF EMPTY(tcTituloReporte)
    tcTituloReporte = "REPORTE GENERADO"
ENDIF

*-- Ruta base
lcRutaDocumentos = GETENV("USERPROFILE") + "\Documents\"
IF !DIRECTORY(lcRutaDocumentos)
    lcRutaDocumentos = GETENV("USERPROFILE") + "\Documentos\"
ENDIF

*-- Carpeta destino
lcCarpetaDestino = lcRutaDocumentos + "Reportes sacfin\"
IF !DIRECTORY(lcCarpetaDestino)
    MD (lcCarpetaDestino)
ENDIF

*-- Nombre del archivo
IF EMPTY(tcNombreArchivo)
    tcNombreArchivo = "Reporte_" + DTOC(DATE()) + "_" + STRTRAN(TIME(), ":", "-") + ".xlsx"
    tcNombreArchivo = STRTRAN(tcNombreArchivo, "/", "-")
ELSE
    IF ATC(".", tcNombreArchivo) = 0
        tcNombreArchivo = tcNombreArchivo + ".xlsx"
    ENDIF
ENDIF

tcArchivo = lcCarpetaDestino + tcNombreArchivo

*-- Evitar sobrescritura
LOCAL lnCont, lcBase, lcExt
lcBase = SUBSTR(tcNombreArchivo, 1, ATC(".", tcNombreArchivo)-1)
lcExt  = SUBSTR(tcNombreArchivo, ATC(".", tcNombreArchivo))
lnCont = 1
DO WHILE FILE(tcArchivo)
    tcArchivo = lcCarpetaDestino + lcBase + "_" + TRANSFORM(lnCont) + lcExt
    lnCont = lnCont + 1
ENDDO

*-- Crear Excel
loExcel = CREATEOBJECT("Excel.Application")
loLibro = loExcel.Workbooks.Add()
loHoja = loLibro.ActiveSheet

loExcel.Visible = .T.
loExcel.DisplayAlerts = .F.

*-- Estructura del cursor
lnCols = FCOUNT(tcCursor)
AFIELDS(laEstruct, tcCursor)
lnTotalFilas = RECCOUNT(tcCursor)

*-- ===== HEADER DE EXCEL (Título y fecha) =====
WITH loHoja.PageSetup
    .LeftHeader = ""
    .CenterHeader = "&14&K0000FF" + tcTituloReporte + "&R&10&K808080" + "Generado: " + DTOC(DATE()) + " " + TIME()
    .RightHeader = ""
    .LeftFooter = ""
    .CenterFooter = "&P/&N"
    .RightFooter = ""
ENDWITH

*-- Encabezados de columnas (Fila 1)
FOR lnI = 1 TO lnCols
    lcCampo = FIELD(lnI, tcCursor)
    loHoja.Cells(1, lnI).Value = STRTRAN(ALLTRIM(lcCampo), "_", " ")
    loHoja.Cells(1, lnI).Font.Bold = .T.
    loHoja.Cells(1, lnI).HorizontalAlignment = -4108
    loHoja.Cells(1, lnI).Interior.Color = RGB(200, 220, 255)
ENDFOR

*-- Datos (desde fila 2)
SELECT (tcCursor)
GO TOP
lnFila = 2
SCAN
    FOR lnCol = 1 TO lnCols
        lcCampo = FIELD(lnCol, tcCursor)
        lcTipo = TYPE(lcCampo)
        lcValor = &lcCampo
        
        *-- Establecer formato primero para tipos de texto para evitar interpretación numérica
        IF INLIST(lcTipo, "C", "V")
            loHoja.Cells(lnFila, lnCol).NumberFormat = "@"
            loHoja.Cells(lnFila, lnCol).Value = IIF(ISNULL(lcValor), "", ALLTRIM(TRANSFORM(lcValor)))
            loHoja.Cells(lnFila, lnCol).HorizontalAlignment = -4131
        ELSE
            DO CASE
                CASE lcTipo $ "NDYB"
                    loHoja.Cells(lnFila, lnCol).Value = lcValor
                    loHoja.Cells(lnFila, lnCol).NumberFormat = IIF(lcTipo = "D", "dd/mm/yyyy", "#,##0.00")
                    IF lcTipo $ "NB" AND lcValor < 0
                        loHoja.Cells(lnFila, lnCol).Interior.Color = RGB(255,200,200)
                    ENDIF

                CASE lcTipo = "T"
                    loHoja.Cells(lnFila, lnCol).Value = lcValor
                    loHoja.Cells(lnFila, lnCol).NumberFormat = "dd/mm/yyyy hh:mm:ss"

                CASE lcTipo = "L"
                    loHoja.Cells(lnFila, lnCol).Value = IIF(lcValor, "Sí", "No")
                    loHoja.Cells(lnFila, lnCol).HorizontalAlignment = -4108

                OTHERWISE
                    loHoja.Cells(lnFila, lnCol).NumberFormat = "@"
                    loHoja.Cells(lnFila, lnCol).Value = IIF(ISNULL(lcValor), "", ALLTRIM(TRANSFORM(lcValor)))
            ENDCASE
        ENDIF
    ENDFOR
    lnFila = lnFila + 1
ENDSCAN

*-- Ancho de columnas
FOR lnI = 1 TO lnCols
    lcTipo = laEstruct[lnI, 2]
    lnLongitud = IIF(laEstruct[lnI, 3] > 0, laEstruct[lnI, 3], 10)

    DO CASE
        CASE INLIST(lcTipo, "N", "B")
            loHoja.Columns(lnI).ColumnWidth = 12
        CASE lcTipo = "D"
            loHoja.Columns(lnI).ColumnWidth = 11
        CASE lcTipo = "T"
            loHoja.Columns(lnI).ColumnWidth = 20
        CASE lcTipo = "L"
            loHoja.Columns(lnI).ColumnWidth = 6
        CASE INLIST(lcTipo, "C", "V")
            loHoja.Columns(lnI).ColumnWidth = MIN(50, MAX(10, lnLongitud * 0.9))
        OTHERWISE
            loHoja.Columns(lnI).ColumnWidth = 12
    ENDCASE
ENDFOR

*-- Totales (con fondo amarillo EN TODA LA FILA)
IF lnTotalFilas > 0 AND ALEN(taTotales) > 0 AND !EMPTY(taTotales[1])
    lnFila = lnFila + 1
    loHoja.Cells(lnFila, 1).Value = "TOTALES"
    loHoja.Cells(lnFila, 1).Font.Bold = .T.

    *-- Fondo amarillo en TODA la fila
    LOCAL lcColLetter
    lcColLetter = ColToLetter(lnCols)
    loHoja.Range("A" + TRANSFORM(lnFila) + ":" + lcColLetter + TRANSFORM(lnFila)).Interior.Color = RGB(255, 255, 150)

    FOR lnI = 1 TO lnCols
        lcCampo = UPPER(ALLTRIM(FIELD(lnI, tcCursor)))
        IF ASCAN(taTotales, lcCampo) > 0
            lcColLetter = ColToLetter(lnI)
            lcFormula = "=SUM(" + lcColLetter + "2:" + lcColLetter + TRANSFORM(lnFila - 1) + ")"
            loHoja.Cells(lnFila, lnI).Formula = lcFormula
            loHoja.Cells(lnFila, lnI).Font.Bold = .T.
            loHoja.Cells(lnFila, lnI).NumberFormat = "#,##0.00"
            loHoja.Cells(lnFila, lnI).HorizontalAlignment = -4152
        ENDIF
    ENDFOR
ENDIF

*-- Formato final
WITH loHoja
    *-- Filtro SOLO en encabezados (fila 1)
    LOCAL lcColLetter
    lcColLetter = ColToLetter(lnCols)
    .Range("A1:" + lcColLetter + "1").AutoFilter()

    *-- Bordes en datos
    loRange = .Range("A1:" + lcColLetter + TRANSFORM(lnFila)).CurrentRegion
    loRange.Borders.LineStyle = 1
    loRange.VerticalAlignment = -4160

    *-- Congelar encabezados
    .Rows("2:2").Select()
    loExcel.ActiveWindow.FreezePanes = .T.

    *-- Autoajuste
    .Columns.AutoFit()
ENDWITH

*-- Guardar
loLibro.SaveAs(tcArchivo)

MESSAGEBOX("Reporte exportado con éxito:" + CHR(13) + ;
    "Documentos\Reportes sacfin\" + CHR(13) + ;
    JUSTFNAME(tcArchivo), 64, "Éxito")

*-- Dejar Excel abierto ? NO cerrar nada
RETURN .T.

ENDFUNC

FUNCTION ColToLetter(lnCol)
LOCAL lcLetter, lnMod
lcLetter = ""
DO WHILE lnCol > 0
    lnMod = MOD(lnCol - 1, 26) + 1
    lcLetter = CHR(64 + lnMod) + lcLetter
    lnCol = INT((lnCol - lnMod) / 26)
ENDDO
RETURN lcLetter

FUNCTION ParseCustomDate
    LPARAMETERS pcFecha
    LOCAL ldResult
    ldResult = {}
    
    * Intentar diferentes formatos
    LOCAL laFormats, lnI, lcFormat
    DIMENSION laFormats[3]
    laFormats[1] = "yyyy-mm-dd"  && 2025-05-12
    laFormats[2] = "dd-mm-yyyy"  && 12-05-2025
    laFormats[3] = "dd.mm.yyyy"  && 12.05.2025
    
    FOR lnI = 1 TO ALEN(laFormats)
        TRY
            ldResult = CTOD(STRTRAN(pcFecha, "-", "/"))
            IF !EMPTY(ldResult)
                RETURN ldResult
            ENDIF
            ldResult = CTOD(STRTRAN(pcFecha, ".", "/"))
            IF !EMPTY(ldResult)
                RETURN ldResult
            ENDIF
        CATCH
        ENDTRY
    ENDFOR
    
    * Si no se puede parsear, intentar como número de serie de Excel
    IF ISNUMERIC(pcFecha)
        LOCAL lnSerial
        lnSerial = VAL(pcFecha)
        IF lnSerial > 0
            ldResult = DATE(1899, 12, 30) + lnSerial
        ENDIF
    ENDIF
    
    RETURN ldResult
ENDFUNC 

FUNCTION HtmlDecode(tcString)
   tcString = STRTRAN(tcString, "&lt;", "<")
   tcString = STRTRAN(tcString, "&gt;", ">")
   tcString = STRTRAN(tcString, "&amp;", "&")
   tcString = STRTRAN(tcString, "&quot;", '"')
   tcString = STRTRAN(tcString, "&apos;", "'")
   RETURN tcString
ENDFUNC



FUNCTION ColumnLetter(lnColumn)
    LOCAL lcLetter, lnTemp
    lcLetter = ""
    DO WHILE lnColumn > 0
        lnTemp = MOD(lnColumn - 1, 26)
        lcLetter = CHR(65 + lnTemp) + lcLetter
        lnColumn = INT((lnColumn - 1) / 26)
    ENDDO
    RETURN lcLetter
ENDFUNC



PROCEDURE ExcelToCursor(pcSrcFile AS STRING, pcCursorName AS STRING)
  IF PCOUNT() = 0
    RETURN .F.
  ELSE
    IF VARTYPE("pcSrcFile")#"C"
      RETURN .F.
    ENDIF

    IF !FILE(pcSrcFile)
      MESSAGEBOX("Archivo no encontrado", 16)
      RETURN .F.
    ENDIF

    IF VARTYPE("pcCursorName")#"C"
      RETURN .F.
    ENDIF
  ENDIF

  *** Instanciar MS Excel
  LOCAL oExcel AS Excel.APPLICATION
  m.oExcel = CREATEOBJECT("Excel.application")

  IF VARTYPE(oExcel,.T.)!='O'
    MESSAGEBOX("No se puede procesar el archivo." ;
      + CHR(13) + "Microsoft Excel no está instalado en su ordenador.", 16)
    m.oExcel = NULL
    RELEASE oExcel
    RETURN .F.
  ENDIF

  *** Abrir archivo de Excel
  m.oExcel.Workbooks.OPEN(pcSrcFile)
  m.oExcel.Worksheets(1).ACTIVATE
  m.oExcel.DisplayAlerts = .F.

  LOCAL oSheet AS OBJECT
  m.oSheet = m.oExcel.ActiveSheet

  LOCAL aExcel(1), laStructure(1)
  LOCAL lnCol, lnRow, lnSize, lcCol, lcRow, lcValue, lcCmd

  *** Redimensionar aExcel de acuerdo a las filas y columnas que
  *** contiene el libro de excel abierto
  IF EVALUATE("ALEN(aExcel)") # m.oSheet.UsedRange.COLUMNS.COUNT
    DIMENSION aExcel [1, m.oSheet.UsedRange.Columns.Count]
  ENDIF

  m.lnCol = m.oSheet.UsedRange.COLUMNS.COUNT
  m.lnRow = m.oSheet.UsedRange.ROWS.COUNT

  *** Pasar los valores del libro de excel
  *** a la matriz redimensionada aExcel
  TEXT TO lcCmd TEXTMERGE NOSHOW PRETEXT 1+2
  aExcel = m.oExcel.ActiveWorkbook.ActiveSheet.Range(m.oSheet.Cells(1,1), m.oSheet.Cells(<<m.lnRow>>,<<m.lnCol>>)).value
  ENDTEXT
  &lcCmd

  *** Cerrar la instancia MS Excel
  m.oExcel.QUIT()
  m.oExcel = NULL
  RELEASE oExcel, oSheet

  *** Procedimiento para determinar los tipo de datos por
  *** columnas y crear la estructura del cursor
  m.lnRow = ALEN(aExcel,1)
  m.lnCol = IIF(ALEN(aExcel,2)>0, ALEN(aExcel,2), 1)

  *** La matriz laStructure bidimensional
  *** almacena la estructura del cursor
  *** Columna 1 -> Nombre de la columna
  *** Columna 2 -> Tipo de datos
  *** Columna 3 -> Largo
  *** Columna 4 -> Decimal
  *** Columna 5 -> Acepta valores null
  DIMENSION laStructure(m.lnCol,5)

  FOR i = 1 TO m.lnCol
    m.lnSize = 1
    m.lcCol = LTRIM(STR(i))
    laStructure(i,1) = aExcel(1,i)
    laStructure(i,2) = VARTYPE(aExcel(2,i))
    DO CASE
      CASE laStructure(i,2) = "C" && Character, Memo, Varchar, Varchar (Binary)
        FOR j = 1 TO m.lnRow
          m.lcValue = IIF(m.lnCol = 1, TRANSFORM(aExcel(j)), TRANSFORM(aExcel(j,i)))
          m.lnSize = MAX(m.lnSize, LEN(TRANSFORM(aExcel(j,i))))
          IF AT(CHR(13), m.lcValue) > 0
            laStructure(i,2) = "M" && Memo
          ENDIF
        ENDFOR

        IF laStructure(i,2) = "C"  && Character, Varchar
          IF lnSize < 10
            laStructure(i,3) = 10
          ELSE
            laStructure(i,3) = lnSize
          ENDIF
          laStructure(i,4) = 0
        ELSE            && Memo, Blob
          laStructure(i,3) = 4
          laStructure(i,4) = 0
        ENDIF

      CASE laStructure(i,2) = "D" OR laStructure(i,2) = "T" && Date, DateTime
        laStructure(i,3) = 8
        laStructure(i,4) = 0

      CASE laStructure(i,2) = "L" && Logical
        laStructure(i,3) = 1
        laStructure(i,4) = 0

      CASE laStructure(i,2) = "N" && Numeric, Float, Double, o Integer
        laStructure(i,3) = 12
        laStructure(i,4) = 2

      OTHERWISE
    ENDCASE
    laStructure(i,5) = .T.
  ENDFOR

  *** Crear el cursor
  CREATE CURSOR &pcCursorName FROM ARRAY laStructure

  *** Insertar en el cursor los valores desde aExcel
  LOCAL lCellValue
  m.lcRow = ""

  FOR i = 1 TO m.lnRow
    FOR j = 1 TO m.lnCol
      IF !EMPTY(m.lcRow)
        m.lcRow = m.lcRow + ", "
      ENDIF

      lCellValue = EVALUATE([aExcel(i,j)])
      DO CASE
        CASE VARTYPE(lCellValue) = "C" && Character, Memo, Varchar, Varchar (Binary)
          IF !EMPTY(lCellValue) OR lCellValue # ""
            m.lcRow = m.lcRow + ['] + EVALUATE([aExcel(i,j)]) + [']
          ELSE
            m.lcRow = m.lcRow + [Null]
          ENDIF

        CASE VARTYPE(lCellValue) = "D" OR VARTYPE(lCellValue) = "T" && Date, DateTime
          m.lcRow = m.lcRow + [{] + EVALUATE([aExcel(i,j)]) + [}]

        CASE VARTYPE(lCellValue) = "N" && Numeric, Float, Double, o Integer
          m.lcRow = m.lcRow + ALLTRIM(STR(EVALUATE([aExcel(i,j)])))

        OTHERWISE
          m.lcRow = m.lcRow + EVALUATE([aExcel(i,j)])
      ENDCASE
    ENDFOR

    IF i > 1
      TEXT TO cSQL TEXTMERGE NOSHOW PRETEXT 1+2
    Insert Into <<pcCursorName>> Values (<<lcRow>>)
      ENDTEXT
      EXECSCRIPT(cSQL)
    ENDIF

    m.lcRow = ""
  ENDFOR

  *** Liberar variables
  RELEASE pcSrcFile, laStructure, lnSize, lcValue, lcCmd
  RELEASE lCellValue, aExcel, lnCol, lnRow, lcCol, lcRow, cSQL, i, j

  SELECT &pcCursorName
  GO TOP

  *** Retornar el cursor
  RETURN SETRESULTSET(pcCursorName)
ENDPROC

FUNCTION datosPersonales(cCedula )
* Crear una instancia de XMLHTTP
oHttp = CREATEOBJECT("MSXML2.XMLHTTP")

* URL de la API
cUrl = "https://apiconsulta.supporttechec.com/getDataCedula.php"

* Crear el cuerpo de la solicitud (body) con la cédula
*cCedula = "1712302510"
cBody = "cedula=" + cCedula

* Configurar la solicitud POST
oHttp.Open("POST", cUrl, .F.)

* Establecer los encabezados (headers)
oHttp.SetRequestHeader("Content-Type", "application/x-www-form-urlencoded")

* Enviar la solicitud con el cuerpo
oHttp.Send(cBody)

* Verificar si la solicitud fue exitosa
IF oHttp.Status = 200
    * Si la respuesta es 200 (OK), entonces mostrar el contenido de la respuesta
    cRespuesta = STRCONV(oHttp.responseText,11)
    RELEASE oHttp
    RETURN cRespuesta
    ELSE
    cRespuesta = "ERROR"
    *'{"status":' + TRANSFORM(oHttp.Status) + ',"message":"Error en la solicitud."}'
    RELEASE oHttp
    RETURN cRespuesta
ENDIF
* Limpiar

ENDFUNC 

FUNCTION accessToken(loClavejson)
LOCAL loFac
LOCAL lcJsonKey
LOCAL loGAuth
LOCAL loTlsSock
LOCAL lnSuccess
loFac = CreateObject('Chilkat_9_5_0.FileAccess')
lcJsonKey = loFac.ReadEntireTextFile("TOKENS/"+loClavejson+".json","utf-8")
IF (loFac.LastMethodSuccess <> 1) THEN
    RELEASE loFac
    lcmes="Error"
    RETURN lcMes
ENDIF
loGAuth = CreateObject('Chilkat_9_5_0.AuthGoogle')
loGAuth.JsonKey = lcJsonKey
loGAuth.Scope = "https://www.googleapis.com/auth/firebase.database https://www.googleapis.com/auth/userinfo.email"
loGAuth.ExpireNumSeconds = 3600
loGAuth.SubEmailAddress = ""
loTlsSock = CreateObject('Chilkat_9_5_0.Socket')
lnSuccess = loTlsSock.Connect("www.googleapis.com",443,1,5000)
IF (lnSuccess <> 1) THEN
    RELEASE loFac
    RELEASE loGAuth
    RELEASE loTlsSock
    lcmes="Error"
   RETURN lcmes
ENDIF
lnSuccess = loGAuth.ObtainAccessToken(loTlsSock)
IF (lnSuccess <> 1) THEN
    ? loGAuth.LastErrorText
    RELEASE loFac
    RELEASE loGAuth
    RELEASE loTlsSock
    lcmes="Error"
    RETURN lcMes
ENDIF
lcMes='Ok'
loFac.WriteEntireTextFile("TOKENS/"+loClavejson+".txt",loGAuth.AccessToken,"utf-8",0)
RELEASE loFac
RELEASE loGAuth
RELEASE loTlsSock
RETURN lcmes

ENDFUNC

FUNCTION BuildXML(tcCursor, tcEtiqueta)

	SELECT (tcCursor)
	GO TOP
	gnfieldcount = AFIELDS (gamyarray) && Crea una matriz.
	lcxmlString=''
	DO WHILE NOT EOF()
	lcxmlString=lcxmlString+'<'+tcEtiqueta+' '
	FOR  ncount = 1 TO gnfieldcount
		lnnamefield=gamyarray (ncount, 1)
		lcvalfield = &lnnamefield
		lctype=gamyarray (ncount, 2)
		DO CASE
			CASE lctype='C' OR lctype='V'
				lcvalfield = STRTRAN(ALLTRIM(lcvalfield),'"','&quot;')
				TEXT TO lcxmlString TEXTMERGE NOSHOW PRETEXT 15 ADDITIVE
     			<<lnNameField>>="<<IIF(ISNULL(lcValField),'',lcValField)>>" << >>
				ENDTEXT
			CASE lctype='D'
				TEXT TO lcxmlString TEXTMERGE NOSHOW PRETEXT 15 ADDITIVE
     			<<lnNameField>>="<<IIF(ISNULL(lcValField),CAMBIAFORMATOFECHA(DATE()),CAMBIAFORMATOFECHA(lcValField))>>" << >>
				ENDTEXT
			CASE lctype='T'
				TEXT TO lcxmlString TEXTMERGE NOSHOW PRETEXT 15 ADDITIVE
     			<<lnNameField>>="<<IIF(ISNULL(lcValField),CAMBIAFORMATOFECHA(DATE()),CAMBIAFORMATOFECHA(lcValField))>>" << >>
				ENDTEXT
			CASE lctype='F'
				TEXT TO lcxmlString TEXTMERGE NOSHOW PRETEXT 15 ADDITIVE
     			<<lnNameField>>="<<IIF(ISNULL(lcValField),0,lcValField)>>" << >>
				ENDTEXT
			CASE lctype='I'
				TEXT TO lcxmlString TEXTMERGE NOSHOW PRETEXT 15 ADDITIVE
     			<<lnNameField>>="<<IIF(ISNULL(lcValField),0,lcValField)>>" << >>
				ENDTEXT
			CASE lctype='B'
				TEXT TO lcxmlString TEXTMERGE NOSHOW PRETEXT 15 ADDITIVE
     			<<lnNameField>>="<<IIF(ISNULL(lcValField),0,lcValField)>>" << >>
				ENDTEXT

			CASE lctype='N'
				TEXT TO lcxmlString TEXTMERGE NOSHOW PRETEXT 15 ADDITIVE
     			<<lnNameField>>="<<IIF(ISNULL(lcValField),0,lcValField)>>" << >>
				ENDTEXT
			CASE lctype='G'
				TEXT TO lcxmlString TEXTMERGE NOSHOW PRETEXT 15 ADDITIVE
     			<<lnNameField>>="<<IIF(ISNULL(lcValField),'',lcValField)>>" << >>
				ENDTEXT
			CASE lctype='M'
				TEXT TO lcxmlString TEXTMERGE NOSHOW PRETEXT 15 ADDITIVE
     			<<lnNameField>>="<<IIF(ISNULL(lcValField),'',lcValField)>>" << >>
				ENDTEXT
			CASE lctype='W'
				TEXT TO lcxmlString TEXTMERGE NOSHOW PRETEXT 15 ADDITIVE
     			<<lnNameField>>="<<IIF(ISNULL(lcValField),'',lcValField)>>" << >>
				ENDTEXT
		ENDCASE

	ENDFOR
	lcxmlString=lcxmlString+'/>'
	SELECT (tcCursor)
	SKIP
	ENDDO 
	
	
 RETURN lcxmlString
ENDFUNC
	
	
	
FUNCTION EscapeXML(tcString)
    tcString = STRTRAN(tcString, "&", "&amp;")
    tcString = STRTRAN(tcString, "<", "&lt;")
    tcString = STRTRAN(tcString, ">", "&gt;")
    tcString = STRTRAN(tcString, '"', "&quot;")
    tcString = STRTRAN(tcString, "'", "&apos;")
    RETURN tcString
ENDFUNC




FUNCTION verificarInternet
	DECLARE LONG InternetGetConnectedState IN "wininet.dll" LONG lpdwFlags, LONG dwReserved
	IF InternetGetConnectedState(0, 0) = 1 THEN
		lnEstado = 1
	ELSE
		lnEstado = 0
	ENDIF
	CLEAR DLLS "InternetGetConnectedState"
	RETURN lnEstado
ENDFUNC

FUNCTION crearData
	*!* CREAR DIRECTORIOS
	IF NOT DIRECTORY("DATA")
		MD "DATA"

		IF !FILE(lcRutaBD+"bd_config.dbf")
			CREATE TABLE lcRutaBD+"bd_config" (nombre1 M, nombre2 M, servicio1 M, servicio2 M, servicio3 M, servicio4 M, celular C(20), formhide N(1) NOT NULL)
			INSERT INTO bd_config (nombre1,nombre2, formhide) VALUES ('EDWIN RODRIGUEZ LEON', 'ROLEESOFT',0)
			CLOSE TABLES
		ENDIF

		IF !FILE(lcRutaBD+"tbl_grupos")
			CREATE TABLE lcRutaBD+"tbl_grupos" (ID INT AUTOINC, id_grupo C (50), grupo C(100))
			SET COLLATE TO 'MACHINE'
			INDEX ON grupo TAG grupo
			CLOSE TABLES
		ENDIF

		IF !FILE(lcRutaBD+"tbl_clientes")
			CREATE TABLE lcRutaBD+"tbl_clientes" (ID INT AUTOINC, nombre C(50), codigo C(10), celular C(20), valido N(1), fecha T, id_grupo N (11))
			SET COLLATE TO 'MACHINE'
			INDEX ON ID TAG ID
			INDEX ON nombre TAG nombre
			INDEX ON celular TAG celular
			INDEX ON id_grupo TAG id_grupo
			CLOSE TABLES
		ENDIF

		IF !FILE(lcRutaBD+"tbl_mensaje")
			CREATE TABLE lcRutaBD+"tbl_mensaje" (ID INT AUTOINC, remitente C(20), id_cliente N(11), destino C(20), mensaje M, archivo M, tipo C(10), grupo N(1), plantilla N(11), idmensaje C(50), fecha T)
			SET COLLATE TO 'MACHINE'
			INDEX ON ID TAG ID
			INDEX ON remitente TAG remitente
			INDEX ON id_cliente TAG id_cliente
			INDEX ON destino TAG destino
			INDEX ON fecha TAG fecha
			CLOSE TABLES
		ENDIF

		IF !FILE(lcRutaBD+"tbl_plantilla")
			CREATE TABLE lcRutaBD+"tbl_plantilla" (ID INT AUTOINC, titulo C(50), mensaje M, archivo M, tipo C(10), fecha T)
			SET COLLATE TO 'MACHINE'
			INDEX ON ID  TAG ID
			INDEX ON titulo TAG titulo
			CLOSE TABLES
		ENDIF

		IF !FILE(lcRutaBD+"tbl_grupcli")
			CREATE TABLE lcRutaBD+"tbl_grupcli" (ID INT AUTOINC, id_grupo N(11), id_cliente N(11), celular C(20), estado C(3), fecha T)
			INDEX ON id_grupo TAG id_grupo
			INDEX ON id_cliente TAG id_cliente
			INDEX ON fecha TAG fecha
			CLOSE TABLES
		ENDIF

	ELSE

		IF !USED("bd_config")
			USE lcRutaBD + "bd_config" IN 0 AGAIN SHARED
		ENDIF

		_SCREEN.cRemite  = ALLTRIM(bd_config.celular)

		IF USED('bd_config')
			USE IN 'bd_config'
		ENDIF

	ENDIF
ENDFUNC

FUNCTION dirSistema
	CD '"'+ gDir + '"'
ENDFUNC

*!* ABRIR LINK EN EL NAVEGADOR
*!* DE LAS FACTURAS
FUNCTION abrirLink
	LPARAMETERS lcAbrirLink

	IF TYPE('lcAbrirLink') ='L'
		RETURN .F.
	ENDIF

	DECLARE INTEGER ShellExecute IN shell32.DLL ;
		INTEGER hndWin, STRING cAction, STRING cFileName, ;
		STRING cParams, STRING cDir, INTEGER nShowWin

	=shellExecute(0, "open", ALLTRIM(lcAbrirLink), "", "", 1)
ENDFUNC

FUNCTION validateToken
PARAMETERS lcToken, lcMac
LOCAL lojwt
LOCAL lnsigverified
LOCAL lnleeway
LOCAL lnbtimevalid
LOCAL lcpayload
LOCAL lojsonx
LOCAL lnsuccessx
LOCAL lcjoseheader
CLEAR
loglob = CREATEOBJECT('Chilkat_9_5_0.Global')
lnsuccessx = loglob.unlockbundle("CYBCMP.CB1042021_mPzNx4AR6npv")
IF (lnsuccessx <> 1) THEN
	posystray.showballoontip("Error al activar el servicio... " +lofac.lasterrortext, tastrade_loc, icono_error, 0)
	RELEASE loglob
	CANCEL
ENDIF
lojwt = CREATEOBJECT('Chilkat_9_5_0.Jwt')
*lctoken = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJtYWMiOiIwNTIwQjY3NzQ4RUIwRUM0IiwiaWF0IjoxNzI1ODgzNjU1LCJleHAiOjE3MjU4ODQyNTV9.1Fp0FSegL6wHWQYbqkYwYyqoLuZoBYBAQcoBvgp0ctc"
lcpayload = lojwt.getpayload(lctoken)
lojsonx = CREATEOBJECT('Chilkat_9_5_0.JsonObject')
lnsuccess = lojsonx.LOAD(lcpayload)
lcEquipo=lojsonx.stringof("mac")
lcexpira=DATETIME(1970, 1, 1, 0, 0, 0) + VAL(lojsonx.stringof("exp"))-(GetTimeZone()*60)
IF lcEquipo=lcMac
IF DATETIME()>lcexpira
	RETURN .F.
	ELSE
	RETURN .T.
ENDIF
ELSE
RETURN .F.
ENDIF
RELEASE lojwt
RELEASE lojsonx
ENDFUNC



************************************************************************
* GetUtcTime
****************************************
*** Function: Returns UTC time from local time
*** Assume:
*** Pass:
*** Return:
************************************************************************
FUNCTION GetUtcTime(ltTime)

IF EMPTY(ltTime)
ltTime = DATETIME()
ENDIF

*** Adjust the timezone offset
RETURN ltTime + (GetTimeZone() * 60)
ENDFUNC
* GetUtcTime

************************************************************************
* FromUtcTime
****************************************
*** Function: Returns local time from UTC Time
*** Assume:
*** Pass:
*** Return:
************************************************************************
FUNCTION FromUtcTime(ltTime)
RETURN ltTime - (GetTimeZone() * 60)
ENDFUNC
* FromUtcTime

************************************************************************
FUNCTION GetTimeZone
*********************************
*** Function: Returns the TimeZone offset from GMT including
*** daylight savings. Result is returned in minutes.
************************************************************************
PUBLIC __TimeZone

*** Cache the timezone so this is fast
IF VARTYPE(__TimeZone) = "N"
RETURN __TimeZone
ENDIF

DECLARE integer GetTimeZoneInformation IN Win32API ;
STRING @ TimeZoneStruct

lcTZ = SPACE(256)

lnDayLightSavings = GetTimeZoneInformation(@lcTZ)
lnOffset = CharToBin(SUBSTR(lcTZ,1,4),.T.)

*** Subtract an hour if daylight savings is active
IF lnDaylightSavings = 2
lnOffset = lnOffset - 60
ENDIF

__TimeZone = lnOffset

RETURN lnOffSet

************************************************************************
FUNCTION CharToBin(lcBinString,llSigned)
****************************************
*** Function: Binary Numeric conversion routine.
*** Converts DWORD or Unsigned Integer string
*** to Fox numeric integer value.
*** Pass: lcBinString - String that contains the binary data
*** llSigned - if .T. uses signed conversion
*** otherwise value is unsigned (DWORD)
*** Return: Fox number
************************************************************************
LOCAL m.i, lnWord

lnWord = 0
FOR m.i = 1 TO LEN(lcBinString)
lnWord = lnWord + (ASC(SUBSTR(lcBinString, m.i, 1)) * (2 ^ (8 * (m.i - 1))))
ENDFOR

IF llSigned AND lnWord > 0x80000000
lnWord = lnWord - 1 - 0xFFFFFFFF
ENDIF

RETURN lnWord



*------------------------------------------------------------
* FUNCTION Semana(tdFecha, tnPriDiaSem)
*------------------------------------------------------------
* Retorna el número de semana de una Fecha
* USO: Semana(DATE(2004,06,03),2)
* PARAMETROS:
*    tdFecha     = Fecha
*    tnPriDiaSem = Primer día de la semana (1=Domingo, ..., 7=Sábado)
* RETORNO: Numérico
*------------------------------------------------------------
FUNCTION Semana(tdFecha, tnPriDiaSem)
  IF EMPTY(tdFecha)
    RETURN 0
  ENDIF
  IF EMPTY(tnPriDiaSem)
    tnPriDiaSem = 1
  ENDIF
  RETURN INT((tdFecha - DATE(YEAR(tdFecha),1,1) + ;
    7 - DOW(tdFecha,tnPriDiaSem)) / 7) + 1
ENDFUNC

*------------------------------------------------------------
* FUNCTION InvSemana(tnSemana, tnAnio, tnNroDiaSem, tnPriDiaSem)
*------------------------------------------------------------
* Retorna una fecha a partir de un número de semana
* USO: InvSemana(23,2004,5,2)
* PARAMETROS:
*    tnSemana    = Número de semana
*    tnAnio      = Año de la semana
*    tnNroDiaSem = Número del día de la semana (1=Domingo, ..., 7=Sábado)
*    tnPriDiaSem = Primer día de la semana (1=Domingo, ..., 7=Sábado)
* RETORNO: Fecha
*------------------------------------------------------------
FUNCTION InvSemana(tnSemana, tnAnio, tnNroDiaSem, tnPriDiaSem)
  IF EMPTY(tnAnio)
    tnAnio = YEAR(DATE())
  ENDIF
  IF EMPTY(tnNroDiaSem)
    tnNroDiaSem = 1
  ENDIF
  IF EMPTY(tnPriDiaSem)
    tnPriDiaSem = 1
  ENDIF
  RETURN DATE(tnAnio,1,1) + (tnSemana * 7) - 7 + ;
    tnNroDiaSem - DOW(DATE(tnAnio,1,1),tnPriDiaSem)
ENDFUNC



FUNCTION POSTAPI
PARAMETERS loUrl, cData
LOCAL loHTTP, lcBody, lcResult, lnStatus, lcStatus
lcBody=cData
loHTTP = CreateObject("MSXML2.ServerXMLHTTP.6.0")
m.loHTTP.open("POST", loUrl,.F.)
m.loHTTP.setRequestHeader("Content-Type", "application/json")
m.loHTTP.send(lcBody)
Do While m.loHTTP.readyState<>4
   Doevents
EndDo
lcResult = m.loHTTP.responseText
STRTOFILE(m.loHTTP.responseText,'postapi.log')
lnStatus = m.loHttp.status
lcStatus = m.loHTTP.statusText 
RETURN lnStatus
ENDFUNC








FUNCTION KillApp
LPARAMETER tcCaption
LOCAL lnWinHandle, lnRetval, lnResult, llRetval
DECLARE INTEGER WaitForSingleObject IN Win32API ;
INTEGER hHandle, ;
INTEGER dwMilliseconds

DECLARE INTEGER FindWindow IN Win32API ;
STRING lpClassName, ;
STRING lpWindowName

DECLARE INTEGER PostMessage IN Win32API ;
INTEGER hwnd, ;
INTEGER wMsg, ;
INTEGER wParam, ;
INTEGER lParam

DECLARE INTEGER IsWindow IN Win32API ;
INTEGER hwnd

#DEFINE WM_CLOSE 16 && H10
#DEFINE INFINITE 4294967295 && HFFFFFFFF

lnWinHandle = FindWindow(0, tcCaption)
lnRetval = PostMessage(lnWinHandle, WM_CLOSE, 0, 0)
lnResult = WaitForSingleObject(lnWinHandle, INFINITE)
llRetval = (IsWindow(lnWinHandle) = 0)
RETURN llRetval
ENDFUNC






*----------------------------------------------------
FUNCTION QuitaEspaciosIntermedios(sCad)
*----------------------------------------------------
	DO WHILE ATC("  ", sCad)  > 0
	    sCad = STRTRAN(sCad, '  ', ' ')  
	ENDDO
	RETURN sCad
ENDFUNC 
*----------------------------------------------------



FUNCTION Rev_texto(Campo as String )
	Local lcNuevo  As String
	lcNuevo = ''
	llPusoEspacio = .F.
	For F = 1 To Len(Alltrim(Campo ))agre
		lcChar = Substr(Campo ,F,1)
		lnEspacios = Iif(Asc(lcChar) = 0 Or Asc(lcChar) = 32,1,0)
		llPusoEspacio = Iif(llPusoEspacio And lnEspacios = 1,.T.,.F.)
		If Asc(lcChar) >= 0
			If lnEspacios <= 1
				If !llPusoEspacio
					lcChar = Icase(Asc(lcChar) = 0,Chr(32),lcChar)
					lcNuevo = lcNuevo + lcChar
				Endif
				If lnEspacios = 1
					llPusoEspacio = .T.
				Endif
			Endif
		Endif
	Next
RETURN lcNuevo  


FUNCTION  mostrarmemo
PARAMETERS  lcTabla, lcCampo
ctexto=[]
lcnamefield=ALLTRIM(lcTabla)+'.'+ALLTRIM(lcCampo)
ctexto=ALLTRIM(&lcnamefield)
RETURN ctexto

FUNCTION GETHTTP(lcUrl)
LOCAL lOk, lohttp, cDATA, cResponse
TRY
	lohttp = CREATEOBJECT("Msxml2.ServerXMLHTTP.6.0")
	lohttp.OPEN("GET", lcurl, .F.)
	lohttp.SEND()
	lok = .T.
	DO WHILE lohttp.readystate <> 4
		DOEVENTS FORCE
	ENDDO
CATCH TO loerr
	cresponse = '{ "Error:" '+ TRANSFORM(loerr.ERRORNO) +' '+ loerr.MESSAGE+'}'
ENDTRY
IF lok
	IF lohttp.STATUS = 200
		cresponse = lohttp.responsetext
	ELSE
		cresponse = '{"Error": "No se logró la conexión con el Web Service.'+lohttp.responsetext+'"}'
		lok = .F.
	ENDIF
ENDIF
lohttp=NULL
RETURN cresponse

********************************************************************
********************************************************************
*!* FUNCTION Exp2Excel( [cCursor, [cFileSave, [cTitulo]]] )
*!*
*!* Exporta un Cursor de Visual FoxPro a Excel, utilizando la
*!* técnica de importación de datos externos en modo texto.
*!*
*!* PARAMETROS OPCIONALES:
*!* - cCursor  Alias del cursor que se va a exportar.
*!*            Si no se informa, utiliza el alias
*!*            en que se encuentra.
*!*
*!* - cFileName  Nombre del archivo que se va a grabar.
*!*              Si no se informa, muestra el libro generado
*!*              una vez concluída la exportación.
*!*
*!* - cTitulo  Titulo del informe. Si se informa, este
*!*            ocuparía la primera file de cada hoja del libro.
********************************************************************
********************************************************************
FUNCTION ExpotoExcel( cCursor, cFileSave, cTitulo )
  LOCAL cWarning
  cWarning = "Exportar a EXCEL"
  IF EMPTY(cCursor)
    cCursor = ALIAS()
  ENDIF
  IF TYPE('cCursor') # 'C' OR !USED(cCursor)
    MESSAGEBOX("Parámetros Inválidos",16,cWarning)
    RETURN .F.
  ENDIF
  *********************************
  *** Creación del Objeto Excel ***
  *********************************
  WAIT WINDOW 'Abriendo aplicación Excel.' NOWAIT NOCLEAR
  oExcel = CREATEOBJECT("Excel.Application")
  WAIT CLEAR

  IF TYPE('oExcel') # 'O'
    MESSAGEBOX("No se puede procesar el archivo porque no tiene la aplicación" ;
      + CHR(13) + "Microsoft Excel instalada en su computador.",16,cWarning)
    RETURN .F.
  ENDIF

  oExcel.workbooks.ADD

  LOCAL lnRecno, lnPos, lnPag, lnCuantos, lnRowTit, lnRowPos, i, lnHojas, cDefault

  cDefault = ADDBS(SYS(5)  + SYS(2003))

  SELECT (cCursor)
  lnRecno = RECNO(cCursor)
  GO TOP

  *************************************************
  *** Verifica la cantidad de hojas necesarias  ***
  *** en el libro para la cantidad de datos     ***
  *************************************************
  lnHojas = ROUND(RECCOUNT(cCursor)/65000,0)
  DO WHILE oExcel.Sheets.COUNT < lnHojas
    oExcel.Sheets.ADD
  ENDDO

  lnPos = 0
  lnPag = 0

  DO WHILE lnPos < RECCOUNT(cCursor)

    lnPag = lnPag + 1 && Hoja que se está procesando

    WAIT WINDOWS 'Exportando cursor '  + UPPER(cCursor)  + ' a Microsoft Excel...' ;
      + CHR(13) + '(Hoja '  + ALLTRIM(STR(lnPag))  + ' de '  + ALLTRIM(STR(lnHojas)) ;
      + ')' NOCLEAR NOWAIT

    IF FILE(cDefault  + cCursor  + ".txt")
      DELETE FILE (cDefault  + cCursor  + ".txt")
    ENDIF

    COPY  NEXT 65000 TO (cDefault  + cCursor  + ".txt") DELIMITED WITH CHARACTER ";"
    lnPos = RECNO(cCursor)

    oExcel.Sheets(lnPag).SELECT

    XLSheet = oExcel.ActiveSheet
    XLSheet.NAME = cCursor + '_' + ALLTRIM(STR(lnPag))

    lnCuantos = AFIELDS(aCampos,cCursor)

    ********************************************************
    *** Coloca título del informe (si este es informado) ***
    ********************************************************
    IF !EMPTY(cTitulo)
      XLSheet.Cells(1,1).FONT.NAME = "Arial"
      XLSheet.Cells(1,1).FONT.SIZE = 12
      XLSheet.Cells(1,1).FONT.BOLD = .T.
      XLSheet.Cells(1,1).VALUE = cTitulo
      XLSheet.RANGE(XLSheet.Cells(1,1),XLSheet.Cells(1,lnCuantos)).MergeCells = .T.
      XLSheet.RANGE(XLSheet.Cells(1,1),XLSheet.Cells(1,lnCuantos)).Merge
      XLSheet.RANGE(XLSheet.Cells(1,1),XLSheet.Cells(1,lnCuantos)).HorizontalAlignment = 3
      lnRowPos = 3
    ELSE
      lnRowPos = 2
    ENDIF

    lnRowTit = lnRowPos - 1
    **********************************
    *** Coloca títulos de Columnas ***
    **********************************
    FOR i = 1 TO lnCuantos
      lcName  = aCampos(i,1)
      lcCampo = ALLTRIM(cCursor) + '.' + aCampos(i,1)
      XLSheet.Cells(lnRowTit,i).VALUE=lcname
      XLSheet.Cells(lnRowTit,i).FONT.bold = .T.
      XLSheet.Cells(lnRowTit,i).Interior.ColorIndex = 15
      XLSheet.Cells(lnRowTit,i).Interior.PATTERN = 1
      XLSheet.RANGE(XLSheet.Cells(lnRowTit,i),XLSheet.Cells(lnRowTit,i)).BorderAround(7)
    NEXT

    XLSheet.RANGE(XLSheet.Cells(lnRowTit,1),XLSheet.Cells(lnRowTit,lnCuantos)).HorizontalAlignment = 3

    *************************
    *** Cuerpo de la hoja ***
    *************************
    oConnection = XLSheet.QueryTables.ADD("TEXT;"  + cDefault  + cCursor  + ".txt", ;
      XLSheet.RANGE("A"  + ALLTRIM(STR(lnRowPos))))

    WITH oConnection
      .NAME = cCursor
      .FieldNames = .T.
      .RowNumbers = .F.
      .FillAdjacentFormulas = .F.
      .PreserveFormatting = .T.
      .RefreshOnFileOpen = .F.
      .RefreshStyle = 1 && xlInsertDeleteCells
      .SavePassword = .F.
      .SaveData = .T.
      .AdjustColumnWidth = .T.
      .RefreshPeriod = 0
      .TextFilePromptOnRefresh = .F.
      .TextFilePlatform = 850
      .TextFileStartRow = 1
      .TextFileParseType = 1 && xlDelimited
      .TextFileTextQualifier = 1 && xlTextQualifierDoubleQuote
      .TextFileConsecutiveDelimiter = .F.
      .TextFileTabDelimiter = .F.
      .TextFileSemicolonDelimiter = .T.
      .TextFileCommaDelimiter = .F.
      .TextFileSpaceDelimiter = .F.
      .TextFileTrailingMinusNumbers = .T.
      .REFRESH
    ENDWITH

    XLSheet.RANGE(XLSheet.Cells(lnRowTit,1),XLSheet.Cells(XLSheet.ROWS.COUNT,lnCuantos)).FONT.NAME = "Arial"
    XLSheet.RANGE(XLSheet.Cells(lnRowTit,1),XLSheet.Cells(XLSheet.ROWS.COUNT,lnCuantos)).FONT.SIZE = 8

    XLSheet.COLUMNS.AUTOFIT
    XLSheet.Cells(lnRowPos,1).SELECT
    oExcel.ActiveWindow.FreezePanes = .T.

    WAIT CLEAR

  ENDDO

  oExcel.Sheets(1).SELECT
  oExcel.Cells(lnRowPos,1).SELECT

  IF !EMPTY(cFileSave)
    oExcel.DisplayAlerts = .F.
    oExcel.ActiveWorkbook.SAVEAS(cFileSave)
    oExcel.QUIT
  ELSE
    oExcel.VISIBLE = .T.
  ENDIF

  GO lnRecno

  RELEASE oExcel,XLSheet,oConnection

  IF FILE(cDefault + cCursor + ".txt")
    DELETE FILE (cDefault + cCursor + ".txt")
  ENDIF

  RETURN .T.

ENDFUNC

***
***


FUNCTION RedondearMas(tnNro, tnPos) 
  RETURN CEILING(tnNro/10^tnPos)*10^tnPos 
ENDFUNC 

FUNCTION RedondearMenos(tnNro, tnPos) 
  RETURN FLOOR(tnNro/10^tnPos)*10^tnPos 
ENDFUNC 

*-------------------------------------------
* FUNCTION Truncar(tnNro, tnDec)
*-------------------------------------------
* Trunca un número en "n" posiciones decimales
* USO: Truncar(nNumero, nDecimales)
* PARAMETROS: 
*   tnNro = Número a truncar
*   tnDec = Número de cifras decimales a truncar
* RETORNO: Numérico
*-------------------------------------------
FUNCTION Truncar(tnNro, tnDec)
  LOCAL ln
  IF EMPTY(tnDec)
    tnDec = 0
  ENDIF
  ln = 10 ^ tnDec
  RETURN ROUND(INT(tnNro * ln) / ln, tnDec)
ENDFUNC
*-------------------------------------------


FUNCTION funchilkatagregadatos
PARAMETERS lcToken, loSucursal, loTransferencia,loProducto, locadena, loRuc, lcHttps1 
LOCAL loFac
LOCAL lcAccessToken
LOCAL loRest
LOCAL lnSuccess
LOCAL loAuthGoogle
LOCAL loPrng
LOCAL lcPushId
LOCAL loPigRecord
LOCAL loPath
LOCAL lcJsonResponse
CPATH=FULLPATH("")
cpath=cpath+'transfer\'
namecarpeta=cpath
TRY 
   MKDIR &namecarpeta
	CATCH 
   namecarpeta=cpath
ENDTRY

nameTransfer=namecarpeta+ALLTRIM(loTransferencia)+".log"
loToken=ALLTRIM(lcToken)
loHttps1 =ALLTRIM(lcHttps1)
loglob = Createobject('Chilkat_9_5_0.Global')
lnsuccess = loglob.unlockbundle("CYBCMP.CB1042021_mPzNx4AR6npv") &&Anything for 30-day trial
If (lnsuccess <> 1) Then
	oapp.mensajebox("Se termino periodo de prueba DLL Chilkat","0+16",tastrade_loc)
	Release loglob
	RETURN
ENDIF 

loFac = CreateObject('Chilkat_9_5_0.FileAccess')
lcAccessToken = loFac.ReadEntireTextFile("tokens/"+LOTOKEN+".txt","utf-8")
IF (loFac.LastMethodSuccess <> 1) THEN
	DO chilkatgeneratoken WITH LOTOKEN
	lcAccessToken = loFac.ReadEntireTextFile("tokens/"+LOTOKEN+".txt","utf-8")
	IF (loFac.LastMethodSuccess <> 1) THEN
    lcMessage='Error al leer el Token:'
    RETURN lcMessage
	ENDIF
ENDIF
loRest = CreateObject('Chilkat_9_5_0.Rest')
*  Make the initial connection (without sending a request yet).
*  Once connected, any number of requests may be sent.  It is not necessary to explicitly
*  call Connect before each request.
lnSuccess = loRest.Connect(loHttps1,443,1,1)  &&"https://transferencias-7bee8-default-rtdb.firebaseio.com"
IF (lnSuccess <> 1) THEN
   * MESSAGEBOX(loRest.LastErrorText)
    RELEASE loFac
    RELEASE loRest
    lcMessage='Error al conectarse a la base de datos:'+loHttps1
    RETURN lcMessage
ENDIF
loAuthGoogle = CreateObject('Chilkat_9_5_0.AuthGoogle')
loAuthGoogle.AccessToken = lcAccessToken
loRest.SetAuthGoogle(loAuthGoogle)

*  Chilkat's sample data (pig-rescue data) is publicly readable at: https://chilkat.firebaseio.com/.json
*  This data is publicly readable, but not writable.  You'll need to
*  run against your own database..

*  Generate a new push ID.
loPrng = CreateObject('Chilkat_9_5_0.Prng')
lcPushId = loProducto &&loPrng.FirebasePushId()

*  We're going to add a new pig with just the name.
loPigRecord = CreateObject('Chilkat_9_5_0.JsonObject')
loPigRecord.AppendString(loproducto,locadena)
loPath = CreateObject('Chilkat_9_5_0.StringBuilder')
loPath.Append("/"+loRuc+"/"+loSucursal+"/"+loTransferencia+"/" )
loPath.Append(lcPushId)
loPath.Append(".json")
lcJsonResponse = loRest.FullRequestString("PUT",loPath.GetAsString(),loPigRecord.Emit())
IF (loRest.LastMethodSuccess <> 1) THEN
    RELEASE loFac
    RELEASE loRest
    RELEASE loAuthGoogle
    RELEASE loPrng
    RELEASE loPigRecord
    RELEASE loPath
    lcMessage='Fallo el metodo PUT de Firebase'
    	IF FILE(nameTransfer)
			gncomfile = FOPEN(nameTransfer,2)
		ELSE
			gncomfile = FCREATE(nameTransfer)
		ENDIF
		FSEEK(gncomfile,0,2)
		FPUTS(gncomfile,locadena)
		FCLOSE(gncomfile)
    RETURN lcMessage
 ENDIF

*  Check the response status code.   A 200 response status indicates success.
IF (loRest.ResponseStatusCode <> 200) THEN
    RELEASE loFac
    RELEASE loRest
    RELEASE loAuthGoogle
    RELEASE loPrng
    RELEASE loPigRecord
    RELEASE loPath
    lcMessage='Status code <> 200'
    RETURN lcMessage
ENDIF

lcMessage="Registro agregado a la Nube..."
RELEASE loFac
RELEASE loRest
RELEASE loAuthGoogle
RELEASE loPrng
RELEASE loPigRecord
RELEASE loPath
RETURN lcMessage
ENDFUNC 




* ================================================================================================ *
* Send any file to windows clipboard
* Usage:
* 			1. Using array
*				dimension myFiles(3)
*				myFiles(1) = 'c:\my\first\file.ext'
*				myFiles(2) = 'c:\my\second\file.ext'
*				myFiles(3) = 'c:\my\third\file.ext'
*				CopyFiles2Clipboard(@myFiles)
*
* 			2. Using a string
*				_Clipboard('c:\my\first\file.ext')
*
* Original Source = https://www.berezniker.com/content/pages/visual-foxpro/copy-files-clipboard
* ================================================================================================ *

* Copy list of files into Clipboard
FUNCTION _clipboard(taFileList)
	LOCAL lnDataLen, lcDropFiles, llOk, i, lhMem, lnPtr, lCurData
	#DEFINE CF_HDROP1 15
	IF TYPE(taFileList,1) != 'A'
		lCurData = taFileList
		DIMENSION taFileList(1)
		taFileList[1] = lCurData
	ENDIF

	*  Global Memory Variables with Compile Time Constants
	#DEFINE GMEM_MOVABLE 	0x0002
	#DEFINE GMEM_ZEROINIT	0x0040
	#DEFINE GMEM_SHARE		0x2000

	* Load required Windows API functions
	=LoadApiDlls()

	llOk = .T.
	* Build DROPFILES structure
	lcDropFiles = ;
		CHR(20) + REPLICATE(CHR(0),3) + ; 	&& pFiles
	REPLICATE(CHR(0),8) + ; 		&& pt
	REPLICATE(CHR(0),8)  			&& fNC + fWide
	* Add zero delimited file list
	FOR i= 1 TO ALEN(taFileList,1)
		* 1-D and 2-D (1st column) arrays
		lcDropFiles = lcDropFiles + IIF(ALEN(taFileList,2)=0, taFileList[i], taFileList[i,1]) + CHR(0)
	ENDFOR
	* Final CHR(0)
	lcDropFiles = lcDropFiles + CHR(0)
	lnDataLen = LEN(lcDropFiles)
	* Copy DROPFILES structure into the allocated memory
	lhMem = GlobalAlloc(GMEM_MOVABLE+GMEM_ZEROINIT+GMEM_SHARE, lnDataLen)
	lnPtr = GlobalLock(lhMem)
	=CopyFromStr(lnPtr, @lcDropFiles, lnDataLen)
	=GlobalUnlock(lhMem)
	* Open clipboard and store DROPFILES into it
	llOk = (OpenClipboard(0) <> 0)
	IF llOk
		=EmptyClipboard()
		llOk = (SetClipboardData(CF_HDROP1, lhMem) <> 0)
		IF NOT llOk
			=GlobalFree(lhMem)
		ENDIF
		* Close clipboard
		=CloseClipboard()
	ENDIF
	=UnloadApiDlls()
	RETURN llOk
ENDFUNC

FUNCTION LoadApiDlls
	*  Clipboard Functions
	DECLARE LONG OpenClipboard IN WIN32API LONG HWND
	DECLARE LONG CloseClipboard IN WIN32API
	DECLARE LONG EmptyClipboard IN WIN32API
	DECLARE LONG SetClipboardData IN WIN32API LONG uFormat, LONG HMEM
	*  Memory Management Functions
	DECLARE LONG GlobalAlloc 	IN WIN32API LONG wFlags, LONG dwBytes
	DECLARE LONG GlobalFree 	IN WIN32API LONG HMEM
	DECLARE LONG GlobalLock 	IN WIN32API LONG HMEM
	DECLARE LONG GlobalUnlock 	IN WIN32API LONG HMEM
	DECLARE LONG RtlMoveMemory 	IN WIN32API AS CopyFromStr LONG lpDest, STRING @lpSrc, LONG iLen
	RETURN
ENDFUNC

FUNCTION UnloadApiDlls
	CLEAR DLLS OpenClipboard, ;
		CloseClipboard, ;
		EmptyClipboard, ;
		SetClipboardData, ;
		GlobalAlloc, ;
		GlobalFree, ;
		GlobalLock, ;
		GlobalUnlock, ;
		CopyFromStr
	RETURN
ENDFUNC


FUNCTION get_nombre_mes
LPARAMETERS tcMes as String
LOCAL lcNomMes 
lcNomMes = ""
DO CASE 
CASE tcMes == "1"
	lcNomMes = "Enero"
CASE tcMes == "2"
	lcNomMes = "Febrero"
CASE tcMes == "3"
	lcNomMes = "Marzo"
CASE tcMes == "4"
	lcNomMes = "Abril"
CASE tcMes == "5"
	lcNomMes = "Mayo"
CASE tcMes == "6"
	lcNomMes = "Junio"
CASE tcMes == "7"
	lcNomMes = "Julio"
CASE tcMes == "8"
	lcNomMes = "Agosto"
CASE tcMes == "9"
	lcNomMes = "Septiembre"
CASE tcMes == "10"
	lcNomMes = "Octubre"
CASE tcMes == "11"
	lcNomMes = "Noviembre"
CASE tcMes == "12"
	lcNomMes = "Diciembre"
ENDCASE 
RETURN lcNomMes 
ENDFUNC


Procedure ListarSubCarpetas
 Lparameters lpcDirectorio, lplNoMostrarResultados
 *- listar todos los niveles de subcarpetas
 *- si elijio el disco raiz listará todos los subdirectorios del disco con
 *- todos los subdirectorios contenidos en ellos.
 *- (o sea recorrerá el disco completo -esto puede llevar tiempo en un disco
 *- grande-)
 *- Este procedimiento requiere recursividad.
 Local x, nSon, nNivel
 nNivel = 0
 Dimension aTodaslasCarpertas[1,2]
 BuscarSubDir(lpcDirectorio, @aTodaslasCarpertas, @nNivel)
 nSon = Alen(aTodaslasCarpertas, 1)
 Wait Clear

 If !lplNoMostrarResultados
  *- Nota: Esto es un ejemplo, no es la mejor forma de scan de directorios
  *- en este ejemplo, primero se recorre y luego se muestra, dividiendo las
  *- tareas... Lento!! como compilador de dos pasadas... :))))
  *- Pero el objetivo es mostrar el uso de Adir.
  For x=2 To nSon
   ?"Nombre: ", Displaypath(aTodaslasCarpertas[x,1], 60)
   ??"   ,Nivel:    ", aTodaslasCarpertas[x,2]
   If x > 50
    ?
    ?'Bueno, listo, para muestra basta un boton..., hay ',nSon,' para listar.'
    Exit
   Endif
  Next
 Endif
ENDPROC

Procedure BuscarSubDir
 Parameters lpcDir, aResultDir, vnNivel
 *- procedimiento recursivo
 vnNivel = vnNivel + 1
 Local x, nSon
 Private aArchivos
 nSon = Adir(aArchivos, lpcDir+"*.*", "D")
 For x=1 To nSon
  If "D"$aArchivos[x,5]
   If aArchivos[x,1] == "." Or aArchivos[x,1] == ".."
    Loop
   Endif
   Dimension aResultDir[ALEN(aResultDir,1)+1,2]
   aResultDir[ALEN(aResultDir,1),1] = Addbs(lpcDir+aArchivos[x,1])
   aResultDir[ALEN(aResultDir,1),2] = vnNivel
   BuscarSubDir(Addbs(lpcDir+aArchivos[x,1]), @aResultDir, vnNivel)
  Endif
 Next
Endproc

    

FUNCTION whatsapp
	Declare  Integer FindWindow In WIN32API String , String
	Local lt, lhwnd
	lt = "Whatsapp"
	lhwnd = findwindow (0, lt)
	If lhwnd!= 0
    	 RETURN .t.
	Else
		RETURN .f.
	ENDIF
ENDFUNC 	

FUNCTION ConvertirDivisa(plFrom, plTo)
  LOCAL strmon, lc , lcUrl
  DECLARE LONG URLDownloadToFile IN URLMON.DLL ;
    LONG, STRING, STRING, LONG, LONG
  ERASE "cambio.txt"
  lcURL = "https://www.google.com/finance/quote/"+plfrom+"-"+plto
  IF 0 = URLDownloadToFile(0, lcURL, "cambio.txt", 0, 0)
    TRY
      INKEY(1)
      lc = FILETOSTR("cambio.txt")
      strmon = SUBSTR(lc,AT("data-last-price",lc)+17,10)
    CATCH
      strmon =  "Error de divisas"
    ENDTRY
  ELSE
    strmon =  "No hay conexion"
  ENDIF
  RETURN VAL(strmon)
ENDFUNC


FUNCTION Exp2Excel( cCursor, cFileSave, cTitulo, nModo )
  LOCAL cWarning
  cWarning = "Exportar a EXCEL"
  IF EMPTY(cCursor)
    cCursor = ALIAS()
  ENDIF
  IF TYPE('cCursor') # 'C' OR !USED(cCursor)
    oApp.MENSAjEBOX("Parámetros Inválidos","0+16",cWarning)
    RETURN .F.
  ENDIF

  *********************************

  *** Creación del Objeto Excel ***

  *********************************
  WAIT WINDOW 'Abriendo aplicación Excel.' NOWAIT NOCLEAR
  oExcel = CREATEOBJECT("Excel.Application")
  WAIT CLEAR
  IF TYPE('oExcel') # 'O'
    oApp.MENSAJEBOX("No se puede procesar el archivo porque no tiene la aplicación" ;
      + CHR(13) + "Microsoft Excel instalada en su computador.","0+16",cWarning)
    RETURN .F.
  ENDIF
  oExcel.workbooks.ADD
  LOCAL lnRecno, lnPos, lnPag, lnCuantos, lnRowTit, lnRowPos, i, lnHojas, cDefault
  cDefault = ADDBS(SYS(5)  + SYS(2003))
  SELECT (cCursor)
  lnRecno = RECNO(cCursor)
  GO TOP
  *************************************************

  *** Verifica la cantidad de hojas necesarias  ***

  *** en el libro para la cantidad de datos     ***

  *************************************************

  lnHojas = ROUND(RECCOUNT(cCursor)/65000,0)
  DO WHILE oExcel.Sheets.COUNT < lnHojas
    oExcel.Sheets.ADD
  ENDDO
  lnPos = 0
  lnPag = 0
  DO WHILE lnPos < RECCOUNT(cCursor)
    lnPag = lnPag + 1 && Hoja que se está procesando
    WAIT WINDOWS 'Exportando cursor '  + UPPER(cCursor)  + ' a Microsoft Excel...' ;
      + CHR(13) + '(Hoja '  + ALLTRIM(STR(lnPag))  + ' de '  + ALLTRIM(STR(lnHojas)) ;
      + ')' NOCLEAR NOWAIT
    IF FILE(cDefault  + cCursor  + ".txt")
      DELETE FILE (cDefault  + cCursor  + ".txt")
    ENDIF
    COPY  NEXT 65000 TO (cDefault  + cCursor  + ".txt") DELIMITED WITH CHARACTER ";"
    lnPos = RECNO(cCursor)
    oExcel.Sheets(lnPag).SELECT
    XLSheet = oExcel.ActiveSheet
    XLSheet.NAME = cCursor + '_' + ALLTRIM(STR(lnPag))
    lnCuantos = AFIELDS(aCampos,cCursor)
    ********************************************************
    *** Coloca título del informe (si este es informado) ***
    ********************************************************

    IF !EMPTY(cTitulo)
      XLSheet.Cells(1,1).FONT.NAME = "Arial"
      XLSheet.Cells(1,1).FONT.SIZE = 12
      XLSheet.Cells(1,1).FONT.BOLD = .T.
      XLSheet.Cells(1,1).VALUE = cTitulo
      XLSheet.RANGE(XLSheet.Cells(1,1),XLSheet.Cells(1,lnCuantos)).MergeCells = .T.
      XLSheet.RANGE(XLSheet.Cells(1,1),XLSheet.Cells(1,lnCuantos)).Merge
      XLSheet.RANGE(XLSheet.Cells(1,1),XLSheet.Cells(1,lnCuantos)).HorizontalAlignment = 3
      lnRowPos = 3
    ELSE
      lnRowPos = 2
    ENDIF
    lnRowTit = lnRowPos - 1

    **********************************

    *** Coloca títulos de Columnas ***

    **********************************
 IF nModo=1
 
    FOR i = 1 TO lnCuantos
      lcName  = aCampos(i,1)
      DO CASE
      
      CASE lcName='MASMES'
      lcName='[+60 DIAS]'
      CASE lcName='DMES'
      lcName='[60 DIAS]'
      CASE lcName='APE'
      lcName='APERTURA SOCIO'
      CASE lcName='MUL'
      lcName='MULTAS'
      CASE lcName='AYU'
      lcName='AYUDA SOCIAL'
      CASE lcName='PRE'
      lcName='CREDITO'
      CASE LEFT(lcName,2)='P0'
      lcCadena="select empresa from cgexped where idexp='"+lcName+"'"
      oApp.mexecute(lcCadena)
      lcName=ALLTRIM(sqlresult.empresa)
      OTHERWISE 
      lcCadena="select descrip from rubros where codigo='"+lcName+"'"
      oApp.mexecute(lcCadena)
      IF RECCOUNT("sqlresult")>0
      GO top
      lcName=UPPER(ALLTRIM(sqlresult.descrip))
      ELSE
      lcName=aCampos(i,1)
      ENDIF
      
      ENDCASE
      lcCampo = ALLTRIM(cCursor) + '.' + aCampos(i,1)
      XLSheet.Cells(lnRowTit,i).VALUE=lcname
      XLSheet.Cells(lnRowTit,i).FONT.bold = .T.
      XLSheet.Cells(lnRowTit,i).Interior.ColorIndex = 15
      XLSheet.Cells(lnRowTit,i).Interior.PATTERN = 1
      XLSheet.RANGE(XLSheet.Cells(lnRowTit,i),XLSheet.Cells(lnRowTit,i)).BorderAround(7)
    NEXT
    ELSE
    FOR i = 1 TO lnCuantos
      lcName  = aCampos(i,1)
      lcCampo = ALLTRIM(cCursor) + '.' + aCampos(i,1)
      XLSheet.Cells(lnRowTit,i).VALUE=lcname
      XLSheet.Cells(lnRowTit,i).FONT.bold = .T.
      XLSheet.Cells(lnRowTit,i).Interior.ColorIndex = 15
      XLSheet.Cells(lnRowTit,i).Interior.PATTERN = 1
      XLSheet.RANGE(XLSheet.Cells(lnRowTit,i),XLSheet.Cells(lnRowTit,i)).BorderAround(7)
    NEXT 
    
    ENDIF 
    
    
    
    
    XLSheet.RANGE(XLSheet.Cells(lnRowTit,1),XLSheet.Cells(lnRowTit,lnCuantos)).HorizontalAlignment = 3
    *************************
    *** Cuerpo de la hoja ***
    *************************
    oConnection = XLSheet.QueryTables.ADD("TEXT;"  + cDefault  + cCursor  + ".txt", ;
    XLSheet.RANGE("A"  + ALLTRIM(STR(lnRowPos))))

    WITH oConnection
      .NAME = cCursor
      .FieldNames = .T.
      .RowNumbers = .F.
      .FillAdjacentFormulas = .F.
      .PreserveFormatting = .T.
      .RefreshOnFileOpen = .F.
      .RefreshStyle = 1 && xlInsertDeleteCells
      .SavePassword = .F.
      .SaveData = .T.
      .AdjustColumnWidth = .T.
      .RefreshPeriod = 0
      .TextFilePromptOnRefresh = .F.
      .TextFilePlatform = 850
      .TextFileStartRow = 1
      .TextFileParseType = 1 && xlDelimited
      .TextFileTextQualifier = 1 && xlTextQualifierDoubleQuote
      .TextFileConsecutiveDelimiter = .F.
      .TextFileTabDelimiter = .F.
      .TextFileSemicolonDelimiter = .T.
      .TextFileCommaDelimiter = .F.
      .TextFileSpaceDelimiter = .F.
      .TextFileTrailingMinusNumbers = .T.
      .REFRESH
    ENDWITH
    XLSheet.RANGE(XLSheet.Cells(lnRowTit,1),XLSheet.Cells(XLSheet.ROWS.COUNT,lnCuantos)).FONT.NAME = "Arial"
    XLSheet.RANGE(XLSheet.Cells(lnRowTit,1),XLSheet.Cells(XLSheet.ROWS.COUNT,lnCuantos)).FONT.SIZE = 8
    XLSheet.COLUMNS.AUTOFIT
    XLSheet.Cells(lnRowPos,1).SELECT
    oExcel.ActiveWindow.FreezePanes = .T.
    WAIT CLEAR
  ENDDO

 
WITH oExcel
   WAIT WINDOW "activando numeros...." NOWAIT 
   .ActiveCell.Replace('.',',')  && Comando para reemplazar directo al excel
   .ActiveCell.Replace("&","'")  && Comando para reemplazar directo al excel
ENDWITH

  oExcel.Sheets(1).SELECT
  oExcel.Cells(lnRowPos,1).SELECT

  IF !EMPTY(cFileSave)
    oExcel.DisplayAlerts = .F.
    oExcel.ActiveWorkbook.SAVEAS(cFileSave)
    oExcel.QUIT
  ELSE
    oExcel.VISIBLE = .T.
  ENDIF
 * GO lnRecno
  RELEASE oExcel,XLSheet,oConnection
  IF FILE(cDefault + cCursor + ".txt")
    DELETE FILE (cDefault + cCursor + ".txt")
  ENDIF
  RETURN .T.
ENDFUNC





FUNCTION ColorToRGB(pnColor)
*
LOCAL oRGB
*oRGB=CREATEOBJECT("Custom")
*oRGB.AddProperty("Red",0)
*oRGB.AddProperty("Green",0)
*oRGB.AddProperty("Blue",0)

LOCAL nExp,nBase,nRest,nValue
LOCAL ARRAY aValues[3]
nRest = pnColor
FOR nExp=2 TO 0 STEP -1
nBase = 256 ^ nExp
nValue = INT(nRest / MAX(1,nBase) )
aValues[nExp + 1]=nValue
nRest = nRest - (nValue * nBase)
ENDFOR
parColor=ALLTRIM(STR(aValues[1]))+','+ALLTRIM(STR(aValues[2]))+","+ALLTRIM(STR(aValues[3]))

*oRGB.Red = aValues[1]
*o*RGB.Green = aValues[2]
*oRGB.Blue = aValues[3]

RETURN parColor
*
ENDFUNC

Function isinternetactive (tcurl)
	***********************************
	* PARAMETERS: URL, no olvidar pasar la URL completa, con http:// al inicio
	* Retorna .T. si hay una conexion a internet activa
	*Tekno
	*Wireless Toyz
	*Ypsilanti, Michigan
	***********************************
	tcurl = Iif(Type("tcURL")="C" And !Empty(tcurl),tcurl,"http://www.google.com")

	Declare Integer InternetCheckConnection In wininet;
		STRING lpszUrl,;
		INTEGER dwFlags,;
		INTEGER dwReserved

	Return ( internetcheckconnection(tcurl, 1, 0) == 1)

ENDFUNC


FUNCTION ExisteCampo(tcCampo,tcTabla)
  LOCAL la(1)
  AFIELDS(la,tcTabla)
  RETURN ASCAN(la,tcCampo,1,0,1,15) # 0
ENDFUNC


*-------------------------------------------
* FUNCTION Truncar(tnNro, tnDec)
*-------------------------------------------
* Trunca un número en "n" posiciones decimales
* USO: Truncar(nNumero, nDecimales)
* PARAMETROS: 
*   tnNro = Número a truncar
*   tnDec = Número de cifras decimales a truncar
* RETORNO: Numérico
*-------------------------------------------
FUNCTION Truncar(tnNro, tnDec)
  LOCAL ln
  IF EMPTY(tnDec)
    tnDec = 0
  ENDIF
  ln = 10 ^ tnDec
  RETURN ROUND(INT(tnNro * ln) / ln, tnDec)
ENDFUNC


Function Codi
  *Encripta
  Parameters string_x
  entrega_x = ""
  DIMENSION CRIP(LEN(string_x))
  FOR i = 1 TO LEN(string_x)
      crip(i) = ASC(SUBSTR(string_x,i,1))  && entrega numero
  ENDFOR
  *
  FOR i = 1 TO LEN(string_x)
      crip(i) = crip(i) + 2 && al ASC le suma dos
  ENDFOR
  *
  j = LEN(string_x)
  FOR i = 1 TO LEN(string_x)
      entrega_x = entrega_x + CHR(crip(j))
      j=j-1
  ENDFOR
  Return entrega_x
****************************
FUNCTION DECOD
 *desencripta
 Parameters string_x
 DIMENSION CRIP(LEN(string_x))
 entrega_x = ""
 string_x  = ALLTRIM(string_x)
 FOR i = 1 TO len(string_x)
     crip(i) = ASC(SUBSTR(string_x,i,1))  && entrega numero
 NEXT
 *
 FOR i = 1 TO len(string_x)
     crip(i) = crip(i) - 2
 NEXT
 *
 j = len(string_x)
 FOR i = 1 TO len(string_x)
     entrega_x = entrega_x + CHR(crip(j))
     j=j-1
 NEXT
Return entrega_x


FUNCTION ENVIAR_EXCEL_CON_DSN
LParameters tcDSN, tcUsuario, tcPassword, tcConsulta, tcRango
Local lcMensajeError, lcConsulta, loExcel, loLibro, loHoja, loTabla, lcConexion, lcBaseDatos
 
  lcMensajeError = ""
 
  tcRango = iif(VarType(tcRango) <> "C", "A1", tcRango)    && Si no se definió donde colocar la tabla, se la coloca en la celda A1
 
  *-- Tratamos de crear un objeto Excel
  if Empty(lcMensajeError)
    loExcel = CreateObject("Excel.Application")
    lcMensajeError = iif(VarType(loExcel) <> "O", "No se pudo crear el objeto EXCEL, verifica si está instaldo EXCEL", lcMensajeError)
  endif
 
  *-- Si todo OK, tratamos de crear un libro Excel
  if Empty(lcMensajeError)
    loLibro = loExcel.Workbooks.Add
    lcMensajeError = iif(VarType(loLibro) <> "O", "No se pudo crear el libro de EXCEL", lcMensajeError)
  endif
 
  *-- Si todo OK, tratamos de crear una hoja en el libro Excel
  if Empty(lcMensajeError)
    loHoja = loLibro.Worksheets(1)
    lcMensajeError = iif(VarType(loHoja) <> "O", "No se pudo crear la hoja en el libro EXCEL", lcMensajeError)
  endif
 
  *-- Si todo OK, creamos el string de conexión a la Base de Datos del Firebird, usando el DSN de esa Base de Datos
  if Empty(lcMensajeError)
    lcConexion = "ODBC;DSN=" + tcDSN + ";USER=" + tcUsuario + ";PASSWORD=" + tcPassword
  endif
 
  *-- Si todo OK, tratamos de conectarnos a la Base de Datos del Firebird
  if Empty(lcMensajeError)
    loTabla = loHoja.QueryTables.Add(lcConexion, loHoja.Range(tcRango), tcConsulta)
    lcMensajeError = iif(VarType(loTabla) <> "O", "No se pudo crear la tabla de consulta en la planilla Excel", lcMensajeError)
  endif
 
  *-- Si todo OK, insertamos la tabla en la planilal Excel
  if Empty(lcMensajeError)
    #DEFINE xlInsertEntireRows 2
    loTabla.RefreshStyle = xlInsertEntireRows
    loTabla.Refresh
  endif
 
  *-- Si todoOK, mostramos la planilla Excel
  if Empty(lcMensajeError)
    loExcel.Visible = .T.
  endif
 
  *-- Liberamos de la memoria los objetos que habíamos creado
  loTabla = .NULL.
  loHoja  = .NULL.
  loLibro = .NULL.
  loExcel = .NULL.
 
Return(lcMensajeError)
*


function dmes(dm)
DIMENSION mes(12)
mes(1)='Enero'
mes(2)='Febrero'
mes(3)='Marzo'
mes(4)='Abril'
mes(5)='Mayo'
mes(6)='Junio'
mes(7)='Julio'
mes(8)='Agosto'
mes(9)='Septiembre'
mes(10)='Octubre'
mes(11)='Noviembre'
mes(12)='Diciembre'
RETURN mes(dm)
*--------------------------------------------------


Function PrimerDiaMes(tdFecha) 

* USO: PrimerDiaMes(DATE()) 
LOCAL ld 
ld = GOMONTH(tdFecha,0) 
RETURN ld - day(ld) + 1 

ENDFUNC 
*--------------------------------------------------------------------------------------------------------------------------------------------------------*
* Libera Memoria
*--------------------------------------------------------------------------------------------------
FUNCTION REDUCEMEMORY()
	DECLARE INTEGER SetProcessWorkingSetSize IN kernel32 AS SetProcessWorkingSetSize  ;
		INTEGER hProcess , ;
		INTEGER dwMinimumWorkingSetSize , ;
		INTEGER dwMaximumWorkingSetSize
	DECLARE INTEGER GetCurrentProcess IN kernel32 AS GetCurrentProcess
	NPROC = GETCURRENTPROCESS()
	BB    = SETPROCESSWORKINGSETSIZE(NPROC,-1,-1)
ENDFUNC


*!* Devuelve las direcciones MAC
*!* Sintaxis: MACAddress()
*!* Valor devuelto: lcRetVal
*!* lcRetVal viene expresado como una cadena con el formato: 00-04-76-A4-73-3A, 00-04-76-A4-72-13, ...
FUNCTION MACAddress
  LOCAL lcNBC, lcAdapter, lnAdapter, lcSource, lnSource, lcRetVal, lnLength, lnLEnum, lcLEnum
  *!* Instrucciones DECLARE DLL para manipular NetBIOS
  DECLARE INTEGER GetProcessHeap IN Win32API
  DECLARE INTEGER Netbios IN Netapi32.DLL STRING @lpNBC
  DECLARE INTEGER HeapFree IN Win32API INTEGER hHeap, INTEGER dwFlags, STRING @lpMem
  DECLARE INTEGER HeapAlloc IN Win32API INTEGER hHeap, INTEGER dwFlags, INTEGER dwBytes
  DECLARE INTEGER RtlMoveMemory IN Win32API STRING @lpDestination, INTEGER nSource, INTEGER nBytes
  *!* Valores
  lcRetVal  = ''
  lcNBC     = REPLICATE(CHR(0), 64)
  lcLEnum   = REPLICATE(CHR(0), 256)
  lcAdapter = REPLICATE(CHR(0), 600)
  *!* Reservar buffer memoria
  lnLEnum = HeapAlloc(GetProcessHeap(), BITOR(HEAP_GENERATE_EXCEPTIONS, HEAP_ZERO_MEMORY), 256)
  IF lnLEnum <> 0
    *!* Valores
    lcNBC = CHR(NCBENUM) + REPLICATE(CHR(0), 3) + LongToStr(lnLEnum) + ;
      IntToStr(256) + SUBSTR(lcNBC, 11, 544)
    *!* Enum LAN´s
    IF Netbios(@lcNBC) = 0
      *!* Leer buffer memoria
      lnSource = lnLEnum
      RtlMoveMemory(@lcLEnum, lnSource, 256)
      *!* Valores
      lnLength = ASC(SUBSTR(lcLEnum, 1, 1))
      *!* Examinar LAN`s
      FOR lnCnt = 1 TO lnLength
        *!* Valores
        lcAdapter = REPLICATE(CHR(0), 600)
        lcNBC     = CHR(NCBRESET) + REPLICATE(CHR(0), 47) +  ;
          SUBSTR(lcLEnum, lnCnt+1, 1) + REPLICATE(CHR(0), 15)
        *!* Reset LAN
        IF Netbios(@lcNBC) = 0
          *!* Reservar buffer memoria
          lnAdapter = HeapAlloc(GetProcessHeap(), ;
            BITOR(HEAP_GENERATE_EXCEPTIONS, HEAP_ZERO_MEMORY), 600)
          IF lnAdapter <> 0
            *!* Valores
            lcNBC = CHR(NCBASTAT) + REPLICATE(CHR(0), 3) + LongToStr(lnAdapter) + ;
              IntToStr(600) + '*               ' + REPLICATE(CHR(0), 22) + ;
              SUBSTR(lcLEnum, lnCnt+1, 1) + REPLICATE(CHR(0), 15)
            *!* Status LAN
            IF Netbios(@lcNBC)  = 0
              *!* Leer buffer memoria
              lnSource = lnAdapter
              RtlMoveMemory(@lcAdapter, lnSource, 600)
              *!* Componer cadena MAC con guiones y separar multiples MAC`s con comas
              lcRetVal = lcRetVal + RIGHT(DecToHex(ASC(SUBSTR(lcAdapter, 1, 1))), 2) + ;
                '-' + RIGHT(DecToHex(ASC(SUBSTR(lcAdapter, 2, 1))), 2) + ;
                '-' + RIGHT(DecToHex(ASC(SUBSTR(lcAdapter, 3, 1))), 2) + ;
                '-' + RIGHT(DecToHex(ASC(SUBSTR(lcAdapter, 4, 1))), 2) + ;
                '-' + RIGHT(DecToHex(ASC(SUBSTR(lcAdapter, 5, 1))), 2) + ;
                '-' + RIGHT(DecToHex(ASC(SUBSTR(lcAdapter, 6, 1))), 2) + ;
                IIF(lnCnt = lnLength, '', ',')
            ENDIF
            *!* Liberar buffer memoria
            lcSource = LongToStr(lnAdapter)
            HeapFree(GetProcessHeap(), 0, @lcSource)
          ENDIF
        ENDIF
      ENDFOR
    ENDIF
    *!* Liberar buffer memoria
    lcSource = LongToStr(lnLEnum)
    HeapFree(GetProcessHeap(), 0, @lcSource)
  ENDIF
  *!* Retorno
  RETURN lcRetVal
ENDFUNC
*!* Devuelve las direcciones IP
*!* Sintaxis: IPAddress()
*!* Valor devuelto: lcRetVal
*!* lcRetVal viene expresado como una cadena con el formato: 192.100.100.100, 192.100.100.101, ...
FUNCTION IPAddress
  LOCAL lnCnt, lpWSAData, lpWSHostEnt, lpHostName, lcRetVal, lpHostIp_Addr, ;
    lpHostEnt_Addr, lnHostEnt_Lenght, lnHostEnt_AddrList
  *!* Instrucciones DECLARE DLL para manipular Windows Sockets
  DECLARE INTEGER WSAGetLastError IN WSock32.DLL
  DECLARE INTEGER WSAStartup IN WSock32.DLL INTEGER wVersionRequested , STRING @lpWSAData
  DECLARE INTEGER WSACleanup IN WSock32.DLL
  DECLARE INTEGER gethostname IN WSock32.DLL STRING @lpHostName, INTEGER iHostNameLenght
  DECLARE INTEGER gethostbyname IN WSock32.DLL STRING lpHostName
  DECLARE RtlMoveMemory IN Win32API STRING @lpDest, INTEGER nSource, INTEGER nBytes
  *!* Valores
  lcRetVal           = ''
  lpHostName         = SPACE(256)
  lnHostEnt_Addr     = 0
  lnHostEnt_Lenght   = 0
  lnHostEnt_AddrList = 0
  lnHostIp_Addr      = 0
  lpTempIp_Addr      = CHR(0)
  lpHostIp_Addr      = REPLICATE(CHR(0), 4)
  lpWSHostEnt        = REPLICATE(CHR(0), 4 +4 +2 +2 +4)
  lpWSAData          = REPLICATE(CHR(0), 2 +2 + ;
    WSADESCRIPTION_LEN +1 +WSASYS_STATUS_LEN +1 +2 +2 +4)
  *!* Iniciar Windows Sockets
  IF WSAStartup(WS_VERSION_REQD, @lpWSAData) =  0
    *!* Valores
    lnVersion    = StrToInt(SUBSTR(lpWSAData, 1, 2))
    lnMaxSockets = StrToInt(SUBSTR(lpWSAData, 391, 2))
    *!* Determinar si Windows Sockets responde
    IF gethostname(@lpHostName, 256) <> SOCKET_ERROR
      *!* Valores
      lpHostName = ALLTRIM(lpHostName)
      lnHostEnt_Addr = gethostbyname(lpHostName)
      *!* Determinar si Windows Sockets no dio error
      IF lnHostEnt_Addr <> 0
        *!* Mover bloques de memoria
        RtlMoveMemory(@lpWSHostEnt, lnHostEnt_Addr, 16)
        *!* Valores
        lnHostEnt_AddrList = StrToLong(SUBSTR(lpWSHostEnt, 13, 4))
        lnHostEnt_Lenght   = StrToInt(SUBSTR(lpWSHostEnt, 11, 2))
        *!* Obtener todas las direcciones IP de la máquina
        DO WHILE .T.
          *!* Mover bloques de memoria
          RtlMoveMemory(@lpHostIp_Addr, lnHostEnt_AddrList, 4)
          *!* Valores
          lnHostIp_Addr = StrToLong(lpHostIp_Addr)
          *!* No hay o no quedan más direcciones validas
          IF lnHostIp_Addr = 0
            EXIT
          ELSE
            *!* Separar multiples IP`s con comas
            lcRetVal = lcRetVal + IIF(EMPTY(lcRetVal), '', ',')
          ENDIF
          lpTempIp_Addr = REPLICATE(CHR(0), lnHostEnt_Lenght)
          *!* Mover bloques de memoria
          RtlMoveMemory(@lpTempIp_Addr, lnHostIp_Addr, lnHostEnt_Lenght)
          *!* Componer cadena IP con puntos
          FOR lnCnt = 1 TO lnHostEnt_Lenght
            lcRetVal = lcRetVal + TRANSFORM(ASC(SUBSTR(lpTempIp_Addr, lnCnt, 1))) + ;
              IIF(lnCnt = lnHostEnt_Lenght, '', '.')
          ENDFOR
          *!* Continuar con la siguiente direccion
          lnHostEnt_AddrList = lnHostEnt_AddrList + 4
        ENDDO
      ENDIF
    ENDIF
  ENDIF
  *!* Parar Windows Sockets
  IF WSACleanup() <> 0
    lcRetVal = ''
  ENDIF
  *!* Retorno
  RETURN lcRetVal
ENDFUNC
*!* Obtiene un GUID en formato {nnnnnnnn-nnnn-nnnn-nnnn-nnnnnnnnnnnn}
*!* Sintaxis: GetGuid()
*!* Valor devuelto: lcGuid
FUNCTION GetGuid
  LOCAL lnCnt, lcGuid, lcData1, lcData2, lcData3, lcData4, lcData5
  *!* Instrucciones DECLARE DLL para manipular obtener un GUID
  DECLARE INTEGER CoCreateGuid IN Ole32.DLL STRING @lpGuid
  *!* Valores
  lnCnt   = 0
  lcGuid  = ''
  lcData1 = ''
  lcData2 = ''
  lcData3 = ''
  lcData4 = ''
  lcData5 = ''
  lpGuid  = REPLICATE(CHR(0), 17)
  *!* Obtener el GUID
  IF CoCreateGuid(@lpGuid) = 0
    *!* Valores
    lcData1 = RIGHT(TRANSFORM(StrToLong(LEFT(lpGuid, 4)), '@0'), 8)           && Los 8 primeros digitos
    lcData2 = RIGHT(TRANSFORM(StrToLong(SUBSTR(lpGuid, 5, 2)), '@0'), 4)      && Los 4 segundos digitos
    lcData3 = RIGHT(TRANSFORM(StrToLong(SUBSTR(lpGuid, 7, 2)), '@0'), 4)      && Los 4 terceros digitos
    lcData4 = RIGHT(TRANSFORM(StrToLong(SUBSTR(lpGuid, 9, 1)), '@0'), 2) + ;
      RIGHT(TRANSFORM(StrToLong(SUBSTR(lpGuid, 10, 1)), '@0'), 2)              && Los 4 cuartos digitos
    lcData5 = ''
    *!* Los 12 digitos finales
    FOR lnCnt = 1 TO 6
      lcData5 = lcData5 + RIGHT(TRANSFORM(StrToLong(SUBSTR(lpGuid, 10 + lnCnt, 1))), 2)
    ENDFOR
    *!* Verifica la longitud de los 12 digitos finales. Si son menores de 12 es que el resto son 0
    IF LEN(lcData5) < 12
      lcData5 = lcData5 + REPLICATE('0', 12 - LEN(lcData5))
    ENDIF
    *!* Valores
    lcGuid = '{' + lcData1 + '-' + lcData2 + '-' + lcData3 + '-' + lcData4 + '-' + lcData5 + '}'
  ENDIF
  *!* Retorno
  RETURN lcGuid
ENDFUNC
********************************************************************************
** Libreria de funciones de conversion de tipo                                **
********************************************************************************

*!* Convierte un long integer a un 4-byte character string
*!* Sintaxis: LongToStr(tnLongVal)
*!* Valor devuelto: lcRetStr
*!* Argumentos: tnLongVal
*!* lnLongVal especifica el long integer a convertir
FUNCTION LongToStr
  LPARAMETERS tnLongVal
  LOCAL lnCnt, lcRetStr, lnLongVal
  *!* Valores
  lcRetStr  = ''
  lnLongVal = IIF(EMPTY(tnLongVal), 0, tnLongVal)
  *!* Convertir
  FOR lnCnt = 24 TO 0 STEP -8
    lcRetStr  = CHR(INT(lnLongVal/(2^lnCnt))) + lcRetStr
    lnLongVal = MOD(lnLongVal, (2^lnCnt))
  NEXT
  *!* Retorno
  RETURN lcRetStr
ENDFUNC

*!* Convierte un 4-byte character string a un long integer
*!* Sintaxis: StrToLong(tcLongStr)
*!* Valor devuelto: lnRetval
*!* Argumentos: tcLongStr
*!* tcLongStr especifica el 4-byte character string a convertir
FUNCTION StrToLong
  LPARAMETERS tcLongStr
  LOCAL lnCnt, lnRetVal, lcLongStr
  *!* Valores
  lnRetVal  = 0
  lcLongStr = IIF(EMPTY(tcLongStr), '', tcLongStr)
  *!* Convertir
  FOR lnCnt = 0 TO 24 STEP 8
    lnRetVal  = lnRetVal + (ASC(lcLongStr) * (2^lnCnt))
    lcLongStr = RIGHT(lcLongStr, LEN(lcLongStr) - 1)
  NEXT
  *!* Retorno
  RETURN lnRetVal
ENDFUNC

*!* Convierte un integer a un 2-byte character string
*!* Sintaxis: IntToStr(tnIntVal)
*!* Valor devuelto: lcRetStr
*!* Argumentos: tnIntVal
*!* lnIntVal especifica el integer a convertir
FUNCTION IntToStr
  LPARAMETERS tnIntVal
  LOCAL lnCnt, lcRetStr, lnIntVal
  *!* Valores
  lcRetStr = ''
  lnIntVal = IIF(EMPTY(tnIntVal), 0, tnIntVal)
  *!* Convertir
  FOR lnCnt = 8 TO 0 STEP -8
    lcRetStr = CHR(INT(lnIntVal/(2^lnCnt))) + lcRetStr
    lnIntVal = MOD(lnIntVal, (2^lnCnt))
  NEXT
  *!* Retorno
  RETURN lcRetStr
ENDFUNC

*!* Convierte un 2-byte character string a un integer
*!* Sintaxis: StrToInt(tcIntStr)
*!* Valor devuelto: lnRetval
*!* Argumentos: tcIntStr
*!* tcIntStr especifica el 2-byte character string a convertir
FUNCTION StrToInt
  LPARAMETERS tcIntStr
  LOCAL lnCnt, lnRetVal, lcIntStr
  *!* Valores
  lnRetVal = 0
  lcIntStr = IIF(EMPTY(tcIntStr), '', tcIntStr)
  *!* Convertir
  FOR lnCnt = 0 TO 8 STEP 8
    lnRetVal = lnRetVal + (ASC(lcIntStr) * (2^lnCnt))
    lcIntStr = RIGHT(lcIntStr, LEN(lcIntStr) - 1)
  NEXT
  *!* Retorno
  RETURN lnRetVal
ENDFUNC

*!* Convierte un numero decimal a una hex character string
*!* Sintaxis: DecToHex(tnDecNumber)
*!* Valor devuelto: lcHexNumber
*!* Argumentos: tnDecNumber
*!* tnDecNumber especifica el numero decimal a convertir
FUNCTION DecToHex
  LPARAMETERS tnDecNumber
  LOCAL lnLength, lnTempHex, lcHexNumber, lnDecNumber
  *!* Valores
  lcHexNumber = ''
  lnDecNumber = IIF(EMPTY(tnDecNumber), 0, tnDecNumber)
  *!* Convertir
  DO CASE
    CASE lnDecNumber = 0
      lcHexNumber = '0x00000000'
    CASE lnDecNumber > 0
      lcHexNumber = TRANSFORM(lnDecNumber, '@0')
    OTHERWISE
      lcHexNumber = TRANSFORM(ABS(lnDecNumber), '@0')
      lnLength    = IIF(SUBSTR(lcHexNumber, 3, 1) = ;
        '0', LEN(SUBSTR(lcHexNumber, Not At('0', lcHexNumber, 2))), ;
        LEN(TRANSFORM(ABS(lnDecNumber), '@0')) - 2)
      lnTempHex   = 0xFFFFFFFF
      lcHexNumber = TRANSFORM(lnTempHex - ABS(lnDecNumber) + 1, '@0')
  ENDCASE
  *!* Retorno
  RETURN lcHexNumber
ENDFUNC

*------------------------------------------------------------
* FUNCTION Semana(tdFecha, tnPriDiaSem)
*------------------------------------------------------------
* Retorna el número de semana de una Fecha
* USO: Semana(DATE(2004,06,03),2)
* PARAMETROS:
*    tdFecha     = Fecha
*    tnPriDiaSem = Primer día de la semana (1=Domingo, ..., 7=Sábado)
* RETORNO: Numérico
*------------------------------------------------------------
FUNCTION Semana(tdFecha, tnPriDiaSem)
  IF EMPTY(tdFecha)
    RETURN 0
  ENDIF
  IF EMPTY(tnPriDiaSem)
    tnPriDiaSem = 1
  ENDIF
  RETURN INT((tdFecha - DATE(YEAR(tdFecha),1,1) + ;
    7 - DOW(tdFecha,tnPriDiaSem)) / 7) + 1
ENDFUNC

*------------------------------------------------------------
* FUNCTION InvSemana(tnSemana, tnAnio, tnNroDiaSem, tnPriDiaSem)
*------------------------------------------------------------
* Retorna una fecha a partir de un número de semana
* USO: InvSemana(23,2004,5,2)
* PARAMETROS:
*    tnSemana    = Número de semana
*    tnAnio      = Año de la semana
*    tnNroDiaSem = Número del día de la semana (1=Domingo, ..., 7=Sábado)
*    tnPriDiaSem = Primer día de la semana (1=Domingo, ..., 7=Sábado)
* RETORNO: Fecha
*------------------------------------------------------------
FUNCTION InvSemana(tnSemana, tnAnio, tnNroDiaSem, tnPriDiaSem)
  IF EMPTY(tnAnio)
    tnAnio = YEAR(DATE())
  ENDIF
  IF EMPTY(tnNroDiaSem)
    tnNroDiaSem = 1
  ENDIF
  IF EMPTY(tnPriDiaSem)
    tnPriDiaSem = 1
  ENDIF
  RETURN DATE(tnAnio,1,1) + (tnSemana * 7) - 7 + ;
    tnNroDiaSem - DOW(DATE(tnAnio,1,1),tnPriDiaSem)
ENDFUNC
*------------------------------------------------------------



**************************************************************************
*-- Funcion: fGetClima
*--    almacena en un array por referncia el estado del clima
*--
*-- Parametros tcPais: String, Nombre del pais
*--    tcCiudad: String, Nombre de la ciudad
*--    taResultado: Array por referencia, estado del clima
*--    tcError: String por referencia, almacena error
*-- Retorna  0:Error, >1:webService consumido correctamente
*--
*-- Fecha:    2012/01/10
*-- Creo  Jose Guillermo Ortiz Hernandez
**************************************************************************
FUNCTION fGetClima
 LPARAMETERS tcPais, tcCiudad, taResultado, tcError
 
 LOCAL loSoapClient, loSoapClientUrl, lnResult
 DIMENSION taResultado[5]
 lnResult=0
 
 *!* Creando web Service
 TRY 
  loSoapClient   = CREATEOBJECT("MSSOAP.SoapClient30")
  loSoapClientUrl  = [http://www.webservicex.net/globalweather.asmx?WSDL]
  
  IF VARTYPE(loSoapClient)=='O'
   loSoapClient.MSSoapInit(loSoapClientUrl)
   lcXml = loSoapClient.GetWeather(tcCiudad,tcPais)
  ENDIF  
  
  IF "CURRENTWEATHER"$UPPER(lcXml)
   lnResult=ALEN(taResultado,1)
   taResultado[1]=STREXTRACT(lcXml,"<Location>","</Location>")
   taResultado[2]=STREXTRACT(lcXml,"<Time>","</Time>")
   taResultado[3]=STREXTRACT(lcXml,"<RelativeHumidity>","</RelativeHumidity>")
   taResultado[4]=STREXTRACT(lcXml,"<Status>","</Status>")
   taResultado[5]=STREXTRACT(STREXTRACT(lcXml,"<Temperature>","</Temperature>"),"(",")")
  ELSE
   tcError="Error:"+lcXml
  ENDIF 
 CATCH TO loError
  tcError="Error:"+loError.message
 ENDTRY 
  
 RETURN lnResult
*************************
FUNCTION consultaDatos
 LPARAMETERS arg1, arg2, arg3, arg4, arg5, arg6, arg7, taResultado, tcError
 LOCAL loSoapClient, loSoapClientUrl, lnResult
 DIMENSION taResultado[4]
 lnResult=0
 *!* Creando web Service
 TRY 
  loSoapClient   = CREATEOBJECT("MSSOAP.SoapClient30")
  loSoapClientUrl  = [http://datosec.com/app/datosfiscales/consultaDeDatos.php?wsdl]
  
  IF VARTYPE(loSoapClient)=='O'
   loSoapClient.MSSoapInit(loSoapClientUrl)
   lcXml = loSoapClient.consultaDeDatos.php(arg1, arg2, arg3, arg4, arg5, arg6, arg7)
  ENDIF  
  
  IF "CURRENTWEATHER"$UPPER(lcXml)
   lnResult=ALEN(taResultado,1)
   taResultado[1]=STREXTRACT(lcXml,"<identificacion>","</identificacion>")
   taResultado[2]=STREXTRACT(lcXml,"<razonsocial>","</razonsocial>")
   taResultado[3]=STREXTRACT(lcXml,"<tipo>","</tipo>")
   taResultado[4]=STREXTRACT(lcXml,"<mensaje>","</mensaje>")
   ELSE
   tcError="Error:"+lcXml
  ENDIF 
 CATCH TO loError
  tcError="Error:"+loError.message
 ENDTRY 
  
 RETURN lnResult
ENDFUNC 

FUNCTION MODULO11
PARAMETER AIL
* *
* --------------------------------------------------------------------------------------------- *
* ESTE PROGRAMA SE ENCARGA DE RECIBIR UNA CADENA DE 48 DIGITOS Y DEVOLVER EL DIGITO VERIFICADOR *
* CON EL MODULO 11 CON UN CHEQUE PONDERADO DE 2 *
* SE UTILIZA PARA LA FACTUACION ELECTRONICA *
* --------------------------------------------------------------------------------------------- *
* *
LOCAL FEA01,FEA02,FEA03,FEA04,I,PIVOTE,CANTIDADTOTAL,CADENAINVERTIDA
*
FEA01=ALLTRIM(AIL)
FEA02=LEN(FEA01)
*
CADENAINVERTIDA=''
FOR I=FEA02 TO 1 STEP -1
CADENAINVERTIDA=CADENAINVERTIDA+SUBSTR(FEA01,I,1)
ENDFOR

PIVOTE=2
CANTIDADTOTAL=0
FOR I=1 TO FEA02
IF PIVOTE=8
PIVOTE=2
ENDIF
FEA03=INT(VAL(SUBSTR(CADENAINVERTIDA,I,1)))*PIVOTE
CANTIDADTOTAL=CANTIDADTOTAL+FEA03
PIVOTE=PIVOTE+1
ENDFOR
CANTIDADTOTAL=11-MOD(CANTIDADTOTAL,11)
IF CANTIDADTOTAL=11
CANTIDADTOTAL=0
ELSE
IF CANTIDADTOTAL=10
CANTIDADTOTAL=1
ENDIF
ENDIF
RETURN(CANTIDADTOTAL)




FUNCTION valdigitosri()
PARAMETERS lcValue

digVal='1'
*Substr(lcValue,3,1)
Do Case
	Case digVal='9'
	Dimension N(9), r(9), nx(9)	
		nx(1)=4
		nx(2)=3
		nx(3)=2
		nx(4)=7
		nx(5)=6
		nx(6)=5
		nx(7)=4
		nx(8)=3
		nx(9)=2
		lstring=Substr(lcValue,1,9)
		cod=Substr(lcValue,10,1)
		For i=1 To 9
			lxs=Substr(lcValue,i,1)
			N(i)=Val(lxs)
			r(i)=N(i)*nx(i)
		Endfor
		tx=0
		For i=1 To 9
				tx=tx+r(i)
		ENDFOR
		x=(tx % 11)
		IF x>0
		x=11-x
		ENDIF 
	Case digVal='6'
	Dimension N(8), r(8), nx(8)	
		nx(1)=3
		nx(2)=2
		nx(3)=7
		nx(4)=6
		nx(5)=5
		nx(6)=4
		nx(7)=3
		nx(8)=2
		lstring=Substr(lcValue,1,9)
		cod=Substr(lcValue,9,1)
		For i=1 To 8
			lxs=Substr(lcValue,i,1)
			N(i)=Val(lxs)
			r(i)=N(i)*nx(i)
		Endfor
		tx=0
		For i=1 To 8
				tx=tx+r(i)
		ENDFOR
		x=(tx % 11)
		IF x>0
		x=11-x
		ENDIF 
	OTHERWISE
	Dimension N(9), r(9), nx(9)
		nx(1)=2
		nx(2)=1
		nx(3)=2
		nx(4)=1
		nx(5)=2
		nx(6)=1
		nx(7)=2
		nx(8)=1
		nx(9)=2
		lstring=Substr(lcValue,1,9)
		cod=Substr(lcValue,10,1)
		For i=1 To 9
			lxs=Substr(lcValue,i,1)
			N(i)=Val(lxs)
			r(i)=N(i)*nx(i)
		Endfor
		tx=0
		For i=1 To 9
			If r(i)>9
				ty=Alltrim(Str(r(i)))
				ty1=Val(Substr(ty,1,1))
				ty2=Val(Substr(ty,2,1))
				tx=tx+ty1+ty2
			Else
				tx=tx+r(i)
			Endif
		Endfor
		vx=Val(Substr(Alltrim(Str(tx)),1,1))
		vx=(vx+1)*10
		x=vx-tx
		If x=10
			x=0
		Endif

Endcase

*StringValida=SUBSTR(lcvalue,1,3)


cod2=Alltrim(Str(x))

RETURN cod2

*If cod<>cod2
*	RETURN .f.
*Else
*	RETURN .t.
*Endif
ENDFUNC


FUNCTION QuitarChr(tcCadena)
 RETURN CHRTRAN(tcCadena, 'ŸáéíóúÀÁÉÍÓÚÑñÿÒàèìòùÀÈÌÒÙ".?¡#&¨°½ºª´º/\ÐÃ±',"NaeiouAAEIOUNnNOaeiouAEIOUN")
ENDFUNC


FUNCTION QuitarAcentos(tcCadena)
 RETURN CHRTRAN(tcCadena, 'ÉŸáéíóúÀÁÉÍÓÚÑñÿÒàèìòùÀÈÌÒÙ".-_?¡#&¨°%½ºª´º/\ÐÃ±',"ENaeiouAAEIOUNnNOaeiouAEIOUN")
ENDFUNC

FUNCTION Quitartildes(tcCadena)
  RETURN CHRTRAN(tcCadena, 'ÉŸáéíóúÀÁÉÍÓÚÑñÿÒàèìòùÀÈÌÒÙ".-_?¡#&¨tilde;amp´º/\ÐÃ±',"ENaeiouAAEIOUNnNOaeiouAEIOUN")
ENDFUNC

Function RPCP17()
	Local lcEntry, lcBuffer, lcOldError, lcCommaPos, lcVal, llError
	lcEntry = 'inicioRapido'
	lcBuffer = Space(10) + Chr(0)
	lcOldError = On('ERROR')
	If GetPrivStr("Config", lcEntry, "", ;
			@lcBuffer, Len(lcBuffer), ;
			CURDIR() + INIFILE) > 0
		On Error llError = .T.
		lnCommaPos = At("=", lcBuffer)
		lnVal = Val(Substr(lcBuffer, lnCommaPos + 1))
		On Error &lcOldError
		If !llError
			Return lnVal
		Else
			Return 0
		Endif
	Endif
ENDFUNC

Function rpcp15()
	Local lcEntry, lcBuffer, lcOldError, lcCommaPos, lcVal, llError
	lcEntry = 'cierres'
	lcBuffer = Space(10) + Chr(0)
	lcOldError = On('ERROR')
	If GetPrivStr("Config", lcEntry, "", ;
			@lcBuffer, Len(lcBuffer), ;
			CURDIR() + INIFILE) > 0
		On Error llError = .T.
		lnCommaPos = At("=", lcBuffer)
		lnVal = Val(Substr(lcBuffer, lnCommaPos + 1))
		On Error &lcOldError
		If !llError
			Return lnVal
		Else
			Return 0
		Endif
	Endif
Endfunc
Function rpcp14()
	Local lcEntry, lcBuffer, lcOldError, lcCommaPos, lcVal, llError
	lcEntry = 'presupuestos'
	lcBuffer = Space(10) + Chr(0)
	lcOldError = On('ERROR')
	If GetPrivStr("Config", lcEntry, "", ;
			@lcBuffer, Len(lcBuffer), ;
			CURDIR() + INIFILE) > 0
		On Error llError = .T.
		lnCommaPos = At("=", lcBuffer)
		lnVal = Val(Substr(lcBuffer, lnCommaPos + 1))
		On Error &lcOldError
		If !llError
			Return lnVal
		Else
			Return 0
		Endif
	Endif
Endfunc
Function rpcp13()
	Local lcEntry, lcBuffer, lcOldError, lcCommaPos, lcVal, llError
	lcEntry = 'leySolidaria'
	lcBuffer = Space(10) + Chr(0)
	lcOldError = On('ERROR')
	If GetPrivStr("Config", lcEntry, "", ;
			@lcBuffer, Len(lcBuffer), ;
			CURDIR() + INIFILE) > 0
		On Error llError = .T.
		lnCommaPos = At("=", lcBuffer)
		lnVal = Val(Substr(lcBuffer, lnCommaPos + 1))
		On Error &lcOldError
		If !llError
			Return lnVal
		Else
			Return 0
		Endif
	Endif
Endfunc

Function rpcp12()
	Local lcEntry, lcBuffer, lcOldError, lcCommaPos, lcVal, llError
	lcEntry = 'impRecibo'
	lcBuffer = Space(10) + Chr(0)
	lcOldError = On('ERROR')
	If GetPrivStr("Config", lcEntry, "", ;
			@lcBuffer, Len(lcBuffer), ;
			CURDIR() + INIFILE) > 0
		On Error llError = .T.
		lnCommaPos = At("=", lcBuffer)
		lnVal = Val(Substr(lcBuffer, lnCommaPos + 1))
		On Error &lcOldError
		If !llError
			Return lnVal
		Endif
	Endif
Endfunc


Function rpcp11()
	Local lcEntry, lcBuffer, lcOldError, lcCommaPos, lcVal, llError
	lcEntry = 'cashdrawer'
	lcBuffer = Space(10) + Chr(0)
	lcOldError = On('ERROR')
	If GetPrivStr("Config", lcEntry, "", ;
			@lcBuffer, Len(lcBuffer), ;
			CURDIR() + INIFILE) > 0
		On Error llError = .T.
		lnCommaPos = At("=", lcBuffer)
		lnVal = Val(Substr(lcBuffer, lnCommaPos + 1))
		On Error &lcOldError
		If !llError
			Return lnVal
		Endif
	Endif
Endfunc

Function rpcp10()
	Local lcEntry, lcBuffer, lcOldError, lcCommaPos, lcVal, llError
	lcEntry = 'cxco'
	lcBuffer = Space(10) + Chr(0)
	lcOldError = On('ERROR')
	If GetPrivStr("Config", lcEntry, "", ;
			@lcBuffer, Len(lcBuffer), ;
			CURDIR() + INIFILE) > 0
		On Error llError = .T.
		lnCommaPos = At("=", lcBuffer)
		lnVal = Val(Substr(lcBuffer, lnCommaPos + 1))
		On Error &lcOldError
		If !llError
			Return lnVal
		Endif
	Endif
Endfunc

Function rpcp9()
	Local lcEntry, lcBuffer, lcOldError, lcCommaPos, lcVal, llError
	lcEntry = 'DV'
	lcBuffer = Space(10) + Chr(0)
	lcOldError = On('ERROR')
	If GetPrivStr("Config", lcEntry, "", ;
			@lcBuffer, Len(lcBuffer), ;
			CURDIR() + INIFILE) > 0
		On Error llError = .T.
		lnCommaPos = At("=", lcBuffer)
		lnVal = Val(Substr(lcBuffer, lnCommaPos + 1))
		On Error &lcOldError
		If !llError
			Return lnVal
		Endif
	Endif
Endfunc


Function rpcp7()
	Local lcEntry, lcBuffer, lcOldError, lcCommaPos, lcVal, llError
	lcEntry = 'facManual'
	lcBuffer = Space(10) + Chr(0)
	lcOldError = On('ERROR')
	If GetPrivStr("Config", lcEntry, "", ;
			@lcBuffer, Len(lcBuffer), ;
			CURDIR() + INIFILE) > 0
		On Error llError = .T.
		lnCommaPos = At("=", lcBuffer)
		lnVal = Val(Substr(lcBuffer, lnCommaPos + 1))
		On Error &lcOldError
		If !llError
			Return lnVal
		Endif
	Endif
Endfunc



Function rpcp1()
	Local lcEntry, lcBuffer, lcOldError, lcCommaPos, lcVal, llError
	lcEntry = 'timerenabled'
	lcBuffer = Space(10) + Chr(0)
	lcOldError = On('ERROR')
	If GetPrivStr("Config", lcEntry, "", ;
			@lcBuffer, Len(lcBuffer), ;
			CURDIR() + INIFILE) > 0
		On Error llError = .T.
		lnCommaPos = At("=", lcBuffer)
		lnVal = Val(Substr(lcBuffer, lnCommaPos + 1))
		On Error &lcOldError
		If !llError
			Return lnVal
		Endif
	Endif
Endfunc

Function rpcp2()
	Local lcEntry, lcBuffer, lcOldError, lcCommaPos, lcVal, llError
	lcEntry = 'btnStyle'
	lcBuffer = Space(10) + Chr(0)
	lcOldError = On('ERROR')
	If GetPrivStr("Config", lcEntry, "", ;
			@lcBuffer, Len(lcBuffer), ;
			CURDIR() + INIFILE) > 0
		On Error llError = .T.
		lnCommaPos = At("=", lcBuffer)
		lnVal = Val(Substr(lcBuffer, lnCommaPos + 1))
		On Error &lcOldError
		If !llError
			Return lnVal
		Endif
	Endif
Endfunc

Function rpcp3()
	Local lcEntry, lcBuffer, lcOldError, lcCommaPos, lcVal, llError
	lcEntry = 'prnfac'
	lcBuffer = Space(10) + Chr(0)
	lcOldError = On('ERROR')
	If GetPrivStr("Config", lcEntry, "", ;
			@lcBuffer, Len(lcBuffer), ;
			CURDIR() + INIFILE) > 0
		On Error llError = .T.
		lnCommaPos = At("=", lcBuffer)
		lnVal = Val(Substr(lcBuffer, lnCommaPos + 1))
		On Error &lcOldError
		If !llError
			Return lnVal
		Endif
	Endif
Endfunc

Function rpcp4()
	Local lcEntry, lcBuffer, lcOldError, lcCommaPos, lcVal, llError
	lcEntry = 'busavd'
	lcBuffer = Space(10) + Chr(0)
	lcOldError = On('ERROR')
	If GetPrivStr("Config", lcEntry, "", ;
			@lcBuffer, Len(lcBuffer), ;
			CURDIR() + INIFILE) > 0
		On Error llError = .T.
		lnCommaPos = At("=", lcBuffer)
		lnVal = Val(Substr(lcBuffer, lnCommaPos + 1))
		On Error &lcOldError
		If !llError
			Return lnVal
		Endif
	Endif
Endfunc
Function rpcp5()
	Local lcEntry, lcBuffer, lcOldError, lcCommaPos, lcVal, llError
	lcEntry = 'dismsg'
	lcBuffer = Space(10) + Chr(0)
	lcOldError = On('ERROR')
	If GetPrivStr("Config", lcEntry, "", ;
			@lcBuffer, Len(lcBuffer), ;
			CURDIR() + INIFILE) > 0
		On Error llError = .T.
		lnCommaPos = At("=", lcBuffer)
		lnVal = Val(Substr(lcBuffer, lnCommaPos + 1))
		On Error &lcOldError
		If !llError
			Return lnVal
		Endif
	Endif
Endfunc

Function rpcp6()
	Local lcEntry, lcBuffer, lcOldError, lcCommaPos, lcVal, llError
	lcEntry = 'VF'
	lcBuffer = Space(10) + Chr(0)
	lcOldError = On('ERROR')
	If GetPrivStr("Config", lcEntry, "", ;
			@lcBuffer, Len(lcBuffer), ;
			CURDIR() + INIFILE) > 0
		On Error llError = .T.
		lnCommaPos = At("=", lcBuffer)
		lnVal = Val(Substr(lcBuffer, lnCommaPos + 1))
		On Error &lcOldError
		If !llError
			Return lnVal
		Endif
	Endif
Endfunc

Function rpcp8()
	Local lcEntry, lcBuffer, lcOldError, lcCommaPos, lcVal, llError
	lcEntry = 'acRuc'
	lcBuffer = Space(10) + Chr(0)
	lcOldError = On('ERROR')
	If GetPrivStr("Config", lcEntry, "", ;
			@lcBuffer, Len(lcBuffer), ;
			CURDIR() + INIFILE) > 0
		On Error llError = .T.
		lnCommaPos = At("=", lcBuffer)
		lnVal = Val(Substr(lcBuffer, lnCommaPos + 1))
		On Error &lcOldError
		If !llError
			Return lnVal
		Endif
	Endif
Endfunc

Function printercfg()
	Local lcEntry, lcBuffer, lcOldError, lcCommaPos, lcVal, llError

	lcEntry = 'PRINTERCFG'
	lcBuffer = Space(10) + Chr(0)
	lcOldError = On('ERROR')

	*-- Read the window position from the INI file
	If GetPrivStr("Printers", lcEntry, "", ;
			@lcBuffer, Len(lcBuffer), ;
			CURDIR() + INIFILE) > 0
		*-- If an error occurs while parsing the string,
		*-- just ignore the string and use the form's
		*-- defaults
		On Error llError = .T.
		lnCommaPos = At("=", lcBuffer)
		lnVal = Val(Substr(lcBuffer, lnCommaPos + 1))
		On Error &lcOldError
		If !llError
			Return lnVal
		Endif
	Endif

Endfunc

Function multilogs()
	Local lcEntry, lcBuffer, lcOldError, lcCommaPos, lcVal, llError

	lcEntry = 'Multilogs'


	lcBuffer = Space(10) + Chr(0)
	lcOldError = On('ERROR')

	*-- Read the window position from the INI file
	If GetPrivStr("WindowPositions", lcEntry, "", ;
			@lcBuffer, Len(lcBuffer), ;
			CURDIR() + INIFILE) > 0
		*-- If an error occurs while parsing the string,
		*-- just ignore the string and use the form's
		*-- defaults
		On Error llError = .T.
		lnCommaPos = At("=", lcBuffer)
		lnVal = Val(Substr(lcBuffer, lnCommaPos + 1))
		On Error &lcOldError
		If !llError
			Return lnVal
		Endif
	Endif

Endfunc

Function despvp()
	Local lcEntry, lcBuffer, lcOldError, lcCommaPos, lcVal, llError

	lcEntry = 'despvp'


	lcBuffer = Space(10) + Chr(0)
	lcOldError = On('ERROR')

	*-- Read the window position from the INI file
	If GetPrivStr("WindowPositions", lcEntry, "", ;
			@lcBuffer, Len(lcBuffer), ;
			CURDIR() + INIFILE) > 0
		*-- If an error occurs while parsing the string,
		*-- just ignore the string and use the form's
		*-- defaults
		On Error llError = .T.
		lnCommaPos = At("=", lcBuffer)
		lnVal = Val(Substr(lcBuffer, lnCommaPos + 1))
		On Error &lcOldError
		If !llError
			Return lnVal
		Endif
	Endif

Endfunc


Function ptoventa()
	Local lcEntry, lcBuffer, lcOldError, lcCommaPos, lcVal, llError

	lcEntry = 'ptoventa'


	lcBuffer = Space(10) + Chr(0)
	lcOldError = On('ERROR')

	*-- Read the window position from the INI file
	If GetPrivStr("WindowPositions", lcEntry, "", ;
			@lcBuffer, Len(lcBuffer), ;
			CURDIR() + INIFILE) > 0
		*-- If an error occurs while parsing the string,
		*-- just ignore the string and use the form's
		*-- defaults
		On Error llError = .T.
		lnCommaPos = At("=", lcBuffer)
		lnVal = Val(Substr(lcBuffer, lnCommaPos + 1))
		On Error &lcOldError
		If !llError
			Return lnVal
		Endif
	Endif

Endfunc


Function autosavex()
	Local lcEntry, lcBuffer, lcOldError, lcCommaPos, lcVal, llError

	lcEntry = 'autosave'


	lcBuffer = Space(10) + Chr(0)
	lcOldError = On('ERROR')

	*-- Read the window position from the INI file
	If GetPrivStr("WindowPositions", lcEntry, "", ;
			@lcBuffer, Len(lcBuffer), ;
			CURDIR() + INIFILE) > 0
		*-- If an error occurs while parsing the string,
		*-- just ignore the string and use the form's
		*-- defaults
		On Error llError = .T.
		lnCommaPos = At("=", lcBuffer)
		lnVal = Val(Substr(lcBuffer, lnCommaPos + 1))
		On Error &lcOldError
		If !llError
			Return lnVal
		Endif
	Endif

Endfunc



Function leeAdmin()
	Local lcEntry, lcBuffer, lcOldError, lcCommaPos, lcVal, llError

	lcEntry = 'Admin'


	lcBuffer = Space(10) + Chr(0)
	lcOldError = On('ERROR')

	*-- Read the window position from the INI file
	If GetPrivStr("WindowPositions", lcEntry, "", ;
			@lcBuffer, Len(lcBuffer), ;
			CURDIR() + INIFILE) > 0
		*-- If an error occurs while parsing the string,
		*-- just ignore the string and use the form's
		*-- defaults
		On Error llError = .T.
		lnCommaPos = At("=", lcBuffer)
		lnVal = Alltrim(Substr(lcBuffer, lnCommaPos + 1))
		On Error &lcOldError
		If !llError
			Return lnVal
		Endif
	Endif
Endfunc


Function SetPath()
	Local lcSys16, ;
		lcProgram

	lcSys16 = Sys(16)
	lcProgram = Substr(lcSys16, At(":", lcSys16) - 1)

	Cd Left(lcProgram, Rat("\", lcProgram))
	*-- Si estamos ejecutando directamente MAIN.PRG,
	*-- usar CD para ir hasta el directorio primario
	If Right(lcProgram, 3) = "FXP"
		Cd ..
	Endif
	Set Path To sacfin,formas,clase, reportes, bmp, photos, XML
	Set Classlib To clases, lmcal, lmgraph, zip

Endfunc


Function numero(num)

	Local S_Billo
	Local S_MilMill
	Local S_Mill
	Local S_Mil
	Local S_Cien
	Local S_Cents
	Local No_Hay_Mil
	Local Tex_Num
	Local Str_Num

	S_Billo = ""
	S_MilMill = ""
	S_Mill = ""
	S_Mil = ""
	S_Cien = ""
	S_Cents = ""
	No_Hay_Mil = .T.
	Tex_Num = ""
	Str_Num = ""


	Str_Num =Alltrim(Transform(Abs(num),"999999999999999.99"))

	Do While Int(Len(Str_Num)/3)!=Len(Str_Num)/3
		Str_Num = "0" + Str_Num
	Enddo

	If Val(Str_Num) < 1
		Tex_Num = " Cero"
	Endif

	If Len(Str_Num)> 18 .Or. Str_Num = "***"
		Tex_Num = "*****"
		Return Tex_Num
	Endif

	* Billones //
	If Len(Str_Num) = 18
		S_Billo = Substr(Str_Num,1,3)
		Tex_Num = Tex_Num + det_qty(@S_Billo)
		Tex_Num = Tex_Num + Iif( Substr(Str_Num,1,3)="001" .And. Len(Tex_Num) <= 4, ;
			" Billon", " Billones")
		Str_Num = Substr(Str_Num,4,15)
	Endif

	* Miles de Millones //
	If Len(Str_Num) = 15
		S_MilMill = Substr(Str_Num,1,3)
		se_pone = Iif(Val(S_MilMill)>0,.T.,.F.)
		Tex_Num = Tex_Num + det_qty(@S_MilMill)
		If se_pone
			Tex_Num = Tex_Num + " Mil"
		Endif
		Str_Num = Substr(Str_Num,4,15)
	Endif


	* Millones //
	If Len(Str_Num) = 12
		S_Mill = Substr(Str_Num,1,3)
		se_pone = Iif(Val(S_Mill)>0,.T.,.F.)
		Tex_Num = Tex_Num + det_qty(@S_Mill)
		Tex_Num = Tex_Num + Iif( Substr(Str_Num,1,3)="001" And Not "Mil"$Tex_Num," Millon",Iif(Val(S_MilMill)>0 .Or. se_pone," Millones",""))
		Str_Num = Substr(Str_Num,4,9)
	Endif


	* Miles //
	If Len(Str_Num) = 9
		S_Mil = Substr(Str_Num,1,3)
		No_Hay_Mil  = Iif(Val(S_Mil)>0,.F.,.T.)
		Tex_Num = Tex_Num + det_qty(@S_Mil)
		Tex_Num = Tex_Num + Iif(Substr(Str_Num,1,3)>"000", " Mil", "")
		Str_Num = Substr(Str_Num,4,6)
	Endif

	* Cienes //
	If Len(Str_Num) = 6
		S_Cien = Substr(Str_Num,1,3)
		peso=Iif(Val(S_Cien)= 1 And No_Hay_Mil,.T.,.F.)
		Tex_Num = Tex_Num + det_qty(@S_Cien)
		Str_Num = Substr(Str_Num,4,3)
	Endif

	If " Un "==Left(Tex_Num,4)
		Tex_Num=Substr(Tex_Num,4)
	Endif

	Return(Ltrim(Tex_Num))

	**
	** Función  Det_qty(n)
	** Determina cantidad.


Function det_qty(N)

	Local Ct
	Local Xc
	Local Dc
	Local tx
	Declare Ct[9]
	Declare Xc[29]
	Declare Dc[9]

	Ct[1] = " Ciento"
	Ct[2] = " Doscientos"
	Ct[3] = " Trescientos"
	Ct[4] = " Cuatrocientos"
	Ct[5] = " Quinientos"
	Ct[6] = " Seiscientos"
	Ct[7] = " Setecientos"
	Ct[8] = " Ochocientos"
	Ct[9] = " Novecientos"

	Xc[1] = " Un"
	Xc[2] = " Dos"
	Xc[3] = " Tres"
	Xc[4] = " Cuatro"
	Xc[5] = " Cinco"
	Xc[6] = " Seis"
	Xc[7] = " Siete"
	Xc[8] = " Ocho"
	Xc[9] = " Nueve"
	Xc[10]= " Diez"
	Xc[11]= " Once"
	Xc[12]= " Doce"
	Xc[13]= " Trece"
	Xc[14]= " Catorce"
	Xc[15]= " Quince"
	Xc[16]= " Dieciseis"
	Xc[17]= " Diecisiete"
	Xc[18]= " Dieciocho"
	Xc[19]= " Diecinueve"
	Xc[20]= " Veinte"
	Xc[21]= " Veintiun"
	Xc[22]= " Veintidos"
	Xc[23]= " Veintitres"
	Xc[24]= " Veinticuatro"
	Xc[25]= " Veinticinco"
	Xc[26]= " Veintiseis"
	Xc[27]= " Veintisiete"
	Xc[28]= " Veintiocho"
	Xc[29]= " Veintinueve"

	Dc[1] = ""
	Dc[2] = ""
	Dc[3] = " Treinta"
	Dc[4] = " Cuarenta"
	Dc[5] = " Cincuenta"
	Dc[6] = " Sesenta"
	Dc[7] = " Setenta"
	Dc[8] = " Ochenta"
	Dc[9] = " Noventa"

	tx= ""
	If N = "100"
		Return " Cien"
	Endif

	tx = tx + Iif(Val(Substr(N,1,1))>0, Ct[val(substr(n,1,1))], "")
	tx = tx + Iif(Val(Substr(N,2,2))>0 And Val(Substr(N,2,2))<30,Xc[val(substr(n,2,2))], "")
	tx = tx + Iif(Val(Substr(N,2,2))>29 , Dc[val(substr(n,2,1))]+ Iif(Val(Substr(N,3,1))>0," y"+Xc[val(substr(n,3,1))],""), "")
	Return(tx)

	*FUNCTION PrimerPlano

	*LOCAL nHwnd


	*IF NOT "FOXTOOLS" $ SET("LIBRARY")
	*SET LIBRARY TO ..\LIBS\FOXTOOLS.fll ADDITIVE
	*ENDIF

	*IF NOT "FOXTOOLS" $ SET("LIBRARY")
	*RETURN
	*ENDIF

	*nHwnd = MainHwnd()

	*DECLARE ;
	Integer SetForegroundWindow ;
	IN WIN32API ;
	Integer nHwnd


	*** Activación
	*SetForegroundWindow ( nHwnd)


	*ENDFUNC


Function SubExtract 
Para mcCadena,mcSimbolo,mnVeces,mcCampo 
        lcCadena = '' 
        lnLetIni=1 
        lnPosSim=0 
        If mnVeces!=0 Then 
                *Se busca una subcadena 
                For i=1 To mnVeces 
                        lnPosSim = At(mcSimbolo,mcCadena,i) 
                        If lnPosSim!=0 Then 
                                *Sigue siendo diferente de cero por lo que encontro otro símbolo 
                                lcCadena = Substr(mcCadena,lnLetIni,lnPosSim-lnLetIni) 
                                lnLetIni = lnPosSim+1 
                        Else 
                                If lnLetIni<=Len(mcCadena) Then 
                                        lcCadena = Substr(mcCadena,lnLetIni,Len(mcCadena)) 
                                        lnLetIni = Len(mcCadena)+1 
                                Else 
                                        lcCadena = ' ' 
                                        Exit 
                                EndIf 
                        EndIf 
                EndFor 
        Else 
                *Se muestra toda la cadena sin símbolos 
                For i=1 To Len(mcCadena) 
                         If SubStr(mcCadena,i,i)!=mcSimbolo Then 
                                 lcCadena = lcCadena+SubStr(mcCadena,i,1) 
                         Else 
                                 *lcCadena = lcCadena+' ' 
                                 lcCadena = lcCadena+IIF(Empty(mcCampo),' ',' '+Allt(mcCampo)+' ') 
                         EndIf 
                EndFor 
        EndIf 
Return lcCadena 

PROCEDURE mailOutlookfe(mailEmpresa, filePdf, fileXml, ctext)
	#DEFINE olMailItem	0
		LOCAL loOutlook AS Outlook.APPLICATION, ;
			loMsg AS Outlook.MESSAGE
			loOutlook = CREATEOBJECT( 'Outlook.Application' )
		loMsg = loOutlook.CreateItem( olMailItem )
		WITH loMsg
			.Recipients.ADD(mailEmpresa)
			.Subject = oApp.empresa   
			.Attachments.ADD(filePdf)
          	.Attachments.ADD(fileXml)
			.HTMLBody = ctext
			.SEND()
		ENDWITH
		RELEASE loMsg, loOutlook
ENDPROC 
 


PROCEDURE mailOutlook(mailEmpresa, filePdf)
	#DEFINE olMailItem	0
		LOCAL loOutlook AS Outlook.APPLICATION, ;
			loMsg AS Outlook.MESSAGE
			loOutlook = CREATEOBJECT( 'Outlook.Application' )
		loMsg = loOutlook.CreateItem( olMailItem )
		WITH loMsg
			.Recipients.ADD(mailEmpresa)
			.Subject = oApp.empresa
          	.Attachments.ADD(filePdf )
		*	.HTMLBody = FILETOSTR( THIS.Report2Mail )
			.SEND()
		ENDWITH
		RELEASE loMsg, loOutlook
ENDPROC 
*---------------------------
	Procedure NAV(url)
*---------------------------
	With z.explorer
		.Navigate(url)
		Do While This.explorer.ReadyState # 4
			DoEvents
		Enddo
	Endwith


*********************************************
Define Class shellexplorer2 As OleControl
*********************************************
	OleClass = 'shell.explorer.2'
	Top=0
	Height=390
	Width=590

********************************************
Enddefine



 
PROCEDURE xmlproc(x as String, nLev as Integer)   as void
   LOCAL cTagName, cContents, mterm
   do while .t.
      cTagName = STREXTRACT(x,"<",">")
      IF LEN(cTagName) = 0   && no tag found
         ??' ',x   && print out raw string as contents
         exit
      endif
      IF RIGHT(cTagName,1) = '/'   && like "<region/>"
         cTagName = LEFT(cTagName, LEN(cTagName)-1)
         cContents=""
         mterm = "<"+cTagName+"/>"   && "<region/>"
      else
         mterm = "</"+cTagName+">"   && "</region>"
         cContents = STREXTRACT(x,"<"+cTagName+">", mterm,1,2)
      endif
      xmlproc(cContents, nLev+1)
      x = STREXTRACT(x, mterm)   && get the rest of the xml
   ENDDO

PROCEDURE colorProducto
   PARAMETERS nCantidad
      DO CASE
        CASE nCantidad<=0
            lnColor = RGB(255,157,157)
        CASE nCantidad>50 AND nCantidad<100
            lnColor = RGB(255,197,138)
        CASE nCantidad>100
            lnColor = RGB(183,255,183)
      ENDCASE

      RETURN lnColor
ENDPROC

FUNCTION tomail(cmensaje)
*LPARAMETERS cMensaje
LOCAL loCfg, loMsg, lcFile, loErr
TRY
  loCfg = CREATEOBJECT("CDO.Configuration")
  WITH loCfg.Fields
    .Item("http://schemas.microsoft.com/cdo/configuration/smtpserver") = "smtp.gmail.com"
    .Item("http://schemas.microsoft.com/cdo/configuration/smtpserverport") = 465
    .Item("http://schemas.microsoft.com/cdo/configuration/sendusing") = 2
    .Item("http://schemas.microsoft.com/cdo/configuration/smtpauthenticate") = .T.
    .Item("http://schemas.microsoft.com/cdo/configuration/smtpusessl") = .T.
    .Item("http://schemas.microsoft.com/cdo/configuration/sendusername") = "sacfinprofesional@gmail.com"
    .Item("http://schemas.microsoft.com/cdo/configuration/sendpassword") = "qwertpoiuy0993"
    .Update
  ENDWITH
  loMsg = CREATEOBJECT ("CDO.Message")
  WITH loMsg
    .Configuration = loCfg
    *-- Remitenete y destinatarios
    .From = "SacfinPRO <sacfinprofesional@gmail.com>"
    .To = "riospava8@gmail.com"
    .Cc = "sacfinprofesional@gmail.com"
    *- Notificación de lectura
    .Fields("urn:schemas:mailheader:disposition-notification-to") = .From
    .Fields("urn:schemas:mailheader:return-receipt-to") = .From
    .Fields.Update
    *-- Tema
    .Subject = "Sacfin Profesional " + TTOC(DATETIME())
    .TextBody = cmensaje
    *-- Envio el mensaje
    .Send()
  ENDWITH
CATCH TO loErr 
  MESSAGEBOX("No se pudo enviar el mensaje" + CHR(13) + ;
    "Error: " + TRANSFORM(loErr.ErrorNo) + CHR(13) + ;
    "Mensaje: " + loErr.Message , 16, "Error")
FINALLY
  loMsg = NULL
  loCfg = NULL
ENDTRY
ENDFUNC 



FUNCTION hex2dec
PARAMETERS hexnum
STORE 0 TO decnum 
STORE '' TO tempnum
IF LEN(ALLTRIM(hexnum)) < 4
   hexnum = PADL(hexnum, 4, '0')
ENDIF ( LEN(ALLTRIM(hexnum)) < 4 )
STORE LEN(hexnum)-1 TO indx
FOR i = 1 TO LEN(hexnum)
   DO CASE
      CASE SUBSTR(UPPER(hexnum), i, 1) == "F"
         tempnum = '15'
      CASE SUBSTR(UPPER(hexnum), i, 1) == "E"
         tempnum = '14'
      CASE SUBSTR(UPPER(hexnum), i, 1) == "D"
         tempnum = '13'
      CASE SUBSTR(UPPER(hexnum), i, 1) == "C"
         tempnum = '12'
      CASE SUBSTR(UPPER(hexnum), i, 1) == "B"
         tempnum = '11'
      CASE SUBSTR(UPPER(hexnum), i, 1) == "A"
         tempnum = '10'
      OTHERWISE
         tempnum = SUBSTR(hexnum, i, 1)
   ENDCASE
   decnum = decnum + (VAL(tempnum) * (16^indx))
   indx = indx - 1
ENDFOR ( i )
RETURN decnum

FUNCTION EoM(tdFecha)
  LOCAL ld
  ld = GOMONTH(tdFecha,1)
  RETURN ld - DAY(ld)
ENDFUNC


FUNCTION BoM(tdFecha)
  RETURN DATE(YEAR(tdFecha),MONTH(tdFecha),1)
ENDFUNC 
*--------------------------------------------------
* Clase cWord
* Autor: LMG
*--------------------------------------------------
DEFINE CLASS MyGridOrd AS GRID
  *-- Puntero actual al objeto Header
  HEADER = .F.
  HEADERHEIGHT = 25
  *-- Habilita el orden de las columnas
  Order_Enabled = .F.
  NAME = "MyGridOrd"
  PROCEDURE Order_Column
    LPARAMETERS toColumn, tcField
    LOCAL tcCaption, tlWordWrap
    DO CASE
      CASE PEMSTATUS(toColumn,"Header1",5)
        tcCaption = toColumn.Header1.CAPTION
        tlWordWrap = toColumn.Header1.WORDWRAP
        toColumn.REMOVEOBJECT('Header1')
      CASE PEMSTATUS(toColumn,"MyHeader",5)
        tcCaption = toColumn.MyHeader.CAPTION
        tlWordWrap = toColumn.MyHeader.WORDWRAP
        toColumn.REMOVEOBJECT('MyHeader')
    ENDCASE
    toColumn.ADDOBJECT('MyHeader', 'MyHeaderOrd', tcField)
    toColumn.MyHeader.CAPTION = tcCaption
    toColumn.MyHeader.WORDWRAP = tlWordWrap
  ENDPROC
  PROCEDURE Order_All
    LOCAL lo, lc
    FOR EACH lo IN THIS.COLUMNS
      *-- No ordena las columnas que tengan algun valor en la propiedad TAG
      IF EMPTY(lo.TAG)
        lc =  SUBSTR(lo.CONTROLSOURCE,AT(".", lo.CONTROLSOURCE) + 1)
        *-- Quita los caracteres especiales del ControlSource
        lc = CHRTRAN(lc, ["'+-/*().,;], [])
        THIS.Order_Column(lo, lc)
      ENDIF
    ENDFOR
  ENDPROC
  PROCEDURE INIT
    DODEFAULT()
    IF THIS.Order_Enabled
      THIS.Order_All()
    ENDIF
  ENDPROC
ENDDEFINE

*------------------------------------------------------
* Clase Column y Header para ordenar las columnas
* de una Grilla con un Click en el Header
*------------------------------------------------------
DEFINE CLASS MyColumnOrd AS COLUMN
  *-- Nada
ENDDEFINE

DEFINE CLASS MyHeaderOrd AS HEADER
  FONTSIZE = 8
  FONTBOLD = .T.
  ALIGNMENT = 2
  nNoReg = 0
  cField = ""
  nOrder = 0
  cFieldType = "U"
  lCyclic = .F. && El orden pasa de ASC > DESC > NO ORDEN > ASC > Etc...
  PROCEDURE INIT(tcField)
    LOCAL  ln1, ln2
    THIS.cField = UPPER(tcField)
    ln1 = AFIELDS(laFields, THIS.PARENT.PARENT.RECORDSOURCE)
    IF ln1 > 0
      ln2 = ASCAN(laFields, THIS.cField, -1, -1, 1, 11)
      IF ln2 > 0
        THIS.cFieldType = laFields(ln2, 2)
      ENDIF
    ENDIF
    IF NOT INLIST(THIS.cFieldType, "U", "G", "M", "W")
      THIS.PICTURE = LOCFILE(HOME(4) + "Bitmaps\Tlbr_w95\DELETE.BMP", "BMP")
      THIS.MOUSEPOINTER = 15 && Mano
    ENDIF
  ENDPROC
  PROCEDURE CLICK
    IF INLIST(THIS.cFieldType, "U", "G", "M", "W")
      *- No se puede ordenar estos tipos de campos
      RETURN
    ENDIF
    THIS.nNoReg = MIN(RECCOUNT(THIS.PARENT.PARENT.RECORDSOURCE), ;
      RECNO(THIS.PARENT.PARENT.RECORDSOURCE))
    IF VARTYPE(THIS.PARENT.PARENT.HEADER) == "O" AND !ISNULL(THIS.PARENT.PARENT.HEADER)
      THIS.PARENT.PARENT.HEADER.PICTURE = LOCFILE(HOME(4) + "Bitmaps\Tlbr_w95\DELETE.BMP", "BMP")
      IF THIS.PARENT.PARENT.HEADER.cField <> THIS.cField
        THIS.PARENT.PARENT.HEADER.nOrder = 0
      ENDIF
    ENDIF
    DO CASE
      CASE THIS.nOrder = 0
        *-- Sin Orden, pasa a ASCending
        IF ATAGINFO(laTag,"",THIS.PARENT.PARENT.RECORDSOURCE) > 0 AND ASCAN(laTag,THIS.cField,-1,-1,1,1) > 0
          *-- Existe el TAG
        ELSE
          LOCAL lcSetSafety
          lcSetSafety = SET("Safety")
          SET SAFETY OFF
          SELECT (THIS.PARENT.PARENT.RECORDSOURCE)
          EXECSCRIPT( "INDEX ON " + THIS.cField + " TO " + THIS.cField + " ADDITIVE")
          SET SAFETY &lcSetSafety
        ENDIF
        EXECSCRIPT("SET ORDER TO " + THIS.cField + " IN " + THIS.PARENT.PARENT.RECORDSOURCE + " ASCENDING")
        THIS.PARENT.PARENT.HEADER = THIS
        THIS.PICTURE = LOCFILE(HOME(4) + "Bitmaps\Tlbr_w95\SORTASC.BMP", "BMP")
      CASE THIS.nOrder = 1
        *-- Orden ASC, pasa a DESCending
        IF ATAGINFO(laTag,"",THIS.PARENT.PARENT.RECORDSOURCE) > 0 AND ASCAN(laTag,THIS.cField,-1,-1,1,1) > 0
          *-- Existe el TAG
        ELSE
          LOCAL lcSetSafety
          lcSetSafety = SET("Safety")
          SET SAFETY OFF
          SELECT (THIS.PARENT.PARENT.RECORDSOURCE)
          EXECSCRIPT( "INDEX ON " + tcField + " TO " + THIS.cField + " ADDITIVE")
          SET SAFETY &lcSetSafety
        ENDIF
        EXECSCRIPT("SET ORDER TO " + THIS.cField + " IN " + THIS.PARENT.PARENT.RECORDSOURCE + " DESCENDING")
        THIS.PARENT.PARENT.HEADER = THIS
        THIS.PICTURE = LOCFILE(HOME(4) + "Bitmaps\Tlbr_w95\SORTDES.BMP", "BMP")
      CASE THIS.nOrder = 2 AND THIS.lCyclic
        *-- Orden DESC, pasa a Sin Orden
        EXECSCRIPT("SET ORDER TO 0 IN " + THIS.PARENT.PARENT.RECORDSOURCE)
        THIS.PARENT.PARENT.HEADER = THIS
        THIS.PICTURE = LOCFILE(HOME(4) + "Bitmaps\Tlbr_w95\DELETE.BMP", "BMP")
    ENDCASE
    THIS.nOrder = MOD(THIS.nOrder + 1, IIF(THIS.lCyclic,3,2))
    THIS.PARENT.PARENT.REFRESH()
    IF THIS.nNoReg > 0
      GO (THIS.nNoReg) IN (THIS.PARENT.PARENT.RECORDSOURCE)
    ENDIF
  ENDPROC
  PROCEDURE RIGHTCLICK
    IF VARTYPE(THIS.PARENT.PARENT.HEADER) <> "O"
      *-- Sin orden
      RETURN
    ENDIF
    *-- Con RightClick (Clic Derecho) quito cualquier orden
    THIS.nNoReg = MIN(RECCOUNT(THIS.PARENT.PARENT.RECORDSOURCE), ;
      RECNO(THIS.PARENT.PARENT.RECORDSOURCE))
    EXECSCRIPT("SET ORDER TO 0 IN " + THIS.PARENT.PARENT.RECORDSOURCE)
    THIS.PARENT.PARENT.HEADER.nOrder = 0
    THIS.PARENT.PARENT.HEADER.PICTURE = LOCFILE(HOME(4) + "Bitmaps\Tlbr_w95\DELETE.BMP", "BMP")
    THIS.PARENT.PARENT.HEADER = THIS
    THIS.PARENT.PARENT.REFRESH()
    IF THIS.nNoReg > 0
      GO (THIS.nNoReg) IN (THIS.PARENT.PARENT.RECORDSOURCE)
    ENDIF
  ENDPROC
ENDDEFINE


*------------------------------------------------
FUNCTION _PlayWave(lcWaveFile,lnPlayType)
*------------------------------------------------
* Ejecuta un archivo .WAV
* USO: _PlayWave( [,])
*     Arch_WAV = Ruta completa del archivo .WAV
*     Tipo_Ejecucion = 1 - Ejecución en background (default)
*                      0 - La aplicación espera la ejecución
*                      2 - Si el archivo no existe, no ejecuta el default
*                      4 - Apaga el sonido que se está ejecutando 
*                      8 - Continuado  
* RETORNA: .T. Si el sonido fue ejecutado
*------------------------------------------------
lnPlayType = IIF(TYPE("lnPlayType")="N",lnPlayType,1)
DECLARE INTEGER PlaySound ;
   IN WINMM.dll  ;
   STRING cWave, ;
   INTEGER nModule, ;
   INTEGER nType
RETURN IIF(PlaySound(lcWaveFile,0,lnPlayType) = 1, .T., .F.)
ENDFUNC

PROCEDURE autorepo
LPARAMETERS cCursor, cTitulo
*
LOCAL cRepo, nLong, sFont, cFont, cCampos, nMaxCol, sExtra

cRepo = SYS(2015) + '.frx'
*
IF VARTYPE(cCursor) # 'C'
  WAIT WINDOW "Faltan Datos"
ENDIF
IF VARTYPE(cTitulo) # 'C'
  cTitulo = ''
ENDIF

cFont = 'Calibri'  && Fuente de letra a usar
nMaxCol = 225      && Nº máximo de columnas (depende de fuente)
nLong = 0
cCampos = ''

* Establecer anchura, limites y tamaño fuente
nCampos = AFIELDS(aCampos, cCursor)
FOR xx = 1 TO nCampos
  nLong = nLong + aCampos(xx, 3)
  IF nLong > nMaxCol
    cTitulo = cTitulo + '    ***'
    EXIT
  ELSE
    IF EMPTY(cCampos)
      cCampos = cCampos + aCampos(xx,1)
    ELSE
      cCampos = cCampos + ', ' +aCampos(xx,1)
    ENDIF
  ENDIF
ENDFOR

* Ajusto tamaño de fuente depende long. datos
* 'sExtra' para ajustar campos (depende de ver. VFP)
DO CASE
  CASE nLong > 190
    sFont = 7
    sExtra = IIF(VERSION(5) / 100 = 9, 120, -320)

  CASE nLong > 160
    sFont = 8
    sExtra = IIF(VERSION(5) / 100 = 9, 200, -170)

  CASE nLong > 135
    sFont = 9
    sExtra = IIF(VERSION(5) / 100 = 9, 360, -110)

  OTHERWISE
    sFont = 10
    sExtra = IIF(VERSION(5) / 100 = 9, 450, 180)
ENDCASE

* Crear un report y pasar a realizar ajustes
CREATE REPORT (cRepo) FROM DBF(cCursor) FIELDS &cCampos COLUMN WIDTH 256
*
USE (cRepo) IN 0 ALIAS mirepor EXCL
SELECT mirepor
*
* Cambiar texto 'Page' por 'Página' en caso de runtime en ingles
REPLACE EXPR WITH ["Página "] FOR ALLTRIM(EXPR) = ["Page "] IN mirepor
*
* Cambiar la fuente para todos 'labels' y 'campos'
REPLACE ALL fontface WITH cFont FOR INLIST(objtype, 5, 8)

* Cambiar tamaño fuente y estilo para 'labels' encabezado columnas
REPLACE ALL FONTSIZE WITH sFont, fontstyle WITH 3  FOR objtype=5 AND Vpos=0 IN mirepor

* Reducir tamaño fuente para todos 'campos'
REPLACE ALL FONTSIZE WITH sFont - 1  FOR objtype = 8

* Cambiar tamaño fuente y estilo para 'labels' y 'campos' del pie de pagina
REPLACE FONTSIZE WITH sFont - 1, fontstyle WITH 2 FOR ALLTRIM(EXPR) = [DATE()] IN mirepor
REPLACE FONTSIZE WITH sFont - 1, fontstyle WITH 2 FOR ALLTRIM(EXPR) = ["Página "] IN mirepor
REPLACE FONTSIZE WITH sFont - 1, fontstyle WITH 2 FOR ALLTRIM(EXPR) = [_PAGENO] IN mirepor
*
* Añadir línea separación en pie de pagina
GOTO TOP
LOCATE FOR ALLTRIM(mirepor.EXPR) = [_PAGENO]
miW = mirepor.hpos + mirepor.WIDTH + 100
miV = mirepor.Vpos -100
*
APPEND BLANK IN mirepor
REPLACE mirepor.objtype WITH 6
REPLACE mirepor.Vpos WITH miV
REPLACE mirepor.WIDTH WITH miW
REPLACE mirepor.HEIGHT WITH 105
REPLACE mirepor.penpat WITH 8
REPLACE mirepor.supalways WITH .T.
REPLACE mirepor.platform WITH 'WINDOWS'
*
* Añadir línea separación en encabezado
GOTO TOP
LOCATE FOR mirepor.objtype=5 AND mirepor.Vpos=0
*
miV = mirepor.Vpos + mirepor.HEIGHT
*
APPEND BLANK IN mirepor
REPLACE mirepor.objtype WITH 6
REPLACE mirepor.Vpos WITH miV
REPLACE mirepor.WIDTH WITH miW
REPLACE mirepor.HEIGHT WITH 105
REPLACE mirepor.penpat WITH 8
REPLACE mirepor.supalways WITH .T.
REPLACE mirepor.platform WITH 'WINDOWS'
*
* Mover todo hacia abajo, para colocar titulo
IF !EMPTY(cTitulo)
  *
  extra = 4000	&& Altura para el titulo
  GOTO TOP
  REPLACE ALL Vpos WITH Vpos + extra FOR INLIST(objtype, 5, 6, 8) IN mirepor
  REPLACE ALL HEIGHT WITH HEIGHT + extra FOR objcode = 1 IN mirepor
  *
  * Añadir Titulo
  APPEND BLANK IN mirepor
  REPLACE mirepor.platform WITH 'WINDOWS'
  REPLACE mirepor.objtype WITH 5
  REPLACE mirepor.hpos WITH 100
  REPLACE mirepor.fontface WITH cFont
  REPLACE mirepor.fontstyle WITH 4
  REPLACE mirepor.FONTSIZE WITH 16
  REPLACE mirepor.WIDTH WITH 70000
  REPLACE mirepor.HEIGHT WITH 2800
  REPLACE mirepor.supalways WITH .T.
  REPLACE mirepor.EXPR WITH ["&cTitulo"]
  REPLACE mirepor.mode WITH 1
  *
ENDIF
*
* Ajustar 'labels' columnas segun version VFP
REPLACE ALL mirepor.Vpos WITH mirepor.Vpos - sExtra FOR mirepor.objtype=5 AND mirepor.Vpos = extra
*
DELETE ALL FOR objtype = 26 IN mirepor
PACK
*
USE IN mirepor
*
* Mandar impresion
oForm = CREATEOBJECT("Form")
WITH oForm
  .CAPTION = "Vista Previa "
  .WINDOWTYPE = 1
  .WIDTH = _SCREEN.WIDTH - 16
  .HEIGHT = _SCREEN.HEIGHT - 16
  *
  SELECT &cCursor
  GOTO TOP
  REPORT FORM (cRepo) PREVIEW WINDOW (.NAME)
  REPORT FORM (cRepo) TO PRINTER PROMPT NOCONSOLE NOEJECT
  *
  .RELEASE()
ENDWITH
*
* Borrar Report autogenerado
DELETE FILE (JUSTSTEM(cRepo) + '.frx')
DELETE FILE (JUSTSTEM(cRepo) + '.frt')
*
RETURN
ENDPROC 



FUNCTION CONFIGRID(QUEOBJ,_ALIS,LISTACAM,LISTATITULOS,_AUTOF,SININDICES)
  *QUEOBJ= objeto tipo grid
  *_ALIS= alias a utilizar
  *LISTACAM= lista de campos que se asignaran al grid en blanco 
  *          toma todos los campos de la columna
  *LISTATITULOS= lista de titulos personalizados
  *_AUTOF= determina si se ejecutara el auofit o autoajuste de columnas
  *SININDICES = si se desea omitir la indexacion del cursor pasar .t.
  LOCAL NCOLUMNAS
  IF EMPTY(LISTACAM)
    SELECT (_ALIS)
    NCOLUMNAS=FCOUNT()
  ELSE
    NCOLUMNAS=OCCURS(",",LISTACAM)+1
  ENDIF
  LISTACAM=IIF(EMPTY(LISTACAM),"",LISTACAM)
  LISTATITULOS=IIF(EMPTY(LISTATITULOS),"",LISTATITULOS)
  WITH QUEOBJ
    IF UPPER(ALLTRIM(.PARENT.CLASS))="FORM"
      *.PARENT.LOCKSCREEN=.T.
    ENDIF
    .VISIBLE=.F.
    .RECORDSOURCETYPE=1
    .RECORDSOURCE=_ALIS
    .COLUMNCOUNT=NCOLUMNAS
    .FONTSIZE=10
    .FONTNAME="TAHOMA"
    IF !SININDICES
      CARGAHEADER(QUEOBJ)
      CARGAINDICES(_ALIS)
    ENDIF
    LOCAL _comass
    _comass=0
    FOR ms=1 TO NCOLUMNAS
      _comass=_comass+1
      _ka=(GETEXP(ALLTRIM(LISTACAM),",",_comass))
      _titu=(GETEXP(ALLTRIM(LISTATITULOS),",",_comass))
      IF EMPTY(_ka)
        _ka=FIELDS(_comass)
      ENDIF
*       nColumns="column"+alltrim(STR(i))+".removeObject('text1')"
*      nColumns1="column"+alltrim(STR(i))+".AddObject('txtgrid1', 'txtgrid')"
*      nColumns2="column"+alltrim(STR(i))+".txtgrid1.visible=.t."
      .COLUMNS(ms).removeObject('text1')
      .COLUMNS(ms).addObject('txtgrid1','txtgrid')
      .COLUMNS(ms).txtgrid1.visible=.T.
      .COLUMNS(ms).txtgrid1.BACKSTYLE=1
      .COLUMNS(ms).txtgrid1.BORDERSTYLE=0
      .COLUMNS(ms).SPARSE=.F.
      .COLUMNS(ms).CONTROLSOURCE=(_ALIS+"."+ALLTRIM(_ka))
      _mtipca=VARTYPE(EVALUATE((_ALIS+"."+ALLTRIM(_ka))))
      DO CASE
        CASE _mtipca="N"
          .COLUMNS(ms).ALIGNMENT=1
           nWidth=75
        CASE _mtipca="C"
          .COLUMNS(ms).ALIGNMENT=0
        clen=LEN(.COLUMNS(ms).txtgrid1.value)
        IF clen<20
        nWidth=clen*8
        ELSE
        nWidth=clen*4.2
        ENDIF  
        CASE _mtipca="D"
         nWidth=70  
      ENDCASE

      .COLUMNS(ms).Width=IIF(nWidth<75,75,nWidth)

      IF !SININDICES
        .COLUMNS(ms).header2.CAPTION=PROPER(IIF(EMPTY(_titu),_ka,_titu))
        .COLUMNS(ms).header2.ALIGNMENT=2
      ELSE

        .COLUMNS(ms).header1.CAPTION=PROPER(IIF(EMPTY(_titu),_ka,_titu))
        .COLUMNS(ms).header1.ALIGNMENT=2
      ENDIF
      .COLUMNS(ms).FONTNAME=.FONTNAME
      .COLUMNS(ms).FONTSIZE=.FONTSIZE

    ENDFOR

    IF !_AUTOF
      .AUTOFIT()
    ENDIF
    IF UPPER(ALLTRIM(.PARENT.CLASS))="FORM"
      *.PARENT.LOCKSCREEN=.F.
    ENDIF
    .VISIBLE=.T.
  ENDWITH
  
  
  ** asigna encabezado ordenador a columnas del grid
FUNCTION CARGAHEADER(ojec)
  WITH ojec
    FOR _a=1 TO ojec.COLUMNCOUNT
      IF VARTYPE(ojec.COLUMNS(_a).header2)#'O'
        ojec.COLUMNS(_a).ADDOBJECT("header2","cabezas")
      ENDIF
      SELECT (ojec.RECORDSOURCE)
      ojec.COLUMNS(_a).header2.tabla=ojec.RECORDSOURCE
      ojec.COLUMNS(_a).header2.CAPTION=PROPER(FIELD(_a))
      ojec.COLUMNS(_a).header2.TOOLTIPTEXT="Clic para ordenar "
    ENDFOR
  ENDWITH
 
  
  ** indexa el cursor
FUNCTION CARGAINDICES
  LPARAMETERS _dt
  SELECT (_dt)
  lnF = AFIELDS(aa,_dt)
  FOR A_ = 1 TO lnF
    lcField = LOWER(aa[A_, 1])
    lcType = aa[A_, 2]
    IF !ALLTRIM(UPPER(lcType ))$"M B G W U"
      INDEX ON &lcField TAG &lcField
    ENDIF
  ENDFOR
  SELECT (_dt)
  IF buscatag(FIELD(1),(_dt))
    SET ORDER TO (FIELD(1))
  ENDIF
  GO TOP
  
  FUNCTION buscatag
  LPARAMETERS TAG_BUSCADO, TABLAX_
  LOCAL NCOUNT
  SELECT (TABLAX_)
  SET ANSI ON
  SET EXACT ON
  FOR NCOUNT = 1 TO 254
    IF TAG(NCOUNT)=UPPER(TAG_BUSCADO)
  
      RETURN .T.
    ENDIF
  ENDFOR
  RETURN .F.
ENDFUNC

FUNCTION GETEXP
  LPARAMETERS EXP_S, CARAT, PARA_VECES
  LOCAL RETIR, I
  RETIR = ""
  PROPIEDADES_ = EXP_S
  CUCOM = OCCURS(CARAT, (PROPIEDADES_))
  IF .NOT. EMPTY(PROPIEDADES_)
    CUCOM1 = IIF(CUCOM=0, 1, CUCOM+1)
    FOR I = 1 TO CUCOM1
      X_CMP = IIF(CUCOM=0, SUBSTR(PROPIEDADES_, 1, LEN(PROPIEDADES_)), SUBSTR(PROPIEDADES_, ;
        IIF(I=1, 1, AT(CARAT, PROPIEDADES_, (I-1))+1), IIF(AT(CARAT, PROPIEDADES_, I)=0, ;
        LEN(PROPIEDADES_), IIF(I=1, AT(CARAT, PROPIEDADES_, I)-1, ;
        AT(CARAT, PROPIEDADES_, I)-AT(CARAT, PROPIEDADES_, I-1)-1))))
      IF I=PARA_VECES
        RETIR = X_CMP
        EXIT
      ENDIF
    ENDFOR
  ENDIF
  RETURN RETIR
ENDFUNC
*****************



** nuevo header ordenador para las columnas del grid
DEFINE CLASS cabezas AS HEADER
  orden=1
  UBICACION = ""
  FONTSIZE = 9
  ALIGNMENT = 2
  FONTBOLD = .T.
  codigo = ""
  tabla=""
  indice=""
  **
  PROCEDURE INIT
    *If _Screen.VARIA.RESOLUCION>15
      THIS.BACKCOLOR= RGB(0,0,0)
*       RGB(244, 244, 244)
    *Endif
  ENDPROC
  **
  PROCEDURE CLICK
    DO CASE
      CASE THIS.orden=1
        THIS.orden=2
        IF EMPTY(THIS.indice)
          _nin=STREXTRACT(ALLTRIM(THIS.PARENT.CONTROLSOURCE ),".","")
        ELSE
          _nin=ALLTR(THIS.indice)
        ENDIF
        
        SELECT (THIS.tabla)
        IF buscatag(_nin,(THIS.tabla))
          SET ORDER TO (_nin) ASCENDING
          SELECT (THIS.tabla)
          GO TOP
        ENDIF
      CASE THIS.orden=2
        THIS.orden=1
        IF EMPTY(THIS.indice)
          _nin=STREXTRACT(ALLTRIM(THIS.PARENT.CONTROLSOURCE ),".","")
          ELSE
          _nin=ALLTR(THIS.indice)
        ENDIF
        IF buscatag(_nin,(THIS.tabla))
          SELECT (THIS.tabla)
          SET ORDER TO (_nin) DESCENDING
        ENDIF
    ENDCASE
    SELECT (THIS.tabla)
    GO TOP
    THIS.PARENT.PARENT.REFRESH()
  ENDPROC
  **
ENDDEFINE
  




FUNCTION GetErr
* returns error info for the ODBC installer functions
#DEFINE SQL_SUCCESS  0
#DEFINE SQL_SUCCESS_WITH_INFO 1
 
    LOCAL nIndex, cMsg, nBufsize, nErrCode,;
        cResult, nResult
 
    cResult = ""
    FOR nIndex = 1 TO 8
        nBufsize = 512
        cMsg = Repli(Chr(0), nBufsize)
        nErrCode = 0
 
        nResult = SQLInstallerError(nIndex, @nErrCode,;
            @cMsg, nBufsize, @nBufsize)
 
        IF INLIST(nResult, SQL_SUCCESS, SQL_SUCCESS_WITH_INFO)
            cMsg = SUBSTR(cMsg, 1, AT(Chr(0), cMsg)-1)
            cResult = cResult + Iif(nIndex=1, "", Chr(13)+Chr(13)) +;
                "Error: " + LTRIM(STR(nErrCode)) + Chr(13) + cMsg + ".     "
        ELSE
            EXIT
        ENDIF
    ENDFOR
RETURN cResult


FUNCTION FormIsObject()
	*-- Devolver .T. si el formulario activo es de tipo "O" y su clase
	*-- de base es "Form".
	RETURN (TYPE("_screen.activeform") == "O" AND ;
		UPPER(_SCREEN.ACTIVEFORM.BASECLASS) = "FORM")
ENDFUNC

FUNCTION OnShutDown()
	*-- Mensaje personal al que se llama mediante el comando ON SHUTDOWN para indicar
	*-- que el usuario debe salir de Tastrade antes de salir de Visual Foxpro.
	=MESSAGEBOX(CANNOTQUIT_LOC, ;
		MB_ICONEXCLAMATION, ;
		TASTRADE_LOC)
	QUIT
ENDFUNC

FUNCTION calcosto
PARAMETERS xc1, xc2
	aq=SELECT()
	&&buscar tasa de Iva
	lcCadena="select tasa from cgiva where idiva='"+xc2+"'"
	oapp.mexecute(lcCadena)
	lTasa=sqlresult.tasa
	lCosto=xc1+(xc1*ltasa)/100
	SELECT(aq)
	RETURN lcosto
ENDFUNC

FUNCTION desglosaIvacosto
PARAMETERS xc1, xc2
	aq=SELECT()
	&&buscar tasa de Iva
	lcCadena="select tasa from cgiva where idiva='"+xc2+"'"
	oapp.mexecute(lcCadena)
	lTasa=sqlresult.tasa
	lCosto=xc1/(1+(ltasa)/100)
	SELECT(aq)
	RETURN lcosto
ENDFUNC




FUNCTION fecha
PARAMETERS xFec, sfecc, c
IF c=1
  RETURN xfec
ENDIF
xDia=DAY(sfecc)
*xdia1=DAY(sfecc)
xmes=MONTH(xfec)
xYear=YEAR(xfec)

IF xDia<=28
  xdia=IIF(LEN(STR(xdia))=1,"0"+STR(xdia),STR(xdia))
  xmes=xmes+1
  IF xmes>12
    xmes="01"
    xyear=STR(xyear+1)
    elSe
    xmes=IIF(LEN(STR(xmes))=1,"0"+STR(xmes),STR(xmes))
    xyear=STR(xyear)
  ENDIF
  xFec=xdia+"/"+xmes+"/"+xyear
  RETURN CTOD(xfec)
ENDIF 

IF xDia>28 AND xDia<=30
  xdia=IIF(LEN(STR(xdia))=1,"0"+STR(xdia),STR(xdia))
  xmes=xmes+1
  IF xmes=2
    xfec=CTOD("01/03/"+STR(xyear))
    RETURN xfec-1
  endif  
  IF xmes>12
    xmes="01"
    xyear=STR(xyear+1)
    elSe
    xmes=IIF(LEN(STR(xmes))=1,"0"+STR(xmes),STR(xmes))
    xyear=STR(xyear)
  ENDIF
  xFec=xdia+"/"+xmes+"/"+xyear
  RETURN CTOD(xfec)
ENDIF 
IF xDia=31
  xdia="01"
  xmes=xmes+2
  IF xmes>12
    IF xmes=14
    xmes="02"
    ELSE
    xmes="01"
    ENDIF
    
    xyear=STR(xyear+1)
    elSe
    xmes=IIF(LEN(STR(xmes))=1,"0"+STR(xmes),STR(xmes))
    xyear=STR(xyear)
  ENDIF
  xFec=xdia+"/"+xmes+"/"+xyear
  
  RETURN CTOD(xfec)-1
ENDIF 




FUNCTION calculaRet() &&Fuente
PARAMETERS xVal, xMonto
	lcCadena="Select tasa, idcuenta, ncuenta from cgreten where idempresa='"+oApp.lxempresa+"' and idretencion='"+xVal+"'"
	oApp.mexecute(lcCadena)
	nValor=xmonto*(sqlresult.tasa/100)
RETURN ROUND(nValor,2)
ENDFUNC

Function multicod
PARAMETERS xCod
l1=LEFT(ALLTRIM(xCod),1)
l2=LEN(ALLTRIM(xcod))
l3=SUBSTR(xcod,2,l2-1)

IF l1='/'  &&buscar por los ultimos 4 digitos del codigo
TEXT TO lcCadena TEXTMERGE NOSHOW PRETEXT 15
  select cod_master from multicod where cod_eslave like'%<<l3>>%'
ENDTEXT    
ELSE
TEXT TO lcCadena TEXTMERGE NOSHOW PRETEXT 15
	Select cod_master from multicod where cod_eslave='<<xCod>>'
ENDTEXT 	
	
ENDIF
oApp.mexecute(lcCadena)
COUNT TO mcount
IF mcount=0
	RETURN ''
ELSE
	GO TOP 
	RETURN sqlresult.cod_master
ENDIF 
ENDFUNC 




FUNCTION valdigito()
PARAMETERS lcValue

digVal=Substr(lcValue,3,1)
Do Case
	Case digVal='9'
	Dimension N(9), r(9), nx(9)	
		nx(1)=4
		nx(2)=3
		nx(3)=2
		nx(4)=7
		nx(5)=6
		nx(6)=5
		nx(7)=4
		nx(8)=3
		nx(9)=2
		lstring=Substr(lcValue,1,9)
		cod=Substr(lcValue,10,1)
		For i=1 To 9
			lxs=Substr(lcValue,i,1)
			N(i)=Val(lxs)
			r(i)=N(i)*nx(i)
		Endfor
		tx=0
		For i=1 To 9
				tx=tx+r(i)
		ENDFOR
		x=(tx % 11)
		IF x>0
		x=11-x
		ENDIF 
	Case digVal='6'
	Dimension N(8), r(8), nx(8)	
		nx(1)=3
		nx(2)=2
		nx(3)=7
		nx(4)=6
		nx(5)=5
		nx(6)=4
		nx(7)=3
		nx(8)=2
		lstring=Substr(lcValue,1,9)
		cod=Substr(lcValue,9,1)
		For i=1 To 8
			lxs=Substr(lcValue,i,1)
			N(i)=Val(lxs)
			r(i)=N(i)*nx(i)
		Endfor
		tx=0
		For i=1 To 8
				tx=tx+r(i)
		ENDFOR
		x=(tx % 11)
		IF x>0
		x=11-x
		ENDIF 
	OTHERWISE
	Dimension N(9), r(9), nx(9)
		nx(1)=2
		nx(2)=1
		nx(3)=2
		nx(4)=1
		nx(5)=2
		nx(6)=1
		nx(7)=2
		nx(8)=1
		nx(9)=2
		lstring=Substr(lcValue,1,9)
		cod=Substr(lcValue,10,1)
		For i=1 To 9
			lxs=Substr(lcValue,i,1)
			N(i)=Val(lxs)
			r(i)=N(i)*nx(i)
		Endfor
		tx=0
		For i=1 To 9
			If r(i)>9
				ty=Alltrim(Str(r(i)))
				ty1=Val(Substr(ty,1,1))
				ty2=Val(Substr(ty,2,1))
				tx=tx+ty1+ty2
			Else
				tx=tx+r(i)
			Endif
		Endfor
		vx=Val(Substr(Alltrim(Str(tx)),1,1))
		vx=(vx+1)*10
		x=vx-tx
		If x=10
			x=0
		Endif

Endcase

*StringValida=SUBSTR(lcvalue,1,3)


cod2=Alltrim(Str(x))

If cod<>cod2
   IF digVal='9' OR digVal='6'
    RETURN .t.
    ELSE 
	RETURN .f.
   ENDIF
Else
	RETURN .t.
Endif
ENDFUNC



FUNCTION calculaIva()
PARAMETERS xVal
lcCadena="select tasa from cgIva where idIva='"+xVal+"'"
oApp.mexecute(lcCadena)
RETURN sqlresult.tasa
ENDFUNC

*!*	FUNCTION calculaIce()
*!*	PARAMETERS xVal
*!*	TEXT TO lcCadena TEXTMERGE NOSHOW PRETEXT 15 
*!*	select tarifa_especifica as tasa from cg_ice_tarifas  where id_tarifa=<<xVal>>
*!*	ENDTEXT 
*!*	oApp.mexecute(lcCadena)
*!*	RETURN sqlresult.tasa
*!*	ENDFUNC


* Función: CalculaICE
* Parámetros:
*   tnIdProducto: ID del producto en cgprod
*   tnCantidad: Cantidad vendida (ej. unidades, litros)
*   tnVolumen: Volumen por unidad (ej. 1 para botellas de 1L; default 1)
* Retorna: Valor ICE (decimal)

FUNCTION CalculaICE
LPARAMETERS tnIdProducto, tnCantidad, tnVolumen

LOCAL lnICE, lcSQL, lnConn, loCursor, lcTipo, lnTarifaEsp, lnPorcAdVal, lnUmbral, lnParam1, lnPrecioEx

* Default volumen si no se pasa
IF PCOUNT() < 3
    tnVolumen = 1
ENDIF
* Query para obtener datos del producto y tarifa (año actual)
  TEXT TO lcCadena TEXTMERGE NOSHOW PRETEXT 15 
	SELECT  t.tipo, t.tarifa_especifica, t.porcentaje_adval, t.umbral_adval, 
            p.ice_param1, p.ice_precio_exaduana , t.unidad_medida
            FROM cgprod p 
            LEFT JOIN cg_ice_tarifas t ON p.iceCompra = t.id_tarifa 
            AND t.anio = YEAR(GETDATE()) AND t.activo = 1 
            WHERE p.idprod ='<<tnIdProducto>>'
  ENDTEXT           
  STRTOFILE(lcCadena,'ice.log')
    * Ejecutar query
    oApp.mejecuta(lcCadena,"curICE")
    IF USED("curICE") AND RECCOUNT("curICE") > 0
        SELECT curICE
        GO TOP
        lcTipo = ALLTRIM(tipo)
        lnTarifaEsp = IIF(ISNULL(tarifa_especifica), 0, tarifa_especifica)
        lnPorcAdVal = IIF(ISNULL(porcentaje_adval), 0, porcentaje_adval / 100)
        lnUmbral = IIF(ISNULL(umbral_adval), 0, umbral_adval)
        lnParam1 = IIF(ISNULL(ice_param1), 0, ice_param1)
        lnPrecioEx = IIF(ISNULL(ice_precio_exaduana), 0, ice_precio_exaduana)
        DO CASE
            CASE lcTipo = "ESPECIFICA"
                * Ej: cigarrillos: tarifa * cantidad
                * Para gaseosas: (param1 / 100) * tarifa * cantidad
                IF "azúcar" $ LOWER(unidad_medida)  && Ajusta según tu unidad_medida
                    lnICE = (lnParam1 / 100) * lnTarifaEsp * tnCantidad
                ELSE
                    lnICE = (lnTarifaEsp * tnCantidad) * lnParam1 
                ENDIF
                
            CASE lcTipo = "AD_VALOREM"
                * Porcentaje sobre precio ex aduana * cantidad
                lnICE = lnPorcAdVal * lnPrecioEx * tnCantidad
                
            CASE lcTipo = "MIXTA"
                * Alcohol puro: volumen * param1 (%/100) * cantidad
                lnAlcoholPuro = tnVolumen * (lnParam1 / 100) * tnCantidad
                lnEspecifica = lnAlcoholPuro * lnTarifaEsp
                
                * Excedente: (precio ex / volumen) - umbral
                lnPrecioPorVol = IIF(tnVolumen > 0, lnPrecioEx / tnVolumen, 0)
                lnExcedente = MAX(0, lnPrecioPorVol - lnUmbral)
                lnAdVal = lnExcedente * lnPorcAdVal * tnCantidad
                
                lnICE = lnEspecifica + lnAdVal
                
            OTHERWISE
                lnICE = 0
        ENDCASE
        
    ELSE
        lnICE = 0  && No aplica ICE
    ENDIF
    
 RETURN ROUND(lnICE, 2)  && Redondea a 2 decimales
ENDFUNC

* Ejemplo de uso en VFP:
*? CalcularICE(12345, 10, 1)  && ID producto, 10 unidades, volumen 1L


******************************
DEFINE CLASS cusError AS CUSTOM
	*-- "aErrores" es un array que guarda los datos del error
	DECLARE aErrores(1,8)
	aErrores(1)	= 0
	aErrores(2)	= ""
	aErrores(3)	= ""
	aErrores(4)	= 0
	aErrores(5)	= 0
	aErrores(6)	= 0
	aErrores(7)	= 0
	aErrores(8)	= 0	&& Este elemento es agregado para guardar 'nLine'
	*-- "nSaltearError" indica el código de Error a saltear,
	*-- ó -1 para saltear cualquier error
	nSaltearError	= 0
	*-- "lError" es .T. si hubo un error
	lError	= .F.
	*-- "Error_Nivel" indica el Nivel actual de evaluación del Error
	*-- Valor por Defecto: 0
	*-- NOTA: Se va incrementando a medida que aumenta la jerarquía
	*--       de eventos Error que intenten controlar el error
	Error_Nivel	= 0
	*-- "Error_Reintentar" indica cuántas veces reintentar
	*-- Valor por Defecto: 0 (Reintentos)
	Error_Reintentar	= 0
	*-- "Error_Temporizar" indica qué tiempo esperar antes de actuar
	*-- Valor por Defecto: 0 (segs)
	Error_Temporizar	= 0

	PROCEDURE INIT
		*-- INICIALIZO LAS PROPIEDADES GLOBALES
		DECLARE Sleep IN Win32API INTEGER
	ENDPROC

	*PROCEDURE oSH.ERROR
	PROCEDURE ERROR
		LPARAMETERS nError, cMethod, nLine
		LOCAL lnAccion, loSH
		*loSH	= THIS &&_SCREEN
		WITH THIS
			#DEFINE NACCION_RETURN		0
			#DEFINE NACCION_RETRY		1
			#DEFINE NACCION_UNHANDLED	2 && (El Error no se pudo controlar)
			lnAccion = NACCION_UNHANDLED
			.Error_Nivel = .Error_Nivel + 1
			IF .Error_Nivel = 1
				AERROR(.aErrores)
				DECLARE .aErrores(1,8)
				.aErrores(8) = IIF(EMPTY(nLine), 0, nLine)
				m.cMethod	= IIF(EMPTY(m.cMethod), PROGRAM(PROGRAM(-1)-.Error_Nivel), m.cMethod)
				*AnidarExcepcion(@goEX)
				*goEX.StackLevel = PROGRAM(-1)-2
				IF NOT EMPTY(.Error_Reintentar)
					.Error_Reintentar = MAX(.Error_Reintentar - 1, 0)
					lnAccion = NACCION_RETRY
				ENDIF
				Sleep(.Error_Temporizar)
			ENDIF
			IF lnAccion # NACCION_RETRY
				.lError	= .T.
				IF .nSaltearError = -1 OR .nSaltearError = .aErrores(1)
					*-- Se indicó saltear este error
					.nSaltearError	= 0
					.Error_Nivel = .Error_Nivel - 1
					.lError	= .F.
					RETURN
				ELSE
					.lError	= .T.
				ENDIF
				lnAccion = THIS.Eval_Error(.aErrores(1), cMethod, nLine)
				IF VARTYPE(lnAccion) # "N" OR NOT BETWEEN(lnAccion,0,2) OR lnAccion = NACCION_UNHANDLED
					*-- Error no controlado (UNHANDLED)
					=MESSAGEBOX(PROGRAM() + " - ERROR NO CONTROLADO" + CHR(13) ;
						+ "Error: " + TRANSFORM(.aErrores(1)) + CHR(13) ;
						+ "Metodo: " + m.cMethod + CHR(13) ;
						+ "Línea: " + TRANSFORM(nLine) + CHR(13) ;
						+ "Mensaje: " + .aErrores(2) + CHR(13) ;
						+ "Contenido de la línea: " + MESSAGE(1))
					*-- AL NO HABER SIDO ARREGLADO POR EL NIVEL SUPERIOR MAXIMO, TERMINA
					*-- NOTA: SE DEBE EVITAR LLEGAR A ESTA SITUACIÓN!
					ON ERROR
					*CANCEL
					SUSPEND
				ENDIF
				*-- FIN MANEJO DE CONDICIONES DE ERROR
			ENDIF
			*-- Con la solución obtenida, actúo
			.Error_Nivel = .Error_Nivel - 1
			DO CASE
			CASE .Error_Nivel > 0
				RETURN lnAccion && Se le pasa la solución al método de nivel inferior
			CASE lnAccion = NACCION_RETURN
				.lError	= .F.
				RETURN
			CASE lnAccion = NACCION_RETRY
				.lError	= .F.
				RETRY
			ENDCASE
			.Error_Nivel = .Error_Nivel - 1
		ENDWITH
	ENDPROC

	PROCEDURE CLEAR
		*-- Limpia los indicadores de Error
		WITH THIS
			.aErrores(1)	= 0
			.aErrores(2)	= ""
			.aErrores(3)	= ""
			.aErrores(4)	= 0
			.aErrores(5)	= 0
			.aErrores(6)	= 0
			.aErrores(7)	= 0
			.aErrores(8)	= 0	&& Este elemento es agregado para guardar 'nLine'
			*-- "nSaltearError" indica el código de Error a saltear,
			*-- ó -1 para saltear cualquier error
			.nSaltearError	= 0
			*-- "lError" es .T. si hubo un error
			.lError	= .F.
			*-- "Error_Nivel" indica el Nivel actual de evaluación del Error
			*-- Valor por Defecto: 0
			*-- NOTA: Se va incrementando a medida que aumenta la jerarquía
			*--       de eventos Error que intenten controlar el error
			.Error_Nivel	= 0
			*-- "Error_Reintentar" indica cuántas veces reintentar
			*-- Valor por Defecto: 0 (Reintentos)
			.Error_Reintentar	= 0
			*-- "Error_Temporizar" indica qué tiempo esperar antes de actuar
			*-- Valor por Defecto: 0 (segs)
			.Error_Temporizar	= 0
		ENDWITH
	ENDPROC
	
	PROCEDURE Eval_Error
		LPARAMETERS nError, cMethod, nLine
		lnAccion = 2
		*-- Aquí iría un DO..CASE con código genérico a nivel de la Aplicación
		*-- IMPORTANTE: RETORNAR ALGUNO DE LOS VALORES 0,1,2 PORQUE
		*--             SINO SE ASUMIRÁ UNHANLDED (NO CONTROLADO)
		IF TYPE("goEX") = "O"
			LOCAL lnNivel, loException
			lnNivel = 0
			loException = goEX
			SET TEXTMERGE ON
			SET TEXTMERGE TO "ERRORES.TXT"
			DO WHILE .T.
				lnNivel = lnNivel + 1
				_PRETEXT = SPACE(3*lnNivel-3) + PROGRAM()
			\ -      Details: <<loException.Details>>
			\ -      ErrorNo: <<TRANSFORM(loException.ErrorNo)>>
			\ - LineContents: <<loException.LineContents>>
			\ -       LineNo: <<TRANSFORM(loException.LineNo)>>
			\ -      Message: <<loException.Message>>
			\ -    Procedure: <<loException.Procedure>>
			\ -   StackLevel: <<TRANSFORM(loException.StackLevel)>>
			\ -    UserValue: <<IIF(VARTYPE(loException.UserValue)="O","(Excepción anidada)", TRANSFORM(loException.UserValue))>>
				IF VARTYPE(loException.UserValue) = "O" AND loException.UserValue.CLASS = "_exception"
					loException = loException.UserValue
				ELSE
					EXIT
				ENDIF
			ENDDO
			SET TEXTMERGE TO
			SET TEXTMERGE OFF
		ENDIF
		RETURN lnAccion
	ENDPROC
ENDDEFINE

*-- FIN IMPLEMENTACION


************************************

FUNCTION IsTag (tcTagName, tcAlias)
	*-- Recibe un nombre de etiqueta y un alias (que es opcional) como
	*-- parámetros y devuelve .T. si el nombre de etiqueta existe en
	*-- el alias. Si no se pasa ningún alias, se asume el alias actual.
	LOCAL llIsTag, ;
		lcTagFound

	IF PARAMETERS() < 2
		tcAlias = ALIAS()
	ENDIF

	IF EMPTY(tcAlias)
		RETURN .F.
	ENDIF

	llIsTag = .F.
	tcTagName = UPPER(ALLTRIM(tcTagName))

	lnTagNum = 1
	lcTagFound = TAG(lnTagNum, tcAlias)
	DO WHILE !EMPTY(lcTagFound)
		IF UPPER(ALLTRIM(lcTagFound)) == tcTagName
			llIsTag = .T.
			EXIT
		ENDIF
		lnTagNum = lnTagNum + 1
		lcTagFound = TAG(lnTagNum, tcAlias)
	ENDDO

	RETURN llIsTag
ENDFUNC

FUNCTION NotYet()
	*-- Se usó durante la construcción de sistema para indicar
	*-- las partes de la aplicación que no estaban completadas.
	=MESSAGEBOX(NOTYET_LOC, MB_ICONINFORMATION)
	RETURN
ENDFUNC

FUNCTION FileSize(tcFileName)
	*-- Devuelve el tamaño de un archivo. SET COMPATIBLE debe ser ON para
	*-- que FSIZE() devuelva el tamaño de un archivo. De lo contrario, devuelve
	*-- el tamaño de un campo.
	LOCAL lcSetCompatible, lnFileSize

	lcSetCompatible = SET('COMPATIBLE')
	SET COMPATIBLE ON
	lnFileSize = FSIZE(tcFileName)
	SET COMPATIBLE &lcSetCompatible
	RETURN lnFileSize
ENDFUNC

*-- INICIO IMPLEMENTACION
*------------------------------------------------------
* PROG. : CodBar.prg
* FECHA : 2000/04/25
* U.ACT : 2002/08/10
* AUTOR : Luis María Guayán
* EMAIL : luismaria@portalfox.com
*------------------------------------------------------
* Estas funciones convierten una cadena de caracteres
* a los siguientes formatos de Códigos de Barras:
*   Codigo 39 : _StrTo39()
*   Codigo 128-A : _StrTo128A()
*   Codigo 128-B : _StrTo128B()
*   Codigo 128-C : _StrTo128C()
*   Codigo EAN-13 : _StrToEan13()
*   Codigo EAN-8 : _StrToEan8()
*   Interleaved 2 of 5 : _StrToI2of5()
*
* Las fuentes True Type utilizadas son:
*   Codigo 39 : "PF Barcode 39"
*   Codigo 128-A : "PF Barcode 128"
*   Codigo 128-B : "PF Barcode 128"
*   Codigo 128-C : "PF Barcode 128"
*   Codigo EAN-13 : "PF EAN P36" ó "PF EAN P72"
*   Codigo EAN-8 : "PF EAN P36" ó "PF EAN P72"
*   Interleaved 2 of 5 : "PF Interleaved 2 of 5" ó "PF Interleaved 2 of 5 Wide"
*
*------------------------------------------------------
* FUNCTION _StrTo39(tcString) * CODIGO 39
*------------------------------------------------------
* Convierte un string para ser impreso con
* fuente True Type "PF Barcode 39"
* USO: _StrTo39('Codigo 39')
* RETORNA: Caracter
*------------------------------------------------------
FUNCTION _StrTo39(tcString)
  LOCAL lcRet
  lcRet = '*' + tcString + '*'
  RETURN lcRet
ENDFUNC

*------------------------------------------------------
* FUNCTION _StrTo128A(tcString) * CODIGO 128A
*------------------------------------------------------
* Convierte un string para ser impreso con
* fuente True Type "PF Barcode 128"
* Caracteres numéricos y alfabeticos (solo mayúsculas)
* Si un caracter es no válido lo remplaza por espacio
* USO: _StrTo128A('CODIGO 128 A')
* RETORNA: Caracter
*------------------------------------------------------
FUNCTION _StrTo128A(tcString)
  LOCAL lcStart, lcStop, lcRet, lcCheck, ;
    lnLong, lnI, lnCheckSum, lnAsc
  lcStart = CHR(103 + 32)
  lcStop = CHR(106 + 32)
  lnCheckSum = ASC(lcStart) - 32
  lcRet = tcString
  lnLong = LEN(lcRet)
  FOR lnI = 1 TO lnLong
    lnAsc = ASC(SUBS(lcRet,lnI,1)) - 32
    IF NOT BETWEEN(lnAsc,0,64)
      lcRet = STUFF(lcRet,lnI,1,CHR(32))
      lnAsc = ASC(SUBS(lcRet,lnI,1)) - 32
    ENDIF
    lnCheckSum = lnCheckSum + (lnAsc * lnI)
  ENDFOR
  lcCheck = CHR(MOD(lnCheckSum,103) + 32)
  lcRet = lcStart + lcRet + lcCheck + lcStop
  *--- Esto es para cambiar los espacios y caracteres invalidos
  lcRet = STRTRAN(lcRet,CHR(32),CHR(232))
  lcRet = STRTRAN(lcRet,CHR(127),CHR(192))
  lcRet = STRTRAN(lcRet,CHR(128),CHR(193))
  RETURN lcRet
ENDFUNC

*------------------------------------------------------
* FUNCTION _StrTo128B(tcString) * CODIGO 128B
*------------------------------------------------------
* Convierte un string para ser impreso con
* fuente True Type "PF Barcode 128"
* Caracteres numéricos y alfabeticos (mayúsculas y minúsculas)
* Si un caracter es no válido lo remplaza por espacio
* USO: _StrTo128B('Codigo 128 B')
* RETORNA: Caracter
*------------------------------------------------------
FUNCTION _StrTo128B(tcString)
  LOCAL lcStart, lcStop, lcRet, lcCheck, ;
    lnLong, lnI, lnCheckSum, lnAsc
  lcStart = CHR(104 + 32)
  lcStop = CHR(106 + 32)
  lnCheckSum = ASC(lcStart) - 32
  lcRet = tcString
  lnLong = LEN(lcRet)
  FOR lnI = 1 TO lnLong
    lnAsc = ASC(SUBS(lcRet,lnI,1)) - 32
    IF NOT BETWEEN(lnAsc,0,99)
      lcRet = STUFF(lcRet,lnI,1,CHR(32))
      lnAsc = ASC(SUBS(lcRet,lnI,1)) - 32
    ENDIF
    lnCheckSum = lnCheckSum + (lnAsc * lnI)
  ENDFOR
  lcCheck = CHR(MOD(lnCheckSum,103) + 32)
  lcRet = lcStart + lcRet + lcCheck + lcStop
  *--- Esto es para cambiar los espacios y caracteres invalidos
  lcRet = STRTRAN(lcRet,CHR(32),CHR(232))
  lcRet = STRTRAN(lcRet,CHR(127),CHR(192))
  lcRet = STRTRAN(lcRet,CHR(128),CHR(193))
  RETURN lcRet
ENDFUNC

*------------------------------------------------------
* FUNCTION _StrTo128C(tcString) * CODIGO 128C
*------------------------------------------------------
* Convierte un string para ser impreso con
* fuente True Type "PF Barcode 128"
* Solo caracteres numéricos
* USO: _StrTo128C('1234567890')
* RETORNA: Caracter
*------------------------------------------------------
FUNCTION _StrTo128C(tcString)
  LOCAL lcStart, lcStop, lcRet, lcCheck, lcCar, ;
    lnLong, lnI, lnCheckSum, lnAsc
  lcStart = CHR(105 + 32)
  lcStop = CHR(106 + 32)
  lnCheckSum = ASC(lcStart) - 32
  lcRet = ALLTRIM(tcString)
  lnLong = LEN(lcRet)
  *--- La longitud debe ser par
  IF MOD(lnLong,2) # 0
    lcRet = '0' + lcRet
    lnLong = LEN(lcRet)
  ENDIF
  *--- Convierto los pares a caracteres
  lcCar = ''
  FOR lnI = 1 TO lnLong STEP 2
    lcCar = lcCar + CHR(VAL(SUBS(lcRet,lnI,2)) + 32)
  ENDFOR
  lcRet = lcCar
  lnLong = LEN(lcRet)
  FOR lnI = 1 TO lnLong
    lnAsc = ASC(SUBS(lcRet,lnI,1)) - 32
    lnCheckSum = lnCheckSum + (lnAsc * lnI)
  ENDFOR
  lcCheck = CHR(MOD(lnCheckSum,103) + 32)
  lcRet = lcStart + lcRet + lcCheck + lcStop
  *--- Esto es para cambiar los espacios y caracteres invalidos
  lcRet = STRTRAN(lcRet,CHR(32),CHR(232))
  lcRet = STRTRAN(lcRet,CHR(127),CHR(192))
  lcRet = STRTRAN(lcRet,CHR(128),CHR(193))
  RETURN lcRet
ENDFUNC

*------------------------------------------------------
* FUNCTION _StrToEan13(tcString,.T.) * CODIGO EAN-13
*------------------------------------------------------
* Convierte un string para ser impreso con
* fuente True Type "PF EAN P36" ó "PF EAN P72"
* PARAMETROS:
*   tcString: Caracter de 12 dígitos (0..9)
*   tlCheckD: .T. Solo genera el dígito de control
*             .F. Genera dígito y caracteres a imprimir
* USO: _StrToEan13('123456789012')
* RETORNA: Caracter
*------------------------------------------------------
FUNCTION _StrToEan13(tcString,tlCheckD)
  LOCAL lcLat, lcMed, lcRet, lcJuego, ;
    lcIni, lcResto, lcCod, lnI, ;
    lnCheckSum, lnAux, laJuego(10), lnPri
  lcRet = ALLTRIM(tcString)
  IF LEN(lcRet) # 12
    *--- Error en parámetro
    *--- debe tener un largo = 12
    RETURN ''
  ENDIF
  *--- Genero dígito de control
  lnCheckSum = 0
  FOR lnI = 1 TO 12
    IF MOD(lnI,2) = 0
      lnCheckSum = lnCheckSum + VAL(SUBS(lcRet,lnI,1)) * 3
    ELSE
      lnCheckSum = lnCheckSum + VAL(SUBS(lcRet,lnI,1)) * 1
    ENDIF
  ENDFOR
  lnAux = MOD(lnCheckSum,10)
  lcRet = lcRet + ALLTRIM(STR(IIF(lnAux = 0,0,10-lnAux)))
  IF tlCheckD
    *--- Si solo genero dígito de control
    RETURN lcRet
  ENDIF
  *--- Para imprimir con fuente True Type PF_EAN_PXX
  *--- 1er. dígito (lnPri)
  lnPri = VAL(LEFT(lcRet,1))
  *--- Tabla de Juegos de Caracteres
  *--- según 'lnPri' (¡NO CAMBIAR!)
  laJuego(1) = 'AAAAAACCCCCC'   && 0
  laJuego(2) = 'AABABBCCCCCC'   && 1
  laJuego(3) = 'AABBABCCCCCC'   && 2
  laJuego(4) = 'AABBBACCCCCC'   && 3
  laJuego(5) = 'ABAABBCCCCCC'   && 4
  laJuego(6) = 'ABBAABCCCCCC'   && 5
  laJuego(7) = 'ABBBAACCCCCC'   && 6
  laJuego(8) = 'ABABABCCCCCC'   && 7
  laJuego(9) = 'ABABBACCCCCC'   && 8
  laJuego(10) = 'ABBABACCCCCC'   && 9
  *--- Caracter inicial (fuera del código)
  lcIni = CHR(lnPri + 35)
  *--- Caracteres lateral y central
  lcLat = CHR(33)
  lcMed = CHR(45)
  *--- Resto de los caracteres
  lcResto = SUBS(lcRet,2,12)
  FOR lnI = 1 TO 12
    lcJuego = SUBS(laJuego(lnPri + 1),lnI,1)
    DO CASE
      CASE lcJuego = 'A'
        lcResto = STUFF(lcResto,lnI,1,CHR(VAL(SUBS(lcResto,lnI,1)) + 48))
      CASE lcJuego = 'B'
        lcResto = STUFF(lcResto,lnI,1,CHR(VAL(SUBS(lcResto,lnI,1)) + 65))
      CASE lcJuego = 'C'
        lcResto = STUFF(lcResto,lnI,1,CHR(VAL(SUBS(lcResto,lnI,1)) + 97))
    ENDCASE
  ENDFOR
  *--- Armo código
  lcCod = lcIni + lcLat + SUBS(lcResto,1,6) + lcMed + ;
  	SUBS(lcResto,7,6) + lcLat
  RETURN lcCod
ENDFUNC

*------------------------------------------------------
* FUNCTION _StrToEan8(tcString,.T.) * CODIGO EAN-8
*------------------------------------------------------
* Convierte un string para ser impreso con
* fuente True Type "PF EAN P36" ó "PF EAN P72"
* PARAMETROS:
*   tcString: Caracter de 7 dígitos (0..9)
*   tlCheckD: .T. Solo genera el dígito de control
*             .F. Genera dígito y caracteres a imprimir
* USO: _StrToEan8('1234567')
* RETORNA: Caracter
*------------------------------------------------------
FUNCTION _StrToEan8(tcString,tlCheckD)
  LOCAL lcLat, lcMed, lcRet, ;
    lcIni, lcCod, lnI, ;
    lnCheckSum, lnAux
  lcRet = ALLTRIM(tcString)
  IF LEN(lcRet) # 7
    *--- Error en parámetro
    *--- debe tener un largo = 7
    RETURN ''
  ENDIF
  *--- Genero dígito de control
  lnCheckSum = 0
  FOR lnI = 1 TO 7
    IF MOD(lnI,2) = 0
      lnCheckSum = lnCheckSum + VAL(SUBS(lcRet,lnI,1)) * 3
    ELSE
      lnCheckSum = lnCheckSum + VAL(SUBS(lcRet,lnI,1)) * 1
    ENDIF
  ENDFOR
  lnAux = MOD(lnCheckSum,10)
  lcRet = lcRet + ALLTRIM(STR(IIF(lnAux = 0,0,10-lnAux)))
  IF tlCheckD
    *--- Si solo genero dígito de control
    RETURN lcRet
  ENDIF
  *--- Para imprimir con fuente True Type PF_EAN_PXX
  *--- Caracteres lateral y central
  lcLat = CHR(33)
  lcMed = CHR(45)
  *--- Caracteres
  FOR lnI = 1 TO 8
    IF lnI <= 4
      lcRet = STUFF(lcRet,lnI,1,CHR(VAL(SUBS(lcRet,lnI,1)) + 48))
    ELSE
      lcRet = STUFF(lcRet,lnI,1,CHR(VAL(SUBS(lcRet,lnI,1)) + 97))
    ENDIF
  ENDFOR
  *--- Armo código
  lcCod = lcLat + SUBS(lcRet,1,4) + lcMed + SUBS(lcRet,5,4) + lcLat
  RETURN lcCod
ENDFUNC

*------------------------------------------------------
* FUNCTION _StrToI2of5(tcString) * INTERLEAVED 2 OF 5
*------------------------------------------------------
* Convierte un string para ser impreso con
* fuente True Type "PF Interleaved 2 of 5" ó "PF Interleaved 2 of 5 Wide"
* Solo caracteres numéricos
* USO: _StrToI2of5('1234567890')
* RETORNA: Caracter
*------------------------------------------------------
FUNCTION _StrToI2of5(tcString)
  LOCAL lcStart, lcStop, lcRet, lcCheck, ;
    lcCar, lnLong, lnI, lnSum, lnAux
  lcStart = CHR(40)
  lcStop = CHR(41)
  lcRet = ALLTRIM(tcString)
  *--- Genero dígito de control
  lnLong = LEN(lcRet)
  lnSum = 0
  lnCount = 1
  FOR lnI = lnLong TO 1 STEP -1
    lnSum = lnSum + VAL(SUBSTR(lcRet,lnI,1)) * ;
      IIF(MOD(lnCount,2) = 0,1,3)
    lnCount = lnCount + 1
  ENDFOR
  lnAux = MOD(lnSum,10)
  lcRet = lcRet + ALLTRIM(STR(IIF(lnAux = 0,0,10 - lnAux)))
  lnLong = LEN(lcRet)
  *--- La longitud debe ser par
  IF MOD(lnLong,2) # 0
    lcRet = '0' + lcRet
    lnLong = LEN(lcRet)
  ENDIF
  *--- Convierto los pares a caracteres
  lcCar = ''
  FOR lnI = 1 TO lnLong STEP 2
    IF VAL(SUBS(lcRet,lnI,2)) < 50
      lcCar = lcCar + CHR(VAL(SUBS(lcRet,lnI,2)) + 48)
    ELSE
      lcCar = lcCar + CHR(VAL(SUBS(lcRet,lnI,2)) + 142)
    ENDIF
  ENDFOR
  *--- Armo código
  lcRet = lcStart + lcCar + lcStop
  RETURN lcRet
ENDFUNC

*------------------------------------------------------
* FIN CodBar.prg
*------------------------------------------------------
FUNCTION letras
para nNumero, nTipoSal1
****
priv all
mnum=INT(nNumero)
mdec=RIGHT(STR(nNumero-mnum,12,2),2)+'/100 USD'

****
if set('talk')='ON'
   set talk off
   cTalk='ON'
else
   cTalk='OFF'
endif
****
dime ;
cUnidades[9]
*
cUnidades[1]='UN'
cUnidades[2]='DOS'
cUnidades[3]='TRES'
cUnidades[4]='CUATRO'
cUnidades[5]='CINCO'
cUnidades[6]='SEIS'
cUnidades[7]='SIETE'
cUnidades[8]='OCHO'
cUnidades[9]='NUEVE'
****
dime ;
cDecenas [9]
*
cDecenas [1]='DIEZ'
cDecenas [2]='VEINTE'
cDecenas [3]='TREINTA'
cDecenas [4]='CUARENTA'
cDecenas [5]='CINCUENTA'
cDecenas [6]='SESENTA'
cDecenas [7]='SETENTA'
cDecenas [8]='OCHENTA'
cDecenas [9]='NOVENTA'
****
dime ;
cPeriodo[13]
*
cPeriodo[ 1]='' && UNIDADES
cPeriodo[ 2]='MI'
cPeriodo[ 3]='BI'
cPeriodo[ 4]='TRI'
cPeriodo[ 5]='CUATRI'
cPeriodo[ 6]='QUINTI'
cPeriodo[ 7]='SEXTI'
cPeriodo[ 8]='SEPTI'
cPeriodo[ 9]='OCTA'
cPeriodo[10]='NONA'
cPeriodo[11]='DECA'
cPeriodo[12]='ENDECA'
cPeriodo[13]='DODECA'
*
* ...
* y bueno... más allá de los dodecallones... qué sigue?, yo ya no sé ;P
****
nPerDef=alen(cPeriodo)

for i=2 to nPerDef
    cPeriodo[i]=iif(type('cPeriodo[i]')='C' and !empt(cPeriodo[i]), ;
                    cPeriodo[i]+'LLON', ;
                    'PER'+ltri(str(i))  )
endfor
****
if type('nNumero')#'N' or nNumero<0
   nNumero=0
endif

nTotDig=CifrEnte(nNumero)
nNumPer=int(nTotDig/6)
if nTotDig%6>0
   nNumPer=nNumPer+1
endif
****
if nNumPer>nPerDef
   for i=nPerDef+1 to nNumPer
       dime cPeriodo[i]
       cPeriodo[i]='PER'+ltri(str(i))
   endfor
endif
****
cNumCad=tran(nNumero,'@l '+repl('999999',nNumPer))
nPos   =1
cTexto =''
*
if nNumero>0
   for i=nNumPer to 1 step -1
       ****
       xNumero=val(subs(cNumCad,nPos  ,6))
       nClase1=val(subs(cNumCad,nPos  ,3))
       nClase2=val(subs(cNumCad,nPos+3,3))
       nPos   =nPos+6
       *
       if nClase1>0
          if !empt(cTexto)
             cTexto=cTexto+' '
          endif
          if nClase1>1
             cTexto=cTexto+ntox(nClase1)+' '
          endif
          cTexto=cTexto+'MIL'
       endif
       if nClase2>0
          if !empt(cTexto)
             cTexto=cTexto+' '
          endif
          cTexto=cTexto+ntox(nClase2)
       endif
       ****
       if xNumero>0 and i>1
          cTexto=cTexto+' '+cPeriodo[i]
          if xNumero>1
             cTexto=cTexto+'ES'
          endif
       endif
       ****
   endfor
else
   cTexto='CERO'
endif
****
x   =nNumero/100
nNum=(x-int(x))*100
****
if inli(nNum,1,21,31,41,51,61,71,81,91)
   if type('nTipoSal1')#'N' or !inli(nTipoSal1,0,1)
      nTipoSal1=0 && UN (por omisi¢n)
   endif
   if nTipoSal1=1
      cTexto=cTexto+'O'
   endif
endif
****
if cTalk='ON'
   set talk on
endif
****
cTexto= STRTRAN(ctexto, 'DIEZC', 'DIEZ' )
retu cTexto+" "+mdec

****************
FUNCTION  ntox
para nNum
cCad =tran(nNum,'999.99')
nCent=val(subs(cCad,1,1))
nDece=val(subs(cCad,2,1))
nUnid=val(subs(cCad,3  ))
****
cNumx=''
nDUni=val(subs(cCad,2  ))
****
if nCent>0
   do case
      case nCent=1
           cNumx='CIEN'
           if nDUni>0
              cNumx=cNumx+'TO'
           endif
      case nCent=5
           cNumx='QUINIENTOS'
      case nCent=7
           cNumx='SETECIENTOS'
      case nCent=9
           cNumx='NOVECIENTOS'
      othe
           cNumx=cUnidades[nCent]+'CIENTOS'
   endcase
   if nDUni>0
      cNumx=cNumx+' '
   endif
endif
****
do case
   case betw(nDUni,11,15)
        do case
           case nDUni=11
                cNumx=cNumx+'ONCE'
           case nDUni=12
                cNumx=cNumx+'DOCE'
           case nDUni=13
                cNumx=cNumx+'TRECE'
           case nDUni=14
                cNumx=cNumx+'CATORCE'
           case nDUni=15
                cNumx=cNumx+'QUINCE'
        endcase
   othe && Entonces aqu¡ "nDUni" est  entre 0 y 10; y, 16 y 99
        if nDece>0
           cNumx=cNumx+cDecenas[nDece]
        endif
        if nUnid>0
           if nDece>0
              cNumx=stuf(cNumx,len(cNumx)+1,0,iif(nDece>1,'','C')+' Y ')
           endif
           cNumx=cNumx+cUnidades[nUnid]
        endif
endcase
****
retu cNumx

****
FUNCTION CifrEnte
parameters nNumero
priv all

if type('nNumero')#'N'
   nNumero=0
endif

n=1
nNumero=abs(nNumero)
if nNumero>1
   do while .t.
      if nNumero>=10^(n-1) and nNumero<10^n
         exit
      else
         n=n+1
      endif
   enddo
endif
retu n



Function dec2hex
    Parameter nDecimal, nDigits
    **  Converts from base 10 to base 16.  Returns Hex notation in a string whose length
    **  is always a multiple of 2, unless the nDigits parameter is specified to pad the
    **  string with zeroes.
    cHex = ""
    Do WHILE nDecimal >= 16
        cHex = hexdigit(nDecimal % 16) + cHex
        nDecimal = int(nDecimal/16)
    Enddo
    cHex = hexdigit(nDecimal) + cHex
    Return PADL(cHex, ;
        iif( PARAMETERS() < 2, ;
        ceiling(len(cHex)/2)*2, nDigits ), "0")

Function hexdigit
    Parameters nDecimal
    Return iif(nDecimal>9,chr(asc("A")+nDecimal%10),str(nDecimal,1))

**********************************
FUNCTION AppendFromExcel(tcXLSFile, tcSheet, tvWorkarea, tcExcelFieldList, tcExcelWhereExpr, tcTableFieldList, tcTableForExpr, tlNoHeaderRow)
	**********************************
	* PARAMETER Information
	* tcXLSFile := a string specifying an excel file (*.xls, *.xlsx, *.xlsm, *.xlsb) on disk
	* tcSheet := a string specifying the name of a worksheet within the excel workbook (can also be a range Sheet1$A1:C20 for instance)
	* tvWorkarea [optional] := the Alias, Work Area, or File Name of the table you want the worksheet result set appended to (default is currently selected Alias)
	* tcExcelFieldList [optional] := a comma delimited list of columns you want from the worksheet (default is '*' - all columns)
	* tcExcelWhereExpr [optional] := a valid SQL Where clause to be used when querying the worksheet (default is '1=1')
	* tcTableFieldList [optional] :=  a comma delimited list of fields you want the worksheet result set inserted into (default is '*' - all fields)
	* tcTableForExpr [optional] := a valid VFP Where clause to be used when querying the worksheet result set (cursor) (default is '.T.')
	* tlNoHeaderRow [optional] := pass .T. if the worksheet does not contain a header row, .F. is the default which specifies that a header row does exist
	*
	* RETURN Information
	* returns numeric, the number of records inserted into tvWorkArea
	*
	* Provider Information
	* the default provider being used in the SQLStringConnect function can be downloaded and installed from:
	* http://www.microsoft.com/downloads/details.aspx?FamilyID=7554F536-8C28-4598-9B72-EF94E038C891&displaylang=en
	**********************************
	LOCAL lnSelect, laErr[1], laTableFields[1], laExcelFields[1], lnFieldCounter, ;
		lcSQLAlias, lnResult, lcInsertValues, lcFieldList, lcNvlFieldList, ;
		lcFieldType, lcExcelFieldType, lcNvlFieldName, lcTempAlias, loExc, lnReturn, ;
		lcHeaderRow, llOpenedtvWorkArea
	m.lnSelect = SELECT(0)
	m.lnReturn = 0
	IF NOT FILE(m.tcXLSFile)
		ERROR 1, m.tcXLSFile
	ENDIF

	IF !USED(m.tvWorkarea) AND TYPE("m.tvWorkArea") = "C" AND FILE(DEFAULTEXT(m.tvWorkarea,"DBF"))
		SELECT 0
		USE (DEFAULTEXT(m.tvWorkarea,"DBF")) SHARED AGAIN
		m.tvWorkarea = ALIAS()
		m.llOpenedtvWorkArea = .T.
	ELSE
		IF !USED(m.tvWorkarea)
			m.tvWorkarea = ALIAS()
		ENDIF
	ENDIF
	IF TYPE("m.tvWorkArea") = "N"
		m.tvWorkArea = ALIAS(m.tvWorkArea)
	ENDIF
	
	m.tcSheet = ALLTRIM(EVL(m.tcSheet,"Sheet1$"))
	IF AT("$",m.tcSheet) = 0
		m.tcSheet = m.tcSheet + "$"
	ENDIF
	m.tcExcelFieldList = EVL(m.tcExcelFieldList,"*")
	m.tcExcelWhereExpr = EVL(m.tcExcelWhereExpr,"1=1")
	m.tcTableFieldList = EVL(m.tcTableFieldList,"*")
	m.tcTableForExpr = EVL(m.tcTableForExpr,".T.")
	m.lcSQLAlias = SYS(2015)
	m.lcTempAlias = SYS(2015)
	m.lnSQL = 0
	m.lcHeaderRow = IIF(EMPTY(m.tlNoHeaderRow), "Yes", "No")
	TRY
		SELECT (m.tvWorkarea)
		
		m.lnSQL = SQLSTRINGCONNECT([Provider=Microsoft.ACE.OLEDB.12.0;Data Source="] + m.tcXLSFile + [";Extended Properties="Excel 12.0 Xml;HDR=] + m.lcHeaderRow + [;";])

		*!* Alternate using DSN that comes with Office install (MSDASQL = OLEDB wrapper for ODBC)
		*!*			m.lnSQL = SQLSTRINGCONNECT("Provider=MSDASQL.1;" ;
		*!*				+"Persist Security Info=False;" ;
		*!*				+"DSN=Excel Files;" ;
		*!*				+"DBQ="+FULLPATH(m.tcXLSFile)+";" ;
		*!*				+"DriverId=790;" ;
		*!*				+"MaxBufferSize=2048;" ;
		*!*				+"PageTimeout=5;")
		
		*!* Try a few other drivers that may be on the user's machine
		IF m.lnSQL < 0
			m.lnSQL = SQLSTRINGCONNECT("Driver={Microsoft Excel Driver (*.xls, *.xlsx, *.xlsm, *.xlsb)};" ;
				+ "DBQ="+FULLPATH(m.tcXLSFile)+";")
			IF m.lnSQL < 0 AND UPPER(ALLTRIM(JUSTEXT(m.tcXLSFile))) == "XLS" && can we try using the older driver?
				IF m.lnSQL < 0
					m.lnSQL = SQLSTRINGCONNECT("Driver={Microsoft Excel Driver (*.xls)};" ;
						+ "DBQ="+FULLPATH(m.tcXLSFile)+";")
				ENDIF
			ENDIF
			IF m.lnSQL < 0
				AERROR(m.laErr)
				ERROR m.laErr[2]
			ENDIF
		ENDIF

		m.lnResult = SQLEXEC(m.lnSQL,[SELECT ] + m.tcExcelFieldList + [ FROM "] + m.tcSheet + [" Where ] + m.tcExcelWhereExpr, m.lcSQLAlias)
		IF m.lnResult < 0
			AERROR(m.laErr)
			ERROR m.laErr[2]
		ENDIF

		IF USED(m.lcSQLAlias)
			m.lcFieldList = ""
			m.lcNvlFieldList = ""
			m.lnTotalExcelFields = AFIELDS(m.laExcelFields, m.lcSQLAlias)
			SELECT &tcTableFieldList FROM (m.tvWorkarea) WHERE .F. INTO CURSOR (m.lcTempAlias)
			FOR m.lnFieldCounter = 1 TO MIN(AFIELDS(m.laTableFields, m.lcTempAlias), m.lnTotalExcelFields)
				m.lcFieldList = m.lcFieldList + IIF(!EMPTY(m.lcFieldList),",","")+m.laTableFields[m.lnFieldCounter,1]
				m.lcFieldType =  CHRTRAN(m.laTableFields[m.lnFieldCounter,2],"NIFYD","BBBBT")
				m.lcExcelFieldType = CHRTRAN(m.laExcelFields[m.lnFieldCounter,2],"CVNIFYD","MMBBBBT")
				m.lcNvlFieldName = m.laExcelFields[m.lnFieldCounter,1]
				IF !m.laTableFields[m.lnFieldCounter,5]
					m.lcNvlFieldName = [NVL(]+m.lcNvlFieldName+[,]+;
						ICASE(m.lcExcelFieldType="B", "0", ;
						m.lcExcelFieldType="M", "''", ;
						m.lcExcelFieldType="T", "{//}", ;
						m.lcExcelFieldType="L", ".F.", ;
						"''")+[)]
				ENDIF
				IF INLIST(m.lcFieldType, "C", "V")
					m.lcNvlFieldName = [CAST(]+m.lcNvlFieldName+[ AS ]+m.lcFieldType+[(] + TRANSFORM(m.laTableFields[m.lnFieldCounter,3]) + [))]
				ELSE
					m.lcNvlFieldName = [CAST(]+m.lcNvlFieldName+[ AS ]+m.lcFieldType+[)]
				ENDIF
				m.lcNvlFieldList = m.lcNvlFieldList + IIF(!EMPTY(m.lcNvlFieldList),",","") + m.lcNvlFieldName
			ENDFOR
			INSERT INTO (m.tvWorkarea) (&lcFieldList) SELECT &lcNvlFieldList FROM (m.lcSQLAlias) WHERE &tcTableForExpr
			m.lnReturn = _TALLY
		ENDIF

	CATCH TO m.loExc
		*!*			MESSAGEBOX(m.loExc.MESSAGE + " : " + TRANSFORM(m.loExc.LINENO))
	FINALLY
		IF m.llOpenedtvWorkArea
			USE IN SELECT(m.tvWorkArea)
		ENDIF
		IF m.lnSQL > 0
			SQLDISCONNECT(m.lnSQL)
		ENDIF
		USE IN SELECT(m.lcTempAlias)
		USE IN SELECT(m.lcSQLAlias)
		SELECT (m.lnSelect)
	ENDTRY
	RETURN m.lnReturn
ENDFUNC

**********************************
FUNCTION AWorkSheets(taArray, tcXLSFile, tlAllTables)
	**********************************
	* PARAMETER Information
	* taArray := an array sent in by reference to fill with Worksheet/Table information
	* tcXLSFile := a string specifying an excel file (*.xls, *.xlsx, *.xlsm, *.xlsb) on disk
	* tlAllTables := if .T., array will contain information regarding all tables in workbook; .F. returns only worksheets
	*
	* RETURN Information
	* returns numeric, the number of tables found in the workbook
	**********************************

	LOCAL lnSQL, laErr[1], lcSQLAlias, lnResult, lnReturn, loExc
	m.lnReturn = 0
	m.lnSQL = SQLSTRINGCONNECT("Driver={Microsoft Excel Driver (*.xls, *.xlsx, *.xlsm, *.xlsb)};" ;
		+"DBQ="+FULLPATH(m.tcXLSFile)+";")
		
	*!* Alternate using DSN that comes with Office install (MSDASQL = OLEDB wrapper for ODBC)
	*!*		m.lnSQL = SQLSTRINGCONNECT("Provider=MSDASQL.1;" ;
	*!*			+"Persist Security Info=False;" ;
	*!*			+"DSN=Excel Files;" ;
	*!*			+"DBQ="+FULLPATH(m.tcXLSFile)+";" ;
	*!*			+"DriverId=790;" ;
	*!*			+"MaxBufferSize=2048;" ;
	*!*			+"PageTimeout=5;")

		*!* Try a few other drivers that may be on the user's machine
	IF m.lnSQL < 0
		IF UPPER(ALLTRIM(JUSTEXT(m.tcXLSFile))) == "XLS" && can we try using the older driver?
			m.lnSQL = SQLSTRINGCONNECT("Driver={Microsoft Excel Driver (*.xls, *.xlsx, *.xlsm, *.xlsb)};" ;
				+ "DBQ="+FULLPATH(m.tcXLSFile)+";")
			IF m.lnSQL < 0
				m.lnSQL = SQLSTRINGCONNECT("Driver={Microsoft Excel Driver (*.xls)};" ;
					+ "DBQ="+FULLPATH(m.tcXLSFile)+";")
			ENDIF
		ELSE
			m.lnSQL = SQLSTRINGCONNECT("Driver={Microsoft Excel Driver (*.xls, *.xlsx, *.xlsm, *.xlsb)};" ;
				+ "DBQ="+FULLPATH(m.tcXLSFile)+";")
		ENDIF
		IF m.lnSQL < 0
			AERROR(m.laErr)
			ERROR m.laErr[2]
		ENDIF
	ENDIF

	m.lcSQLAlias = SYS(2015)
	m.lnResult = SQLTABLES(m.lnSQL,"VIEW,TABLE,SYSTEM TABLE",m.lcSQLAlias)

	IF m.lnSQL > 0
		SQLDISCONNECT(m.lnSQL)
	ENDIF

	IF m.lnResult < 0
		AERROR(m.laErr)
		ERROR m.laErr[2]
	ENDIF

	IF USED(m.lcSQLAlias)
		TRY
			IF tlAllTables
				SELECT CAST(ALLTRIM(table_name) AS V(100)), ;
					CAST(ALLTRIM(table_type) AS V(12)) ;
					FROM (m.lcSQLAlias) ;
					INTO ARRAY taArray
			ELSE
				SELECT CAST(ALLTRIM(table_name) AS V(100)), ;
					CAST(ALLTRIM(table_type) AS V(12)) ;
					FROM (m.lcSQLAlias) ;
					WHERE table_type = "SYSTEM TABLE" ;
					INTO ARRAY taArray
			ENDIF
			m.lnReturn = _TALLY
		CATCH TO m.loExc
			THROW
		FINALLY
			*!*				USE IN SELECT(m.lcSQLAlias)
		ENDTRY
	ENDIF

	RETURN m.lnReturn
ENDFUNC

**********************************
FUNCTION AWorkSheetColumns(taArray, tcXLSFile, tcSheet)
	**********************************
	* PARAMETER Information
	* taArray := an array sent in by reference to fill with the specified worksheet's column information
	* tcXLSFile := a string specifying an excel file (*.xls, *.xlsx, *.xlsm, *.xlsb) on disk
	* tcSheet := a string specifying the worksheet or table to use when retrieving column information
	*
	* RETURN Information
	* returns numeric, the number of columns found in the worksheet/table
	**********************************
	LOCAL lnSQL, laErr[1], lnResult, lnReturn, lcSQLAlias, loExc
	m.lnReturn = 0
	m.lnSQL = SQLSTRINGCONNECT("Driver={Microsoft Excel Driver (*.xls, *.xlsx, *.xlsm, *.xlsb)};" ;
		+"DBQ="+FULLPATH(m.tcXLSFile)+";")
	*!* Alternate using DSN that comes with Office install (MSDASQL = OLEDB wrapper for ODBC)
	*!*		m.lnSQL = SQLSTRINGCONNECT("Provider=MSDASQL.1;" ;
	*!*			+"Persist Security Info=False;" ;
	*!*			+"DSN=Excel Files;" ;
	*!*			+"DBQ="+FULLPATH(m.tcXLSFile)+";" ;
	*!*			+"DriverId=790;" ;
	*!*			+"MaxBufferSize=2048;" ;
	*!*			+"PageTimeout=5;")

	*!* Try a few other drivers that may be on the user's machine
	IF m.lnSQL < 0
		IF UPPER(ALLTRIM(JUSTEXT(m.tcXLSFile))) == "XLS" && can we try using the older driver?
			m.lnSQL = SQLSTRINGCONNECT("Driver={Microsoft Excel Driver (*.xls, *.xlsx, *.xlsm, *.xlsb)};" ;
				+ "DBQ="+FULLPATH(m.tcXLSFile)+";")
			IF m.lnSQL < 0
				m.lnSQL = SQLSTRINGCONNECT("Driver={Microsoft Excel Driver (*.xls)};" ;
					+ "DBQ="+FULLPATH(m.tcXLSFile)+";")
			ENDIF
		ELSE
			m.lnSQL = SQLSTRINGCONNECT("Driver={Microsoft Excel Driver (*.xls, *.xlsx, *.xlsm, *.xlsb)};" ;
				+ "DBQ="+FULLPATH(m.tcXLSFile)+";")
		ENDIF
		IF m.lnSQL < 0
			AERROR(m.laErr)
			ERROR m.laErr[2]
		ENDIF
	ENDIF

	m.lcSQLAlias = SYS(2015)
	m.lnResult = SQLEXEC(m.lnSQL,[SELECT * FROM "] + m.tcSheet + [$" Where 1=0], m.lcSQLAlias)

	IF m.lnSQL > 0
		SQLDISCONNECT(m.lnSQL)
	ENDIF

	IF m.lnResult < 0
		AERROR(m.laErr)
		ERROR m.laErr[2]
	ENDIF

	IF USED(m.lcSQLAlias)
		TRY
			m.lnReturn = AFIELDS(m.taArray, m.lcSQLAlias)
		CATCH TO m.loExc
			THROW
		FINALLY
			USE IN SELECT(m.lcSQLAlias)
		ENDTRY
	ENDIF

	RETURN m.lnReturn
ENDFUNC

***********************************
FUNCTION CopyToExcel(tcXLSFile, tcSheet, tvWorkArea, tcExcelFieldList, tcTableFieldList, tcTableForExpr)
	***********************************
	* PARAMETER Information
	* tcXLSFile := a string specifying an excel file (*.xls, *.xlsx, *.xlsm, *.xlsb) on disk
	* tcSheet := a string specifying the name of the worksheet to create within the excel workbook
	* tvWorkarea [optional] := the Alias, Work Area, or File Name of the table you want to be copied to the worksheet (default is currently selected Alias)
	* tcExcelFieldList [optional] := a comma delimited list of columns you want to create in the worksheet (default is '*' - columns will match table field list)
	* tcTableFieldList [optional] :=  a comma delimited list of fields you want this function to copy from tvWorkArea
	* tcTableForExpr [optional] := a valid VFP Where/For clause to be used when querying tvWorkArea for data to be copied to the worksheet
	*
	* RETURN Information
	* returns numeric, the number of records inserted into the worksheet
	*
	* Provider Information
	* the default provider being used in the SQLStringConnect function can be downloaded and installed from:
	* http://www.microsoft.com/downloads/details.aspx?FamilyID=7554F536-8C28-4598-9B72-EF94E038C891&displaylang=en
	**********************************
	#DEFINE adOpenStatic 3
	#DEFINE adOpenKeyset 1
	#DEFINE adLockOptimistic 3
	#DEFINE adUseClient 3
	#DEFINE adUseServer 2
	#DEFINE adCmdText 0x0001
	LOCAL loConnection as ADODB.Connection, lcCreateTableCommand, llOpenedtvWorkArea, loExc as Exception, ;
		lnReturn, lnResult, lnFieldCounter, lnSQL, loCursorAdapter as CursorAdapter, ;
		lcFieldName, lcFieldType, lcSelectFields, lcUpdateNameListFields, lcUpdatableFieldList, ;
		loRecordSet as ADODB.Recordset, lcConversionFunc, lcVFPFieldName, laTableFields[1], laErr[1]
	
	m.lnSelect = SELECT(0)
	m.lnReturn = 0
	
	m.llOpenedtvWorkArea = .F.
	IF !USED(m.tvWorkarea) AND TYPE("m.tvWorkArea") = "C" AND FILE(DEFAULTEXT(m.tvWorkarea,"DBF"))
		SELECT 0
		USE (DEFAULTEXT(m.tvWorkarea,"DBF")) SHARED AGAIN
		m.tvWorkarea = ALIAS()
		m.llOpenedtvWorkArea = .T.
	ELSE
		IF !USED(m.tvWorkarea)
			m.tvWorkarea = ALIAS()
		ENDIF
	ENDIF
	IF TYPE("m.tvWorkArea") = "N"
		m.tvWorkArea = ALIAS(m.tvWorkArea)
	ENDIF

	m.tcSheet = ALLTRIM(EVL(m.tcSheet,"Sheet1$"))
	IF AT("$",m.tcSheet) = 0
		m.tcSheet = m.tcSheet + "$"
	ENDIF
	m.tcExcelFieldList = EVL(m.tcExcelFieldList,"")
	m.tcTableFieldList = EVL(m.tcTableFieldList,"*")
	m.tcTableForExpr = EVL(m.tcTableForExpr,".T.")
	m.lnSQL = 0
	m.lcTempAlias = SYS(2015)
	
	TRY
		CreateExcelTemplate(m.tcXLSFile)
		IF !FILE(m.tcXLSFile)
			m.lnReturn
		ENDIF
		m.loConnection = CreateObject ( "ADODB.Connection")
		*!* This is the only provider/driver that appears to work without showing Select Data Source dialog
		*!* or throwing a weird error about the excel Database being readonly.
		m.loConnection.ConnectionString = [Provider=Microsoft.ACE.OLEDB.12.0;Data Source="] + m.tcXLSFile + [";Extended Properties="Excel 12.0 Xml;HDR=Yes;";]
		m.loConnection.Open()
		m.loConnection.Execute("DROP TABLE [Sheet1$]")
		SELECT &tcTableFieldList FROM (m.tvWorkarea) WHERE &tcTableForExpr INTO CURSOR (m.lcTempAlias) NOFILTER
		GO TOP IN (m.lcTempAlias)
		m.lnReturn = RECCOUNT(m.lcTempAlias)
		m.lcCreateTableCommand = ""
		m.lcSelectFields = ""
		m.lcUpdateNameListFields = ""
		m.lcUpdatableFieldList = ""
		m.lcConversionFunc = ""
		FOR m.lnFieldCounter = 1 TO AFIELDS(m.laTableFields, m.lcTempAlias)
			m.lcVFPFieldName = m.laTableFields(m.lnFieldCounter, 1)
			m.lcFieldName = ALLTRIM(GETWORDNUM(m.tcExcelFieldList, m.lnFieldCounter, ","))
			IF EMPTY(m.lcFieldName)
				m.lcFieldName = m.laTableFields(m.lnFieldCounter, 1)
			ENDIF
			m.lcSelectFields = m.lcSelectFields + "[" + m.lcFieldName + "] " + " AS " + m.lcVFPFieldName
			m.lcUpdateNameListFields = m.lcUpdateNameListFields + m.lcVFPFieldName + " [" + m.tcSheet + "].[" + m.lcFieldName + "]"
			m.lcUpdatableFieldList = m.lcUpdatableFieldList + m.lcVFPFieldName
			m.lcCreateTableCommand = m.lcCreateTableCommand + "[" + m.lcFieldName + "] "
			m.lcFieldType = m.laTableFields(m.lnFieldCounter, 2)
			m.lcCreateTableCommand = m.lcCreateTableCommand + ;
				ICASE(m.lcFieldType = 'C', 'Char(' + TRANSFORM(m.laTableFields(m.lnFieldCounter, 3)) + ')', ;
				 m.lcFieldType = 'Y', 'Currency', ;
				 m.lcFieldType = 'D', 'Date', ;
				 m.lcFieldType = 'T', 'DateTime', ;
				 m.lcFieldType = 'B', 'Double', ;
				 m.lcFieldType = 'F', 'Double', ;
				 m.lcFieldType = 'G', 'Binary', ;
				 m.lcFieldType = 'I', 'Integer', ;
				 m.lcFieldType = 'L', 'Logical', ;
				 m.lcFieldType = 'M', 'Text', ;
				 m.lcFieldType = 'N', 'Numeric(' + TRANSFORM(m.laTableFields(m.lnFieldCounter, 3)) + ',' + TRANSFORM(m.laTableFields(m.lnFieldCounter, 4)) + ')', ;
				 m.lcFieldType = 'Q', 'Binary', ;
				 m.lcFieldType = 'V', 'VarChar(' + TRANSFORM(m.laTableFields(m.lnFieldCounter, 3)) + ')', ;
				 m.lcFieldType = 'W', 'Blob', ;
				 'Char(' + TRANSFORM(m.laTableFields(m.lnFieldCounter, 3)) + ')')
			IF INLIST(m.lcFieldType,"T","D")
				m.lcConversionFunc = IIF(!EMPTY(m.lcConversionFunc), ", ", "") + m.lcConversionFunc + m.lcVFPFieldName + " EmptyFieldToNull"
			ENDIF
			IF m.lnFieldCounter != ALEN(m.laTableFields,1)
				m.lcCreateTableCommand = m.lcCreateTableCommand + ','
				m.lcSelectFields = m.lcSelectFields + ','
				m.lcUpdateNameListFields = m.lcUpdateNameListFields + ','
				m.lcUpdatableFieldList = m.lcUpdatableFieldList + ','
			ENDIF
		ENDFOR
		IF !EMPTY(m.lcCreateTableCommand)
			IF m.tcSheet != [Sheet1$]
				m.tcSheet = STRTRAN(m.tcSheet,"$","")
			ENDIF
			m.lcCreateTableCommand = "CREATE TABLE [" + m.tcSheet + "](" + m.lcCreateTableCommand + ")"
			m.loConnection.Errors.Clear()
			m.loConnection.Execute(m.lcCreateTableCommand)
			IF m.loConnection.Errors.Count>0
				ERROR m.loConnection.Errors(0).Description
			ENDIF
			m.loRecordSet = CreateObject("ADODB.Recordset")
			With m.loRecordSet
			    .ActiveConnection = m.loConnection
			    .CursorLocation = adUseClient
			    .CursorType = adOpenStatic
			    .LockType = adLockOptimistic
			ENDWITH
			m.loCursorAdapter = CREATEOBJECT("CursorAdapter")
			m.loCursorAdapter.Alias = SYS(2015)
			m.loCursorAdapter.DataSourceType = "ADO"
			m.loCursorAdapter.DataSource = m.loRecordSet
			m.loCursorAdapter.SelectCmd = "Select " + m.lcSelectFields + " From [" + m.tcSheet + "]"
			IF m.loCursorAdapter.CursorFill(.F.,.T.)
				m.loCursorAdapter.Tables = "[" + m.tcSheet + "]"
				m.loCursorAdapter.BufferModeOverride = 3 && faster than 5 when dealing with larger record sets
				m.loCursorAdapter.UpdateNameList = m.lcUpdateNameListFields
				m.loCursorAdapter.UpdatableFieldList = m.lcUpdatableFieldList
				IF !EMPTY(m.lcConversionFunc)
					m.loCursorAdapter.ConversionFunc = m.lcConversionFunc
				ENDIF
				INSERT INTO (m.loCursorAdapter.Alias) SELECT * FROM (m.lcTempAlias)
				m.lnReturn = TABLEUPDATE(.T.,.T.,m.loCursorAdapter.Alias)
			ELSE
				AERROR(m.laErr)
				ERROR m.laErr(2)
			ENDIF
		ENDIF
		m.loConnection.Close()
	CATCH TO m.loExc
		m.lnReturn = 0
	FINALLY
		m.loCursorAdapter = Null
		m.loConnection = Null
		RELEASE loCursorAdapter, loConnection
		IF m.llOpenedtvWorkArea
			USE IN SELECT(m.tvWorkarea)
		ENDIF
		USE IN SELECT(m.lcTempAlias)
		SELECT (m.lnSelect)
	ENDTRY
	RETURN m.lnReturn
ENDFUNC

*******************
FUNCTION EmptyFieldToNull(tdFieldValue)
*******************
	RETURN EVL(m.tdFieldValue,NULL)
ENDFUNC

*******************
FUNCTION CreateExcelTemplate(tcExcelFile)
*******************
	LOCAL lcExcelFileExtension, lcFileBinary
	m.llReturn = .F.
	IF FILE(m.tcExcelFile)
		m.llReturn = .T.
	ELSE
		m.lcExcelFileExtension = UPPER(JUSTEXT(m.tcExcelFile))
		DO case
		CASE m.lcExcelFileExtension = "XLSX"
			m.lcFileBinary = 0h504B030414000600080000002100CC7EE6A14E010000080400001300DF015B436F6E74656E745F54797065735D2E786D6C20A2DB0128A00002000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
			m.lcFileBinary = m.lcFileBinary + 0h000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
			m.lcFileBinary = m.lcFileBinary + 0h000000000000000000000000000000000000AC93CB4EC3301045F748FC83E52D8ADDB2400835ED82C712BA281F60EC4963D52F79DCD2FE3D938422814A455536B1226BEE9D39733D996DBD631BC86863A8F9588C3883A0A3B16159F3D7C55375CB1916158C723140CD77807C36BDBC982C7609905175C09AB7A5A43B2951B7E0158A9820D04D13B357857EF35226A5576A09F27A34BA913A8602A154A5D3E0D3C90B3590AD013657B93C2B4F3E72EB64213518BE63417A9CDD0F859D77CD554ACE6A55A873B909E6876B159BC66A3051AF3D79895EECAA5391BF1A62D939C0B3AD306550065B80E29D1844F7CE0FD0A8B52BEC714B0406E8191C9E36DA274C
			m.lcFileBinary = m.lcFileBinary + 0h4195FDF8D8DA84471C8EB33BCEE43DE6D55B8CABFFA6D2D1115ED9B0EFFB5008687BF31C134ADAF5D90D4087DC80A91249422E16BE981DF2A60076B3F76B44D91FE7A7F07B34BEF4FFC440C70CA743D867A5AB3E30B9ECDFF1F4030000FFFF0300504B030414000600080000002100B5553023F50000004C0200000B00CE015F72656C732F2E72656C7320A2CA0128A0000200000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
			m.lcFileBinary = m.lcFileBinary + 0h000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
			m.lcFileBinary = m.lcFileBinary + 0h0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000008C92CF4EC3300CC6EF48BC43E4FBEA6E4808A1A5BB4C48BB21541EC024EE1FB58DA32440F7F68403824A63DBD1F6E7CF3F5BDEEEE669541F1C622F4EC3BA2841B133627BD76A78AD9F560FA06222676914C71A8E1C6157DDDE6C5F78A4949B62D7FBA8B28B8B1ABA94FC2362341D4F140BF1EC72A5913051CA6168D19319A865DC94E53D86BF1E502D3CD5C16A08077B07AA3EFA3CF9B2B7344D6F782FE67D62974E8C409E
			m.lcFileBinary = m.lcFileBinary + 0h133BCB76E543660BA9CFDBA89A42CB498315F39CD311C9FB2263039E26DA5C4FF4FFB63871224B89D048E0F33CDF8A7340EBEB812E9F68A9F8BDCE3CE2A784E14D64F861C1C50F545F000000FFFF0300504B0304140006000800000021008D87DA70E00000002D0200001A000801786C2F5F72656C732F776F726B626F6F6B2E786D6C2E72656C7320A2040128A00001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
			m.lcFileBinary = m.lcFileBinary + 0h00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000AC91CB6AC3301045F785FE83987D3D760AA594C8D99442B6C5FD00218F1FC496846692D67F5FE182DD404836D908AE06DD73246D773FE3A04E14B9F74E4391E5A0C8595FF7AED5F0557D3CBD826231AE368377A46122865DF9F8B0FDA4C1483AC45D1F58A516C71A3A91F086C8B6
			m.lcFileBinary = m.lcFileBinary + 0hA3D170E603B934697C1C8DA4185B0CC61E4C4BB8C9F3178CFF3BA03CEB54FB5A43DCD7CFA0AA2924F2ED6EDF34BDA5776F8F2339B98040966948175095892D8986BF9C2547C0CBF8CD3DF1929E8556FA1C715E8B6B0EC53D1DBE7D3C704724ABC7B2C5384F16193CFBE4F2170000FFFF0300504B030414000600080000002100A460FAFF52010000270200000F000000786C2F776F726B626F6F6B2E786D6C8C915D6FC2201486EF97EC3F10EE272DA9CE185B93655BE6CD6232A7D7AC9C5A228506A8D57FBF534CE776B72BCE073CE7BC2FCBD5B9D1E404CE2B6B729A4E124AC094562A73C8E9E7F6F5614E890FC248A1AD819C5EC0D355717FB7ECAD3B7E
			m.lcFileBinary = m.lcFileBinary + 0h597B2408303EA77508ED82315FD6D0083FB12D18EC54D6352260EA0ECCB70E84F435406834E34932638D50865E090BF71F86AD2A55C2B32DBB064CB8421C6811707D5FABD6D36259290DBBAB2222DAF65D34B8F75953A2850F2F52059039CD30B53DFC29B8AE7DEA941EBAD3644A59F12372E3085203B88D5327515ED0294A2454A2D3618B82C77958E719E7B3E1ED60CE4E41EF6F982125E7BD32D2F639E5199A7D19B31427923EB6F64A861A51D9FC567B0375A8434EE7499A0C74F60B1F2DC531F12426EAFD186CC625636D8D9230760B85815BCB3412C667A5D0250A1C8E78914F1F7954CFC63F2EBE010000FFFF0300504B0304140006000800000021
			m.lcFileBinary = m.lcFileBinary + 0h00A083C4AEA3010000640300000D000000786C2F7374796C65732E786D6CA453C16ADC3010BD17F20F42F746BB0B0D6DB19D436121909440B6D0AB6CC95EC16864A4F1B2EED767643BDEDD530EBD584F4F336F9E66E4E2F1EC419C6C4C2E6029B7F71B292C36C138EC4AF9E7B0FFFA5D8A441A8D8680B694A34DF2B1BAFB52241AC1BE1DAD25C112984A7924EA7F2A959AA3F53ADD87DE229FB4217A4DBC8D9D4A7DB4DAA49CE441ED369B07E5B54359156D404AA2090312BB5888AA48FFC44903335BA9AAA20910A2209667231383DADB39E29706574797C35AED1D8C33BDCBC4E46889F30E43CCA4CA259725719203580DECB20126AAA2D74436E29E3762
			m.lcFileBinary = m.lcFileBinary + 0hC187B1E7F2C8DD9865A6B84FA2BBA8C7EDEEDB55829A0A56451DA2E1EE5F5F7DA6AA026C4B6C34BAEE98570A3D7FEB40143C03E37417500343F591B100BE4E6301DEF284FEB637DAE756E0E0F79E9E4C2979D6B9091F902FB2C0596FDE64FD6BB559FBBF65C5B9BDD567C52BDB37A6D7F222CFBB94BFF39302B94A887A70400E6F05A7EBB3A6395F5AB0C913205DF3CBCDCD59AB70278C6DF50074580F4B79C12FD6B8C1FF58A35EDD29D02451CA0B7ECE93DA3E4C534EEBEF51BD030000FFFF0300504B030414000600080000002100E9A625B882060000531B000013000000786C2F7468656D652F7468656D65312E786D6CEC594F6FDB3614BF0FD87720
			m.lcFileBinary = m.lcFileBinary + 0h746F6D27B61B07758AD8B19BAD4D1BC46E871E6999965853A240D2497D1BDAE38001C3BA619701BBED306C2BD002BB749F265B87AD03FA15F6484AB218CB4BD2061BD6D58744227F7CFFDFE32375F5DA8388A1432224E571DBAB5DAE7A88C43E1FD338687B7786FD4B1B1E920AC763CC784CDADE9C48EFDAD6FBEF5DC59B2A241141B03E969BB8ED854A259B958AF46118CBCB3C2131CC4DB888B082571154C6021F01DD8855D6AAD56625C234F6508C23207B7B32A13E41434DD2DBCA88F718BCC64AEA019F8981264D9C15063B9ED63442CE659709748859DB033E637E34240F948718960A26DA5ED5FCBCCAD6D50ADE4C1731B5626D615DDFFCD275E982
			m.lcFileBinary = m.lcFileBinary + 0hF174CDF014C128675AEBD75B577672FA06C0D432AED7EB757BB59C9E0160DF074DAD2C459AF5FE46AD93D12C80ECE332ED6EB551ADBBF802FDF525995B9D4EA7D14A65B1440DC83ED697F01BD5667D7BCDC11B90C53796F0F5CE76B7DB74F00664F1CD257CFF4AAB5977F10614321A4F97D0DAA1FD7E4A3D874C38DB2D856F007CA39AC2172888863CBA348B098FD5AA588BF07D2EFA00D04086158D919A2764827D88E22E8E468262CD006F125C98B143BE5C1AD2BC90F4054D54DBFB30C190110B7AAF9E7FFFEAF953F4EAF993E387CF8E1FFE74FCE8D1F1C31F2D2D67E12E8E83E2C297DF7EF6E7D71FA33F9E7EF3F2F117E57859C4FFFAC327BFFCFC79
			m.lcFileBinary = m.lcFileBinary + 0h3910326821D18B2F9FFCF6ECC98BAF3EFDFDBBC725F06D814745F8904644A25BE4081DF0087433867125272371BE15C3105367050E817609E99E0A1DE0AD396665B80E718D775740F128035E9FDD77641D8462A66809E71B61E400F738671D2E4A0D7043F32A5878388B8372E66256C41D607C58C6BB8B63C7B5BD590255330B4AC7F6DD903862EE331C2B1C909828A4E7F8949012EDEE51EAD8758FFA824B3E51E81E451D4C4B4D32A4232790168B7669047E9997E90CAE766CB3771775382BD37A871CBA484808CC4A841F12E698F13A9E291C95911CE288150D7E13ABB04CC8C15CF8455C4F2AF074401847BD3191B26CCD6D01FA169C7E0343BD2A75FB
			m.lcFileBinary = m.lcFileBinary + 0h1E9B472E52283A2DA37913735E44EEF06937C45152861DD0382C623F905308518CF6B92A83EF713743F43BF801C72BDD7D9712C7DDA717823B3470445A04889E9909ED4B28D44EFD8D68FC77C59851A8C63606DE15E3B6B70D5B53594AEC9E28C1AB70FFC1C2BB8367F13E81585FDE78DED5DD7775D77BEBEBEEAA5C3E6BB55D1458A8BDBA79B07DB1E992A3954DF28432365073466E4AD3274BD82CC67D18D4EBCC0191E487A62484C7B4B83BB84060B30609AE3EA22A1C8438811EBBE66922814C490712255CC2D9CE0C97D2D678E8D3953D1936F499C1D60389D51E1FDBE1753D9C1D0D723266CB09CCF93363B4AE099C95D9FA959428A8FD3ACC6A5AA8
			m.lcFileBinary = m.lcFileBinary + 0h3373AB19D14CA973B8E52A830F975583C1DC9AD08520E85DC0CA4D38A26BD67036C18C8CB5DDED069CB9C578E1225D24433C26A98FB4DECB3EAA192765B1622E0320764A7CA4CF79A758ADC0ADA5C9BE01B7B338A9C8AEBE825DE6BD37F15216C10B2FE9BC3D918E2C2E26278BD151DB6B35D61A1EF271D2F62670AC85C72801AF4BDDF86116C0DD90AF840DFB5393D964F9C29BAD4C3137096A705361EDBEA4B053071221D50E96A10D0D339586008B35272BFF5A03CC7A510AD8487F0D29D6372018FE3529C08EAE6BC964427C5574766144DBCEBEA6A594CF141183707C84466C260E30B85F872AE833A6126E274C45D02F7095A6AD6DA6DCE29C265DF1
			m.lcFileBinary = m.lcFileBinary + 0h02CBE0EC38664988D372AB5334CB640B37799CCB60DE0AE2816EA5B21BE5CEAF8A49F90B52A518C6FF3355F47E02D705EB63ED011F6E7205463A5FDB1E172AE450859290FA7D018D83A91D102D701D0BD31054709F6CFE0B72A8FFDB9CB3344C5AC3A94F1DD000090AFB910A0521FB50964CF49D42AC96EE5D96244B0999882A882B132BF6881C1236D435B0A9F7760F8510EAA69AA465C0E04EC69FFB9E66D028D04D4E31DF9C1A92EFBD3607FEE9CEC7263328E5D661D3D064F6CF452CD955ED7AB33CDB7B8B8AE889459B55CFB2029815B682569AF6AF29C239B75A5BB196345E6B64C28117973586C1BC214AE0D207E93FB0FF51E133FB71426FA8437E
			m.lcFileBinary = m.lcFileBinary + 0h00B515C1B7064D0CC206A2FA926D3C902E907670048D931DB4C1A44959D3A6AD93B65AB6595F70A79BF33D616C2DD959FC7D4E63E7CD99CBCEC9C58B34766A61C7D6766CA5A9C1B32753148626D941C638C67CD52A7E78E2A3FBE0E81DB8E29F31254D30C1672581A1F51C983C80E4B71CCDD2ADBF000000FFFF0300504B030414000600080000002100075F38D31E010000C701000018000000786C2F776F726B7368656574732F7368656574312E786D6C8C514D6BC3300CBD0FF61F8CEE8BD38D6EA324298352B6C360ECEBEE2472626A5BC156D7EDDFCF496819F4B29B3EDE7BD2938AF5B7B3E20B4334E44B58643908F40DB5C677257CBC6FAFEE4144
			m.lcFileBinary = m.lcFileBinary + 0h56BE55963C96F08311D6D5E54571A0B08B3D228BA4E063093DF3B09232363D3A15331AD0A78EA6E014A73474320E01553B919C95D7797E2B9D321E668555F88F06696D1ADC50B377E87916096815A7FD636F860855D19AD41B0D8980BA848705C8AA98C67E1A3CC43FB16055BFA1C586B14DEE418CAE6AA2DD087C4AA57CA4CA33EE7672F512448B5AED2DBFD2E1114DD77312599EA66D14AB441F5487CF2A74C6476151274C9EDD8108337E8A9986A9BA04511333B963D6A783613A4C9EDD80D0447C4CC6B54E2FA87E010000FFFF0300504B030414000600080000002100A6A453EB3E0100005102000011000801646F6350726F70732F636F72652E786D
			m.lcFileBinary = m.lcFileBinary + 0h6C20A2040128A00001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
			m.lcFileBinary = m.lcFileBinary + 0h000000000000000000007C92516BC3201485DF07FB0FC1F7449342DB4992C236FAB4C260191B7B13BD6D65D188BAA5FDF733499BA65006BE78CFB9DF3D5ECC57075547BF609D6C7481D284A008346F84D4BB02BD57EB788922E79916AC6E3414E8080EADCAFBBB9C1BCA1B0BAFB63160BD0417059276949B02EDBD371463C7F7A0984B82430771DB58C57CB8DA1D368C7FB31DE08C903956E099609EE10E189B91884E48C147A4F9B1750F101C430D0AB477384D527CF17AB0CADD6CE8958953497F34E14DA7B853B6E08338BA0F4E8EC6B66D9376D6C708F953FCB97979EB9F1A4BDDED8A032A73C129B7C07C63CB1C4F2F617135737E1376BC95201E8F41
			m.lcFileBinary = m.lcFileBinary + 0hBF5113BC8F3B40404421001DE29E958FD9D373B54665B7C3983CC4E9BC2284F6E7AB1B79D5DF051A0AEA34F87FE2B223924595113A5BD02C9B10CF8021F7F52728FF000000FFFF0300504B03041400060008000000210027388BC4880100001103000010000801646F6350726F70732F6170702E786D6C20A2040128A000010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
			m.lcFileBinary = m.lcFileBinary + 0h00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000009C92C16EDB300C86EF03F60E86EE8D9C601886405651A41D7AD8B00049BBB326D3B150591244D648F6F4A36DA471BA9DA613C99FF8F58994BA3D76BEE821A38BA112CB45290A0836D62E1C2AF1B4FF7AF345144826D4C6C7009538018A5BFDF183DAE6982093032CD82260255AA2B496126D0B9DC105CB819526E6CE10A7F9
			m.lcFileBinary = m.lcFileBinary + 0h2063D3380BF7D1BE761048AECAF2B3842341A8A1BE496F8662725CF7F4BFA675B4031F3EEF4F8981B5BA4BC93B6B885FA9BF3B9B23C6868A87A305AFE45C544CB703FB9A1D9D74A9E43C553B6B3C6CD85837C623287929A84730C3D0B6C665D4AAA7750F96622ED0FDE6B1AD44F1CB200C3895E84D762610630D6D5332C63E2165FD33E6176C010895E486A93886F3DE79EC3EE9E5D8C0C175E3603081B0708DB877E4017F345B93E91FC4CB39F1C830F14E38BB816FBA73CE373E996F7AE7BD895D32E1C4C25BF4CD85177C4AFB786F08CEE3BC2EAA5D6B32D4BC81B37E29A8479E64F683C9A635E100F5B9E76F6158FEF3F4C3F572B528F98C3B3FD794BC
			m.lcFileBinary = m.lcFileBinary + 0hFC65FD070000FFFF0300504B01022D0014000600080000002100CC7EE6A14E010000080400001300000000000000000000000000000000005B436F6E74656E745F54797065735D2E786D6C504B01022D0014000600080000002100B5553023F50000004C0200000B000000000000000000000000005E0300005F72656C732F2E72656C73504B01022D00140006000800000021008D87DA70E00000002D0200001A000000000000000000000000004A060000786C2F5F72656C732F776F726B626F6F6B2E786D6C2E72656C73504B01022D0014000600080000002100A460FAFF52010000270200000F000000000000000000000000006A080000786C2F776F
			m.lcFileBinary = m.lcFileBinary + 0h726B626F6F6B2E786D6C504B01022D0014000600080000002100A083C4AEA3010000640300000D00000000000000000000000000E9090000786C2F7374796C65732E786D6C504B01022D0014000600080000002100E9A625B882060000531B00001300000000000000000000000000B70B0000786C2F7468656D652F7468656D65312E786D6C504B01022D0014000600080000002100075F38D31E010000C701000018000000000000000000000000006A120000786C2F776F726B7368656574732F7368656574312E786D6C504B01022D0014000600080000002100A6A453EB3E010000510200001100000000000000000000000000BE130000646F635072
			m.lcFileBinary = m.lcFileBinary + 0h6F70732F636F72652E786D6C504B01022D001400060008000000210027388BC48801000011030000100000000000000000000000000033160000646F6350726F70732F6170702E786D6C504B050600000000090009003E020000F11800000000
		CASE m.lcExcelFileExtension = "XLSB"
			m.lcFileBinary = 0h504B030414000600080000002100558086C16D010000020400001300DD015B436F6E74656E745F54797065735D2E786D6C20A2D90128A00002000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
			m.lcFileBinary = m.lcFileBinary + 0h000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
			m.lcFileBinary = m.lcFileBinary + 0h00000000000000000000000000000000A453CD4BC33014BF0BFE0F255769B2791091B53BE8042FBAC3C47396BEAE616912F2B2D9FEF7BEB6ACA0EC83E1A5A16D7E9F2F99CD9BDA247B08A89DCDD8944F580256B942DB4DC63E57AFE9234B304A5B48E32C64AC0564F3FCF666B66A3D6042688B19AB62F44F42A0AAA096C89D074B7F4A176A19E9356C84976A2B3720EE279307A19C8D60631A3B0E96CF5EA0943B139345439F07276B6D59F23CECEBA43226BD375AC94846C5DE16BCC6141A058663051039016468792D55700B2BD706688B241691CF3E2860D005244B19E2BBAC894D344644720BC373CAC9EF05C1DFA95257965A41E1D4AEA62CBC27BBEB
			m.lcFileBinary = m.lcFileBinary + 0h584E0B7EBBB0EDDDA2E89769E7FA82EA1873047702471A0B60F002D79F047E980927645F2B56DAE321C21185F3159D894E252D83F3286886FF2E1ABA435240917AA28410358C9E4FCC796C0EC5704ADE08DF5C553EE17AD0179E192FC6D6005E33D301718A72AC4DB900D7F776186F873E5296E86F70FE030000FFFF0300504B0304140006000800000021004382E3C5F70000004C0200000B00CE015F72656C732F2E72656C7320A2CA0128A000020000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
			m.lcFileBinary = m.lcFileBinary + 0h000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
			m.lcFileBinary = m.lcFileBinary + 0h00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000008C92CF4EC3300CC6EF48BC43E4FBEA6E4808A1B5BB20A4DD102A0FE0256E1BB58DA32440F7F66427A834B61DFDEFF3CF9FBCDDCDD3A8BE38442BAE8275518262A7C558D755F0D1BCAE9E40C544CED0288E2B3872845D7D7FB77DE791521E8ABDF5516515172BE853F2CF8851F73C512CC4B3CB9556C2442987A1434F7AA08E7153968F18FE6A40BD
			m.lcFileBinary = m.lcFileBinary + 0hD0547B5341D89B0750CDD1E7CDD7B5A56DADE617D19F13BB746605F29CD819362B1F325B48365FA31A0A1DA70A8CE8B79C8E48DE17191BF03CD1E676A2FFAFC58913194A845A025FE639755C025ADF0E74DDA265C7AF3BF388DF128683C8501CAC3B99838B1FA87F000000FFFF0300504B03041400060008000000210006332055E50000002D0200001A000801786C2F5F72656C732F776F726B626F6F6B2E62696E2E72656C7320A2040128A000010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
			m.lcFileBinary = m.lcFileBinary + 0h0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000AC91C16AC3301044EF85FE83D87BBD760AA594C8B98442AEC1FD00555EDB22B624B4DB36FEFB0A97360DA4F4928B60B468DEEC68BD394EA37AA7C42E780D555182226F43EB7CAFE1A579BE7B04C562
			m.lcFileBinary = m.lcFileBinary + 0h7C6BC6E049C34C0C9BFAF666BDA7D1487EC4838BACB28B670D83487C42643BD064B808917C9E74214D46B24C3D46630FA6275C95E503A6DF1E509F79AA5DAB21EDDA7B50CD1C33F97FEFD075CED236D8B789BC5C4020CB3CE6055463524FA2E14B17AFCE035EC6AFAE89975C0B9DE88BC4E5AC8ADCD35F19AA6B66F808E9C003919C72FC5C312E93EABB103CFBE4FA130000FFFF0300504B030414000600080000002100A76734B792000000C00000000F000000786C2F776F726B626F6F6B2E62696E6A66646860346040034C407E05430E0323903681922C60B62983018329C34C461E0DA0B0D35390020686764686798CB21F80AC4C20BE6AC9C0E025CF
			m.lcFileBinary = m.lcFileBinary + 0hC0100132050A2A3A1819FA1919E630AA800440BA40C615317832A4301832B001D9C10C190CA9405802E44F606498CB2825FB9A11AC320528FB67E5C74BBE4901F6209D590CB31819196603710B2303000000FFFF0300504B030414000600080000002100F98F44D4E0000000CA0100000D000000786C2F7374796C65732E62696EA4904F4B424114C57FBEB9E8F6B9EB1BB410FF1104EE8C5CA608F60514438522100DFA16ADEAC3E52E15FCB3D255923CCFBC47E2D26860CE9C7BCF993B73EF7BC097590AC85D4E846F9E0690F127444146784B9B470674180AA7C6A7993CE46BDEE3AA1E89DC8D402B8EFE00F95A56EEFF569918B3A491C295CAA58E1F38
			m.lcFileBinary = m.lcFileBinary + 0h8FCD8D4D72BD189EB61086B03516BFDAB1AC88D796C62AD14A175ED36B515A6783670DEB291EDCDAF876E6D59DE3C7353DCB6ADF4BED68B00FB418F11AB3BAA2AE863CD6DD4AEC6A2A7A51B5D189EB4EB91E7DE5CA5CB3777C041C000000FFFF0300504B030414000600080000002100E9A625B882060000531B000013000000786C2F7468656D652F7468656D65312E786D6CEC594F6FDB3614BF0FD87720746F6D27B61B07758AD8B19BAD4D1BC46E871E6999965853A240D2497D1BDAE38001C3BA619701BBED306C2BD002BB749F265B87AD03FA15F6484AB218CB4BD2061BD6D58744227F7CFFDFE32375F5DA8388A1432224E571DBAB5DAE7A88C43E
			m.lcFileBinary = m.lcFileBinary + 0h1FD338687B7786FD4B1B1E920AC763CC784CDADE9C48EFDAD6FBEF5DC59B2A241141B03E969BB8ED854A259B958AF46118CBCB3C2131CC4DB888B082571154C6021F01DD8855D6AAD56625C234F6508C23207B7B32A13E41434DD2DBCA88F718BCC64AEA019F8981264D9C15063B9ED63442CE659709748859DB033E637E34240F948718960A26DA5ED5FCBCCAD6D50ADE4C1731B5626D615DDFFCD275E982F174CDF014C128675AEBD75B577672FA06C0D432AED7EB757BB59C9E0160DF074DAD2C459AF5FE46AD93D12C80ECE332ED6EB551ADBBF802FDF525995B9D4EA7D14A65B1440DC83ED697F01BD5667D7BCDC11B90C53796F0F5CE76B7DB74F006
			m.lcFileBinary = m.lcFileBinary + 0h64F1CD257CFF4AAB5977F10614321A4F97D0DAA1FD7E4A3D874C38DB2D856F007CA39AC2172888863CBA348B098FD5AA588BF07D2EFA00D04086158D919A2764827D88E22E8E468262CD006F125C98B143BE5C1AD2BC90F4054D54DBFB30C190110B7AAF9E7FFFEAF953F4EAF993E387CF8E1FFE74FCE8D1F1C31F2D2D67E12E8E83E2C297DF7EF6E7D71FA33F9E7EF3F2F117E57859C4FFFAC327BFFCFC793910326821D18B2F9FFCF6ECC98BAF3EFDFDBBC725F06D814745F8904644A25BE4081DF0087433867125272371BE15C3105367050E817609E99E0A1DE0AD396665B80E718D775740F128035E9FDD77641D8462A66809E71B61E400F738671D2E
			m.lcFileBinary = m.lcFileBinary + 0h4A0D7043F32A5878388B8372E66256C41D607C58C6BB8B63C7B5BD590255330B4AC7F6DD903862EE331C2B1C909828A4E7F8949012EDEE51EAD8758FFA824B3E51E81E451D4C4B4D32A4232790168B7669047E9997E90CAE766CB3771775382BD37A871CBA484808CC4A841F12E698F13A9E291C95911CE288150D7E13ABB04CC8C15CF8455C4F2AF074401847BD3191B26CCD6D01FA169C7E0343BD2A75FB1E9B472E52283A2DA37913735E44EEF06937C45152861DD0382C623F905308518CF6B92A83EF713743F43BF801C72BDD7D9712C7DDA717823B3470445A04889E9909ED4B28D44EFD8D68FC77C59851A8C63606DE15E3B6B70D5B53594AEC9E28
			m.lcFileBinary = m.lcFileBinary + 0hC1AB70FFC1C2BB8367F13E81585FDE78DED5DD7775D77BEBEBEEAA5C3E6BB55D1458A8BDBA79B07DB1E992A3954DF28432365073466E4AD3274BD82CC67D18D4EBCC0191E487A62484C7B4B83BB84060B30609AE3EA22A1C8438811EBBE66922814C490712255CC2D9CE0C97D2D678E8D3953D1936F499C1D60389D51E1FDBE1753D9C1D0D723266CB09CCF93363B4AE099C95D9FA959428A8FD3ACC6A5AA83373AB19D14CA973B8E52A830F975583C1DC9AD08520E85DC0CA4D38A26BD67036C18C8CB5DDED069CB9C578E1225D24433C26A98FB4DECB3EAA192765B1622E0320764A7CA4CF79A758ADC0ADA5C9BE01B7B338A9C8AEBE825DE6BD37F15216
			m.lcFileBinary = m.lcFileBinary + 0hC10B2FE9BC3D918E2C2E26278BD151DB6B35D61A1EF271D2F62670AC85C72801AF4BDDF86116C0DD90AF840DFB5393D964F9C29BAD4C3137096A705361EDBEA4B053071221D50E96A10D0D339586008B35272BFF5A03CC7A510AD8487F0D29D6372018FE3529C08EAE6BC964427C5574766144DBCEBEA6A594CF141183707C84466C260E30B85F872AE833A6126E274C45D02F7095A6AD6DA6DCE29C265DF102CBE0EC38664988D372AB5334CB640B37799CCB60DE0AE2816EA5B21BE5CEAF8A49F90B52A518C6FF3355F47E02D705EB63ED011F6E7205463A5FDB1E172AE450859290FA7D018D83A91D102D701D0BD31054709F6CFE0B72A8FFDB9CB3344C
			m.lcFileBinary = m.lcFileBinary + 0h5AC3A94F1DD000090AFB910A0521FB50964CF49D42AC96EE5D96244B0999882A882B132BF6881C1236D435B0A9F7760F8510EAA69AA465C0E04EC69FFB9E66D028D04D4E31DF9C1A92EFBD3607FEE9CEC7263328E5D661D3D064F6CF452CD955ED7AB33CDB7B8B8AE889459B55CFB2029815B682569AF6AF29C239B75A5BB196345E6B64C28117973586C1BC214AE0D207E93FB0FF51E133FB71426FA8437E00B515C1B7064D0CC206A2FA926D3C902E907670048D931DB4C1A44959D3A6AD93B65AB6595F70A79BF33D616C2DD959FC7D4E63E7CD99CBCEC9C58B34766A61C7D6766CA5A9C1B32753148626D941C638C67CD52A7E78E2A3FBE0E81DB8E29F
			m.lcFileBinary = m.lcFileBinary + 0h31254D30C1672581A1F51C983C80E4B71CCDD2ADBF000000FFFF0300504B030414000600080000002100A1512698C10000001C01000023000000786C2F776F726B7368656574732F5F72656C732F7368656574312E62696E2E72656C736CCFC16AC3300C06E0FBA0EF60745F9CF430C68853D861906BE91E40B395C434968D654AF2F6F56DEDD8F197F83FA1FEB48555DD288B8F6CA06B5A50C4363ACFB381EFCBD7EB3B2829C80ED7C864602781D37078E9CFB462A925597C12551516034B29E9436BB10B05942626E2BA99620E586ACCB34E68AF38933EB6ED9BCE8F060C4FA61A9D813CBA0ED4654FF5F21F3B789BA3C4A93436061DA7C9DBFF54BDAD9F
			m.lcFileBinary = m.lcFileBinary + 0h9E31EF233BDAAA8579A662E0E777D83535801E7AFDF4D370070000FFFF0300504B030414000600080000002100A273D38D810000001601000018000000786C2F776F726B7368656574732F7368656574312E62696E6A646498CC287E928589C181010CFE430188338551002C8644B432327432CADD61461202EB4C411298C1A882220F946244928631BB1819DA18199E32F3806CE460D001AB99C8C8308991613A8B134415480C9B5E9819301A5D0D887F97994980E10EB3411A183CB387D1103D2FEC61B431185CB687D14D8C0C00000000FFFF0300504B0304140006000800000021001E06781015000000200000001E000000786C2F776F726B73686565
			m.lcFileBinary = m.lcFileBinary + 0h74732F62696E617279496E646578312E62696ED29260000205108106A632310011000000FFFF0300504B0304140006000800000021004B7C9F083E0100005102000011000801646F6350726F70732F636F72652E786D6C20A2040128A0000100000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
			m.lcFileBinary = m.lcFileBinary + 0h0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000007C925F4BC33014C5DF05BF43C97B9B74835943DB81CA9E1C085614DF4272D7159B3F24D16EDFDEB4DD6A0743C84BEE39F7774F2EC9D707D9463F605DA35581D284A00814D7A2517581DEAA4D9CA1C879A6046BB582021DC1A175797B937343B9B6F062B501EB1B7051202947B929D0DE7B4331767C0F92B92438541077DA4AE6C3D5D6D830FEC56AC00B42565882678279867B606C26223A21059F90E6DBB6
			m.lcFileBinary = m.lcFileBinary + 0h0340700C2D4850DEE13449F19FD78395EE6AC3A0CC9CB2F14713DE748A3B670B3E8A93FBE09AC9D8755DD22D8718217F8A3FB6CFAFC353E346F5BBE280CA5C70CA2D30AF6D99E3F9252CAE65CE6FC38E770D888763D0AFD4041FE28E1010510840C7B867E57DF9F8546D50D9EF3026F771BAAA08A1C3F9EC475EF4F781C6823C0DFE9F98F54472572D085D66946433E21930E6BEFC04E52F000000FFFF0300504B0304140006000800000021006F7E771280010000FE02000010000801646F6350726F70732F6170702E786D6C20A2040128A00001000000000000000000000000000000000000000000000000000000000000000000000000000000000000
			m.lcFileBinary = m.lcFileBinary + 0h000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000009C92416BE3301085EF85FD0F46F7464E589625C82AA569E9614B0349B367551EC7228A64345393F4D7
			m.lcFileBinary = m.lcFileBinary + 0h776C93C6D9EDA93A8DE63D9E3E8DA46E0E7B9FB590D0C55088E9241719041B4B17B68578593F5CFF16199209A5F13140218E80E246FFB852CB141B48E400338E0858889AA8994B89B686BDC109CB81952AA6BD21DEA6AD8C55E52C2CA27DDB432039CBF35F120E04A184F2BAF90C1443E2BCA5EF8696D1767CB8591F1B06D6EAB669BCB386F896FAC9D914315694DD1F2C7825C7A262BA15D8B7E4E8A87325C75BB5B2C6C31D07EBCA780425CF0DF508A61BDAD2B8845AB5346FC1524C19BA771EDB4C64AF06A1C329446B92338118ABB30D9BBEF60D52D27F63DA610D40A8241B86665F8EBDE3DAFDD4D3DEC0C5A5B10B184058B8445C3BF280CFD5D224FA
			m.lcFileBinary = m.lcFileBinary + 0h82783A26EE1906DE0167D5F10D678EF9FA2BF349FF64FF7161872FCD3A2E0CC16976974DB5AA4D8292C77DD2CF0DF5C8634BBE0BB9AB4DD84279F2FC2F742FBD19BEB39ECE2639AFFE814F3D25CF1F577F000000FFFF0300504B01022D0014000600080000002100558086C16D010000020400001300000000000000000000000000000000005B436F6E74656E745F54797065735D2E786D6C504B01022D00140006000800000021004382E3C5F70000004C0200000B000000000000000000000000007B0300005F72656C732F2E72656C73504B01022D001400060008000000210006332055E50000002D0200001A00000000000000000000000000690600
			m.lcFileBinary = m.lcFileBinary + 0h00786C2F5F72656C732F776F726B626F6F6B2E62696E2E72656C73504B01022D0014000600080000002100A76734B792000000C00000000F000000000000000000000000008E080000786C2F776F726B626F6F6B2E62696E504B01022D0014000600080000002100F98F44D4E0000000CA0100000D000000000000000000000000004D090000786C2F7374796C65732E62696E504B01022D0014000600080000002100E9A625B882060000531B00001300000000000000000000000000580A0000786C2F7468656D652F7468656D65312E786D6C504B01022D0014000600080000002100A1512698C10000001C01000023000000000000000000000000000B
			m.lcFileBinary = m.lcFileBinary + 0h110000786C2F776F726B7368656574732F5F72656C732F7368656574312E62696E2E72656C73504B01022D0014000600080000002100A273D38D810000001601000018000000000000000000000000000D120000786C2F776F726B7368656574732F7368656574312E62696E504B01022D00140006000800000021001E06781015000000200000001E00000000000000000000000000C4120000786C2F776F726B7368656574732F62696E617279496E646578312E62696E504B01022D00140006000800000021004B7C9F083E01000051020000110000000000000000000000000015130000646F6350726F70732F636F72652E786D6C504B01022D001400
			m.lcFileBinary = m.lcFileBinary + 0h06000800000021006F7E771280010000FE02000010000000000000000000000000008A150000646F6350726F70732F6170702E786D6C504B0506000000000B000B00DB020000401800000000
		CASE m.lcExcelFileExtension = "XLSM"
			m.lcFileBinary = 0h504B03041400060008000000210038088E4F60010000F20300001300DB015B436F6E74656E745F54797065735D2E786D6C20A2D70128A00002000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
			m.lcFileBinary = m.lcFileBinary + 0h000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
			m.lcFileBinary = m.lcFileBinary + 0h0000000000000000000000000000A4934D6EC2301085F7957A87C8DB2A31745155158105A5CB96053D80B127C4C27FF2181A6EDF495290401481D838B2A279DFBC37E3D1A4B126DB4244ED5DC986C58065E0A457DAAD4AF6BDF8C85F59864938258C7750B21D209B8C1F1F468B5D00CCA8DA61C9EA94C21BE7286BB0020B1FC0D19FCA472B125DE38A0721D76205FC793078E1D2BB042EE5A9D560E3D1173510B5826C2E62FA149638BC313C911AF4E7B0203D964DFBC2965D321182D15224EA9C6F9D3AA1E6BEAAB404E5E5C612ABE8C49E5A15FE2F10D3CE00DE8DC2104128AC019235452FBA27BF4325362665B38612E8438F60F0366B7F611654D9D9C7
			m.lcFileBinary = m.lcFileBinary + 0h5A07BC40B89CDDE54C7E7C5C2FBD5F5F918AC51C1A0964B9B55E5821A39F39B134A0E8A2DDBEC373E3A639CDA30FC869AA57A08E37EC74D6D086AB40E5812421260D8774CEB169D55A975DD7C8BBCFFDFB76BC0407FDAB32903EC2ED21ECB7A2AD3EE39C772F76FC0B0000FFFF0300504B030414000600080000002100B5553023F50000004C0200000B00CE015F72656C732F2E72656C7320A2CA0128A000020000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
			m.lcFileBinary = m.lcFileBinary + 0h000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
			m.lcFileBinary = m.lcFileBinary + 0h00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000008C92CF4EC3300CC6EF48BC43E4FBEA6E4808A1A5BB4C48BB21541EC024EE1FB58DA32440F7F68403824A63DBD1F6E7CF3F5BDEEEE669541F1C622F4EC3BA2841B133627BD76A78AD9F560FA06222676914C71A8E1C6157DDDE6C5F78A4949B62D7FBA8B28B8B1ABA94FC2362341D4F140BF1EC72A5913051CA6168D19319A865DC94E53D86BF1E502D3CD5C16A08077B07AA3EFA3CF9B2
			m.lcFileBinary = m.lcFileBinary + 0hB7344D6F782FE67D62974E8C409E133BCB76E543660BA9CFDBA89A42CB498315F39CD311C9FB2263039E26DA5C4FF4FFB63871224B89D048E0F33CDF8A7340EBEB812E9F68A9F8BDCE3CE2A784E14D64F861C1C50F545F000000FFFF0300504B0304140006000800000021008D87DA70E00000002D0200001A000801786C2F5F72656C732F776F726B626F6F6B2E786D6C2E72656C7320A2040128A0000100000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
			m.lcFileBinary = m.lcFileBinary + 0h000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000AC91CB6AC3301045F785FE83987D3D760AA594C8D99442B6C5FD00218F1FC496846692D67F5FE182DD404836D908AE06DD73246D773FE3A04E14B9F74E4391E5A0C8595FF7AED5F0557D3CBD826231AE368377A46122865DF9F8B0FDA4C1483A
			m.lcFileBinary = m.lcFileBinary + 0hC45D1F58A516C71A3A91F086C8B6A3D170E603B934697C1C8DA4185B0CC61E4C4BB8C9F3178CFF3BA03CEB54FB5A43DCD7CFA0AA2924F2ED6EDF34BDA5776F8F2339B98040966948175095892D8986BF9C2547C0CBF8CD3DF1929E8556FA1C715E8B6B0EC53D1DBE7D3C704724ABC7B2C5384F16193CFBE4F2170000FFFF0300504B030414000600080000002100A460FAFF52010000270200000F000000786C2F776F726B626F6F6B2E786D6C8C915D6FC2201486EF97EC3F10EE272DA9CE185B93655BE6CD6232A7D7AC9C5A228506A8D57FBF534CE776B72BCE073CE7BC2FCBD5B9D1E404CE2B6B729A4E124AC094562A73C8E9E7F6F5614E890FC248A1
			m.lcFileBinary = m.lcFileBinary + 0hAD819C5EC0D355717FB7ECAD3B7E597B2408303EA77508ED82315FD6D0083FB12D18EC54D6352260EA0ECCB70E84F435406834E34932638D50865E090BF71F86AD2A55C2B32DBB064CB8421C6811707D5FABD6D36259290DBBAB2222DAF65D34B8F75953A2850F2F52059039CD30B53DFC29B8AE7DEA941EBAD3644A59F12372E3085203B88D5327515ED0294A2454A2D3618B82C77958E719E7B3E1ED60CE4E41EF6F982125E7BD32D2F639E5199A7D19B31427923EB6F64A861A51D9FC567B0375A8434EE7499A0C74F60B1F2DC531F12426EAFD186CC625636D8D9230760B85815BCB3412C667A5D0250A1C8E78914F1F7954CFC63F2EBE010000FFFF03
			m.lcFileBinary = m.lcFileBinary + 0h00504B030414000600080000002100A083C4AEA3010000640300000D000000786C2F7374796C65732E786D6CA453C16ADC3010BD17F20F42F746BB0B0D6DB19D436121909440B6D0AB6CC95EC16864A4F1B2EED767643BDEDD530EBD584F4F336F9E66E4E2F1EC419C6C4C2E6029B7F71B292C36C138EC4AF9E7B0FFFA5D8A441A8D8680B694A34DF2B1BAFB52241AC1BE1DAD25C112984A7924EA7F2A959AA3F53ADD87DE229FB4217A4DBC8D9D4A7DB4DAA49CE441ED369B07E5B54359156D404AA2090312BB5888AA48FFC44903335BA9AAA20910A2209667231383DADB39E29706574797C35AED1D8C33BDCBC4E46889F30E43CCA4CA25972571920358
			m.lcFileBinary = m.lcFileBinary + 0h0DECB20126AAA2D74436E29E3762C187B1E7F2C8DD9865A6B84FA2BBA8C7EDEEDB55829A0A56451DA2E1EE5F5F7DA6AA026C4B6C34BAEE98570A3D7FEB40143C03E37417500343F591B100BE4E6301DEF284FEB637DAE756E0E0F79E9E4C2979D6B9091F902FB2C0596FDE64FD6BB559FBBF65C5B9BDD567C52BDB37A6D7F222CFBB94BFF39302B94A887A70400E6F05A7EBB3A6395F5AB0C913205DF3CBCDCD59AB70278C6DF50074580F4B79C12FD6B8C1FF58A35EDD29D02451CA0B7ECE93DA3E4C534EEBEF51BD030000FFFF0300504B030414000600080000002100E9A625B882060000531B000013000000786C2F7468656D652F7468656D65312E78
			m.lcFileBinary = m.lcFileBinary + 0h6D6CEC594F6FDB3614BF0FD87720746F6D27B61B07758AD8B19BAD4D1BC46E871E6999965853A240D2497D1BDAE38001C3BA619701BBED306C2BD002BB749F265B87AD03FA15F6484AB218CB4BD2061BD6D58744227F7CFFDFE32375F5DA8388A1432224E571DBAB5DAE7A88C43E1FD338687B7786FD4B1B1E920AC763CC784CDADE9C48EFDAD6FBEF5DC59B2A241141B03E969BB8ED854A259B958AF46118CBCB3C2131CC4DB888B082571154C6021F01DD8855D6AAD56625C234F6508C23207B7B32A13E41434DD2DBCA88F718BCC64AEA019F8981264D9C15063B9ED63442CE659709748859DB033E637E34240F948718960A26DA5ED5FCBCCAD6D50ADE
			m.lcFileBinary = m.lcFileBinary + 0h4C1731B5626D615DDFFCD275E982F174CDF014C128675AEBD75B577672FA06C0D432AED7EB757BB59C9E0160DF074DAD2C459AF5FE46AD93D12C80ECE332ED6EB551ADBBF802FDF525995B9D4EA7D14A65B1440DC83ED697F01BD5667D7BCDC11B90C53796F0F5CE76B7DB74F00664F1CD257CFF4AAB5977F10614321A4F97D0DAA1FD7E4A3D874C38DB2D856F007CA39AC2172888863CBA348B098FD5AA588BF07D2EFA00D04086158D919A2764827D88E22E8E468262CD006F125C98B143BE5C1AD2BC90F4054D54DBFB30C190110B7AAF9E7FFFEAF953F4EAF993E387CF8E1FFE74FCE8D1F1C31F2D2D67E12E8E83E2C297DF7EF6E7D71FA33F9E7EF3F2
			m.lcFileBinary = m.lcFileBinary + 0hF117E57859C4FFFAC327BFFCFC793910326821D18B2F9FFCF6ECC98BAF3EFDFDBBC725F06D814745F8904644A25BE4081DF0087433867125272371BE15C3105367050E817609E99E0A1DE0AD396665B80E718D775740F128035E9FDD77641D8462A66809E71B61E400F738671D2E4A0D7043F32A5878388B8372E66256C41D607C58C6BB8B63C7B5BD590255330B4AC7F6DD903862EE331C2B1C909828A4E7F8949012EDEE51EAD8758FFA824B3E51E81E451D4C4B4D32A4232790168B7669047E9997E90CAE766CB3771775382BD37A871CBA484808CC4A841F12E698F13A9E291C95911CE288150D7E13ABB04CC8C15CF8455C4F2AF074401847BD3191B2
			m.lcFileBinary = m.lcFileBinary + 0h6CCD6D01FA169C7E0343BD2A75FB1E9B472E52283A2DA37913735E44EEF06937C45152861DD0382C623F905308518CF6B92A83EF713743F43BF801C72BDD7D9712C7DDA717823B3470445A04889E9909ED4B28D44EFD8D68FC77C59851A8C63606DE15E3B6B70D5B53594AEC9E28C1AB70FFC1C2BB8367F13E81585FDE78DED5DD7775D77BEBEBEEAA5C3E6BB55D1458A8BDBA79B07DB1E992A3954DF28432365073466E4AD3274BD82CC67D18D4EBCC0191E487A62484C7B4B83BB84060B30609AE3EA22A1C8438811EBBE66922814C490712255CC2D9CE0C97D2D678E8D3953D1936F499C1D60389D51E1FDBE1753D9C1D0D723266CB09CCF93363B4AE09
			m.lcFileBinary = m.lcFileBinary + 0h9C95D9FA959428A8FD3ACC6A5AA83373AB19D14CA973B8E52A830F975583C1DC9AD08520E85DC0CA4D38A26BD67036C18C8CB5DDED069CB9C578E1225D24433C26A98FB4DECB3EAA192765B1622E0320764A7CA4CF79A758ADC0ADA5C9BE01B7B338A9C8AEBE825DE6BD37F15216C10B2FE9BC3D918E2C2E26278BD151DB6B35D61A1EF271D2F62670AC85C72801AF4BDDF86116C0DD90AF840DFB5393D964F9C29BAD4C3137096A705361EDBEA4B053071221D50E96A10D0D339586008B35272BFF5A03CC7A510AD8487F0D29D6372018FE3529C08EAE6BC964427C5574766144DBCEBEA6A594CF141183707C84466C260E30B85F872AE833A6126E274C45
			m.lcFileBinary = m.lcFileBinary + 0hD02F7095A6AD6DA6DCE29C265DF102CBE0EC38664988D372AB5334CB640B37799CCB60DE0AE2816EA5B21BE5CEAF8A49F90B52A518C6FF3355F47E02D705EB63ED011F6E7205463A5FDB1E172AE450859290FA7D018D83A91D102D701D0BD31054709F6CFE0B72A8FFDB9CB3344C5AC3A94F1DD000090AFB910A0521FB50964CF49D42AC96EE5D96244B0999882A882B132BF6881C1236D435B0A9F7760F8510EAA69AA465C0E04EC69FFB9E66D028D04D4E31DF9C1A92EFBD3607FEE9CEC7263328E5D661D3D064F6CF452CD955ED7AB33CDB7B8B8AE889459B55CFB2029815B682569AF6AF29C239B75A5BB196345E6B64C28117973586C1BC214AE0D207
			m.lcFileBinary = m.lcFileBinary + 0hE93FB0FF51E133FB71426FA8437E00B515C1B7064D0CC206A2FA926D3C902E907670048D931DB4C1A44959D3A6AD93B65AB6595F70A79BF33D616C2DD959FC7D4E63E7CD99CBCEC9C58B34766A61C7D6766CA5A9C1B32753148626D941C638C67CD52A7E78E2A3FBE0E81DB8E29F31254D30C1672581A1F51C983C80E4B71CCDD2ADBF000000FFFF0300504B030414000600080000002100075F38D31E010000C701000018000000786C2F776F726B7368656574732F7368656574312E786D6C8C514D6BC3300CBD0FF61F8CEE8BD38D6EA324298352B6C360ECEBEE2472626A5BC156D7EDDFCF496819F4B29B3EDE7BD2938AF5B7B3E20B4334E44B586439
			m.lcFileBinary = m.lcFileBinary + 0h08F40DB5C677257CBC6FAFEE414456BE55963C96F08311D6D5E54571A0B08B3D228BA4E063093DF3B09232363D3A15331AD0A78EA6E014A73474320E01553B919C95D7797E2B9D321E668555F88F06696D1ADC50B377E87916096815A7FD636F860855D19AD41B0D8980BA848705C8AA98C67E1A3CC43FB16055BFA1C586B14DEE418CAE6AA2DD087C4AA57CA4CA33EE7672F512448B5AED2DBFD2E1114DD77312599EA66D14AB441F5487CF2A74C6476151274C9EDD8108337E8A9986A9BA04511333B963D6A783613A4C9EDD80D0447C4CC6B54E2FA87E010000FFFF0300504B0304140006000800000021000ACFE8CF3F0100005102000011000801646F
			m.lcFileBinary = m.lcFileBinary + 0h6350726F70732F636F72652E786D6C20A2040128A0000100000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
			m.lcFileBinary = m.lcFileBinary + 0h0000000000000000000000000000000000000000000000007C92CB6AC3301045F785FE83D1DE969C904785ED405BB26AA0509794EE8434494CAD07925A277F5FD94E5C0742411BCDBD73E66A50B63ACA3AFA01EB2AAD7294260445A0B81695DAE7E8BD5CC74B1439CF9460B55690A31338B42AEEEF326E28D7165EAD36607D052E0A24E52837393A786F28C68E1F40329704870AE24E5BC97CB8DA3D368C7FB13DE00921732CC133C13CC32D303603119D91820F48F36DEB0E2038861A2428EF709AA4F8CFEBC14A77B3A153464E59F993096F3AC71DB305EFC5C17D74D5606C9A2669A65D8C903FC51F9B97B7EEA971A5DA5D7140452638E51698D7B6C8F0
			m.lcFileBinary = m.lcFileBinary + 0hF812165733E73761C7BB0AC4E329E8376A8277717B08882804A07DDC8BB29D3E3D976B54B43B8CC9439CCE4B4268773EDB9157FD6DA0BE20CF83FF272E5B2259941342A70B3A9B8D8817409FFBFA1314BF000000FFFF0300504B0304140006000800000021006F7E771280010000FE02000010000801646F6350726F70732F6170702E786D6C20A2040128A000010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
			m.lcFileBinary = m.lcFileBinary + 0h00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000009C92416BE3301085EF85FD0F46F7464E589625C82AA569E9614B0349B367551EC7228A64345393F4D7776C93C6D9EDA93A8DE63D9E3E8DA46E0E7B9FB590D0C55088E9241719041B4B17B68578593F5CFF16199209A5F13140218E80E246FFB852CB141B48E400338E0858889AA8994B
			m.lcFileBinary = m.lcFileBinary + 0h89B686BDC109CB81952AA6BD21DEA6AD8C55E52C2CA27DDB432039CBF35F120E04A184F2BAF90C1443E2BCA5EF8696D1767CB8591F1B06D6EAB669BCB386F896FAC9D914315694DD1F2C7825C7A262BA15D8B7E4E8A87325C75BB5B2C6C31D07EBCA780425CF0DF508A61BDAD2B8845AB5346FC1524C19BA771EDB4C64AF06A1C329446B92338118ABB30D9BBEF60D52D27F63DA610D40A8241B86665F8EBDE3DAFDD4D3DEC0C5A5B10B184058B8445C3BF280CFD5D224FA82783A26EE1906DE0167D5F10D678EF9FA2BF349FF64FF7161872FCD3A2E0CC16976974DB5AA4D8292C77DD2CF0DF5C8634BBE0BB9AB4DD84279F2FC2F742FBD19BEB39ECE2639
			m.lcFileBinary = m.lcFileBinary + 0hAFFE814F3D25CF1F577F000000FFFF0300504B01022D001400060008000000210038088E4F60010000F20300001300000000000000000000000000000000005B436F6E74656E745F54797065735D2E786D6C504B01022D0014000600080000002100B5553023F50000004C0200000B000000000000000000000000006C0300005F72656C732F2E72656C73504B01022D00140006000800000021008D87DA70E00000002D0200001A0000000000000000000000000058060000786C2F5F72656C732F776F726B626F6F6B2E786D6C2E72656C73504B01022D0014000600080000002100A460FAFF52010000270200000F000000000000000000000000007808
			m.lcFileBinary = m.lcFileBinary + 0h0000786C2F776F726B626F6F6B2E786D6C504B01022D0014000600080000002100A083C4AEA3010000640300000D00000000000000000000000000F7090000786C2F7374796C65732E786D6C504B01022D0014000600080000002100E9A625B882060000531B00001300000000000000000000000000C50B0000786C2F7468656D652F7468656D65312E786D6C504B01022D0014000600080000002100075F38D31E010000C7010000180000000000000000000000000078120000786C2F776F726B7368656574732F7368656574312E786D6C504B01022D00140006000800000021000ACFE8CF3F010000510200001100000000000000000000000000CC13
			m.lcFileBinary = m.lcFileBinary + 0h0000646F6350726F70732F636F72652E786D6C504B01022D00140006000800000021006F7E771280010000FE020000100000000000000000000000000042160000646F6350726F70732F6170702E786D6C504B050600000000090009003E020000F81800000000
		OTHERWISE && XLS
			m.lcFileBinary = 0hD0CF11E0A1B11AE1000000000000000000000000000000003E000300FEFF0900060000000000000000000000010000000100000000000000001000001A00000001000000FEFFFFFF0000000000000000FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
			m.lcFileBinary = m.lcFileBinary + 0hFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
			m.lcFileBinary = m.lcFileBinary + 0hFFFFFDFFFFFF1C000000030000000400000005000000060000000700000008000000090000000A0000000B0000000C0000000D0000000E0000000F00000010000000110000001200000013000000140000001500000016000000170000001800000019000000FEFFFFFFFEFFFFFF1D000000FEFFFFFFFEFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
			m.lcFileBinary = m.lcFileBinary + 0hFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
			m.lcFileBinary = m.lcFileBinary + 0hFFFFFFFF52006F006F007400200045006E00740072007900000000000000000000000000000000000000000000000000000000000000000000000000000000000000000016000500FFFFFFFFFFFFFFFF020000002008020000000000C00000000000004600000000000000000000000030C843AA2911C9011B000000800200000000000057006F0072006B0062006F006F006B000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000001200020104000000FFFFFFFFFFFFFFFF00000000000000000000000000000000000000000000000000000000000000000000000002000000892F00
			m.lcFileBinary = m.lcFileBinary + 0h00000000000500530075006D006D0061007200790049006E0066006F0072006D006100740069006F006E000000000000000000000000000000000000000000000000000000280002010100000003000000FFFFFFFF00000000000000000000000000000000000000000000000000000000000000000000000000000000C800000000000000050044006F00630075006D0065006E007400530075006D006D0061007200790049006E0066006F0072006D006100740069006F006E000000000000000000000038000201FFFFFFFFFFFFFFFFFFFFFFFF00000000000000000000000000000000000000000000000000000000000000000000000004000000E000
			m.lcFileBinary = m.lcFileBinary + 0h0000000000000908100000060500A91FCD07C100010006040000E1000200B004C10002000000E20000005C0070000200002020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202020202042000200B004610102000000C00100003D01020001009C0002001000190002000000120002000000130002000000AF0102000000BC01020000003D001200F0006900D5394A1F380000000000010058024000020000008D00020000002200020000
			m.lcFileBinary = m.lcFileBinary + 0h000E0002000100B70102000000DA000200000031001E00DC000000080090010000000200AA0701430061006C00690062007200690031001E00DC000000080090010000000200AA0701430061006C00690062007200690031001E00DC000000080090010000000200AA0701430061006C00690062007200690031001E00DC000000080090010000000200AA0701430061006C00690062007200690031001E00DC000000080090010000000200AA0701430061006C00690062007200690031001E00680101003800BC020000000200AA0701430061006D00620072006900610031001E002C0101003800BC020000000200AA0701430061006C00690062007200
			m.lcFileBinary = m.lcFileBinary + 0h690031001E00040101003800BC020000000200AA0701430061006C00690062007200690031001E00DC0001003800BC020000000200AA0701430061006C00690062007200690031001E00DC000000110090010000000200AA0701430061006C00690062007200690031001E00DC000000140090010000000200AA0701430061006C00690062007200690031001E00DC0000003C0090010000000200AA0701430061006C00690062007200690031001E00DC0000003E0090010000000200AA0701430061006C00690062007200690031001E00DC0001003F00BC020000000200AA0701430061006C00690062007200690031001E00DC0001003400BC02000000
			m.lcFileBinary = m.lcFileBinary + 0h0200AA0701430061006C00690062007200690031001E00DC000000340090010000000200AA0701430061006C00690062007200690031001E00DC0001000900BC020000000200AA0701430061006C00690062007200690031001E00DC0000000A0090010000000200AA0701430061006C00690062007200690031001E00DC000200170090010000000200AA0701430061006C00690062007200690031001E00DC0001000800BC020000000200AA0701430061006C00690062007200690031001E00DC000000090090010000000200AA0701430061006C0069006200720069001E041C000500170000222422232C2323305F293B5C28222422232C2323305C29
			m.lcFileBinary = m.lcFileBinary + 0h1E04210006001C0000222422232C2323305F293B5B5265645D5C28222422232C2323305C291E04220007001D0000222422232C2323302E30305F293B5C28222422232C2323302E30305C291E0427000800220000222422232C2323302E30305F293B5B5265645D5C28222422232C2323302E30305C291E0437002A003200005F282224222A20232C2323305F293B5F282224222A205C28232C2323305C293B5F282224222A20222D225F293B5F28405F291E042E0029002900005F282A20232C2323305F293B5F282A205C28232C2323305C293B5F282A20222D225F293B5F28405F291E043F002C003A00005F282224222A20232C2323302E30305F293B5F
			m.lcFileBinary = m.lcFileBinary + 0h282224222A205C28232C2323302E30305C293B5F282224222A20222D223F3F5F293B5F28405F291E0436002B003100005F282A20232C2323302E30305F293B5F282A205C28232C2323302E30305C293B5F282A20222D223F3F5F293B5F28405F29E000140000000000F5FF200000000000000000000000C020E000140000000000F5FF200000000000000000000000C020E000140000000000F5FF200000000000000000000000C020E000140000000000F5FF200000000000000000000000C020E000140000000000F5FF200000000000000000000000C020E000140000000000F5FF200000000000000000000000C020E000140000000000F5FF20000000
			m.lcFileBinary = m.lcFileBinary + 0h0000000000000000C020E000140000000000F5FF200000000000000000000000C020E000140000000000F5FF200000000000000000000000C020E000140000000000F5FF200000000000000000000000C020E000140000000000F5FF200000000000000000000000C020E000140000000000F5FF200000000000000000000000C020E000140000000000F5FF200000000000000000000000C020E000140000000000F5FF200000000000000000000000C020E000140000000000F5FF200000000000000000000000C020E0001400000000000100200000000000000000000002C020E000140005000000F5FF200000B400000000000000049F20E000140005
			m.lcFileBinary = m.lcFileBinary + 0h000000F5FF200000B40000000000000004AD20E000140005000000F5FF200000B40000000000000004AA20E000140005000000F5FF200000B40000000000000004AE20E000140005000000F5FF200000B400000000000000049B20E000140005000000F5FF200000B40000000000000004AF20E000140005000000F5FF200000B40000000000000004AC20E000140005000000F5FF200000B400000000000000049D20E000140005000000F5FF200000B400000000000000048B20E000140005000000F5FF200000B40000000000000004AE20E000140005000000F5FF200000B40000000000000004AC20E000140005000000F5FF200000B4000000000000
			m.lcFileBinary = m.lcFileBinary + 0h0004B320E000140015000000F5FF200000B400000000000000049E20E000140015000000F5FF200000B400000000000000049D20E000140015000000F5FF200000B400000000000000048B20E000140015000000F5FF200000B40000000000000004A420E000140015000000F5FF200000B40000000000000004B120E000140015000000F5FF200000B40000000000000004B420E000140015000000F5FF200000B40000000000000004BE20E000140015000000F5FF200000B400000000000000048A20E000140015000000F5FF200000B40000000000000004B920E000140015000000F5FF200000B40000000000000004A420E000140015000000F5FF20
			m.lcFileBinary = m.lcFileBinary + 0h0000B40000000000000004B120E000140015000000F5FF200000B40000000000000004B520E00014000B000000F5FF200000B40000000000000004AD20E00014000F000000F5FF200000941111970B970B00049620E000140011000000F5FF200000946666BF1FBF1F0004B720E000140005002B00F5FF200000F80000000000000000C020E000140005002900F5FF200000F80000000000000000C020E000140005002C00F5FF200000F80000000000000000C020E000140005002A00F5FF200000F80000000000000000C020E000140013000000F5FF200000F40000000000000000C020E00014000A000000F5FF200000B40000000000000004AA20E000
			m.lcFileBinary = m.lcFileBinary + 0h140007000000F5FF200000D400500000001F0000C020E000140008000000F5FF200000D400500000000B0000C020E000140009000000F5FF200000D400200000000F0000C020E000140009000000F5FF200000F40000000000000000C020E00014000D000000F5FF200000941111970B970B0004AF20E000140010000000F5FF200000D400600000001A0000C020E00014000C000000F5FF200000B40000000000000004AB20E000140005000000F5FF2000009C1111160B160B00049A20E00014000E000000F5FF200000941111BF1FBF1F00049620E000140005000900F5FF200000F80000000000000000C020E000140006000000F5FF200000F4000000
			m.lcFileBinary = m.lcFileBinary + 0h0000000000C020E000140014000000F5FF200000D4006100003E1F0000C020E000140012000000F5FF200000F40000000000000000C0207C0814007C080000000000000000000000003E00DED9EE787D082D007D080000000000000000000000000000000002000D001400030000000100000030305C293B5F282A0E000500027D082D007D080000000000000000000000000100000002000D001400030000000100000030305C293B5F282A0E000500027D082D007D080000000000000000000000000200000002000D001400030000000100000030305C293B5F282A0E000500027D082D007D080000000000000000000000000300000002000D00140003
			m.lcFileBinary = m.lcFileBinary + 0h0000000100000030305C293B5F282A0E000500027D082D007D080000000000000000000000000400000002000D001400030000000100000030305C293B5F282A0E000500027D082D007D080000000000000000000000000500000002000D001400030000000100000030305C293B5F282A0E000500027D082D007D080000000000000000000000000600000002000D001400030000000100000030305C293B5F282A0E000500027D082D007D080000000000000000000000000700000002000D001400030000000100000030305C293B5F282A0E000500027D082D007D080000000000000000000000000800000002000D001400030000000100000030305C
			m.lcFileBinary = m.lcFileBinary + 0h293B5F282A0E000500027D082D007D080000000000000000000000000900000002000D001400030000000100000030305C293B5F282A0E000500027D082D007D080000000000000000000000000A00000002000D001400030000000100000030305C293B5F282A0E000500027D082D007D080000000000000000000000000B00000002000D001400030000000100000030305C293B5F282A0E000500027D082D007D080000000000000000000000000C00000002000D001400030000000100000030305C293B5F282A0E000500027D082D007D080000000000000000000000000D00000002000D001400030000000100000030305C293B5F282A0E00050002
			m.lcFileBinary = m.lcFileBinary + 0h7D082D007D080000000000000000000000000E00000002000D001400030000000100000030305C293B5F282A0E000500027D082D007D080000000000000000000000000F00000002000D001400030000000100000030305C293B5F282A0E000500027D082D007D080000000000000000000000002B00000002000D001400030000000100000030305C293B5F282A0E000500027D082D007D080000000000000000000000002C00000002000D001400030000000100000030305C293B5F282A0E000500027D082D007D080000000000000000000000002D00000002000D001400030000000100000030305C293B5F282A0E000500027D082D007D0800000000
			m.lcFileBinary = m.lcFileBinary + 0h00000000000000002E00000002000D001400030000000100000030305C293B5F282A0E000500027D082D007D080000000000000000000000003A00000002000D001400030000000100000030305C293B5F282A0E000500027D082D007D080000000000000000000000003B00000002000D001400030000000300000030305C293B5F282A0E000500017D0841007D080000000000000000000000003100000003000D001400030000000300000030305C293B5F282A0E000500020800140003000000040000003B5F28405F2920207D0841007D080000000000000000000000003200000003000D001400030000000300000030305C293B5F282A0E00050002
			m.lcFileBinary = m.lcFileBinary + 0h080014000300FF3F040000003B5F28405F2920207D0841007D080000000000000000000000003300000003000D001400030000000300000030305C293B5F282A0E000500020800140003003233040000003B5F28405F2920207D082D007D080000000000000000000000003400000002000D001400030000000300000030305C293B5F282A0E000500027D0841007D080000000000000000000000003000000003000D00140002000000006100FF30305C293B5F282A0E000500020400140002000000C6EFCEFF3B5F28405F2920207D0841007D080000000000000000000000002800000003000D001400020000009C0006FF30305C293B5F282A0E000500
			m.lcFileBinary = m.lcFileBinary + 0h020400140002000000FFC7CEFF3B5F28405F2920207D0841007D080000000000000000000000003700000003000D001400020000009C6500FF30305C293B5F282A0E000500020400140002000000FFEB9CFF3B5F28405F2920207D0891007D080000000000000000000000003500000007000D001400020000003F3F76FF30305C293B5F282A0E000500020400140002000000FFCC99FF3B5F28405F29202007001400020000007F7F7FFF202020202020202008001400020000007F7F7FFF202020202020202009001400020000007F7F7FFF00000000000000000A001400020000007F7F7FFF00000000000000007D0891007D0800000000000000000000
			m.lcFileBinary = m.lcFileBinary + 0h00003900000007000D001400020000003F3F3FFF30305C293B5F282A0E000500020400140002000000F2F2F2FF3B5F28405F29202007001400020000003F3F3FFF202020202020202008001400020000003F3F3FFF202020202020202009001400020000003F3F3FFF00000000000000000A001400020000003F3F3FFF00000000000000007D0891007D080000000000000000000000002900000007000D00140002000000FA7D00FF30305C293B5F282A0E000500020400140002000000F2F2F2FF3B5F28405F29202007001400020000007F7F7FFF202020202020202008001400020000007F7F7FFF202020202020202009001400020000007F7F7FFF00
			m.lcFileBinary = m.lcFileBinary + 0h000000000000000A001400020000007F7F7FFF00000000000000007D0841007D080000000000000000000000003600000003000D00140002000000FA7D00FF30305C293B5F282A0E000500020800140002000000FF8001FF3B5F28405F2920207D0891007D080000000000000000000000002A00000007000D001400030000000000000030305C293B5F282A0E000500020400140002000000A5A5A5FF3B5F28405F29202007001400020000003F3F3FFF202020202020202008001400020000003F3F3FFF202020202020202009001400020000003F3F3FFF00000000000000000A001400020000003F3F3FFF00000000000000007D082D007D0800000000
			m.lcFileBinary = m.lcFileBinary + 0h00000000000000003D00000002000D00140002000000FF0000FF30305C293B5F282A0E000500027D0891007D080000000000000000000000003800000007000D001400030000000100000030305C293B5F282A0E000500020400140002000000FFFFCCFF3B5F28405F2920200700140002000000B2B2B2FF20202020202020200800140002000000B2B2B2FF20202020202020200900140002000000B2B2B2FF00000000000000000A00140002000000B2B2B2FF00000000000000007D082D007D080000000000000000000000002F00000002000D001400020000007F7F7FFF30305C293B5F282A0E000500027D0855007D08000000000000000000000000
			m.lcFileBinary = m.lcFileBinary + 0h3C00000004000D001400030000000100000030305C293B5F282A0E000500020700140003000000040000003B5F28405F29202008001400030000000400000020202020202020207D0841007D080000000000000000000000002200000003000D001400030000000000000030305C293B5F282A0E000500020400140003000000040000003B5F28405F2920207D0841007D080000000000000000000000001000000003000D001400030000000100000030305C293B5F282A0E000500020400140003006566040000003B5F28405F2920207D0841007D080000000000000000000000001600000003000D001400030000000100000030305C293B5F282A0E00
			m.lcFileBinary = m.lcFileBinary + 0h050002040014000300CC4C040000003B5F28405F2920207D0841007D080000000000000000000000001C00000003000D001400030000000000000030305C293B5F282A0E000500020400140003003233040000003B5F28405F2920207D0841007D080000000000000000000000002300000003000D001400030000000000000030305C293B5F282A0E000500020400140003000000050000003B5F28405F2920207D0841007D080000000000000000000000001100000003000D001400030000000100000030305C293B5F282A0E000500020400140003006566050000003B5F28405F2920207D0841007D080000000000000000000000001700000003000D
			m.lcFileBinary = m.lcFileBinary + 0h001400030000000100000030305C293B5F282A0E00050002040014000300CC4C050000003B5F28405F2920207D0841007D080000000000000000000000001D00000003000D001400030000000000000030305C293B5F282A0E000500020400140003003233050000003B5F28405F2920207D0841007D080000000000000000000000002400000003000D001400030000000000000030305C293B5F282A0E000500020400140003000000060000003B5F28405F2920207D0841007D080000000000000000000000001200000003000D001400030000000100000030305C293B5F282A0E000500020400140003006566060000003B5F28405F2920207D084100
			m.lcFileBinary = m.lcFileBinary + 0h7D080000000000000000000000001800000003000D001400030000000100000030305C293B5F282A0E00050002040014000300CC4C060000003B5F28405F2920207D0841007D080000000000000000000000001E00000003000D001400030000000000000030305C293B5F282A0E000500020400140003003233060000003B5F28405F2920207D0841007D080000000000000000000000002500000003000D001400030000000000000030305C293B5F282A0E000500020400140003000000070000003B5F28405F2920207D0841007D080000000000000000000000001300000003000D001400030000000100000030305C293B5F282A0E00050002040014
			m.lcFileBinary = m.lcFileBinary + 0h0003006566070000003B5F28405F2920207D0841007D080000000000000000000000001900000003000D001400030000000100000030305C293B5F282A0E00050002040014000300CC4C070000003B5F28405F2920207D0841007D080000000000000000000000001F00000003000D001400030000000000000030305C293B5F282A0E000500020400140003003233070000003B5F28405F2920207D0841007D080000000000000000000000002600000003000D001400030000000000000030305C293B5F282A0E000500020400140003000000080000003B5F28405F2920207D0841007D080000000000000000000000001400000003000D001400030000
			m.lcFileBinary = m.lcFileBinary + 0h000100000030305C293B5F282A0E000500020400140003006566080000003B5F28405F2920207D0841007D080000000000000000000000001A00000003000D001400030000000100000030305C293B5F282A0E00050002040014000300CC4C080000003B5F28405F2920207D0841007D080000000000000000000000002000000003000D001400030000000000000030305C293B5F282A0E000500020400140003003233080000003B5F28405F2920207D0841007D080000000000000000000000002700000003000D001400030000000000000030305C293B5F282A0E000500020400140003000000090000003B5F28405F2920207D0841007D0800000000
			m.lcFileBinary = m.lcFileBinary + 0h00000000000000001500000003000D001400030000000100000030305C293B5F282A0E000500020400140003006566090000003B5F28405F2920207D0841007D080000000000000000000000001B00000003000D001400030000000100000030305C293B5F282A0E00050002040014000300CC4C090000003B5F28405F2920207D0841007D080000000000000000000000002100000003000D001400030000000000000030305C293B5F282A0E000500020400140003003233090000003B5F28405F2920209302120010000D0000323025202D20416363656E743192084D0092080000000000000000000001041EFF0D0032003000250020002D0020004100
			m.lcFileBinary = m.lcFileBinary + 0h6300630065006E00740031000000030001000C0007046566DBE5F1FF05000C0007010000000000FF25000500029302120011000D0000323025202D20416363656E743292084D00920800000000000000000000010422FF0D0032003000250020002D00200041006300630065006E00740032000000030001000C0007056566F2DDDCFF05000C0007010000000000FF25000500029302120012000D0000323025202D20416363656E743392084D00920800000000000000000000010426FF0D0032003000250020002D00200041006300630065006E00740033000000030001000C0007066566EAF1DDFF05000C0007010000000000FF250005000293021200
			m.lcFileBinary = m.lcFileBinary + 0h13000D0000323025202D20416363656E743492084D0092080000000000000000000001042AFF0D0032003000250020002D00200041006300630065006E00740034000000030001000C0007076566E5E0ECFF05000C0007010000000000FF25000500029302120014000D0000323025202D20416363656E743592084D0092080000000000000000000001042EFF0D0032003000250020002D00200041006300630065006E00740035000000030001000C0007086566DBEEF3FF05000C0007010000000000FF25000500029302120015000D0000323025202D20416363656E743692084D00920800000000000000000000010432FF0D0032003000250020002D
			m.lcFileBinary = m.lcFileBinary + 0h00200041006300630065006E00740036000000030001000C0007096566FDE9D9FF05000C0007010000000000FF25000500029302120016000D0000343025202D20416363656E743192084D0092080000000000000000000001041FFF0D0034003000250020002D00200041006300630065006E00740031000000030001000C000704CC4CB8CCE4FF05000C0007010000000000FF25000500029302120017000D0000343025202D20416363656E743292084D00920800000000000000000000010423FF0D0034003000250020002D00200041006300630065006E00740032000000030001000C000705CC4CE6B9B8FF05000C0007010000000000FF25000500
			m.lcFileBinary = m.lcFileBinary + 0h029302120018000D0000343025202D20416363656E743392084D00920800000000000000000000010427FF0D0034003000250020002D00200041006300630065006E00740033000000030001000C000706CC4CD7E4BCFF05000C0007010000000000FF25000500029302120019000D0000343025202D20416363656E743492084D0092080000000000000000000001042BFF0D0034003000250020002D00200041006300630065006E00740034000000030001000C000707CC4CCCC0DAFF05000C0007010000000000FF2500050002930212001A000D0000343025202D20416363656E743592084D0092080000000000000000000001042FFF0D0034003000
			m.lcFileBinary = m.lcFileBinary + 0h250020002D00200041006300630065006E00740035000000030001000C000708CC4CB6DDE8FF05000C0007010000000000FF2500050002930212001B000D0000343025202D20416363656E743692084D00920800000000000000000000010433FF0D0034003000250020002D00200041006300630065006E00740036000000030001000C000709CC4CFCD5B4FF05000C0007010000000000FF2500050002930212001C000D0000363025202D20416363656E743192084D00920800000000000000000000010420FF0D0036003000250020002D00200041006300630065006E00740031000000030001000C000704323395B3D7FF05000C0007000000FFFFFF
			m.lcFileBinary = m.lcFileBinary + 0hFF2500050002930212001D000D0000363025202D20416363656E743292084D00920800000000000000000000010424FF0D0036003000250020002D00200041006300630065006E00740032000000030001000C0007053233D99795FF05000C0007000000FFFFFFFF2500050002930212001E000D0000363025202D20416363656E743392084D00920800000000000000000000010428FF0D0036003000250020002D00200041006300630065006E00740033000000030001000C0007063233C2D69AFF05000C0007000000FFFFFFFF2500050002930212001F000D0000363025202D20416363656E743492084D0092080000000000000000000001042CFF0D
			m.lcFileBinary = m.lcFileBinary + 0h0036003000250020002D00200041006300630065006E00740034000000030001000C0007073233B2A1C7FF05000C0007000000FFFFFFFF25000500029302120020000D0000363025202D20416363656E743592084D00920800000000000000000000010430FF0D0036003000250020002D00200041006300630065006E00740035000000030001000C000708323393CDDDFF05000C0007000000FFFFFFFF25000500029302120021000D0000363025202D20416363656E743692084D00920800000000000000000000010434FF0D0036003000250020002D00200041006300630065006E00740036000000030001000C0007093233FAC090FF05000C000700
			m.lcFileBinary = m.lcFileBinary + 0h0000FFFFFFFF250005000293020C002200070000416363656E74319208410092080000000000000000000001041DFF070041006300630065006E00740031000000030001000C00070400004F81BDFF05000C0007000000FFFFFFFF250005000293020C002300070000416363656E743292084100920800000000000000000000010421FF070041006300630065006E00740032000000030001000C0007050000C0504DFF05000C0007000000FFFFFFFF250005000293020C002400070000416363656E743392084100920800000000000000000000010425FF070041006300630065006E00740033000000030001000C00070600009BBB59FF05000C000700
			m.lcFileBinary = m.lcFileBinary + 0h0000FFFFFFFF250005000293020C002500070000416363656E743492084100920800000000000000000000010429FF070041006300630065006E00740034000000030001000C00070700008064A2FF05000C0007000000FFFFFFFF250005000293020C002600070000416363656E74359208410092080000000000000000000001042DFF070041006300630065006E00740035000000030001000C00070800004BACC6FF05000C0007000000FFFFFFFF250005000293020C002700070000416363656E743692084100920800000000000000000000010431FF070041006300630065006E00740036000000030001000C0007090000F79646FF05000C000700
			m.lcFileBinary = m.lcFileBinary + 0h0000FFFFFFFF25000500029302080028000300004261649208390092080000000000000000000001011BFF03004200610064000000030001000C0005FF0000FFC7CEFF05000C0005FF00009C0006FF25000500029302100029000B000043616C63756C6174696F6E92088100920800000000000000000000010216FF0B00430061006C00630075006C006100740069006F006E000000070001000C0005FF0000F2F2F2FF05000C0005FF0000FA7D00FF250005000206000E0005FF00007F7F7FFF010007000E0005FF00007F7F7FFF010008000E0005FF00007F7F7FFF010009000E0005FF00007F7F7FFF010093020F002A000A0000436865636B2043656C
			m.lcFileBinary = m.lcFileBinary + 0h6C92087F00920800000000000000000000010217FF0A0043006800650063006B002000430065006C006C000000070001000C0005FF0000A5A5A5FF05000C0007000000FFFFFFFF250005000206000E0005FF00003F3F3FFF060007000E0005FF00003F3F3FFF060008000E0005FF00003F3F3FFF060009000E0005FF00003F3F3FFF0600930204002B8003FF92082000920800000000000000000000010503FF050043006F006D006D00610000000000930204002C8006FF92082800920800000000000000000000010506FF090043006F006D006D00610020005B0030005D0000000000930204002D8004FF92082600920800000000000000000000010504
			m.lcFileBinary = m.lcFileBinary + 0hFF0800430075007200720065006E006300790000000000930204002E8007FF92082E00920800000000000000000000010507FF0C00430075007200720065006E006300790020005B0030005D0000000000930215002F001000004578706C616E61746F7279205465787492084700920800000000000000000000010235FF10004500780070006C0061006E00610074006F0072007900200054006500780074000000020005000C0005FF00007F7F7FFF2500050002930209003000040000476F6F6492083B0092080000000000000000000001011AFF040047006F006F0064000000030001000C0005FF0000C6EFCEFF05000C0005FF0000006100FF250005
			m.lcFileBinary = m.lcFileBinary + 0h000293020E00310009000048656164696E67203192084700920800000000000000000000010310FF0900480065006100640069006E006700200031000000030005000C00070300001F497DFF250005000207000E00070400004F81BDFF050093020E00320009000048656164696E67203292084700920800000000000000000000010311FF0900480065006100640069006E006700200032000000030005000C00070300001F497DFF250005000207000E000704FF3FA8C0DEFF050093020E00330009000048656164696E67203392084700920800000000000000000000010312FF0900480065006100640069006E006700200033000000030005000C0007
			m.lcFileBinary = m.lcFileBinary + 0h0300001F497DFF250005000207000E000704323395B3D7FF020093020E00340009000048656164696E67203492083900920800000000000000000000010313FF0900480065006100640069006E006700200034000000020005000C00070300001F497DFF250005000293020A003500050000496E70757492087500920800000000000000000000010214FF050049006E007000750074000000070001000C0005FF0000FFCC99FF05000C0005FF00003F3F76FF250005000206000E0005FF00007F7F7FFF010007000E0005FF00007F7F7FFF010008000E0005FF00007F7F7FFF010009000E0005FF00007F7F7FFF01009302100036000B00004C696E6B6564
			m.lcFileBinary = m.lcFileBinary + 0h2043656C6C92084B00920800000000000000000000010218FF0B004C0069006E006B00650064002000430065006C006C000000030005000C0005FF0000FA7D00FF250005000207000E0005FF0000FF8001FF060093020C0037000700004E65757472616C9208410092080000000000000000000001011CFF07004E00650075007400720061006C000000030001000C0005FF0000FFEB9CFF05000C0005FF00009C6500FF250005000293020400008000FF92083300920800000000000000000000010100FF06004E006F0072006D0061006C000000020005000C0007010000000000FF25000500029302090038000400004E6F746592086200920800000000
			m.lcFileBinary = m.lcFileBinary + 0h00000000000001020AFF04004E006F00740065000000050001000C0005FF0000FFFFCCFF06000E0005FF0000B2B2B2FF010007000E0005FF0000B2B2B2FF010008000E0005FF0000B2B2B2FF010009000E0005FF0000B2B2B2FF010093020B0039000600004F757470757492087700920800000000000000000000010215FF06004F00750074007000750074000000070001000C0005FF0000F2F2F2FF05000C0005FF00003F3F3FFF250005000206000E0005FF00003F3F3FFF010007000E0005FF00003F3F3FFF010008000E0005FF00003F3F3FFF010009000E0005FF00003F3F3FFF0100930204003A8005FF9208240092080000000000000000000001
			m.lcFileBinary = m.lcFileBinary + 0h0505FF0700500065007200630065006E0074000000000093020A003B000500005469746C659208310092080000000000000000000001030FFF05005400690074006C0065000000020005000C00070300001F497DFF250005000193020A003C00050000546F74616C92084D00920800000000000000000000010319FF050054006F00740061006C000000040005000C0007010000000000FF250005000206000E00070400004F81BDFF010007000E00070400004F81BDFF0600930211003D000C00005761726E696E67205465787492083F0092080000000000000000000001020BFF0C005700610072006E0069006E00670020005400650078007400000002
			m.lcFileBinary = m.lcFileBinary + 0h0005000C0005FF0000FF0000FF25000500028E0858008E080000000000000000000090000000110011005400610062006C0065005300740079006C0065004D0065006400690075006D0039005000690076006F0074005300740079006C0065004C0069006700680074003100360060010200000085000E00032E0000000006005368656574319A0818009A0800000000000000000000010000000000000001000000A3081000A30800000000000000000000000000008C00040001000100C1010800C10100001DEB0100FC0008000000000000000000FF00020008006308160063080000000000000000000016000000040000000200960810009608000000
			m.lcFileBinary = m.lcFileBinary + 0h0000000000000042E501009B0810009B0800000000000000000000010000008C0810008C0800000000000000000000000000000A0000000908100000061000A91FCD07C1000100060400000B021000000000000000000000000000152F00000D00020001000C00020064000F000200010011000200000010000800FCA9F1D24D62503F5F00020001002A00020000002B00020000008200020001008000080000000000000000002502040000002C0181000200C104140000001500000083000200000084000200000026000800666666666666E63F27000800666666666666E63F28000800000000000000E83F29000800000000000000E83FA10022000000
			m.lcFileBinary = m.lcFileBinary + 0h2C01010001000100040042E50100333333333333D33F333333333333D33F74009C0826009C0800000000000000000000000000000000000000000000000000003C33000000000000000055000200080000020E0000000000000000000000000000003E021200B606000000004000000000000000000000008B0810008B0800000000000000000000000002001D000F0003000000000000010000000000000067081700670800000000000000000000020001FFFFFFFF034400000A0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
			m.lcFileBinary = m.lcFileBinary + 0h000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000010000000200000003000000FEFFFFFF050000000600000007000000FEFFFFFF09000000FEFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
			m.lcFileBinary = m.lcFileBinary + 0hFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
			m.lcFileBinary = m.lcFileBinary + 0hFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEFF0000060002000000000000000000000000000000000001000000E0859FF2F94F6810AB9108002B27B3D930000000980000000700000001000000400000000400000048000000080000005400000012000000600000000C000000780000000D00000084000000130000009000000002000000E40400001E00000004000000000000001E00000004000000000000001E000000100000004D6963726F736F667420457863656C004000000000C07C0D23D9C601400000000086FCA92911C90103000000000000
			m.lcFileBinary = m.lcFileBinary + 0h000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000FEFF000006000200000000000000000000000000000000000100000002D5CDD59C2E1B10939708002B2CF9AE30000000B000000008000000010000004800000017000000500000000B000000580000001000000060000000130000006800000016000000700000000D000000780000000C0000008B00000002000000E40400000300000000000C000B000000000000000B000000000000000B000000000000000B000000000000001E1000000100000007000000536865657431000C100000020000001E0000
			m.lcFileBinary = m.lcFileBinary + 0h000B000000576F726B73686565747300030000000100000000000000000000000000000000000000000000000000000000000000000000000000010043006F006D0070004F0062006A0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000012000200FFFFFFFFFFFFFFFFFFFFFFFF0000000000000000000000000000000000000000000000000000000000000000000000000800000072000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000FF
			m.lcFileBinary = m.lcFileBinary + 0hFFFFFFFFFFFFFFFFFFFFFF0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000FFFFFFFFFFFFFFFFFFFFFFFF0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
			m.lcFileBinary = m.lcFileBinary + 0hFFFFFFFFFFFFFFFFFFFFFFFF0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000100FEFF030A0000FFFFFFFF2008020000000000C000000000000046260000004D6963726F736F6674204F666669636520457863656C203230303320576F726B736865657400060000004269666638000E000000457863656C2E53686565742E3800F439B271000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
			m.lcFileBinary = m.lcFileBinary + 0h000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
			m.lcFileBinary = m.lcFileBinary + 0h0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
		ENDCASE
		IF !EMPTY(m.lcFileBinary)
			IF STRTOFILE(m.lcFileBinary, m.tcExcelFile, 0) > 0
				m.llReturn = .T.
			ENDIF
		ENDIF
	ENDIF
	RETURN m.llReturn
ENDFUNC

**************************************************
*!* Code used to create hex binary of worksheet templates
**************************************************
*!*	LOCAL lcBinary, lcCode
*!*	_cliptext = STRCONV(FILETOSTR(GETFILE()),15)
*!*	m.lcBinary = _ClipText
*!*	m.lcCode = ""
*!*	DO WHILE !EMPTY(m.lcBinary)
*!*		m.lcCode = m.lcCode + CHR(9) + iif(Empty(m.lcCode), "m.FileBinary = ", "m.FileBinary = m.FileBinary + ") + "0h" + LEFT(m.lcBinary, 510) + CHR(13) + CHR(10)
*!*		m.lcBinary = SUBSTR(m.lcBinary, 511)
*!*	ENDDO
*!*	_cliptext = m.lcCode



