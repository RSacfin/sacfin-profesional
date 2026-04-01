*--------------------------------------------------
* Clase cWord
* Autor: LMG
*--------------------------------------------------
DEFINE CLASS cWord AS CUSTOM
  *--
  * Propiedades
  *--
  oWord = .NULL.   &&   Objeto Word
  cDirApp = ADDBS(SYS(5) + SYS(2003))
  cDirDat = ADDBS(HOME(2) + 'Northwind')
  cDataSource = ''

  *--------------------------------------------------
  * Creo el servidor de automatización
  *--------------------------------------------------
  PROCEDURE CrearServidor()
    *-- Creo el objeto
    THIS.oWord = CREATEOBJECT('Word.Application')
    RETURN VARTYPE(THIS.oWord) = 'O'
  ENDPROC

  *--------------------------------------------------
  * Cierro el servidor de automatización
  *--------------------------------------------------
  PROCEDURE CerrarServidor()
    *-- Cierro Word
    THIS.oWord.QUIT()
    THIS.oWord = .NULL.
    RETURN
  ENDPROC

  *--------------------------------------------------
  * Abro la Carta, si no existe la creo
  *--------------------------------------------------
  PROCEDURE AbrirCarta(tcArchivo, tcFecha, tcDirec)
    LOCAL loDoc AS 'Word.Document'
    tcArchivo = FORCEEXT(tcArchivo,'DOC')
    tcFecha=tcFecha
    IF NOT FILE(THIS.cDirApp + tcArchivo)
      *-- Si no existe la carta, la creo
      loDoc = THIS.CrearCarta(tcArchivo, tcFecha, tcDirec)
    ELSE
      *-- Si existe la carta, la abro
      loDoc = THIS.oWord.Documents.OPEN(THIS.cDirApp + tcArchivo)
      *-- y me aseguro que no tiene un documento asociado
      loDoc.MailMerge.MainDocumentType = -1  && wdNotAMergeDocument
    ENDIF
    *-- Retorno un objeto Document
    RETURN loDoc
  ENDPROC

  *--------------------------------------------------
  * Creo la Carta
  *--------------------------------------------------
  PROCEDURE CrearCarta(tcArchivo, tcFecha, tcDirec)
    LOCAL loDoc AS 'Word.Document'
    *-- Creo un nuevo documento
    loDoc = THIS.oWord.Documents.ADD(,,0)
    *-- Guardo el documento como ...
    loDoc.SAVEAS(THIS.cDirApp + tcArchivo)
    *-- Activo el documento
    loDoc.ACTIVATE
    *-- Comienzo a 'escribir' el documento
    area=SELECT()
    lcCadena="select impvalor, cArticulo, cPlazo from agconf where idempresa='"+oApp.lxempresa+"'"
    oApp.mexecute(lCcadena)
    q1=sqlresult.impValor
    q2=ALLTRIM(sqlresult.cArticulo)
    q3=ALLTRIM(sqlresult.cPlazo)
    SELECT(area)
    WITH this.oWord.ActiveDocument.PageSetup
		* características del documento:
		.papersize = 9
		.PaperSize = 9
		.PageWidth = "21"
		.PageHeight = "14.85"		
		.orientation = 0 && orientación página vertical
		.TopMargin = 70 && margen superior
		.BottomMargin = 65 && margen inferior
		.LeftMargin = 85 &&80 && margen izq
		.RightMargin = 85 &&84 && marquen derecho
	ENDWITH 
	
    WITH THIS.oWord.SELECTION
      .FONT.NAME = 'Tahoma'
      .FONT.SIZE = 12
      .FONT.Bold = .T.
      .ParagraphFormat.ALIGNMENT = 1 && wdAlignParagraphRight
      .TypeText(oApp.empresa)
      .TypeParagraph
      .FONT.SIZE = 18
      .TypeText('NOTIFICACION DE CORTE')
      .FONT.Bold = .F.
      .FONT.SIZE = 9
      .TypeParagraph
      .ParagraphFormat.ALIGNMENT = 2 && wdAlignParagraphLeft
      .TypeText(ALLTRIM(tcDirec)+', '+DTOC(DATE())) 
      .TypeParagraph
      .ParagraphFormat.ALIGNMENT = 3 && wdAlignParagraphLeft
      .FONT.Bold = .T.
      .TypeText('Sr. (a), ')
       .FIELDS.ADD(.RANGE, -1, 'MERGEFIELD  nombres ')
       .FONT.Bold = .F.
       .TypeParagraph
       .TypeText('Presente: ')
      .TypeParagraph
      .TypeText('En uso de las atribuciones establecidas en el art. '+q2+' del reglamento Interno, ')
      .FONT.Bold = .T.
       .TypeText('SE NOTIFICA: ')
       .FONT.Bold = .F.
       .TypeText('que a partir del día ')
      .FONT.Bold = .T.
      .TypeText( tcFecha) 
      .FONT.Bold = .F.
      .TypeText(' se iniciará el programa '+;
      'de corte y suspensión del servicio de agua, por encontrarse en mora con ')
      .FONT.Bold = .T.
      .FIELDS.ADD(.RANGE, -1, 'MERGEFIELD  contador ')
      .FONT.Bold = .F.
      .TypeText(' meses, del medidor No.') 
      .FONT.Bold = .T.
      .FIELDS.ADD(.RANGE, -1, 'MERGEFIELD  nmedidor ')
      .FONT.Bold = .F.
      .TypeText(', de la Manzana No: ')
      .FONT.Bold = .T.
      .FIELDS.ADD(.RANGE, -1, 'MERGEFIELD  Manzana ')
      .FONT.Bold = .F.
      .TypeText(', Solar No: ')
      .FONT.Bold = .T.
      .FIELDS.ADD(.RANGE, -1, 'MERGEFIELD  Solar ')
      .FONT.Bold = .F.
      IF q1=1
      .TypeText(', El Monto adeudado es de $:')
      .FONT.Bold = .T.
      .FIELDS.ADD(.RANGE, -1, 'MERGEFIELD  cTotal ')
      .FONT.Bold = .F.
      .TypeText(', por efecto de consumo.')
      ENDIF 
      IF vNoved>0
 	 .TypeText(' Mas $:')
      .FONT.Bold = .T.
      .FIELDS.ADD(.RANGE, -1, 'MERGEFIELD  vNoved ')
      .FONT.Bold = .F.
      .TypeText(', por efecto de Novedades.')     
      ENDIF
      
      
      .TypeParagraph
      .TypeText('La junta previene que una vez suspendido el servicio, la re conexión será a las ')
      .FONT.Bold = .T.
      .TypeText(q3)
      .FONT.Bold = .F.
      .TypeText('. Después que usted haya efectuado el pago, rogamos respetar el horario. Evítese molestias y ')
      .FONT.Bold = .T.
      .TypeText('CANCELE A TIEMPO SUS PLANILLAS') 
      .FONT.Bold = .F.
      .TypeParagraph
      .ParagraphFormat.ALIGNMENT = 0 && wdAlignParagraphLeft
      .TypeText('Atte.') 
      .TypeParagraph
      .TypeText('LA DIRECTIVA') 
      
       ENDWITH
    *-- Retorno un objeto Document
    RETURN loDoc
  ENDPROC

  *--------------------------------------------------
  * Creo archivo DataSource
  *--------------------------------------------------
  PROCEDURE GenerarDataSource
    LOCAL lcArchivo AS CHARACTER
 *   IF NOT DBUSED('Northwind')
 *     OPEN DATABASE (THIS.cDirDat + 'Northwind') SHARED
 *   ENDIF
 *   SET DATABASE TO 'Northwind'
    IF USED('lectu')
      *OPEN DATABASE (THIS.cDirDat + 'Northwind') SHARED
      SELECT lectu
      SELECT * FROM lectu INTO CURSOR cCorte ORDER BY manzana, solar 
    ENDIF
 *   SET DATABASE TO 'Northwind'

    *-- Consulta a los Clientes de Northwind
 *   SELECT CompanyName, ContactName, ;
      Address, PostalCode, City, Country ;
      FROM Customers ;
      INTO CURSOR Clientes

    *-- Copio el cursor al archivo para combinar
    lcArchivo = SYS(2015)
    COPY TO (THIS.cDirApp + lcArchivo) TYPE CSV
    USE IN cCorte
    THIS.cDataSource = THIS.cDirApp + FORCEEXT(lcArchivo,'CSV')
    RETURN
  ENDPROC

  *--------------------------------------------------
  * Combino la Carta
  *--------------------------------------------------
  PROCEDURE CombinarCarta(toDoc)
    WITH toDoc.MailMerge
      .MainDocumentType = 0  && wdFormLetters
      .OpenDataSource(THIS.cDataSource)
      .Execute()
    ENDWITH
    WITH THIS.oWord
      *-- Cambio la Carpeta del cuadro de diálogo 'Guardar...'
      .ChangeFileOpenDirectory(THIS.cDirApp)
      *-- Maximizo y hago visible
      .WINDOWSTATE = 1  && wdWindowStateMaximize
      .VISIBLE = .T.  && True
    ENDWITH
    RETURN
  ENDPROC

  *--------------------------------------------------
  * Guardo el Documento, si tlCierra = .T. lo cierra
  *--------------------------------------------------
  PROCEDURE GuardarCarta(toDoc, tlCierra)
    *-- Guardo el documento
    toDoc.SAVE()
    IF tlCierra
      *-- Cierro el documento
      toDoc.CLOSE()
    ENDIF
  ENDPROC

ENDDEFINE

*--------------------------------------------------
* Fin Clase cWord
*--------------------------------------------------
