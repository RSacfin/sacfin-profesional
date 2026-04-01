*-------------------------------------------------------
* MonitoreaSQL.PRG
* Autor: Richard / ChatGPT
* Descripción: Monitorea un servicio SQL Server y lo
*              inicia automáticamente si está detenido
* Uso:         DO MonitoreaSQL WITH "MSSQLSERVER"
*              o DO MonitoreaSQL WITH "MSSQL$MIINSTANCIA"
*-------------------------------------------------------
*LPARAMETERS lcServicio
lcServicio='SQLEXPRESS01'
IF EMPTY(lcServicio)
    MESSAGEBOX("Debe indicar el nombre del servicio SQL Server (ej: MSSQLSERVER o MSSQL$INSTANCIA)", 16, "Error")
    RETURN
ENDIF

LOCAL lcEstadoFile, lcEstado, lcLogFile, lcHora, lnEspera
lcEstadoFile = SYS(2023) + "\estado_sql.txt"  && Archivo temporal
lcLogFile    = ADDBS(SYS(2023)) + "MonitoreaSQL.log" && Log de eventos
lnEspera     = 300  && Segundos de espera entre revisiones (5 minutos)

* Bucle infinito
DO WHILE .T.
    * Limpia archivo temporal
    IF FILE(lcEstadoFile)
        ERASE (lcEstadoFile)
    ENDIF

    * Consulta estado del servicio
    lcCmd = "SC QUERY " + lcServicio + " > " + lcEstadoFile
    RUN /N &lcCmd

    * Lee resultado
    lcEstado = ""
    IF FILE(lcEstadoFile)
        lcEstado = FILETOSTR(lcEstadoFile)
    ENDIF

    lcHora = TTOC(DATETIME(), 1)

    * Verifica si está corriendo
    IF "RUNNING" $ UPPER(lcEstado)
        * Escribe log
        STRTOFILE(lcHora + " - Servicio " + lcServicio + " activo" + CHR(13)+CHR(10), lcLogFile, 1)
    ELSE
        * Escribe log e intenta iniciar
        STRTOFILE(lcHora + " - Servicio " + lcServicio + " DETENIDO, intentando iniciar..." + CHR(13)+CHR(10), lcLogFile, 1)
        RUN /N NET START &lcServicio
        * Espera 10 segundos para dar tiempo a iniciar y loguea
        INKEY(10)
        STRTOFILE(lcHora + " - Servicio " + lcServicio + " reiniciado." + CHR(13)+CHR(10), lcLogFile, 1)
    ENDIF

    * Espera antes de la próxima verificación
    INKEY(lnEspera)
ENDDO
