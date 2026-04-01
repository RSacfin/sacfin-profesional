Local loXML
loXML=Filetostr('c:\sacfin\detalle.xml')
loItems=Occurs('<codigoPrincipal>', loXML)
CREATE CURSOR PRODUCTOS(IDPROD C(20), DESCRIPCION C(100), CANT N(10,2), PVP N(10,5), IVA N(8), V_IVA N(10,5))
For lnI = 1 To loItems
	lcCod = Strextract(loXML, '<codigoPrincipal>', '</codigoPrincipal>',lnI)
	lcDesc = Strextract(loXML, '<descripcion>', '</descripcion>',lnI)
	lcCant = Strextract(loXML, '<cantidad>', '</cantidad>',lnI)
	lcPvp = Strextract(loXML, '<precioUnitario>', '</precioUnitario>',lnI)
	loTotal=Strextract(loXML, '<precioTotalSinImpuesto>', '</precioTotalSinImpuesto>',lnI)
	loXml1=Strextract(loXML, '<impuestos>', '</impuestos>',lnI)
	APPEND  BLANK
	REPLACE IDPROD WITH LCCOD
	REPLACE DESCRIPCION  WITH LCDESC
	REPLACE CANT WITH VAL(LCCANT)
	REPLACE PVP WITH VAL(LCPVP)
	loOccurs=Occurs('<impuesto>', loXml1)
	For i=1 To loOccurs
		loCodigo=Strextract(loXml1, '<codigo>', '</codigo>',i)
		loPorcentaje=Strextract(loXml1, '<codigoPorcentaje>', '</codigoPorcentaje>',i)
		loTarifa=Strextract(loXml1, '<tarifa>', '</tarifa>',i)
		loBase=Strextract(loXml1, '<baseImponible>', '</baseImponible>',i)
		loValor=Strextract(loXml1, '<valor>', '</valor>',i)
		DO CASE
		CASE ALLTRIM(loCodigo)='2'
		REPLACE IVA WITH VAL(loPorcentaje)
		REPLACE V_IVA WITH VAL(LOVALOR)
		
		ENDCASE
	Endfor
Next lnI
SELECT PRODUCTOS
BROWSE

