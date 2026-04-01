*** Dependencies  - DO webstoreserviceproxy.prg
DO wwDotNetBridge
SET PROCEDURE TO webstoreserviceproxy ADDITIVE

#IF .F.
******************
*** USAGE EXAMPLE
******************
*** Load Proxy Class and Dependencies
DO webstoreserviceproxy

*** Create Proxy Instance & specify .NET version
loProxy = CREATEOBJECT("WebStoreServiceProxy","V4")

*** Call your methods and retrieve result
lcResult = loProxy.YourMethod("Parm1",22.12)

*** Check for error message if result is failing
? loProxy.cErrorMsg
#ENDIF

*************************************************************
DEFINE CLASS WebStoreServiceProxy AS Custom
*************************************************************
*: Generated with West Wind .NET Web Service Proxy Generator
*: Created: 06/07/17 11:07:03 PM
*: 
*: It's recommended you don't modify this class as it may be
*: regenerated. If you need customization use a subclass in
*: separate PRG file that overrides behavior.
*************************************************************

*** Stock Properties
oBridge = null
oService = null
cServiceUrl = "https://store.west-wind.com/Service/webstoreconsumerservice.asmx"
cWsdlUrl = "http://store.west-wind.com/Service/webstoreconsumerservice.asmx?wsdl"
cAssemblyPath = LOWER(FULLPATH([webstoreserviceproxy.dll]))
cComClass = "WebStoreService.WebStoreService"

cErrorMsg = ""
cErrorDetailXml = ""
lError = .F.

*** Holds any array based results
DIMENSION aResult[1]

 
   
************************************************************************
*  UploadInvoice
****************************************
FUNCTION UploadInvoice(invoice as InvoiceEntity,updateCustomerInfo as Boolean) as String
LOCAL loException as Exception, lvResult as String

THIS.lError = .F.
this.cErrorMsg = ""

lvResult = .F.
TRY	
	lvResult = this.oBridge.InvokeMethod(this.oService, "UploadInvoice", invoice,updateCustomerInfo)
	
CATCH to loException
	THIS.GetErrorDetail(loException)
ENDTRY

RETURN lvResult
ENDFUNC
*   UploadInvoice

 
   
************************************************************************
*  DownloadInventoryItem
****************************************
FUNCTION DownloadInventoryItem(Sku as String) as ItemEntity
LOCAL loException as Exception, lvResult as ItemEntity

THIS.lError = .F.
this.cErrorMsg = ""

lvResult = .F.
TRY	
	lvResult = this.oBridge.InvokeMethod(this.oService, "DownloadInventoryItem", Sku)
	
CATCH to loException
	THIS.GetErrorDetail(loException)
ENDTRY

RETURN lvResult
ENDFUNC
*   DownloadInventoryItem

 
   
************************************************************************
*  UploadInventoryItem
****************************************
FUNCTION UploadInventoryItem(item as ItemEntity) as String
LOCAL loException as Exception, lvResult as String

THIS.lError = .F.
this.cErrorMsg = ""

lvResult = .F.
TRY	
	lvResult = this.oBridge.InvokeMethod(this.oService, "UploadInventoryItem", item)
	
CATCH to loException
	THIS.GetErrorDetail(loException)
ENDTRY

RETURN lvResult
ENDFUNC
*   UploadInventoryItem

 
   
************************************************************************
*  UploadInventoryItems
****************************************
FUNCTION UploadInventoryItems(Items as ItemEntityArray) as Int32
LOCAL loException as Exception, lvResult as Int32

THIS.lError = .F.
this.cErrorMsg = ""

lvResult = .F.
TRY	
	lvResult = this.oBridge.InvokeMethod(this.oService, "UploadInventoryItems", Items)
	
CATCH to loException
	THIS.GetErrorDetail(loException)
ENDTRY

RETURN lvResult
ENDFUNC
*   UploadInventoryItems

 
   
************************************************************************
*  GetDescription
****************************************
FUNCTION GetDescription(Sku as String) as String
LOCAL loException as Exception, lvResult as String

THIS.lError = .F.
this.cErrorMsg = ""

lvResult = .F.
TRY	
	lvResult = this.oBridge.InvokeMethod(this.oService, "GetDescription", Sku)
	
CATCH to loException
	THIS.GetErrorDetail(loException)
ENDTRY

RETURN lvResult
ENDFUNC
*   GetDescription

 
   
************************************************************************
*  DownloadInventoryItems
****************************************
FUNCTION DownloadInventoryItems(Category as String) as ItemEntityArray
LOCAL loException as Exception, lvResult as ItemEntityArray

THIS.lError = .F.
this.cErrorMsg = ""

lvResult = .F.
TRY	
	lvResult = this.oBridge.InvokeMethod(this.oService, "DownloadInventoryItems", Category)
	
CATCH to loException
	THIS.GetErrorDetail(loException)
ENDTRY

RETURN lvResult
ENDFUNC
*   DownloadInventoryItems

 
   
************************************************************************
*  DownloadInventoryItemsDataSet
****************************************
FUNCTION DownloadInventoryItemsDataSet(Category as String) as DataSet
LOCAL loException as Exception, lvResult as DataSet

THIS.lError = .F.
this.cErrorMsg = ""

lvResult = .F.
TRY	
	lvResult = this.oBridge.InvokeMethod(this.oService, "DownloadInventoryItemsDataSet", Category)
	
	*** Turn the result into a XmlAdapter - use loAdapter.Tables[0] to access cursors
	lvResult = THIS.oBridge.DatasetToXmlAdapter(lvResult)

CATCH to loException
	THIS.GetErrorDetail(loException)
ENDTRY

RETURN lvResult
ENDFUNC
*   DownloadInventoryItemsDataSet

 
   
************************************************************************
*  DownloadInventoryItemString
****************************************
FUNCTION DownloadInventoryItemString(Sku as String) as String
LOCAL loException as Exception, lvResult as String

THIS.lError = .F.
this.cErrorMsg = ""

lvResult = .F.
TRY	
	lvResult = this.oBridge.InvokeMethod(this.oService, "DownloadInventoryItemString", Sku)
	
CATCH to loException
	THIS.GetErrorDetail(loException)
ENDTRY

RETURN lvResult
ENDFUNC
*   DownloadInventoryItemString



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