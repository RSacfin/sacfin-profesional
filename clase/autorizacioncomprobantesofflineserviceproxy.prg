*** Dependencies  - DO autorizacioncomprobantesofflineserviceproxy.prg
DO wwDotNetBridge.prg
SET PROCEDURE TO ..\sacfin\clase\autorizacioncomprobantesofflineserviceproxy ADDITIVE
DO autorizacioncomprobantesofflineserviceproxy
#IF .F.
WAIT WINDOW "hgsdfagsfh"
******************
*** USAGE EXAMPLE
******************
*** Load Proxy Class and Dependencies
DO ..\sacfin\clase\autorizacioncomprobantesofflineserviceproxy.prg

*** Create Proxy Instance & specify .NET version
loProxy = CREATEOBJECT("AutorizacionComprobantesOfflineServiceProxy","V4")

*** llame a su metodo y obten ga resutados
lcResult = loProxy.autorizacionComprobante('2201201807130395777100110020010000000011234567813')
?lcResult
*** Check for error message if result is failing
? loProxy.cErrorMsg
ELSE
WAIT WINDOW "gasfdgfasd"
#ENDIF


*************************************************************
DEFINE CLASS AutorizacionComprobantesOfflineServiceProxy AS Custom
*************************************************************
*: Generated with West Wind .NET Web Service Proxy Generator
*: Created: 01/23/18 12:33:01 PM
*: 
*: It's recommended you don't modify this class as it may be
*: regenerated. If you need customization use a subclass in
*: separate PRG file that overrides behavior.
*************************************************************

*** Stock Properties
oBridge = null
oService = null
cServiceUrl = "https://celcer.sri.gob.ec/comprobantes-electronicos-ws/AutorizacionComprobantesOffline"
cWsdlUrl = "https://celcer.sri.gob.ec/comprobantes-electronicos-ws/AutorizacionComprobantesOffline?wsdl"
cAssemblyPath = LOWER(FULLPATH([autorizacioncomprobantesofflineserviceproxy.dll]))
cComClass = "AutorizacionComprobantesOfflineService.AutorizacionComprobantesOfflineService"

cErrorMsg = ""
cErrorDetailXml = ""
lError = .F.

*** Holds any array based results
DIMENSION aResult[1]

 
   
************************************************************************
*  autorizacionComprobante
****************************************
FUNCTION autorizacionComprobante(claveAccesoComprobante as String) as respuestaComprobante
LOCAL loException as Exception, lvResult as respuestaComprobante
WAIT WINDOW "solicitando autorizacion"
THIS.lError = .F.
this.cErrorMsg = ""

lvResult = .F.
TRY	
	lvResult = this.oBridge.InvokeMethod(this.oService, "autorizacionComprobante", claveAccesoComprobante)
	
CATCH to loException
	THIS.GetErrorDetail(loException)
ENDTRY

RETURN lvResult
ENDFUNC
*   autorizacionComprobante

 
   
************************************************************************
*  autorizacionComprobanteLote
****************************************
FUNCTION autorizacionComprobanteLote(claveAccesoLote as String) as respuestaLote
LOCAL loException as Exception, lvResult as respuestaLote

THIS.lError = .F.
this.cErrorMsg = ""

lvResult = .F.
TRY	
	lvResult = this.oBridge.InvokeMethod(this.oService, "autorizacionComprobanteLote", claveAccesoLote)
	
CATCH to loException
	THIS.GetErrorDetail(loException)
ENDTRY

RETURN lvResult
ENDFUNC
*   autorizacionComprobanteLote



*** Helper Methods  ***


************************************************************************
*  Init
****************************************
FUNCTION Init(lcDotNetVersion,llNoLoad)

IF !llNoLoad
	IF !this.LoadService(lcDotNetVersion)
		ERROR this.cErrorMsg
	ENDIF
ENDIF	

ENDFUNC
* Init

************************************************************************
*  LoadService
****************************************
***  Function: Loads an instance of the .NET Runtime if not loaded
***            and loads wwDotnetBridge .NET component into the runtime.
***    Assume: .NET is available
***            Failure will throw a FoxPro error
***      Pass: lcDotnetVersion
***               "V2","V4" or explicit .NET version
***               defaults to V2
***    Return: .T. or .F.
************************************************************************
FUNCTION LoadService(lcDotNetVersion)
LOCAL loBridge as wwDotNetBridge

IF ISNULL(this.oBridge)
	THIS.oBridge = CREATEOBJECT("wwDotNetBridge",lcDotNetVersion)
	IF !this.oBridge.Loadassembly(this.cAssemblyPath)
	   this.cErrorMsg = this.oBridge.cErrorMsg
	   RETURN .F.
	ENDIF   
ENDIF

IF ISNULL(this.oService)
	this.oService = this.oBridge.CreateInstance(this.cComClass)
	IF ISNULL(this.oService)
	   this.cErrorMsg = this.oBridge.cErrorMsg
	   RETURN .F.
	ENDIF

	*** For some reason accessing URL directly doesnt work - use indirect referencing
	*this.oService.Url = this.cServiceUrl
	this.oBridge.SetProperty(this.oService,"Url",this.cServiceUrl)
ENDIF

RETURN .T.
ENDFUNC
*   LoadService
 
 
************************************************************************
*  HttpLogin
****************************************
***  Function: Sends authentication credentials to the server.
***    Assume: Negotiates the auth protocol requested by the server
***      Pass: username/password
***            OR pass "Windows" or empty for username to use 
***               Windows default credentials (works only with Windows Auth)
***    Return: nothing
************************************************************************
FUNCTION HttpLogin(lcUserName, lcPassword, llPreAuthenticate)

IF EMPTY(lcUserName)
   lcUserName = "Windows"
ENDIF
IF EMPTY(lcPassword)
   lcPassword = ""
ENDIF

this.oService.HttpLogin(lcUsername, lcPassword, llPreAuthenticate)     
ENDFUNC
* HttpLogin

************************************************************************
*  GetErrorDetail
****************************************
***  Function: Internal method to pick up error information
***            from exceptions
************************************************************************
PROTECTED FUNCTION GetErrorDetail(loException,laError)
LOCAL loException, loType, lcTypeName

this.lError = .T.
this.cErrorDetailXml = ""
this.cErrorMsg = loException.Message

IF AT("OLE ",this.cErrorMsg) > 0 AND AT(":",this.cErrorMsg) > 0
   this.cErrorMsg = ALLTRIM(SUBSTR(this.cErrorMsg,AT(":",this.cErrorMsg) + 1))
ENDIF


*** Make sure we're dealing with a SOAP Exception
loException = THIS.oBridge.oDotnetBridge.LastException
IF ISNULL(loException) OR ISNULL(loException.InnerException)
   RETURN
ENDIF   

IF TYPE("loException.InnerException") = "O"
	loException = loException.InnerException
ELSE
    RETURN
ENDIF	

loType = this.oBridge.InvokeMethod(loException,"GetType")
lcTypeName = this.oBridge.GetProperty(loType,"Name")

IF lcTypeName != "SoapException"
  this.cErrorDetailXml = this.oBridge.GetPropertyEx(loException,"Message")
  RETURN
ENDIF

*** Grab the full XML Error Detail block 
this.cErrorDetailXml = this.oBridge.GetPropertyEx(loException,"Detail.OuterXml")

ENDFUNC
* GetErrorDetail


ENDDEFINE