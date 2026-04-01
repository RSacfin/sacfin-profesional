LPARAMETERS toForm
*--- Variables locales ---
LOCAL llContinue, lnSubtotal, lnTotal, lnDesc, lcNota, lnFac, lcCadena
LOCAL lovalorcondescuento, preciosiniva, nivaproducto, xiva, xIce, precioConiva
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
=CalcularValores(toForm, lovalorcondescuento,toForm.text1.value, toForm.text3.value, @preciosiniva, @nivaproducto, @xiva, ;
                 @precioConiva, @lnSubtotal, @lnSubtotalCosto, @lnTotal, @lnDesc, @xIce)

*=====================================================================
* 7. CONTROL DE SERIES - AQUÍ ES EL LUGAR CORRECTO
*=====================================================================
IF toForm.tserie = 1  && El producto requiere serie
    LOCAL logetInvoice
    DO FORM tseries NAME logetInvoice LINKED WITH toForm.text3.Value, toForm.text1.Value, 'DV'
    
    llContinue = logetInvoice.iRetVal
    
    IF !llContinue
        logetInvoice.Release()
        oapp.mensajebox("Operación cancelada: no se ingresaron las series del producto.", "0+16", tastrade_loc)
        =LimpiarCamposEntrada(toForm)
        toForm.text1.SetFocus()
        RETURN .F.
    ENDIF

    *-- Verificar que realmente se hayan seleccionado las series
    SELECT * FROM dseries WHERE selecciona = 1 INTO CURSOR seriesi READWRITE
    IF RECCOUNT('seriesi') = 0 OR RECCOUNT('seriesi') < toForm.text3.Value
        logetInvoice.Release()
        oapp.mensajebox("No se han seleccionado todas las series requeridas (" + TRANSFORM(toForm.text3.Value) + ") series.", "0+48", tastrade_loc)
        =LimpiarCamposEntrada(toForm)
        toForm.text1.SetFocus()
        RETURN .F.
    ENDIF

    *-- Guardar las series en la tabla permanente 'series' (solo si no existen)
    SELECT seriesi
    SCAN
        nprod = ALLTRIM(toForm.text1.Value)
        nseri = ALLTRIM(serie)
        
        SELECT series
        LOCATE FOR ALLTRIM(idprod) == nprod AND ALLTRIM(nserie) == nseri
        IF !FOUND()
            APPEND BLANK
            REPLACE idprod WITH nprod, ;
                    nserie WITH nseri
        ENDIF
        SELECT seriesi
    ENDSCAN

    USE IN seriesi
    logetInvoice.Release()

ENDIF

*=====================================================================
* 8. SERIES, LOTES, NOTAS (lotes se mantienen igual)
*=====================================================================
loteproducto = IIF(oapp.lotesventa = 0, ObtenerLote(toForm.text1.Value), '')
lnFac = ObtenerFactorUnidad(toForm)
lcNota = ObtenerNotasAdicionales(toForm.text1.Value)

*=====================================================================
* 9. AGREGAR AL DETALLE CON LISTA
*=====================================================================
=AgregarDetalle(toForm, ;
    lnSubtotal, xiva, xIce, lnTotal, lnDesc, lnSubtotalCosto, ;
    lnFac, loteproducto, lcNota, preciosiniva, precioConiva, ;
    IIF(VARTYPE(toForm.idrequiere)='N', toForm.idrequiere, 0), ;
    lcListaPrecio)

*toForm.idrequiere = 0

*=====================================================================
* 10. ACTUALIZAR TOTALES
*=====================================================================
LOCAL lnDiffImporte, lnDiffVdesc, lnDiffIVAProd, lnDiffV_ice, lnDiffTcosto, lnDiffVtot
lnDiffImporte = lnSubtotal
lnDiffVdesc = lnDesc * toForm.text3.Value
lnDiffIVAProd = nivaproducto * toForm.text3.Value
lnDiffV_ice = calculaice(toForm.text1.Value,toForm.text3.Value,1)
lnDiffTcosto = lnSubtotalCosto
lnDiffVtot = lnTotal

SELECT detalle
lnValorRealPVP = detalle.pvpprod * (toForm.text3.Value / IIF(detalle.factor > 0, detalle.factor, 1))

=ActualizarTotalesIncremental( ;
    toForm, lnDiffImporte, lnDiffVdesc, lnDiffIVAProd, lnDiffV_ice, ;
    lnDiffTcosto, lnDiffVtot, detalle.v_iva, detalle.esservi, detalle.deducible, lnValorRealPVP)

toForm.grid1.Refresh()

*=====================================================================
* 11. LIMPIAR CAMPOS
*=====================================================================
=LimpiarCamposEntrada(toForm)

*=====================================================================
* 12. FOCO
*=====================================================================
toForm.enabled=.t.
=SetTimerFocus(toForm, "text1")

*=====================================================================
* 13. BACKUP
*=====================================================================
=GuardarBackupXML()

*=====================================================================
* 14. LÍMITE DE LÍNEAS
*=====================================================================
IF RECCOUNT("detalle") > oapp.nlineas
    oapp.mensajebox("Máximo de líneas alcanzado.", "0+16", tastrade_loc)
    toForm.text1.Enabled = .F.
ENDIF

*=====================================================================
* 15. PROMOCIÓN TIPO 4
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





