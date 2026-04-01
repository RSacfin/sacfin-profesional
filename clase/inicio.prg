PUBLIC m.pcFolderStyle
LOCAL lcPath

#INCLUDE "CLASE\CLASE.H"

Set Decimals To 4
Set Date To mdy

Set Century On
Set Sysmenu To
*-----------------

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

Clear

*-- Ensure the project manager is closed, or we may run into
*-- conflicts when trying to KEYBOARD a hot-key
Deactivate Window "Project Manager"
Clear
SET BELL OFF
SET HOURS TO 24
Set Safety Off
Set CLASSLIB  TO ..\sacfin\clase\clases.vcx ADDITIVE
SET CLASSLIB  TO ..\sacfin\clase\FoxRibbon.vcx ADDITIVE
SET CLASSLIB  TO ..\sacfin\clase\MyDesigns.vcx ADDITIVE
Set Procedure To ..\sacfin\clase\UTILITY.PRG
Set Procedure To ..\sacfin\clase\PRINT2PDF Additive
Set Procedure To ..\sacfin\clase\FoxBarcode, ..\sacfin\clase\gpImage2 Additive


DO SYSTEM.APP

IF VARTYPE(_SCREEN.oRibbon) = "O"
	_SCREEN.REMOVEOBJECT('oRibbon')
ENDIF
_SCREEN.NEWOBJECT('oRibbon','RibbonSettings')

*-- Open DBF
*USE (HOME(2) + "\Northwind\Customers.dbf") IN SELECT("Customers") NOUPDATE 
*

*--Default folder
m.pcFolderStyle = "Styles"

WITH _SCREEN.oRibbon
	*--Other Style
	*--.FileIni = SYS(5) + CURDIR() + pcFolderStyle + "\Black.ini"
	*--.Settings()
	*--.ReDraw()

	*--Language (See the folder LNG)
	*--.LANGUAGE = "English"
	.LANGUAGE = "Español"
	*--Show time out progress bar in MessageBox
	.ShowProgressMessageBox = .T.
	*--Calendars
	.c_FirstDayWeek = 2
	*--Holidays of the week
	.c_1SunHoli = .T.
	.c_2MonHoli = .F.
	.c_3TueHoli = .F.
	.c_4WedHoli = .F.
	.c_5ThuHoli = .F.
	.c_6FriHoli = .F.
	.c_7SatHoli = .T.
ENDWITH

On Error Do ..\sacfin\clase\ATRAPARERRORES With Error(), Message(), Message(1), Program(), Lineno(1)

*_Screen.Icon='C:\sacfin\BMP\sacfinpro.ico'
*_screen.BackColor=14144966
*_screen.Picture='C:\Sacfin\BMP\fondo2.JPG'
*_Screen.BackColor = Rgb(240,240,240)
*_Screen.WindowState= 2
*_Screen.Caption='Cargando un momento por favor.....'
*_Screen.MinHeight =600
*_Screen.MinWidth  =800


Set Memowidth To 120
Set Multilocks On               && For table buffering
*SET HELP TO HELP\TASTRADE.CHM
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
If !DEBUGMODE
	Set Escape Off
Else
	Set Escape On
Endif

*-- Asegurarse de que el Administrador de proyectos está cerrado; de lo contrario
*-- podemos tener conflictos al intentar usar KEYBOARD para una tecla de acceso

*DEACTIVATE WINDOW "Project Manager"

*-- Todas las variables públicas se liberarán en cuanto se cree
*-- el objeto aplicación.

If Set('TALK') = 'ON'
	Set Talk Off
	Public gcOldTalk
	gcOldTalk = 'ON'
Else
	Public gcOldTalk
	gcOldTalk = 'OFF'
Endif

Public gcOldDir, gcOldPath, gcOldClassLib, gcOldEscape
gcOldEscape   = Set('ESCAPE')
gcOldDir       = Fullpath(Curdir())
gcOldPath     = Set('PATH')
gcOldClassLib = Set('CLASSLIB')
*set sysmenu to
Set Date TO DMY

*-- Establecer la ruta de acceso de modo que podamos instanciar el objeto aplicación

If SetPath()
	Public oApp, swicht
	oApp = Createobject("main")
	If Type('oApp') = "O"
		*-- Liberar todas las variables públicas, ya que sus valores
		*-- fueron recogidos por la clase Environment
		Release gcOldDir, gcOldPath, gcOldClassLib, gcOldTalk, gcOldEscape
		tLogin=multilogs()
		inicioRapido=0
		inicioRapido=RPCP17()
		If inicioRapido=0
			lcIngreso=oApp.oConexion1(tLogin)
		Else
			lcIngreso=oApp.oConexion1(2)
		Endif
		If gnConnHandle < 0
			= Messagebox('No se puede conectar', 16, 'Error de conexión SQL')
		Else
			oApp.Ologin()
		If oApp.oAcceso=.F.
				Messagebox("ERROR AL ACCESAR APLICACION...",0+16,"Sacfin Profesional ")
				oApp.lisclean=.T.
				oApp.oCleanup()
				oApp.oShutdown()
				Clear Events
				Quit
			Endif


		Endif
	Endif
Endif
Read Events()
Clear Dlls
Clear All
Release All Extended


