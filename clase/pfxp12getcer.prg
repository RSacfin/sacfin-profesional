LOCAL loPfx
LOCAL lnSuccess
LOCAL lnNumCerts
LOCAL i
LOCAL loCert
LOCAL loIssuer
CLEAR 
loPfx = CreateObject('Chilkat_9_5_0.Pfx')

lnSuccess = loPfx.LoadPfxFile("d:/bdsacfin/FIRMACHAUCA.p12","CHAUCA2023")
IF (lnSuccess = 0) THEN
    ? loPfx.LastErrorText
    RELEASE loPfx
    CANCEL
ENDIF

* Iterate over the certs contained in the PFX
lnNumCerts = loPfx.NumCerts
i = 0
DO WHILE i < lnNumCerts
    loCert = loPfx.GetCert(i)

    ? "--- " + STR(i) + " ---"
    ? loCert.SubjectDN
    * Is this a root cert, or self-signed?
    ? "Root: " + STR(loCert.IsRoot)
    ? "Self-Signed: " + STR(loCert.SelfSigned)

    * If this certificate is not the root (self-signed), then get the issuer.
    * If the issuing certificate is contained in the PFX, then it will be found here..
    IF (loCert.SelfSigned <> 1) THEN
        loIssuer = loCert.FindIssuer()
        IF (loCert.LastMethodSuccess = 0) THEN
            ? "Issuer not found."
        ELSE
            ? "Issuer: " + loIssuer.SubjectDN
            RELEASE loIssuer
        ENDIF

    ENDIF

    RELEASE loCert
    i = i + 1
ENDDO

* Usually, the user certificate is at index 0, its issuer is at index 1, etc. until we get to the root certificate.

RELEASE loPfx