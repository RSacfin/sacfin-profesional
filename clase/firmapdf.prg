LOCAL loPdf
LOCAL lnSuccess
LOCAL loJson
LOCAL loCert

loglob = CREATEOBJECT('Chilkat_9_5_0.Global')
lnsuccess = loglob.unlockbundle("CYBCMP.CB1042021_mPzNx4AR6npv")
IF (lnsuccess <> 1) THEN
	posystray.showballoontip("Error al activar el servicio... " +lofac.lasterrortext, tastrade_loc, icono_error, 0)
	RELEASE loglob
	CANCEL
ENDIF
loPdf = CreateObject('Chilkat_9_5_0.Pdf')

lnSuccess = loPdf.LoadFile("D:/BDSACFIN/DOCPDFS/2311202301130964182500110011000000214280002142819.PDF")
IF (lnSuccess = 0) THEN
    ? loPdf.LastErrorText
    RELEASE loPdf
    CANCEL
ENDIF

loJson = CreateObject('Chilkat_9_5_0.JsonObject')
loJson.UpdateInt("signingCertificateV2",1)
loJson.UpdateInt("signingTime",1)
loJson.UpdateInt("page",1)
loJson.UpdateString("appearance.y","bottom")
loJson.UpdateString("appearance.x","right")
loJson.UpdateString("appearance.fontScale","10.0")

loJson.UpdateString("appearance.text[0]","Digitally signed by: cert_cn")
loJson.UpdateString("appearance.text[1]","current_dt")
*loJson.UpdateString("appearance.text[2]","The crazy brown fox jumps over the lazy dog.")

* Load the signing certificate. (Use your own certificate.)
* For versions of Chilkat < 10.0.0, use CreateObject('Chilkat_9_5_0.Cert')
loCert = CreateObject('Chilkat_9_5_0.Cert')
lnSuccess = loCert.LoadPfxFile("D:/BDSACFIN/FIRMA/firmaElectronica.p12","Clave1234")
IF (lnSuccess = 0) THEN
    ? loCert.LastErrorText
    RELEASE loPdf
    RELEASE loJson
    RELEASE loCert
    CANCEL
ENDIF

* Tell the pdf object to use the certificate for signing.
lnSuccess = loPdf.SetSigningCert(loCert)
IF (lnSuccess = 0) THEN
    ? loPdf.LastErrorText
    RELEASE loPdf
    RELEASE loJson
    RELEASE loCert
    CANCEL
ENDIF

lnSuccess = loPdf.SignPdf(loJson,"d:/hello_signed.pdf")
IF (lnSuccess = 0) THEN
    ? loPdf.LastErrorText
    RELEASE loPdf
    RELEASE loJson
    RELEASE loCert
    CANCEL
ENDIF

? "The PDF has been successfully cryptographically signed."