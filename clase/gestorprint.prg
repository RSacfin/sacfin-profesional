********************************************************************************
* FUNCIÓN: ImprimirDocumento
* USO: =ImprimirDocumento("FAC", "000093000", .T., .F., .F.,.T.)
********************************************************************************
FUNCTION ImprimirDocumento(tcTipoDoc, tcIdDoc, tlCrearPdf, tlEnviarEmail, tlEnviarWhatsapp, tlOutputScreen)
	LOCAL lcReporte, loError, lcPathPdf, lcNombreArchivo
	PUBLIC xdescadicional,;
		totalbase0,;
		totalbase5,;
		totalbase12,;
		totalbase13,;
		totalbase15,;
		totaliva5,;
		totaliva12,;
		totaliva13,;
		totaliva15,;
		totaliva,;
		totalsinimpuestos,;
		totalDescuento,;
		lcInfoAdicional,;
		lcFormaPago,;
		lcInfoPie


	xdescadicional=0
	totalbase0=0
	totalbase5=0
	totalbase12=0
	totalbase13=0
	totalbase15=0
	totaliva5=0
	totaliva12=0
	totaliva13=0
	totaliva15=0
	totaliva=0
	totalsinimpuestos=0
	totalDescuento=0

	* Validar que el ID no esté vacío
	IF EMPTY(tcIdDoc)
		MESSAGEBOX("ID de documento no válido", 16, "Error")
		RETURN .F.
	ENDIF

	loEAN13 = CREATEOBJECT("FoxBarCode")
	loEAN13.nBarCodeType = 110 && Code 128
	loEAN13.nFactor = 1
	loEAN13.nImageHeight = 110 && in pixels
	loEAN13.nFontSize = 10
	loEAN13.lFontBold = .T.
	loEAN13.nAlignText = 1
	loEAN13.cImageType = IIF(VERSION(5) > 600, "PNG", "JPG")


	TRY
		* 1. PREPARACIÓN DE DATOS (DATASET)
		DO CASE
			CASE tcTipoDoc = "FAC"  &&FACTURA
				* Cabecera
				TEXT TO lcCadena TEXTMERGE NOSHOW PRETEXT 15
                SELECT IDCLIENTE, NCLIENTE, DOCFISCAL, FECVENTA,
                       SERIE1 AS ESTAB, SERIE2 AS PTOEMI, NFACTURA AS SECUENCIAL,
                       DIRECCION, EMAIL, CLAVEACCESO, AUTORIZADO, FECHAHORA, HORA, IDVENTA, FPAGO
                FROM CGVENTAC
                WHERE IDVENTA = '<<tcIdDoc>>'
				ENDTEXT
				oApp.mejecuta(lcCadena,'cCabecera')
				lcReporte = "depurados\factura.frx"
				lcNombreArchivo = "Factura_" + ALLTRIM(ESTAB)+'-'+ALLTRIM(PTOEMI)+ALLTRIM(SECUENCIAL)

				lcFormaPago=IIF(fpago='01','Otros sin utilización del Sistema Financiero','Otros con utilización del Sistema Financiero')
				* Detalle
				TEXT TO lcCadena TEXTMERGE NOSHOW PRETEXT 15
                SELECT IDPROD, DESCRIPCION, CANT, TPBUL, COSTO AS PVP,
                       DESCU AS DESCUENTO, PVPSINIVA * CANTX AS BASEIMPONIBLE,
                       IVAPRODUCTO, IMPORTE AS SUBTOTAL, LOTE, TASA, NOTA, CANTX, PVPSINIVA, DESCU
                FROM CGDVEN
                WHERE IDVENTA = '<<tcIdDoc>>'
				ENDTEXT
				oApp.mejecuta(lcCadena,'cDetalle')

				* Información Adicional
				TEXT TO lcCadena TEXTMERGE NOSHOW PRETEXT 15
                SELECT NOMBRE, VALOR FROM INFOADICIONAL WHERE IDVENTA = '<<tcIdDoc>>'
				ENDTEXT
				oApp.mejecuta(lcCadena,'cInfoAdic')


				lcInfoAdicional = ""


				* 2. Recorrer y concatenar
				SELECT cInfoAdic
				SCAN
					lcInfoAdicional = lcInfoAdicional + ALLTRIM(NOMBRE) + ": " + ALLTRIM(VALOR) + CHR(13)
				ENDSCAN

				SELECT tasa, SUM(pvpsiniva*cantx) baseimp, SUM(ivaproducto) AS ivap FROM cDetalle GROUP BY tasa INTO CURSOR impuestos
				IF RECCOUNT('impuestos')>0
					GO TOP
					cbase='totalbase'
					civa='totalIva'
					DO WHILE NOT EOF()
						DO CASE
							CASE tasa=0
								totalbase0=ROUND(baseimp,2)
							CASE tasa=5
								totalbase5=ROUND(baseimp,2)
								totaliva5=ROUND(ivap,2)
							CASE tasa=12
								totalbase12=ROUND(baseimp,2)
								totaliva12=ROUND(ivap,2)
							CASE tasa=13
								totalbase13=ROUND(baseimp,2)
								totaliva13=ROUND(ivap,2)
							CASE tasa=15
								totalbase15=ROUND(baseimp,2)
								totaliva15=ROUND(ivap,2)
						ENDCASE
						SELECT impuestos
						SKIP
					ENDDO
					SUM baseimp TO totalsinimpuestos
					SUM ivap TO totaliva
					lograntotal=ROUND(totalsinimpuestos+totaliva,2)
				ENDIF

				TEXT TO lcInfoPie TEXTMERGE NOSHOW PRETEXT 15
				DEBO Y PAGARE, INCONDICIONALMENTE EN LA CIUDAD DE STO. DOMINGO, A LA ORDEN DE CORPORACION LOPEZ VILLAGOMEZ CIA. LTDA LA SUMA SEÑALADA
				EN EL PRESENTE DOCUMENTO, DENTRO DEL PLAZO ESTIPULADO COMO FECHA DE VENCIMIENTO, SIN PROTESTO.
				EXIMESE DE LA PRESENTACION PARA EL PAGO, ASI COMO EL DE LOS AVISOS POR FALTA DE ESTE. EN CASO DE MORA PAGARE ADEMAS LA MAXIMA TASA PERMITIDA POR LA LEY
				Y LOS CORRESPONDIENTES GASTOS POR COBRANZA.
				ENDTEXT

			CASE tcTipoDoc = "PAP"  &&PEDIDO COBERTURA
				* Aquí irían tus consultas de pedidos cuando las tengas...
				lcReporte = "depurados\pedidosapk1.frx"
				* Cabecera
				TEXT TO lcCadena TEXTMERGE NOSHOW PRETEXT 15
	                EXEC spDetallePedido @ID=<<tcIdDoc>>
				ENDTEXT
				oApp.mejecuta(lcCadena,'cCabecera')
				lcNombreArchivo = "Pedido_" + ALLTRIM(ID)
				* Detalle
				TEXT TO lcCadena TEXTMERGE NOSHOW PRETEXT 15
                SELECT IDPROD, DESCRIPCION, CANT, TPBUL, COSTO AS PVP,
                	   DESCU AS DESCUENTO, PVPSINIVA * CANTX AS BASEIMPONIBLE,
                       IVAPRODUCTO, IMPORTE AS SUBTOTAL, LOTE, TASA, NOTA, CANTX, PVPSINIVA, DESCU
                FROM PEDIDODETAPK
                WHERE IDPED = <<tcIdDoc>>
				ENDTEXT
				oApp.mejecuta(lcCadena,'cDetalle')
				lcInfoAdicional = ""

				SELECT tasa, SUM(pvpsiniva*cantx) baseimp, SUM(ivaproducto) AS ivap FROM cDetalle GROUP BY tasa INTO CURSOR impuestos
				IF RECCOUNT('impuestos')>0
					GO TOP
					cbase='totalbase'
					civa='totalIva'
					DO WHILE NOT EOF()
						DO CASE
							CASE tasa=0
								totalbase0=ROUND(baseimp,2)
							CASE tasa=5
								totalbase5=ROUND(baseimp,2)
								totaliva5=ROUND(ivap,2)
							CASE tasa=12
								totalbase12=ROUND(baseimp,2)
								totaliva12=ROUND(ivap,2)
							CASE tasa=13
								totalbase13=ROUND(baseimp,2)
								totaliva13=ROUND(ivap,2)
							CASE tasa=15
								totalbase15=ROUND(baseimp,2)
								totaliva15=ROUND(ivap,2)
						ENDCASE
						SELECT impuestos
						SKIP
					ENDDO
					SUM baseimp TO totalsinimpuestos
					SUM ivap TO totaliva
					lograntotal=ROUND(totalsinimpuestos+totaliva,2)
				ENDIF

			CASE tcTipoDoc = "PED"  &&PEDIDO RETAIL
				* Aquí irían tus consultas de pedidos cuando las tengas...
				lcReporte = "depurados\pedidosapk1.frx"
				* Cabecera
				TEXT TO lcCadena TEXTMERGE NOSHOW PRETEXT 15
	                EXEC spDetallePedidoRetail @ID=<<tcIdDoc>>
				ENDTEXT
				oApp.mejecuta(lcCadena,'cCabecera')
				lcNombreArchivo = "Pedido_" + ALLTRIM(ID)
				* Detalle
				TEXT TO lcCadena TEXTMERGE NOSHOW PRETEXT 15
                SELECT IDPROD, DESCRIPCION, CANT, TPBUL, COSTO AS PVP,
                	   DESCU AS DESCUENTO, PVPSINIVA * CANTX AS BASEIMPONIBLE,
                       IVAPRODUCTO, IMPORTE AS SUBTOTAL, LOTE, TASA, NOTA, CANTX, PVPSINIVA, DESCU
                FROM PEDIDODET
                WHERE IDV = <<tcIdDoc>>
				ENDTEXT
				oApp.mejecuta(lcCadena,'cDetalle')
				lcInfoAdicional = ""

				SELECT tasa, SUM(pvpsiniva*cantx) baseimp, SUM(ivaproducto) AS ivap FROM cDetalle GROUP BY tasa INTO CURSOR impuestos
				IF RECCOUNT('impuestos')>0
					GO TOP
					cbase='totalbase'
					civa='totalIva'
					DO WHILE NOT EOF()
						DO CASE
							CASE tasa=0
								totalbase0=ROUND(baseimp,2)
							CASE tasa=5
								totalbase5=ROUND(baseimp,2)
								totaliva5=ROUND(ivap,2)
							CASE tasa=12
								totalbase12=ROUND(baseimp,2)
								totaliva12=ROUND(ivap,2)
							CASE tasa=13
								totalbase13=ROUND(baseimp,2)
								totaliva13=ROUND(ivap,2)
							CASE tasa=15
								totalbase15=ROUND(baseimp,2)
								totaliva15=ROUND(ivap,2)
						ENDCASE
						SELECT impuestos
						SKIP
					ENDDO
					SUM baseimp TO totalsinimpuestos
					SUM ivap TO totaliva
					lograntotal=ROUND(totalsinimpuestos+totaliva,2)
				ENDIF
			CASE tcTipoDoc = "DCO"  &&DIARIO CONTABLE
				* Aquí irían tus consultas de pedidos cuando las tengas...
				lcReporte = "depurados\diariocontable.frx"
				* Cabecera
				TEXT TO lcCadena TEXTMERGE NOSHOW PRETEXT 15
					SELECT A.DUNICO,
						   A.FECHA,
						   A.DESCRIPCION,
						   A.VALOR,
						   A.NDOC,
						   COALESCE(B.DESCRIPCION,'CENTRO DE COSTO NO ASIGNADO') AS PROYECTO
						   FROM CGLIBRO A
						   LEFT JOIN POA1 B
						   ON A.IDPROYECTO=B.IDPROYECTO
					WHERE A.DUNICO='<<tcIdDoc>>'
				ENDTEXT
				oApp.mejecuta(lcCadena,'cCabecera')
				lcNombreArchivo = "Diario_" + ALLTRIM(dunico)
				* Detalle
				TEXT TO lcCadena TEXTMERGE NOSHOW PRETEXT 15
					SELECT IDCUENTA,
						   DESCRIPCION,
						   DEBE,
						   HABER,
						   TIPO,
						   REF
					FROM CGLIBDIA WHERE DUNICO='<<tcIdDoc>>'
				ENDTEXT
				oApp.mejecuta(lcCadena,'cDetalle')
			CASE tcTipoDoc = "REQ"  &&REQUERIMIENTO A BODEGA
				lcReporte = "depurados\requerimientos.frx"
				TEXT TO lcCadena TEXTMERGE NOSHOW PRETEXT 15
               select idtransfer from requierecab where idtransfer=<<tcIdDoc>>
				ENDTEXT
				oApp.mejecuta(lcCadena,'cCabecera')

				TEXT TO lcCadena TEXTMERGE NOSHOW PRETEXT 15
					SELECT	FORMAT(A.IDTRANSFER, '000000000') as IDTRANSFER,
							A.USUARIO,
							A.FECHA ,
							B.IDPROD,
							B.DESCRIPCION,
							B.CANTIDAD,
							B.ORIGEN AS IDBOD,
							C.DESCRIPCION AS BODEGA,
							D.DESCRIPCION AS BODEGASOLICITA
					FROM REQUIERECAB A
					INNER JOIN REQUIEREDET B
					ON A.IDTRANSFER=B.IDTRANSFER
					INNER JOIN CGBOD C
					ON B.ORIGEN=C.IDBOD
					INNER JOIN CGBOD D
					ON B.DESTINO=D.IDBOD
					WHERE A.IDTRANSFER=<<tcIdDoc>>
				ENDTEXT
				oApp.mejecuta(lcCadena,'cDetalle')
				lcNombreArchivo = "Requerimiento_" + ALLTRIM(IDTRANSFER)
		ENDCASE

		* 2. VERIFICACIÓN DE DATOS
		IF RECCOUNT("cCabecera") = 0
			MESSAGEBOX("No se encontró la cabecera del documento.", 48, "Aviso")
			RETURN .F.
		ENDIF

		* 3. GENERACIÓN DE SALIDA
		* Definimos la ruta del PDF si es necesario
		lcPathPdf = ADDBS(SYS(2023)) + lcNombreArchivo + ".pdf"

		* Seleccionamos el cursor principal para el reporte
		SELECT cDetalle

		DO CASE
			CASE tlCrearPdf
				* Ejemplo usando FoxyPreviewer (el estándar actual)
				REPORT FORM (lcReporte) OBJECT TYPE 10 TO (lcPathPdf)
				MESSAGEBOX("PDF Generado en: " + lcPathPdf, 64, "Éxito")

			CASE tlEnviarEmail
				* Aquí llamarías a tu función de correo enviando lcPathPdf
				* =EnviarPorEmail(cCabecera.Email, lcPathPdf)

			CASE tlEnviarWhatsapp
				* Aquí llamarías a tu función de WhatsApp
				* =EnviarPorWhatsApp(cCabecera.Telefono, lcPathPdf)
			CASE tlOutputScreen
				REPORT FORM (lcReporte) PREVIEW

			OTHERWISE
				* Impresión física
				REPORT FORM (lcReporte) TO PRINTER PROMPT NOCONSOLE
		ENDCASE

	CATCH TO loError
		MESSAGEBOX("Error en Impresión: " + loError.MESSAGE, 16, "Error")
	ENDTRY

	* Limpieza de cursores opcional
	* USE IN SELECT("cCabecera")
	* USE IN SELECT("cDetalle")

ENDFUNC
