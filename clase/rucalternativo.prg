	  oruc='0924830995'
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
                        ENDWITH
                        STRTOFILE(jsonString,'respuesta.txt')
                        Do c:\sacfin\clase\json.prg
                        TEXT TO cjsonString NOSHOW TEXTMERGE
							<<jsonString>>
                        ENDTEXT
                        IF LEFT(jsonstring,5)='Error'
					     loname= ''
                           lodireccion=''
                           loruc=''
                           lotipo=''
                           losexo='M'
                           loestado='A'
                           loactividad=''
                           loclase=''
                           lonace={}
                           loobligado=''                        
                        ELSE 
                        
                        Resp = _Screen.json.parse(cjsonstring)
                        If Resp.success = .F.
                           loname= ''
                           lodireccion=''
                           loruc=lcnumdoc
                           lotipo=''
                           losexo='M'
                           loestado='A'
                           loactividad=''
                           loclase=''
                           lonace={}
                           loobligado=''
                        Else
                           loname= Resp.consolidado.razonsocial
                           lodireccion=Resp.consolidado.direccioncompleta
                           loruc=Resp.consolidado.numerorucced
                           lotipo=''
                           losexo='MASCULINO'
                           loestado='A'
                           loactividad='SIN ACTIVIDAD ECONOMICA'
                           loclase='SIN ACTIVIDAD ECONOMICA'
                           lonace=Dtoc(Date())
                           loobligado=Resp.consolidado.obligado

                        ENDIF
                        ENDIF 
                        