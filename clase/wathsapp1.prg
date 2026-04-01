Parameters numerodotelefonecomdddsemespacos, cmsgenviar, nomedaimagembmp, nomedaimagempdf, cmodulo, ccomenta
**=enviarwhatsapp(smstelefono, smsmensaje,"", "Inf_clientes","")
*MESSAGEBOX(cMsgEnviar)
*
If Parameters()<=2  && no envia BMP
   nomedaimagembmp =""
   cmodulo=''
   ccomenta=''
   nomedaimagempdf=''
Endif
Declare  Integer FindWindow In WIN32API String , String
Declare  Integer SetForegroundWindow In WIN32API Integer
Declare  Integer  ShowWindow  In WIN32API Integer , Integer
Declare Integer ShellExecute In shell32.Dll ;
   INTEGER hndWin, ;
   STRING cAction, ;
   STRING cFileName, ;
   STRING cParams, ;
   STRING cDir, ;
   INTEGER nShowWin

cfonealvo  = numerodotelefonecomdddsemespacos
cmsgenviar = Strtran( cmsgenviar , Chr(13)+Chr(10), '%0A' )
cmsgenviar = Strtran( cmsgenviar , ' ', '%20' )

Local lt, lhwnd

comando='whatsapp://send?phone='+Alltrim(cfonealvo )+'&text='+cmsgenviar
=shellexecute(0, 'open', comando,'', '', 1)

Wait "" Timeout 1
lt    = "WhatsApp"
lhwnd = findwindow (0, lt)

If lhwnd!= 0 && se estiver com o formulario do WhatsApp ativo
   setforegroundwindow (lhwnd) && Foca no fomulario do Whatsapp
   ShowWindow (lhwnd, 1)
   ox = Createobject ( "Wscript.Shell" )
   *****
   Dimension myfiles(1)
   myfiles(1) = nomedaimagempdf
   _clipboard(@myfiles)
   lcok=_clipboard(@myfiles)
   If lcok
      Inkey(1)
      ox.sendkeys ( "^{v}" )
      Inkey(1)
      ox.sendkeys ( '{ENTER}' )
   Else
      _Cliptext = ""
   Endif
Else
   Wait "" Timeout 1
   lt    = "WhatsApp (Outdated)"
   lhwnd = findwindow (0, lt)
   If lhwnd!= 0 && se estiver com o formulario do WhatsApp ativo
      setforegroundwindow (lhwnd) && Foca no fomulario do Whatsapp
      ShowWindow (lhwnd, 1)
      ox = Createobject ( "Wscript.Shell" )
      *****
      Dimension myfiles(1)
      myfiles(1) = nomedaimagempdf
      _clipboard(@myfiles)
      lcok=_clipboard(@myfiles)
      If lcok
         Inkey(1)
         ox.sendkeys ( "^{v}" )
         Inkey(1)
         ox.sendkeys ( '{ENTER}' )
      Else
         _Cliptext = ""
      Endif
   Endif
Endif






Function ctrl_c_bmp( cimagebmp )
   lc_filename=cimagebmp
   Local lok
   Declare Long OpenClipboard In User32 Long nhWnd
   Declare Long EmptyClipboard In User32
   Declare Long CloseClipboard In User32
   Declare Long SetClipboardData In User32 Integer nFormat, Long Hmem
   Declare Long LoadImage In User32 ;
      Long hInst, String cFilename, Integer nType, ;
      Integer cxDesired, Integer cyDesired, Integer fuLoad
   lok = .F.
   hbitmap = loadimage(0, lc_filename, 0, 0,0, 0x10)
   If (hbitmap != 0)
      openclipboard(0)
      emptyclipboard()
      setclipboarddata(2, hbitmap)
      closeclipboard()
      lok = .T.
   Endif
   Return lok
