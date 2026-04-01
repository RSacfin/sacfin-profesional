*========================================================
* updater.prg - Actualizador robusto para sacfin.exe (VFP)
* Compilar: BUILD EXE updater.exe FROM updater.prg
*========================================================

#DEFINE MAIN_EXE "sacfin.exe"
#DEFINE VERSION_URL "https://drive.google.com/uc?export=download&id=154bio8jpg5bm4peYlUVI37rcOHor5ioP"

PUBLIC gcAppTitle
gcAppTitle = IIF(FILE('title.log'), ALLTRIM(FILETOSTR('title.log')), "Mi Sistema Financiero")

*--------------------------------------------------------
* BLINDAJE: evitar doble ejecución del updater
*--------------------------------------------------------
IF IsUpdaterRunning()
   MESSAGEBOX("El actualizador ya está en ejecución.", 48, gcAppTitle)
   QUIT
ENDIF

WAIT WINDOW "Verificando actualizaciones..." NOWAIT

*--------------------------------------------------------
* PROGRAMA PRINCIPAL
*--------------------------------------------------------
LOCAL lcTempVer, laLines[1], lnLines, lcRemoteVer, lcLocalVer, lnI
lcTempVer = SYS(2023) + "\version.txt"
IF DownloadFile(VERSION_URL, lcTempVer) = 0
   MESSAGEBOX("No se pudo conectar al servidor de actualizaciones." + CHR(13) + ;
              "Iniciando aplicación normalmente.", 64, gcAppTitle)
   DO LaunchApp
   RETURN
ENDIF

lnLines = ALINES(laLines, FILETOSTR(lcTempVer))
IF lnLines = 0
   DO LaunchApp
   RETURN
ENDIF

lcRemoteVer = ALLTRIM(laLines[1])
lcLocalVer  = GetLocalVersion()

IF CompareVersion(lcRemoteVer, lcLocalVer) <= 0
   DO LaunchApp
   RETURN
ENDIF

IF MESSAGEBOX("Nueva versión disponible:" + CHR(13) + ;
              "Actual: " + lcLocalVer + CHR(13) + ;
              "Nueva: " + lcRemoteVer + CHR(13) + CHR(13) + ;
              "¿Desea actualizar ahora?", 4 + 32, gcAppTitle) = 7
   DO LaunchApp
   RETURN
ENDIF

*--------------------------------------------------------
* Cerrar aplicación principal por EXE
*--------------------------------------------------------
  
CloseProcessByExe(MAIN_EXE)
WAIT WINDOW "Cerrando aplicación..." TIMEOUT 5

*--------------------------------------------------------
* Descargar archivos (ZIP o sueltos)
*--------------------------------------------------------
FOR lnI = 2 TO lnLines
   IF EMPTY(ALLTRIM(laLines[lnI]))
      LOOP
   ENDIF

   LOCAL lcUrl, lcFile
   lcUrl  = LEFT(laLines[lnI], AT("|", laLines[lnI]) - 1)
   lcFile = ALLTRIM(SUBSTR(laLines[lnI], AT("|", laLines[lnI]) + 1))

   WAIT WINDOW "Descargando: " + lcFile TIMEOUT 1

   IF DownloadFile(lcUrl, lcFile) = 1
      IF LOWER(JUSTEXT(lcFile)) = "zip"
         UnzipFile(lcFile, CURDIR())
         ERASE (lcFile)
      ENDIF
   ELSE
      WAIT WINDOW "Error al descargar: " timeout 2
   ENDIF
ENDFOR

WAIT WINDOW "Actualización completada." TIMEOUT 2
IF FILE("update.flag")
   ERASE update.flag
ENDIF
DO LaunchApp
RETURN

*========================================================
* FUNCIONES
*========================================================

FUNCTION IsUpdaterRunning
   DECLARE INTEGER CreateMutex IN kernel32.dll ;
      INTEGER lpMutexAttributes, INTEGER bInitialOwner, STRING lpName

   DECLARE INTEGER GetLastError IN kernel32.dll

   LOCAL lnHandle
   lnHandle = CreateMutex(0, 1, "Global\SacfinUpdaterMutex")

   IF GetLastError() = 183   && ERROR_ALREADY_EXISTS
      RETURN .T.
   ENDIF

   RETURN .F.
ENDFUNC



FUNCTION GetLocalVersion
   LOCAL lcExePath, lcVer
   DIMENSION laVer[4]
   lcExePath = FULLPATH(MAIN_EXE)
   lcVer = "0.0.0"

   IF FILE(lcExePath)
      TRY
         * El tercer parámetro evita el error en varios entornos
            AGETFILEVERSION(laVer, lcExePath)
            lcVer = Alltrim(laVer(4))
     CATCH
         * Si el EXE no tiene info de versión o el SO falla
         lcVer = "0.0.0"
      ENDTRY
   ENDIF

   RETURN lcVer
ENDFUNC




FUNCTION CompareVersion(tcV1, tcV2)
   LOCAL a1[1], a2[1], i, n
   ALINES(a1, STRTRAN(tcV1, ".", CHR(10)))
   ALINES(a2, STRTRAN(tcV2, ".", CHR(10)))
   n = MAX(ALEN(a1), ALEN(a2))

   FOR i = 1 TO n
      IF VAL(GETWORDNUM(tcV1, i, ".")) > VAL(GETWORDNUM(tcV2, i, "."))
         RETURN 1
      ELSE
      IF VAL(GETWORDNUM(tcV1, i, ".")) < VAL(GETWORDNUM(tcV2, i, "."))
         RETURN -1
      ENDIF
      ENDIF 
   ENDFOR
   RETURN 0
ENDFUNC

FUNCTION CloseProcessByExe(tcExe)
   LOCAL lnTry, lcCmd

   * Intentar cerrar hasta 5 veces
   FOR lnTry = 1 TO 5
      IF NOT IsProcessRunning(tcExe)
         EXIT
      ENDIF

      lcCmd = "TASKKILL /F /IM " + tcExe + " /T"
      RUN /N cmd /c &lcCmd

      WAIT WINDOW "" TIMEOUT 1
   ENDFOR

   RETURN NOT IsProcessRunning(tcExe)
ENDFUNC



FUNCTION UnzipFile(tcZipFile, tcDestDir)
   LOCAL loShell, loZip, loDest, lcZip, lcDest

   lcZip  = FULLPATH(tcZipFile)
   lcDest = FULLPATH(tcDestDir)
   
   * Esperar a que la app se cierre sola
		FOR lnI = 1 TO 10
		   IF NOT FILE("update.flag")
		      EXIT
		   ENDIF
		   WAIT WINDOW "" TIMEOUT 1
		ENDFOR
   * Validaciones críticas
   IF NOT FILE(lcZip)
      MESSAGEBOX("ZIP no encontrado:" + CHR(13) + lcZip, 16, gcAppTitle)
      RETURN .F.
   ENDIF

   IF NOT DIRECTORY(lcDest)
      MD (lcDest)
   ENDIF

   loShell = CREATEOBJECT("Shell.Application")

   loZip  = loShell.NameSpace(lcZip)
   loDest = loShell.NameSpace(lcDest)

   IF VARTYPE(loZip) # "O" OR VARTYPE(loDest) # "O"
      MESSAGEBOX("No se pudo abrir el ZIP para extracción.", 16, gcAppTitle)
      RETURN .F.
   ENDIF

   * 16 = No UI, sobrescribir
   loDest.CopyHere(loZip.Items(), 16)

   * Esperar a que termine (Shell es asíncrono)
   WAIT WINDOW "Extrayendo archivos..." TIMEOUT 3

   RETURN .T.
ENDFUNC


FUNCTION DownloadFile(tcUrl, tcLocal)
   LOCAL loReq, loStream
   loReq = CREATEOBJECT("MSXML2.ServerXMLHTTP.6.0")
   loReq.Open("GET", tcUrl, .F.)
   loReq.Send()
   IF loReq.Status != 200
      RETURN 0
   ENDIF
   loStream = CREATEOBJECT("ADODB.Stream")
   loStream.Type = 1
   loStream.Open()
   loStream.Write(loReq.responseBody)
   loStream.SaveToFile(tcLocal, 2)
   loStream.Close()
   RETURN 1
ENDFUNC

FUNCTION IsProcessRunning(tcExe)
   LOCAL lcTmp, lcCmd, lcTxt

   lcTmp = SYS(2023) + "\_task.txt"
   lcCmd = "TASKLIST /FI " + CHR(34) + ;
           "IMAGENAME eq " + tcExe + CHR(34) + ;
           " > " + CHR(34) + lcTmp + CHR(34)

   RUN /N cmd /c &lcCmd
   WAIT WINDOW "" TIMEOUT 0.5

   IF FILE(lcTmp)
      lcTxt = FILETOSTR(lcTmp)
      ERASE (lcTmp)
      RETURN ATC(tcExe, lcTxt) > 0
   ENDIF

   RETURN .F.
ENDFUNC



*========================================================
* LANZAR APP PRINCIPAL
*========================================================
PROCEDURE LaunchApp
   DECLARE INTEGER ShellExecute IN shell32.dll ;
      INTEGER, STRING, STRING, STRING, STRING, INTEGER
   ShellExecute(0, "open", MAIN_EXE, "", "", 1)
   QUIT
ENDPROC
