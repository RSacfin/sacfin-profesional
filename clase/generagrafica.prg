Parameters ctipo,ctypegrafico,cEmpresa,cTitle
Set Classlib To Locfile("c:\sacfin\clase\FoxCharts.vcx")
Public oform As Form
oform = Createobject("Form")
oform.Newobject("oChart", "FoxCharts", "c:\sacfin\clase\FoxCharts.vcx")
Local lochart As foxcharts Of "FoxCharts.vcx"
Do (Locfile("System.app"))
lochart = oform.ochart
nf=Iif(ctipo='VENTAS',4,2)
Do Case
	Case ctipo='VENTAS'
		nf=4
		legendField1='Total'
		legendField2='Costo'

	Case ctipo='COBROS'
		nf=2
		legendField1='Total Crédito'
		legendField2='Total Cobrado'

	Case ctipo='COMPRAS'
		nf=5
		legendField1='Total Mercaderia'
		legendField2='Total Servicios'

Endcase
SELECT SALES
GO TOP 

With lochart
	.alphachannel = 255
	.BackColor = Rgb(255,255,255)
	.backcolor2 = Rgb(255,255,255)
	.barsspacebetween = 10
	.brushtype = 2
	.chartscount = nf
	.charttype = ctypegrafico
	.colortype = 1
	.depth = 20
	.donutratio = 0.50
	.fieldaxis2 = 'Legend'
	.fieldcolor = 'Color'
	.fielddetachslice = 'Detach'
	.fieldhideslice = 'Hide_Slice'
	.fieldlegend = 'Legend'
	.FontName = 'Verdana'
	.gradientlevel = 5
	.Height = 444
	.marginbottom = 10
	.marginleft = 10
	.marginright = 10
	.margintop = 10
	.xAxis.Caption    = "Meses"
    .yAxis.Caption        = "en dólares"	
	.ShowValuesOnShapes=.t.
    .ShowPercentages=.f.
	.piecompensateangles = .T.
	.pieshowpercent = .T.
	.sourcealias = 'Sales'
	.Width = 902
	With .axislegend2
		.FontName = 'Verdana'
	Endwith
	With .scalelegend
		.FontName = 'Verdana'
		.ForeColor = Rgb(0,128,128)
	Endwith
	With .shapelegend
		.BackColor = Rgb(255,255,255)
		.backcoloralpha = 128
		.fontsize=7
		.FontName = 'Verdana'
		.ForeColor = Rgb(0,0,0)
	Endwith
	With .sidelegend
		.Alignment = 0
		.FontName = 'Verdana'
		.ForeColor = Rgb(0,0,64)
	Endwith
	With .subtitle
		.Alignment = 2
		.Caption = cTitle
		.FontName = 'Verdana'
		.FontUnderline = .F.
	Endwith
	With .Title
		.Alignment = 2
		.Caption = cEmpresa
		.FontItalic = .T.
		.FontName = 'Verdana'
		.ForeColor = Rgb(0,128,255)
	Endwith
	With .xaxis
		.Alignment = 2
		.FontName = 'Verdana'
	Endwith
	With .yaxis
		.FontName = 'Verdana'
	Endwith

	With .Fields(1)
		.Color = Rgb(123,120,235)
		.fieldvalue = 'Chart1'
		.legend = legendField1
		.Shape = 5
	Endwith

	With .Fields(2)
		.Color = Rgb(235,155,229)
		.fieldvalue = 'Chart2'
		.legend = legendField2
		.Shape = 8
	Endwith


	If ctipo='COMPRAS'
		With .Fields(3)
			.Color = Rgb(30,235,221)
			.fieldvalue = 'Chart3'
			.legend = 'Base Imponible'
			*     .Shape =  &&Custom object - Xfcgraphicspath
		Endwith
		With .Fields(4)
			.Color = Rgb(235,196,7)
			.fieldvalue = 'Chart4'
			.legend = 'Base Cero'
		Endwith
		With .Fields(5)
			.Color = Rgb(172,235,144)
			.fieldvalue = 'Chart5'
			.legend = 'IVA Pagado'
		Endwith
	Endif
	If ctipo='VENTAS'
		With .Fields(3)
			.Color = Rgb(30,235,221)
			.fieldvalue = 'Chart3'
			.legend = 'Margen'
			*     .Shape =  &&Custom object - Xfcgraphicspath
		Endwith
		With .Fields(4)
			.Color = Rgb(235,196,7)
			.fieldvalue = 'Chart4'
			.legend = 'Porcentaje'
		Endwith
	Endif
	lochart.drawchart()
	lochart.Visible = .T.
Endwith
oform.Width = lochart.Width
oform.Height = lochart.Height
cfile=ctipo+'.png'

PRIVATE oFoxChart && needed by report
oFoxChart = loChart.ChartCanvas
*REPORT FORM ..\REPORTES\telegramreport.frx;
 *  OBJECT TYPE 11 ; && OBJTYPE 10 = PDF , 11 = PDF AS IMAGE , 12 = RTF , 13 = XLS , 14 = HTML
  * TO FILE 'C:\SACFIN\venta.PNG' &&&cfile
   * ; &&' Destination
   *PREVIEW && Open the default PDF viewer
LOCAL loReport as "PreviewHelper" OF "FoxyPreviewer.App" 
loReport = CREATEOBJECT("PreviewHelper") 
WITH loReport as ReportHelper 
  .AddReport("C:\SACFIN\REPORTES\telegramreport.frx", "NODIALOG") 
  DO case
  CASE ctipo='VENTAS'
  .cDestFile = "c:\sacfin\VENTAS.png"
  CASE ctipo='COBROS'
  .cDestFile = "c:\sacfin\COBROS.png"
  CASE ctipo='COMPRAS'
  .cDestFile = "c:\sacfin\COMPRAS.png"
  
  ENDCASE 
  .RunReport() 
ENDWITH 
loReport = NULL 
*oform.ochart.savetofile(cfile)
*oForm.Show()
oform.Release()
