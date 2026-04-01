*SQLStringConnect("Driver={SQL Server};Server=10.10.15.100;Database=BDsum;Uid=usera01;Pwd=145ew;")
lccadenaconexion = "Driver={SQL Server};" ;
   + "Server="+'192.168.10.7'+";" ;
   + "DataBase=SACFINPRO;" ;
   + "Uid=sacfin;" ;
   + "Pwd=ismael1712302510;";

gnconnhandle= Sqlstringconnect(lccadenaconexion)
If gnconnhandle<0
   MESSAGEBOX("No se ha podido conectar...",0+16,'CPMEXOION')
Endif


