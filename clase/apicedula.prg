* Crear una instancia de XMLHTTP
oHttp = CREATEOBJECT("MSXML2.XMLHTTP")

* URL de la API
cUrl = "https://apiconsulta.supporttechec.com/getDataCedula.php"

* Crear el cuerpo de la solicitud (body) con la cédula
cCedula = "1712302510"
cBody = "cedula=" + cCedula

* Configurar la solicitud POST
oHttp.Open("POST", cUrl, .F.)

* Establecer los encabezados (headers)
oHttp.SetRequestHeader("Content-Type", "application/x-www-form-urlencoded")

* Enviar la solicitud con el cuerpo
oHttp.Send(cBody)

* Verificar si la solicitud fue exitosa
IF oHttp.Status = 200
    * Si la respuesta es 200 (OK), entonces mostrar el contenido de la respuesta
    cRespuesta = STRCONV(oHttp.responseText,11)
   
* Crear un objeto de tipo Microsoft Script Control
oScript = CREATEOBJECT("MSScriptControl.ScriptControl")
oScript.Language = "JScript"

* Evaluar el JSON usando JavaScript
oScript.ExecuteStatement('var jsonData = ' + cRespuesta)

* Acceder a los datos
codigo = oScript.Eval("jsonData.codigo")
mensaje = oScript.Eval("jsonData.mensaje")
cedula = oScript.Eval("jsonData.resultado.Cedula")
nombre = oScript.Eval("jsonData.resultado.NombreCiudadano")
condicion = oScript.Eval("jsonData.resultado.CondicionCiudadano")
sexo = oScript.Eval("jsonData.resultado.Sexo")
fechaNacimiento = oScript.Eval("jsonData.resultado.FechaNacimiento")
lugarNacimiento = oScript.Eval("jsonData.resultado.LugarNacimiento")
nacionalidad = oScript.Eval("jsonData.resultado.Nacionalidad")
estadoCivil = oScript.Eval("jsonData.resultado.EstadoCivil")
domicilio = oScript.Eval("jsonData.resultado.Domicilio")
ultimaConsulta = oScript.Eval("jsonData.resultado.UltimaConsulta")

* Mostrar los valores
? "Código: " + STR(codigo)
? "Cédula: " + cedula
? "Nombre: " + nombre
? "Condición: " + condicion
? "Sexo: " + sexo
? "Fecha de Nacimiento: " + fechaNacimiento
? "Lugar de Nacimiento: " + lugarNacimiento
? "Nacionalidad: " + nacionalidad
? "Estado Civil: " + estadoCivil
? "Domicilio: " + domicilio
? "Última Consulta: " + ultimaConsulta

    
ELSE
    * Si hubo un error, mostrar el código de error
    ? "Error en la solicitud. Código de estado: " + TRANSFORM(oHttp.Status)
ENDIF

* Limpiar
RELEASE oHttp
