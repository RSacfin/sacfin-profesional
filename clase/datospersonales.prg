oruc='1712302510'
Local loxmlhttp As "MSXML2.XMLHTTP",mirucced,edi,edi2
loxmlhttp = Createobject("MSXML2.XMLHTTP")
url='http://rucced.microplussql.com/consultaSRI'
mirucced='rucced='+oruc
variables = mirucced
With loxmlhttp
   .Open("POST",url,.F.)
   .setrequestheader("Content-Type", "application/x-www-form-urlencoded")
   .Send(variables)
   jsonstring=.responsetext
   *=Messagebox( .responsetext ,0)
Endwith
Do c:\sacfin\clase\json.prg
TEXT TO cjsonString NOSHOW TEXTMERGE
	<<jsonString>>
ENDTEXT
?cjsonstring
Resp = json.parse(cjsonstring)
RETURN 


If Resp.success = .F.
  * oapp.mensajebox("NUMERO DE CEDULA INVALIDO","0+16",tastrade_loc)
   Return
Else
   loname= Resp.consolidado.razonsocial
   lodireccion=Resp.consolidado.direccioncompleta
   loruc=Resp.consolidado.numerorucced
   lotipo='' &&
   losexo='MASCULINO'
   loestado='0'
   loactividad='SIN ACTIVIDAD ECONOMICA'
   loclase='SIN ACTIVIDAD ECONOMICA'
   lonace=Dtoc(Date())
   loobligado='N'
Endif
