CLEAR 
gDir= (SYS(5)+CURDIR())+"modulo.dll"
?gDir

DECLARE STRING crearLinea IN &gDir STRING,STRING,STRING
DECLARE STRING iniciar IN &gDir STRING,STRING
DECLARE STRING extraer_qr IN &gDir STRING,STRING
DECLARE STRING enviar_mensaje IN &gDir STRING,STRING,STRING,STRING
DECLARE STRING extraer_contactos_grupos IN &gDir STRING,STRING,STRING
DECLARE STRING convertir_base64_mimetype IN &gDir STRING,STRING
DECLARE STRING buscar_mensajes IN &gDir STRING,STRING,STRING
DECLARE STRING enviar_archivo IN &gDir STRING,STRING,STRING,STRING,STRING,STRING
DECLARE STRING extraer_participantes_de_un_grupo IN &gDir STRING,STRING,STRING
DECLARE STRING crear_grupo IN &gDir STRING,STRING,STRING,STRING
DECLARE STRING agregar_participante IN &gDir STRING,STRING,STRING,STRING
DECLARE STRING eliminar_participante IN &gDir STRING,STRING,STRING,STRING
DECLARE STRING salir_del_grupo IN &gDir STRING,STRING,STRING


*!*	DECLARE STRING crearLinea IN &gDir STRING,STRING,STRING
*!*	DECLARE STRING iniciar IN &gDir STRING,STRING
*!*	DECLARE STRING extraer_qr IN &gDir STRING,STRING
*!*	DECLARE STRING enviar_mensaje IN &gDir STRING,STRING,STRING,STRING
*!*	DECLARE STRING extraer_contactos_grupos IN &gDir STRING,STRING,STRING
*!*	DECLARE STRING convertir_base64_mimetype IN &gDir STRING,STRING
*!*	DECLARE STRING buscar_mensajes IN &gDir STRING,STRING,STRING
*!*	DECLARE STRING enviar_archivo IN &gDir STRING,STRING,STRING,STRING,STRING,STRING
*!*	DECLARE STRING extraer_participantes_de_un_grupo IN &gDir STRING,STRING,STRING
*!*	DECLARE STRING crear_grupo IN &gDir STRING,STRING,STRING,STRING
*!*	DECLARE STRING agregar_participante IN &gDir STRING,STRING,STRING,STRING
*!*	DECLARE STRING eliminar_participante IN &gDir STRING,STRING,STRING,STRING
*!*	DECLARE STRING salir_del_grupo IN &gDir STRING,STRING,STRING


	crearlinea = crearLinea("3001","127.0.0.1","elian")
	?crearlinea

*!*	iniciarLinea = iniciar("127.0.0.1","3001")
*!*	?iniciarLinea


*!*	extraer_q = extraer_qr("127.0.0.1","3001")
*!*	?extraer_q

*!*	?TIME()
*!*	enviarMensaje = enviar_mensaje("127.0.0.1","3001","HOLA PROBANDO DLL","593968644432@c.us")
*!*	?enviarMensaje



*!*	archivo_base64 = convertir_base64_mimetype("D:\\BDSACFIN\\DOCPDFS\\OC10.PDF","base64")
*!*	*?archivo_base64
*!*	mimetype = convertir_base64_mimetype("D:\\BDSACFIN\\DOCPDFS\\OC10.PDF","mimetype")
*!*	*?mimetype
*!*	enviarArchivo = enviar_archivo("127.0.0.1","3001","593968644432@c.us",archivo_base64,"D:\\BDSACFIN\\DOCPDFS\\OC10.PDF",mimetype)
*!*	?enviarArchivo
*!*	?TIME()





*contactos/grupos  => parametros
*extraerContactGroups = extraer_contactos_grupos("127.0.0.1","3001","grupos")  
*?extraerContactGroups
*_cliptext = extraerContactGroups




*extraerContactosGrupo = extraer_participantes_de_un_grupo("127.0.0.1","3001","120363337291459176@g.us")
*?extraerContactosGrupo




*buscarMensajes = buscar_mensajes("127.0.0.1","3001","hola")
*?buscarMensajes



*crearGrupooo = crear_grupo("127.0.0.1","3001","matias-grupo","51946719018@c.us")
*?crearGrupooo


*agregarGrupoUsuario = agregar_participante("127.0.0.1","3001","120363389068659925@g.us","51988714360@c.us")
*?agregarGrupoUsuario


*eliminarGrupoUsuario = eliminar_participante("127.0.0.1","3001","120363389068659925@g.us","51988714360@c.us")
*?eliminarGrupoUsuario 


*salirDelGrupo = salir_del_grupo("127.0.0.1","3001","120363389068659925@g.us")
*?salirDelGrupo 





















