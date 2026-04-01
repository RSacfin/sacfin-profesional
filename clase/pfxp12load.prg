LOCAL loPfx
LOCAL lnSuccess
LOCAL lnNumPrivateKeys
LOCAL loPrivKey
LOCAL i
LOCAL loCert
LOCAL lnNumCerts
CLEAR 
loPfx = CreateObject('Chilkat_9_5_0.Pfx')

* Load the PKCS12 from a file
lnSuccess = loPfx.LoadPfxFile("d:/bdsacfin/FIRMACHAUCA.p12","CHAUCA2023")
IF (lnSuccess <> 1) THEN
    ? loPfx.LastErrorText
    RELEASE loPfx
    CANCEL
ENDIF

lnNumPrivateKeys = loPfx.NumPrivateKeys

? "Private Keys:"

i = 0
DO WHILE i < lnNumPrivateKeys
    loPrivKey = loPfx.GetPrivateKey(i)

    * Do something with the private key ...

    RELEASE loPrivKey
    i = i + 1
ENDDO

lnNumCerts = loPfx.NumCerts

? "Certs:"
i = 0
DO WHILE i < lnNumCerts
    loCert = loPfx.GetCert(i)
    ? loCert.SubjectDN

    * If the certificate has a private key (one of the private keys within the PFX)
    * then it can also be obtained via the certificate object:
    IF (loCert.HasPrivateKey() = 1) THEN

        ? "Has private key!"

        loPrivKey = loCert.ExportPrivateKey()
        * ...
        RELEASE loPrivKey
    ENDIF

    RELEASE loCert
    i = i + 1
ENDDO

RELEASE loPfx
