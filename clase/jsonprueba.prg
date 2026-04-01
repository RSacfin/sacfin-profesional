FUNCTION validateToken
PARAMETERS lcToken, lcMac
LOCAL lojwt
LOCAL lctoken
LOCAL lnsigverified
LOCAL lnleeway
LOCAL lnbtimevalid
LOCAL lcpayload
LOCAL lojson
LOCAL lnsuccess
LOCAL lcjoseheader
CLEAR
loglob = CREATEOBJECT('Chilkat_9_5_0.Global')
lnsuccess = loglob.unlockbundle("CYBCMP.CB1042021_mPzNx4AR6npv")
IF (lnsuccess <> 1) THEN
	posystray.showballoontip("Error al activar el servicio... " +lofac.lasterrortext, tastrade_loc, icono_error, 0)
	RELEASE loglob
	CANCEL
ENDIF
lojwt = CREATEOBJECT('Chilkat_9_5_0.Jwt')
*lctoken = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJtYWMiOiIwNTIwQjY3NzQ4RUIwRUM0IiwiaWF0IjoxNzI1ODgzNjU1LCJleHAiOjE3MjU4ODQyNTV9.1Fp0FSegL6wHWQYbqkYwYyqoLuZoBYBAQcoBvgp0ctc"
lcpayload = lojwt.getpayload(lctoken)
lojson = CREATEOBJECT('Chilkat_9_5_0.JsonObject')
lnsuccess = lojson.LOAD(lcpayload)
lcEquipo=lojson.stringof("mac")
IF lcEquipo=lcMac
IF DATETIME()>lcexpira
	RETURN .F.
	ELSE
	RETURN .T.
ENDIF
ELSE
RETURN .F.
ENDIF
RELEASE lojwt
RELEASE lojson
ENDFUNC

