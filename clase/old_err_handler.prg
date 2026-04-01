LPARAMETERS nError, cMethod, nLine, cFormName

LOCAL lcMessage, lcStackInfo, laStack[1], lnStackRows, i, lcFolder, lcFileName

* 1. Definir la ruta de la carpeta y el archivo
lcFolder = "ERRORES\"
lcFileName = lcFolder + "Errores_Sistema.log"

* 2. Verificar si la carpeta existe, si no, crearla
IF !DIRECTORY(lcFolder)
    MD (lcFolder)
ENDIF

* 3. Capturar la pila de llamadas (Traceback)
lnStackRows = ASTACKINFO(laStack)
lcStackInfo = ""
FOR i = 1 TO lnStackRows
    lcStackInfo = lcStackInfo + "Nivel " + ALLTRIM(STR(laStack[i,1])) + ": " + ;
                  laStack[i,2] + " -> " + laStack[i,3] + " (Línea: " + ALLTRIM(STR(laStack[i,5])) + ")" + CHR(13)
ENDFOR

* 4. Construir el mensaje del log (Sin volcado de memoria)
lcMessage = "=======================================" + CHR(13) + ;
            "FECHA/HORA: " + TTOC(DATETIME()) + CHR(13) + ;
            "Error #: " + ALLTRIM(STR(nError)) + CHR(13) + ;
            "Mensaje: " + MESSAGE() + CHR(13) + ;
            "Código que falló: " + MESSAGE(1) + CHR(13) + ;
            "---------------------------------------" + CHR(13) + ;
            "UBICACIÓN:" + CHR(13) + ;
            "Formulario: " + ALLTRIM(TRANSFORM(cFormName)) + CHR(13) + ;
            "Método/Proc: " + ALLTRIM(cMethod) + CHR(13) + ;
            "Línea #: " + ALLTRIM(STR(nLine)) + CHR(13) + ;
            "---------------------------------------" + CHR(13) + ;
            "TRAZA DE EJECUCIÓN:" + CHR(13) + ;
            lcStackInfo + ;
            "=======================================" + CHR(13) + CHR(13)

* 5. Guardar el error en la carpeta ERRORES (el parámetro 1 es para Append)
STRTOFILE(lcMessage, lcFileName, 1)

* 6. Mostrar mensaje visual corto
oApp.MENSAJEBOX("Se ha registrado un error técnico en: " + CHR(13) + lcFileName, "0+16", "Error detectado")

RETURN
