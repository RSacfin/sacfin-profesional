*--------------------------------------------------------------------------------------
* MAIN.PRG
*--------------------------------------------------------------------------------------

**codigo activacio chilckat
**CYBCMP.CB1042021_mPzNx4AR6npv


Public m.pcfolderstyle, oapp, swicht, gcolddir, gcoldpath, gcoldclasslib, gcoldescape, cmainfile, cnameprop, filedata, SOFTWARE,loSysTray,gDir,lcRutaBD
Local lcpath, lcmensajeerror, llregistracionok
#include "CLASE\CLASE.H"

Set Bell Off
Set Hours To 24
Set Safety Off
Set Console Off
Set Memowidth To 120
Set Multilocks On
Set Deleted On
Set Exclusive Off
Set Notify Off
Set Bell Off
Set Near Off
Set Exact Off
Set Intensity Off
Set Confirm On
Set Compatible Off
Set Decimals To 4
Set Printer To Default
Set Exact On

If !debugmode
   Set Escape Off
Else
   Set Escape On
Endif
m.lcpath = Addbs(Justpath(Sys(16,1)))
*WAIT WINDOW m.lcpath
Set Default To (m.lcpath)
Do (Locfile("System.app"))
SOFTWARE = 'Sacfin Pro '+ALLTRIM(STR(YEAR(DATE())))
gDir	 = (SYS(5)+CURDIR())
lcRutaBD = gDir + "Data\"

*Set Path To Home()+"CLASE",;
HOME()+"\REPORTES",;
HOME()+"\FORMS",;
HOME()+"\IMAGES",;
HOME()+"\STYLES",;
HOME()+"\PIC",;
HOME()+"\BMP",;
HOME()+"\FORMAS";
HOME()+"\TOKENS";
HOME()+"\DATA"

*lcPath = Addbs(Justpath(Sys(16,0)))
*SET DEFAULT TO (m.lcPath)
**Set Path To (m.lcPath)
*WAIT WINDOW m.lcPath
SET PATH TO ADDBS((m.lcPath)+"CLASE") ADDITIVE 
SET PATH TO ADDBS((m.lcPath)+"REPORTES") ADDITIVE 
SET PATH TO ADDBS((m.lcPath)+"FORMS") ADDITIVE 
SET PATH TO ADDBS((m.lcPath)+"images") ADDITIVE 
SET PATH TO ADDBS((m.lcPath)+"STYLES") ADDITIVE 
SET PATH TO ADDBS((m.lcPath)+"PIC") ADDITIVE 
SET PATH TO ADDBS((m.lcPath)+"BMP") ADDITIVE 
SET PATH TO ADDBS((m.lcPath)+"FORMAS") ADDITIVE 
SET PATH TO ADDBS((m.lcPath)+"TOKENS") ADDITIVE 
SET PATH TO ADDBS((m.lcPath)+"DATA") ADDITIVE 
SET PATH TO ADDBS((m.lcPath)+"NEWSKIN") ADDITIVE 

Set Classlib To ADDBS((m.lcPath)+"CLASE")+'clases'  
Set Classlib To ADDBS((m.lcPath)+"CLASE")+'_ssClasses'  ADDITIVE 
Set Classlib To ADDBS((m.lcPath)+"CLASE")+'foxribbon'  ADDITIVE 
Set Classlib To ADDBS((m.lcPath)+"CLASE")+'mydesigns'  ADDITIVE 
Set Classlib To ADDBS((m.lcPath)+"CLASE")+'foxscheduler'  ADDITIVE 
Set Classlib To ADDBS((m.lcPath)+"CLASE")+'gradobjects'  ADDITIVE 
Set Classlib To ADDBS((m.lcPath)+"CLASE")+'ctl32'  ADDITIVE 
Set Classlib To ADDBS((m.lcPath)+"CLASE")+'blowfish'  ADDITIVE 
Set Classlib To ADDBS((m.lcPath)+"CLASE")+'cboMultiSel'  ADDITIVE 
Set Classlib To ADDBS((m.lcPath)+"CLASE")+'crm'  ADDITIVE 
Set Classlib To ADDBS((m.lcPath)+"CLASE")+'oWordClass'  ADDITIVE 
Set Classlib To ADDBS((m.lcPath)+"CLASE")+'WhatsApp'  ADDITIVE 
Set Classlib To ADDBS((m.lcPath)+"CLASE")+'gdiplusx'  ADDITIVE 


Set Procedure  To ADDBS((m.lcPath)+"CLASE")+'utility'  
Set Procedure  To ADDBS((m.lcPath)+"CLASE")+'foxbarcode'  ADDITIVE 
Set Procedure  To ADDBS((m.lcPath)+"CLASE")+'gpimage2'  ADDITIVE 
Set Procedure  To ADDBS((m.lcPath)+"CLASE")+'procedimientos'  ADDITIVE 
Set Procedure  To ADDBS((m.lcPath)+"CLASE")+'FoxExtends'  ADDITIVE 
Set Procedure  To ADDBS((m.lcPath)+"CLASE")+'json'  ADDITIVE 
Set Procedure  To ADDBS((m.lcPath)+"CLASE")+'FoxBarcodeQR'  ADDITIVE 
Set Procedure  To ADDBS((m.lcPath)+"CLASE")+'ATRAPARERRORES'  ADDITIVE 
Set Procedure  To ADDBS((m.lcPath)+"CLASE")+'GESTORPRINT'  ADDITIVE 

Set Library To myFll 
_SCREEN.ADDPROPERTY('lnXint', 0)
_SCREEN.ADDPROPERTY('cRemite', "")
=crearData()
filedata = 'DATA\data_conf.dll'




ag_default = readfiledata(filedata, 'DATA','DEFAULT')
If !Empty(ag_default)
   lcbd = readfiledata(filedata, m.ag_default,'BaseD')
   lcprop = readfiledata(filedata, m.ag_default,'prop')
   cmainfile = 'Data\' + Alltrim(m.lcbd )
   cnameprop = Alltrim(m.lcprop)
Else
   agdefault = writefiledata(filedata, 'DATA','DEFAULT','0')
   cmainfile = 'sampledb'
   cnameprop = 'Agenda de ejemplo'
Endif
_ReportBuilder = "REPORTBUILDER.APP"
_ReportPreview = "REPORTPREVIEW.APP"
_ReportOutput = "REPORTOUTPUT.APP"
Do foxypreviewer.App
_Screen.ofoxypreviewer.clanguage = "SPANISH"


Do System.App
If Vartype(_Screen.oribbon) = "O"
   _Screen.RemoveObject('oRibbon')
Endif
_Screen.Newobject('oRibbon','RibbonSettings')
*--Default folder
m.pcfolderstyle = "Styles"
With _Screen.oribbon
   .Language = "Español"
   *--Show time out progress bar in MessageBox
   .showprogressmessagebox = .T.
   *--Calendars
   .c_firstdayweek = 2
   *--Holidays of the week
   .c_1sunholi = .T.
   .c_2monholi = .F.
   .c_3tueholi = .F.
   .c_4wedholi = .F.
   .c_5thuholi = .F.
   .c_6friholi = .F.
   .c_7satholi = .T.
Endwith
*------------------------------------

Set Date Dmy
Set Century On
*-- DECLARE DLL statements for reading/writing to private INI files
Declare Integer GetPrivateProfileString In Win32API  As GetPrivStr ;
   String cSection, String cKey, String cDefault, String @cBuffer, ;
   Integer nBufferSize, String cINIFile

Declare Integer WritePrivateProfileString In Win32API As WritePrivStr ;
   String cSection, String cKey, String cValue, String cINIFile

*-- DECLARE DLL statements for reading/writing to system registry
Declare Integer RegOpenKeyEx In Win32API ;
   Integer nKey, String @cSubKey, Integer nReserved,;
   Integer nAccessMask, Integer @nResult

Declare Integer RegQueryValueEx In Win32API ;
   Integer nKey, String cValueName, Integer nReserved,;
   Integer @nType, String @cBuffer, Integer @nBufferSize

Declare Integer RegCloseKey In Win32API ;
   Integer nKey

*-- DECLARE DLL statement for Windows 3.1 API function GetProfileString
Declare Integer GetProfileString In Win32API As GetProStr ;
   String cSection, String cKey, String cDefault, ;
   String @cBuffer, Integer nBufferSize

Declare Integer URLDownloadToFile In urlmon.Dll;
   INTEGER pCaller, String szURL, String szFileName,;
   INTEGER dwReserved, Integer lpfnCB

*DECLARE INTEGER SetProcessDPIAware IN WIN32APISetProcessDPIAware()


Declare Integer ShellExecute In shell32.Dll ;
   INTEGER hndWin, ;
   STRING cAction, ;
   STRING cFileName, ;
   STRING cParams, ;
   STRING cDir, ;
   INTEGER nShowWin


Local lcmyapplicationname,lnhandle
lcmyapplicationname = "Sacfin Web Pro"
Declare Integer FindWindow ;
   IN WIN32API String cNull, String cWinName
Declare Integer SetForegroundWindow ;
   IN WIN32API Integer hWinHandle
Declare Integer ShowWindow ;
   IN WIN32API Integer, Integer

Clear

gcoldescape   = Set('ESCAPE')
gcolddir       = Fullpath(Curdir())
gcoldpath     = Set('PATH')
gcoldclasslib = Set('CLASSLIB')
*set sysmenu to
Set Date To Dmy


If setpath()
   Public oapp, swicht
   oapp = Createobject("main")
   If Type('oApp') = "O"
      Release gcolddir, gcoldpath, gcoldclasslib, gcoldtalk, gcoldescape
      Try
         Do Form Forms\Main
      Catch To ex
         mostrarmensajeerror(ex)
      Finally
         Clear Events
      Endtry
   Endif
Endif
Read Events()
=cerrarconexionsql()
=reducememory()
Clear Dlls
Clear All
Release All Extended
*ELSE
*MESSAGEBOX(lcMensajeError ,0+64,tastrade_loc)
*ENDIF




* Esta función se encarga de evitar la duplicidad del programa
*-----------------------------

Function cerrarconexionsql
   Local lnresultado

   lnresultado = SQLDisconnect(0)

   Return(lnresultado)



Function reducememory()
   Declare Integer SetProcessWorkingSetSize In kernel32 As SetProcessWorkingSetSize  ;
      INTEGER hProcess , ;
      INTEGER dwMinimumWorkingSetSize , ;
      INTEGER dwMaximumWorkingSetSize
   Declare Integer GetCurrentProcess In kernel32 As GetCurrentProcess
   nproc = getcurrentprocess()
   bb    = setprocessworkingsetsize(nproc,-1,-1)
Endfunc


Procedure mostrarmensajeerror(poex)
   Set Textmerge On
   Set Textmerge To "sacfinpro.log" Additive Noshow
  \<<DATETIME()>>
  \<<poEx.Message>>
   Set Textmerge To
   Set Textmerge Off
Endproc


*--------------------------------------------------------------------------------------

Function cambiaformatofecha
   Parameters cfecha
   *tomar en cuenta el tipo de base de datos
   Do Case
      Case oapp.Source=1
         If Vartype(cfecha)='C'
            cfecha=Ctod(cfecha)
         Endif

         a=Dtoc(cfecha)
         dd=Left(a,2)
         mm=Substr(a,4,2)
         yy=Right(a,4)
         cvalor=dd+"."+mm+"."+yy
      Case oapp.Source=2
         If Vartype(cfecha)='D'
            a=Dtoc(cfecha)
            dd=Left(a,2)
            mm=Substr(a,4,2)
            yy=Right(a,4)
            cvalor=yy+"-"+mm+"-"+dd
         Else
            cvalor= cfecha
         Endif
   Endcase
   Return(cvalor)
Endfunc





Function mostrarfotografia
   Parameters lnidenti
   lcconsulta = "SELECT fotografia FROM cgprod WHERE idprod = ?lnIdenti"
   lnresultado = SQLExec(gnconnhandle, lcconsulta,'foto')
   If lnresultado > 0
      If !Isnull(fotografia)
         Clear Resources
         lnnumveces = 0
         llfotografiaok = .F.
         Do While lnnumveces <= 3 .And. !llfotografiaok
            llfotografiaok = .T.
            Try
               Strtofile(footografia,Curdir() + "TEMP.JPG")
               Thisform.image1.Picture= Curdir() + "TEMP.JPG"
            Catch
               llfotografiaok = .F.
            Endtry
            lnnumveces = lnnumveces + 1
         Enddo
         If !llfotografiaok
            cfoto=''
         Endif
      Else
         cfoto=''
      Endif
   Else
      cfoto=''
   Endif
   Return(cfoto)



Procedure capturescreen
   Declare Integer keybd_event In Win32API Integer , Integer , Integer , Integer
   Local vk_snapshot
   vk_snapshot = 44
   *: Copia toda la pantalla COMPLETA DEL ESCRITORIO al cipboard de Windows
   keybd_event(vk_snapshot,0,0,0)
   Clear Dlls 'keybd_event'
Endproc



***********
Function getdefaultprinterapi()
   ***********
   Declare Integer GetDefaultPrinter In winspool.drv;
      STRING  @ pszBuffer,;
      INTEGER @ pcchBuffer

   * returns default printer name (WinNT)
   nbufsize = 250
   cprinter = Replicate(Chr(0), nbufsize)

   = getdefaultprinter(@cprinter, @nbufsize)
   cprinter = Substr(cprinter, 1, At(Chr(0),cprinter)-1)
   Return(cprinter)
Endfunc

********
Function changeprinterwinapi(pszprinter)
   *******
   Declare Integer SetDefaultPrinter In winspool.drv As apiSetDefaultPrinter ;
      String  pszPrinter
   Return apisetdefaultprinter(m.pszprinter)
Endfunc

***********
Function waitabit(lndelay)
   ***********
   Declare Sleep In kernel32 Integer
   dwmilliseconds = lndelay * 1000
   sleep(dwmilliseconds)
   Clear Dlls 'SLEEP'
   Return
Endfunc

