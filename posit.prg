Clear
*lcURL  = "https://sacfin-mobile-api-production.up.railway.app/pedidos/getPedidosCompletados/"+ALLTRIM(STR(oApp.idApk))
lcurl  = "https://sacfin-mobile-api-production.up.railway.app/pedidos/getPedidosCompletados/1"
lohttp = Createobject("Msxml2.ServerXMLHTTP.6.0")
lohttp.Open("GET", lcurl, .F.)
lohttp.Send()
Do While lohttp.readystate <> 4
   DoEvents Force
Enddo
Local lojson
Local lcjsonstr
Local lnsuccess
Local loemployees
Local lnnumemployees
Local i
Local loempobj

loJsonArray= Createobject('Chilkat_9_5_0.JsonArray')
*Createobject('Chilkat_9_5_0.JsonObject')

lcjsonstr =lohttp.responsetext
lnsuccess = loJsonArray.Load(lcjsonstr)
If (lnsuccess <> 1) Then
   Release loJsonArray
Endif
lnNumRecords = loJsonArray.Size
i = 0
CREATE CURSOR pedidos(IDPEDIDO N(8), IDUSUARIO C(80), NOMBRES C(180), DOCFISCAL C(13), DIRECCION C(180), TELEFONO C(10),;
EMAIL C(180), IDPRODUCTO C(20),DESCRIPCION C(180), CANTIDAD N(10,4),PRECIO N(10,5), DESCUENTO N(8,2), TASA N(8,2), ;
PVP1 N(10,5),PVP2 N(10,5),PVP3 N(10,5),PVP4 N(10,5),PVP5 N(10,5),PVP6 N(10,5), NOMBREUSER C(180), IDSACFIN N(8), VDESC N(10,2), VIVA N(10,2), IMPORTE N(10,2), FECHAEMISION T)
DO WHILE i < lnNumRecords
   loJsonRecord = loJsonArray.ObjectAt(i)
   lnNumDetPedido = loJsonRecord.SizeOfArray("detallesPedido")
    j = 0
    DO WHILE j < lnNumDetPedido 
        loJsonRecord.J = j
        lnCant=VAL(loJsonRecord.StringOf("detallesPedido[j].cantidad"))
        lnPrecio=VAL(loJsonRecord.StringOf("detallesPedido[j].precio"))
        lnDescuento=VAL(loJsonRecord.StringOf("detallesPedido[j].descuento"))
        lntasa=VAL(loJsonRecord.StringOf("detallesPedido[j].productos.tasa"))
        INSERT INTO PEDIDOS(IDPEDIDO, IDUSUARIO, NOMBRES, DOCFISCAL, DIRECCION, TELEFONO,EMAIL,IDPRODUCTO,DESCRIPCION,CANTIDAD,PRECIO,DESCUENTO,TASA,;
         PVP1,PVP2,PVP3,PVP4,PVP5,PVP6, NOMBREUSER, IDSACFIN, VDESC, VIVA, IMPORTE, FECHAEMISION);
        VALUES(;
        loJsonRecord.intOf("detallesPedido[j].idPedido"),;
        loJsonRecord.StringOf("idUsuario"),;
        UPPER(loJsonRecord.StringOf("clientes.nombres")),;
        loJsonRecord.StringOf("clientes.docfiscal"),;
        UPPER(loJsonRecord.StringOf("clientes.direccion")),;
        loJsonRecord.StringOf("clientes.telefono"),;
        LOWER(loJsonRecord.StringOf("clientes.email")),;
        loJsonRecord.StringOf("detallesPedido[j].productos.codigo"),;
        UPPER(loJsonRecord.StringOf("detallesPedido[j].productos.descripcion")),;
        VAL(loJsonRecord.StringOf("detallesPedido[j].cantidad")),;
        VAL(loJsonRecord.StringOf("detallesPedido[j].precio")),;
        VAL(loJsonRecord.StringOf("detallesPedido[j].descuento")),;
        VAL(loJsonRecord.StringOf("detallesPedido[j].productos.tasa")),;
        VAL(loJsonRecord.StringOf("detallesPedido[j].productos.pvp1")),;
        VAL(loJsonRecord.StringOf("detallesPedido[j].productos.pvp2")),;
        VAL(loJsonRecord.StringOf("detallesPedido[j].productos.pvp3")),;
        VAL(loJsonRecord.StringOf("detallesPedido[j].productos.pvp4")),;
        VAL(loJsonRecord.StringOf("detallesPedido[j].productos.pvp5")),;
        VAL(loJsonRecord.StringOf("detallesPedido[j].productos.pvp6")),;
        UPPER(loJsonRecord.StringOf("usuario.nombres")),;
        loJsonRecord.intOf("usuario.idSacfin"),;
        (lnCant*lnPrecio)* (lnDescuento/100),;
        ((lnCant*lnPrecio)-((lnCant*lnPrecio)* (lnDescuento/100)))*(lntasa/100),;
        (lnCant*lnPrecio)-((lnCant*lnPrecio)* (lnDescuento/100)),;
        CTOT(loJsonRecord.StringOf("fechaEmision")))
        j = j + 1
    ENDDO
    
    RELEASE loJsonRecord
    i = i + 1
ENDDO
SELECT pedidos

BROWSE

