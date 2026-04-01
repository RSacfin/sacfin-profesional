* This example requires the Chilkat API to have been previously unlocked.
* See Global Unlock Sample for sample code.

	
LOCAL loMailman
LOCAL loEmail
LOCAL lnSuccess
CLEAR 
* This example requires the Chilkat API to have been previously unlocked.
* See Global Unlock Sample for sample code.
	loglob = Createobject('Chilkat_9_5_0.Global')
	lnsuccess = loglob.unlockbundle("CYBCMP.CB1042021_mPzNx4AR6npv")
	If (lnsuccess <> 1) Then
		posystray.showballoontip("Error al activar el servicio... " +lofac.lasterrortext, tastrade_loc, icono_error, 0)
		Release loglob
		Cancel
	ENDIF


* The mailman object is used for sending and receiving email.
loMailman = CreateObject('Chilkat_9_5_0.MailMan')

* Set the SMTP server.
loMailman.SmtpHost = "smtp.gmail.com"

loMailman.SmtpUsername = "mailssacfinpro@gmail.com"
loMailman.SmtpPassword = "gngepsfjfrwbkhkr"
loMailman.SmtpSsl = 1
loMailman.StartTLS=  0
loMailman.SmtpPort = 25 &&465
* Create a new email object
loEmail = CreateObject('Chilkat_9_5_0.Email')
loEmail.Subject = "This is a test"
loEmail.Body = "This is a test"
loEmail.From = "Chilkat Support <mailssacfinpro@gmail.com>"
lnSuccess = loEmail.AddTo("Chilkat Admin","sacfinpro@outlook.com")

lnSuccess = loMailman.SendEmail(loEmail)
IF (lnSuccess <> 1) THEN
    MESSAGEBOX(loMailman.LastErrorText)
    STRTOFILE(loMailman.LastErrorText,'logEmail')
    RELEASE loMailman
    RELEASE loEmail
    CANCEL
ENDIF

lnSuccess = loMailman.CloseSmtpConnection()
IF (lnSuccess <> 1) THEN
    ? "Connection to SMTP server not closed cleanly."
ENDIF

? "Mail Sent!"

RELEASE loMailman
RELEASE loEmail
