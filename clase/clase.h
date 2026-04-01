*-- (c) PcSolutions 2008
*--para fotos
	#Define WM_CAP_START 0x0400
	#Define WM_CAP_DRIVER_CONNECT (WM_CAP_START+10)
	#Define WM_CAP_DRIVER_DISCONNECT (WM_CAP_START+11)
	#Define WM_CAP_DRIVER_GET_CAPS (WM_CAP_START+14)
	#Define WM_CAP_SET_PREVIEW (WM_CAP_START+50)
	#Define WM_CAP_SET_OVERLAY (WM_CAP_START+51)
	#Define WM_CAP_SET_PREVIEWRATE (WM_CAP_START+52)
	#Define WM_CAP_GET_STATUS (WM_CAP_START+54)
	#Define WM_CAP_GRAB_FRAME (WM_CAP_START+60)
	#DEFINE BADGEDIAMETER 80
	#DEFINE TOPMARGIN 4
	#DEFINE LEFTMARGIN 2

#DEFINE _GridTreeViewVCX 	"c:\sacfin\clase\GridTreeview.vcx"
#DEFINE TablaEstilo1_loc	"Sombreado medio 2 - Énfasis 1"
#DEFINE TablaEstilo2_loc	"Tabla con cuadrícula"
#DEFINE TablaEstilo3_loc	"Sombreado medio 1 - Énfasis 6"

*-- Common include file




*!* Windows Sockets
#DEFINE WS_VERSION_REQD        257
#DEFINE WS_VERSION_MAJOR    1
#DEFINE WS_VERSION_MINOR    1
#DEFINE MIN_SOCKETS_REQD    1
#DEFINE SOCKET_ERROR        -1
#DEFINE WSADESCRIPTION_LEN     256
#DEFINE WSASYS_STATUS_LEN     128

*!* Windows NetBIOS
#DEFINE NCBENUM                     55
#DEFINE NCBASTAT                    51
#DEFINE NCBNAMSZ                    16
#DEFINE HEAP_ZERO_MEMORY            8
#DEFINE HEAP_GENERATE_EXCEPTIONS    4
#DEFINE NCBRESET                    50

#INCLUDE "FOXPRO.H"
#INCLUDE "STRING.H"
#DEFINE DEBUGMODE	.T.
#Define TASTRADE_LOC        "Sacfin Pro "+Alltrim(Str(Year(Date())))
#DEFINE INIFILE		"sacfin.INI"
#DEFINE INIFILE_L	"lenguaje.INI"
#DEFINE CRLF		CHR(13) + CHR(10)
#DEFINE CR			CHR(13)
#DEFINE TAB			CHR(9)

#DEFINE CURRENCY	"$"
#DEFINE AERRORARRAY	7

*-- These constants are used in tsbaseform to 
*-- indicate the status of the current alias
#DEFINE FILE_OK		0
#DEFINE FILE_BOF	1
#DEFINE FILE_EOF	2
#DEFINE FILE_CANCEL	3

*-- Constants to identify which trigger failed
*-- using element 5 of the array returned by 
*-- AERROR(), as well as to reference the appropriate
*-- array element in the error message array: aErrorMsg[]
#DEFINE INSERTTRIG  1
#DEFINE UPDATETRIG  2
#DEFINE DELETETRIG  3

*-- Constants used to read the system registry
#DEFINE HKEY_LOCAL_MACHINE			-2147483646  
#DEFINE KEY_SHARED_TOOLS_LOCATION	"Software\Microsoft\Shared Tools"
#DEFINE KEY_NTCURRENTVERSION		"Software\Microsoft\Windows NT\CurrentVersion"
#DEFINE KEY_WIN4CURRENTVERSION		"Software\Microsoft\Windows\CurrentVersion"
#DEFINE KEY_WIN4_MSINFO				"Software\Microsoft\Shared Tools\MSInfo"
#DEFINE KEY_QUERY_VALUE				1
#DEFINE ERROR_SUCCESS				0

#DEFINE ADMINBAR_LOC "Administración"
#DEFINE ALL_LOC "Todo"

#DEFINE USER_APPDEV_LOC "PROGRAMADOR DE APLICACIONES"
#DEFINE USER_OPSMGR_LOC "DIRECTOR DE OPERACIONES"

#DEFINE DOLLAR_FORMAT1_LOC ": $"
#DEFINE DOLLAR_FORMAT2_LOC ""
#DEFINE DOLLAR_FORMAT3_LOC "$"
#DEFINE SEEKVALUE_LOC	"*Supuesto práctico"

#DEFINE SYS2011_EXCLUSIVE_LOC 	"EXCLUSIVO"
#DEFINE SYS2011_RECLOCK_LOC 	"REGISTRO BLOQUEADO"
#DEFINE SYS2011_RECUNLOCK_LOC 	"REGISTRO DESBLOQUEADO"

#DEFINE	I_SHPMIN	111			&& how far left can the Behind the Scenes splitter go?
#DEFINE I_SHPMAX	303			&& how far right can the Behind the Scenes splitter go?
#DEFINE wdSeekMainDocument 0
#DEFINE wdSeekCurrentPageHeader 9
#DEFINE wdSeekCurrentPageFooter 10
#DEFINE wdAlignParagraphCenter 1

