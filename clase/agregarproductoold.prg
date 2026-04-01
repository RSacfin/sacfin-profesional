LPARAMETERS toForm

*--- Variables locales ---
LOCAL llContinue, lnSubtotal, lnTotal, lnDesc, lcNota, lnFac, lcCadena
LOCAL lovalorcondescuento, preciosiniva, nivaproducto, xiva, precioConiva
LOCAL lnSubtotalCosto, loteproducto, valorrealpvp, lototal
LOCAL xcount, losaldo, lnCantSol, lresp, logetRequiere
LOCAL cvcod1, lnCant, lc3
LOCAL lcListaPrecio, lnPrecioRegla

#include "CLASE\CLASE.H"

*=====================================================================
* 1. VALIDACIONES INICIALES
*=====================================================================
IF toForm.notaventa = 1 AND toForm.csri = '18'
    oapp.mensajebox("Este producto no se puede facturar con documento legal...", "0+16", tastrade_loc)
    toForm.text1.enabled=.t.
    =SetTimerFocus(toForm, "text1")
    RETURN .F.
ENDIF

IF EMPTY(ALLTRIM(toForm.text1.Value))
    toForm.text1.enabled=.t.
    =SetTimerFocus(toForm, "text1")
    RETURN .F.
ENDIF

IF toForm.text3.Value = 0
    toForm.text1.enabled=.t.
    =SetTimerFocus(toForm, "text1")
    RETURN .F.
ENDIF

IF toForm.text4.Value = 0
    lresp=oapp.mensajebox("Este producto No tiene un PVP asignado... "+CHR(13);
    +" Si desea continuar debe asignar un precio..", "4+32", tastrade_loc)
    IF lresp=7
     toForm.text1.enabled=.t.
     toForm.text3.value=0
     toForm.text4.value=0
     =SetTimerFocus(toForm, "text1")
     RETURN .F.
    ELSE
     toForm.sinprecio=.t.
     toForm.TEXT4.ENABLED=.T.
     =SetTimerFocus(toForm, "text4")
     toForm.command2.enabled=.t.
     RETURN
    ENDIF
ENDIF

IF RECCOUNT('detalle') = oapp.nlineas
    LOCAL TxtMax
    TxtMax = "El diseño de su factura permite máximo " + TRANSFORM(oapp.nlineas) + " items por factura. Guarde esta y cree una nueva..."
    oapp.mensajebox(TxtMax, "0+16", tastrade_loc)
    RETURN .F.
ENDIF

*=====================================================================
* 2. VALIDAR STOCK + REQUERIMIENTO
*=====================================================================
cvcod1 = ALLTRIM(toForm.text1.Value)
lnCant = toForm.text3.Value

*!*	IF toForm.ventanegativo = 1 AND toForm.csri <> '00' AND toForm.productonegativo = 0 AND toForm.canal = 0
*!*	    TEXT TO lcCadena TEXTMERGE NOSHOW PRETEXT 15
*!*	    EXEC saldosBodegasXproducto '<<cvcod1>>', '<<oApp.Bodega>>', 2
*!*	    ENDTEXT
*!*	    oapp.mexecute(lcCadena)
*!*	    losaldo = sqlresult.saldo + sqlresult.transito

*!*	    IF lnCant > losaldo
*!*	        lnCantSol = lnCant - losaldo
*!*	        lresp = oapp.mensajebox("Saldo insuficiente (" + TRANSFORM(losaldo) + "). ¿Desea hacer un requerimiento por " + TRANSFORM(lnCantSol) + "?", "4+32", tastrade_loc)
*!*	        IF lresp = 7 && No
*!*	            toForm.text3.Value = losaldo
*!*	            toForm.text1.enabled=.t.
*!*	            toForm.text4.enabled=.f.
*!*	            oapp.mensajebox("Cantidad ajustada al stock disponible.", "0+16", tastrade_loc)
*!*	            =SetTimerFocus(toForm, "text1")
*!*	            RETURN .F.
*!*	        ENDIF

*!*	        DO FORM requestform ;
*!*	            WITH cvcod1, ;
*!*	                 oapp.bodega, ;
*!*	                 toForm.combo7.Value, ;
*!*	                 lnCantSol, ;
*!*	                 0 ;
*!*	            NAME logetRequiere LINKED

*!*	        llContinue = logetRequiere.lcretval
*!*	        IF llContinue
*!*	            losaldo = losaldo + logetRequiere.requeridos
*!*	            IF toForm.text3.Value > losaldo
*!*	                oapp.mensajebox("El requerimiento no cubre la cantidad necesaria.", "0+16", tastrade_loc)
*!*	                toForm.text3.Value = losaldo
*!*	                toForm.text2.Value = ''
*!*	                toForm.text1.enabled=.t.
*!*	                =SetTimerFocus(toForm, "text1")
*!*	                logetRequiere.Release()
*!*	                RETURN .F.
*!*	            ENDIF
*!*	            toForm.idrequiere = logetRequiere.idrequest
*!*	        ELSE
*!*	            oapp.mensajebox("Requerimiento cancelado. Cantidad ajustada.", "0+16", tastrade_loc)
*!*	            toForm.text3.Value = 0
*!*	            toForm.text2.Value = ''
*!*	            logetRequiere.Release()
*!*	            toForm.text1.enabled=.t.
*!*	            =SetTimerFocus(toForm, "text1")
*!*	            RETURN .F.
*!*	        ENDIF
*!*	        logetRequiere.Release()
*!*	    ENDIF
*!*	ENDIF

*=====================================================================
* 3. APLICAR REGLA DE PRECIO SEGÚN CANTIDAD
*=====================================================================
lcListaPrecio = ALLTRIM(str(toForm.inprec))
lnPrecioRegla = 0

IF toForm.ObtenerReglaDePrecio(cvcod1, lnCant, @lcListaPrecio, @lnPrecioRegla)
    lcNameprecio='toform.'+lnPrecioRegla
    lovalorcondescuento = &lcNameprecio && lnPrecioRegla
    toForm.text4.Value=lovalorcondescuento 
ELSE
    lovalorcondescuento = toForm.text4.Value
ENDIF

*=====================================================================
* 4. VALIDACIÓN COSTO vs PVP
*=====================================================================
IF toForm.combo5.Value <> 'P' AND toForm.pcosto > lovalorcondescuento AND toForm.canal = 0
    oapp.mensajebox("Costo mayor al PVP. No puede facturar.", "0+16", tastrade_loc)
    IF oapp.pvpBodegas = 0
        DO FORM ..\formas\modprec1.scx WITH toForm.text1.Value
    ENDIF
    toForm.text3.Value = 0
    toForm.text2.Value = ''
    toForm.text1.enabled=.t.
    =SetTimerFocus(toForm, "text1")
    RETURN .F.
ENDIF

*=====================================================================
* 5. INICIALIZACIÓN
*=====================================================================
toForm.despres = IIF(toForm.masdetalle = 0, '', toForm.despres)
toForm.pvp6 = IIF(toForm.pvp6 = 0, lovalorcondescuento, toForm.pvp6)

*=====================================================================
* 6. CALCULAR VALORES
*=====================================================================
=CalcularValores(toForm, lovalorcondescuento, @preciosiniva, @nivaproducto, @xiva, ;
                 @precioConiva, @lnSubtotal, @lnSubtotalCosto, @lnTotal, @lnDesc)

*=====================================================================
* 7. SERIES, LOTES, NOTAS
*=====================================================================
loteproducto = IIF(oapp.lotesventa = 0, ObtenerLote(toForm.text1.Value), '')
lnFac = ObtenerFactorUnidad(toForm)
lcNota = ObtenerNotasAdicionales(toForm.text1.Value)

*=====================================================================
* 8. AGREGAR AL DETALLE CON LISTA
*=====================================================================
=AgregarDetalle(toForm, ;
    lnSubtotal, xiva, lnTotal, lnDesc, lnSubtotalCosto, ;
    lnFac, loteproducto, lcNota, preciosiniva, precioConiva, ;
    IIF(VARTYPE(toForm.idrequiere)='N', toForm.idrequiere, 0), ;
    lcListaPrecio)

toForm.idrequiere = 0

*=====================================================================
* 9. ACTUALIZAR TOTALES
*=====================================================================
LOCAL lnDiffImporte, lnDiffVdesc, lnDiffIVAProd, lnDiffV_ice, lnDiffTcosto, lnDiffVtot
lnDiffImporte = lnSubtotal
lnDiffVdesc = lnDesc * toForm.text3.Value
lnDiffIVAProd = nivaproducto * toForm.text3.Value
lnDiffV_ice = (calculaice(toForm.nice) * preciosiniva) / 100 * toForm.text3.Value
lnDiffTcosto = lnSubtotalCosto
lnDiffVtot = lnTotal

SELECT detalle
lnValorRealPVP = detalle.pvpprod * (toForm.text3.Value / IIF(detalle.factor > 0, detalle.factor, 1))

=ActualizarTotalesIncremental( ;
    toForm, lnDiffImporte, lnDiffVdesc, lnDiffIVAProd, lnDiffV_ice, ;
    lnDiffTcosto, lnDiffVtot, detalle.v_iva, detalle.esservi, detalle.deducible, lnValorRealPVP)

toForm.grid1.Refresh()

*=====================================================================
* 10. LIMPIAR CAMPOS
*=====================================================================
=LimpiarCamposEntrada(toForm)

*=====================================================================
* 11. FOCO
*=====================================================================
toForm.enabled=.t.
=SetTimerFocus(toForm, "text1")

*=====================================================================
* 12. BACKUP
*=====================================================================
=GuardarBackupXML()

*=====================================================================
* 13. LÍMITE DE LÍNEAS
*=====================================================================
IF RECCOUNT("detalle") > oapp.nlineas
    oapp.mensajebox("Máximo de líneas alcanzado.", "0+16", tastrade_loc)
    toForm.text1.Enabled = .F.
ENDIF

*=====================================================================
* 14. PROMOCIÓN TIPO 4
*=====================================================================
DO CASE
    CASE toForm.tipopromo = 4
        toForm.grid1.Refresh()
        =SetTimerFocus(toForm, "column5.txtventas1")
        KEYBOARD '{ENTER}'
        toForm.timerVolverText1.Interval = 100
        toForm.timerVolverText1.Enabled = .T.
        RETURN .T.
    OTHERWISE
        =SetTimerFocus(toForm, "text1")
        KEYBOARD '{ENTER}'
        toForm.timerVolverText1.Interval = 100
        toForm.timerVolverText1.Enabled = .T.
        RETURN .T.
ENDCASE

