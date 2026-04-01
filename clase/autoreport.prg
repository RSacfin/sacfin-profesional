*****************************************************************
* Autogeneracion de un listado (report rapido) partiendo de un
* cursor o tabla.
* Se autoajusta fuente, tamaño y nº de columnas a mostrar
*
* Parametros:	cCursor	 --> Nombre del cursor/tabla origen
* 				cTitulo  --> Titulo para el listado
*				nOrienta --> Orientación de la página 0 ó 1
*
* Ej.   	do autoreport with "micursor", "Titulo del Listado"
*
*****************************************************************
Lparameters cCursor, cTitulo, nOrienta

Local cRepo, nLong, sFont, cFont, cCampos, nMaxCol, sExtra, nOrientation, nOriginal
cRepo = Sys(2015) + '.frx'

If Vartype(cCursor) # 'C'
	Wait Window "Faltan Datos"
Endif
If Vartype(cTitulo) # 'C'
	cTitulo = ''
Endif

cFont = 'Calibri'		&& Fuente de letra a usar
nMaxCol = 315			&& Nº máximo de columnas (depende de fuente)
nLong = 0
cCampos = ''
nOrientation = nOrienta
nOriginal = Prtinfo(1)

* Establecer anchura, limites y tamaño fuente
nCampos = Afields(aCampos, cCursor)
For xx = 1 To nCampos
	nLong = nLong + aCampos(xx, 3)
	If nLong > nMaxCol
		cTitulo = cTitulo + '    ***'
		Exit
	Else
		If Empty(cCampos)
			cCampos = cCampos + aCampos(xx,1)
		Else
			cCampos = cCampos + ', ' +aCampos(xx,1)
		Endif
	Endif
Endfor

* Establecer orientación necesaria
If nLong > 225
	nOrientation = 1
Else
	nMaxCol = 225
Endif

* Comprobar y cambiar orientacion si procede
If nOriginal <> nOrientation
	CambiarOrientacion(nOrientation)
Endif

* Ajusto tamaño de fuente depende long. datos
* 'sExtra' para ajustar campos (depende de ver. VFP)
Do Case
	Case nLong > nMaxCol - 35	&& 190
		sFont = 7
		sExtra = 120
	Case nLong > nMaxCol - 65	&& 160
		sFont = 8
		sExtra = 200
	Case nLong > nMaxCol - 90	&& 135
		sFont = 9
		sExtra = 360
	Otherwise
		sFont = 10
		sExtra = 450
Endcase

* Crear un report y pasar a realizar ajustes
Create Report (cRepo) From Dbf(cCursor) Fields &cCampos Column Width 256

Use (cRepo) In 0 Alias mirepor Excl
Select mirepor

* Cambiar texto 'Page' por 'Página' en caso de runtime en ingles
Replace Expr With ["Página "] For Alltrim(Expr) = ["Page "] In mirepor
Replace Expr With [DATETIME()], fillchar With 'T', Width With 10000 For Upper(Alltrim(Expr)) = [DATE()] In mirepor

* Cambiar la fuente para todos 'labels' y 'campos'
Replace All fontface With cFont For Inlist(objtype, 5, 8)

* Cambiar tamaño fuente y estilo para 'labels' encabezado columnas
Replace All FontSize With sFont, fontstyle With 3  For objtype=5 And Vpos=0 In mirepor

* Reducir tamaño fuente para todos 'campos'
Replace All FontSize With sFont - 1  For objtype = 8

* Cambiar tamaño fuente y estilo para 'labels' y 'campos' del pie de pagina
Replace FontSize With sFont - 1, fontstyle With 2 For Alltrim(Expr) = [DATETIME()] 
Replace FontSize With sFont - 1, fontstyle With 2 For Alltrim(Expr) = ["Página "] 
Replace FontSize With sFont - 1, fontstyle With 2 For Alltrim(Expr) = [_PAGENO]

* Añadir línea separación en pie de pagina
Goto Top
Locate For Alltrim(Expr) = [_PAGENO]
miW = hpos + Width + 100
miV = Vpos -100

* Inserta el Marco del encabezado
Goto Top
Locate For objtype=5 And Vpos=0
Insert Blank Before
Replace objtype With 7
Replace objcode With 4
Replace hpos With 0
Replace Vpos With 2900-sExtra
Replace Height With 1900
Replace Width With Iif(nOrientation=0,80000,114500)  && 80208.333
Replace penred With -1
Replace pengreen With -1
Replace penblue With -1
Replace fillred With 218
Replace fillgreen With 218
Replace fillblue With 218
Replace Pensize With 1
Replace fillpat With 1
Replace penpat With 0
Replace mode With 0
Replace offset With 12
Replace supalways With .T.
Replace platform With 'WINDOWS'

Append Blank
Replace objtype With 6
Replace Vpos With miV
Replace Width With miW
Replace Height With 105
Replace penpat With 8
Replace supalways With .T.
Replace platform With 'WINDOWS'

* Mover todo hacia abajo, para colocar titulo
If !Empty(cTitulo)
	extra = 3000	&& Altura para el titulo 4000
	Goto Top
	Replace All Vpos With Vpos + extra For Inlist(objtype, 5, 6, 8)
	Replace All Height With Height + extra For objcode = 1
*
	Append Blank
	Replace platform With 'WINDOWS'
	Replace objtype With 5
	Replace hpos With 100
	Replace fontface With cFont
	Replace fontstyle With 2
	Replace FontSize With 15
	Replace Width With 70000
	Replace Height With 2800
	Replace supalways With .T.
	Replace Expr With ["&z(1)"]
	Replace mode With 1

* Añadir Titulo
	Append Blank
	Replace platform With 'WINDOWS'
	Replace objtype With 5
	Replace hpos With Iif(nOrientation=0,78500,113000)-(Len(cTitulo)*850)
	Replace fontface With cFont
	Replace fontstyle With 0
	Replace FontSize With 15
	Replace Width With 70000
	Replace Height With 2800
	Replace supalways With .T.
	Replace Expr With ["&cTitulo"]
	Replace mode With 1
Endif

* Ajustar 'labels' columnas segun version VFP
Replace All mirepor.Vpos With mirepor.Vpos - sExtra For mirepor.objtype=5 And mirepor.Vpos = extra

Delete All For objtype = 26 In mirepor
Pack

Use In mirepor

* Mandar impresion
oForm = Createobject("Form")
With oForm
	.Caption = "Vista Previa "
	.WindowState = 2
	.WindowType = 0
	.Width = _Screen.Width - 8
	.Height = _Screen.Height - 64

	Select &cCursor
	Goto Top
	Report Form (cRepo) Preview Window (.Name)

	.Release()
Endwith
*
* Borrar Report autogenerado
Delete File (Juststem(cRepo) + '.frx')
Delete File (Juststem(cRepo) + '.frt')
*
* Comprobar y establecer orientacion original si procede
If nOriginal <> nOrientation
	CambiarOrientacion(nOriginal)
Endif

Return


*************
* Funciones *
*************
Function CambiarOrientacion
	Lparameters nValor
	Local cValor1, cValor2

	cValor1=[ORIENTATION=0]
	cValor2=[ORIENTATION=1]
	If nValor = 0
		cValor1=[ORIENTATION=1]
		cValor2=[ORIENTATION=0]
	Endif

	Create Cursor mytemp (nulo c(1))

* Crear un report temporal para cambiar orientacion
	cRepo2 = Sys(2015)+'.frx'
	Create Report (cRepo2) From Dbf('mytemp') Fields nulo Column Width 256 && tal vez haya que aumentar

	Use (cRepo2) In 0 Alias mytempfrx Excl
	Select mytempfrx

	Goto Top
	Replace mytempfrx.Expr With Strtran(mytempfrx.Expr,cValor1,cValor2)

	Sys(1037,3)

* Eliminar cursor y reports temporales
	Use In Select('mytempfrx')
	Use In Select('mytemp')
	Delete File (Juststem(cRepo2) + '.frx')
	Delete File (Juststem(cRepo2) + '.frt')
Endfunc

