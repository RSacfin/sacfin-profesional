Declare  Integer FindWindow In WIN32API String , String
	Local lt, lhwnd
	lt = "C:\flexwa\flexwa.exe"
	lhwnd = findwindow (0, lt)
	If lhwnd!= 0
    	 WAIT WINDOW "encontrado"
	Else
WAIT WINDOW "no encontrado"
	ENDIF