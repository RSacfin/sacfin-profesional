LOCAL loGlob
LOCAL lnSuccess
LOCAL lnStatus
CLEAR 

* La API de Chilkat se puede desbloquear para una prueba de 30 días completamente funcional pasando cualquier
* cadena al método UnlockBundle. Un programa puede desbloquearse una vez al comienzo. Una vez desbloqueado,
* todos los objetos instanciados posteriormente se crean en el estado desbloqueado.
* *
* Después de licenciar Chilkat, reemplace "Cualquier cosa por 30 días de prueba" con el código de desbloqueo adquirido.
* Para verificar que se haya reconocido el código de desbloqueo comprado, examine el contenido de LastErrorText
* propiedad después de desbloquear. Por ejemplo:

loGlob = CreateObject('Chilkat_9_5_0.Global')
lnSuccess = loGlob.UnlockBundle("Anything for 30-day trial")
IF (lnSuccess <> 1) THEN
    ? loGlob.LastErrorText
    RELEASE loGlob
    CANCEL
ENDIF

lnStatus = loGlob.UnlockStatus
IF (lnStatus = 2) THEN
    ? "Unlocked using purchased unlock code."
ELSE
    ? "Unlocked in trial mode."
ENDIF
* LastErrorText se puede examinar en el caso de éxito para ver si se desbloqueó en
* prueba más, o con un código de desbloqueo comprado.
MESSAGEBOX(loGlob.LastErrorText)


RELEASE loGlob
