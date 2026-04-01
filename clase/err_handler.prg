LPARAMETERS nError, cMethod, nLine, cFormName

LOCAL lcMessage, lcStackInfo, laStack[1], lnStackRows, i
LOCAL lcFolder, lcFileName
LOCAL laError[1], lcErrorDetalle

* 1. Ruta
lcFolder = "ERRORES\"
lcFileName = lcFolder + "Errores_Sistema.log"

IF !DIRECTORY(lcFolder)
    MD (lcFolder)
ENDIF

* 2. ?? Capturar error REAL
AERROR(laError)

lcErrorDetalle = ""
IF ALEN(laError,1) > 0
    lcErrorDetalle = ;
        "Código: " + TRANSFORM(laError[1]) + CHR(13) + ;
        "Mensaje real: " + TRANSFORM(laError[2]) + CHR(13) + ;
        "Programa: " + TRANSFORM(laError[3]) + CHR(13) + ;
        "Línea: " + TRANSFORM(laError[4]) + CHR(13)

    * Si es error OLE agrega más detalle
    IF ALEN(laError,1) >= 5
        lcErrorDetalle = lcErrorDetalle + ;
            "Detalle adicional: " + TRANSFORM(laError[5]) + CHR(13)
    ENDIF
ENDIF

* 3. Stack
lnStackRows = ASTACKINFO(laStack)
lcStackInfo = ""
FOR i = 1 TO lnStackRows
    lcStackInfo = lcStackInfo + ;
        "Nivel " + ALLTRIM(STR(laStack[i,1])) + ": " + ;
        laStack[i,2] + " -> " + laStack[i,3] + ;
        " (Línea: " + ALLTRIM(STR(laStack[i,5])) + ")" + CHR(13)
ENDFOR

* 4. Mensaje completo
lcMessage = ;
"=======================================" + CHR(13) + ;
"FECHA/HORA: " + TTOC(DATETIME()) + CHR(13) + ;
"Error #: " + ALLTRIM(STR(nError)) + CHR(13) + ;
"Mensaje básico: " + MESSAGE() + CHR(13) + ;
"---------------------------------------" + CHR(13) + ;
"DETALLE REAL DEL ERROR:" + CHR(13) + ;
lcErrorDetalle + ;
"---------------------------------------" + CHR(13) + ;
"UBICACIÓN:" + CHR(13) + ;
"Formulario: " + ALLTRIM(TRANSFORM(cFormName)) + CHR(13) + ;
"Método/Proc: " + ALLTRIM(cMethod) + CHR(13) + ;
"Línea #: " + ALLTRIM(STR(nLine)) + CHR(13) + ;
"---------------------------------------" + CHR(13) + ;
"TRAZA DE EJECUCIÓN:" + CHR(13) + ;
lcStackInfo + ;
"=======================================" + CHR(13) + CHR(13)

* 5. Guardar
STRTOFILE(lcMessage, lcFileName, 1)

* 6. Mostrar error REAL al usuario (más útil)
oApp.MENSAJEBOX( ;
    "Error: " + CHR(13) + lcErrorDetalle, ;
    "0+16", ;
    "Error detectado")

RETURN