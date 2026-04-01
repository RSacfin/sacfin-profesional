
*save this code as yslave.prg  in same folder

*Begin code yslave
Parameters xtop,xleft,xwidth,xheight
If Pcount()<>4
    Return .F.
Endif

yslave=Newobject("yslave_")
yslave.Show(1)
Retu
*
Define Class yslave_ As Form
	BorderStyle = 3
	Top = 1
	Left = 75
	Height = 358
	Width = 382
	ShowWindow = 2
	ShowInTaskbar = .F.
	Caption = ""
	ControlBox = .F.
	AlwaysOnBottom = .T.
	Name = "yslave"

	Add Object image1 As Image With ;
		Anchor = 15, ;
		Stretch = 2, ;
		Height = 360, ;
		Left = 0, ;
		Top = 0, ;
		Visible = .F., ;
		Width = 385, ;
		Name = "Image1"

	Procedure Init
		With Thisform
			.Top    =xtop
			.Left   =xleft
			.Width  =xwidth
			.Height =xheight
			.BackColor=255
		Endwith
	Endproc

Enddefine
*Endcode yslave

