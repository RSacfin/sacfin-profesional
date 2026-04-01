DECLARE STRING crearLinea IN "C:\\rust\\modulo\\target\\i686-pc-windows-gnu\\release\\modulo.dll" STRING,STRING,STRING
DECLARE STRING iniciar IN "C:\\rust\\modulo\\target\\i686-pc-windows-gnu\\release\\modulo.dll" STRING,STRING
DECLARE STRING extraer_qr IN "C:\\rust\\modulo\\target\\i686-pc-windows-gnu\\release\\modulo.dll" STRING,STRING
DECLARE STRING enviar_mensaje IN "C:\\rust\\modulo\\target\\i686-pc-windows-gnu\\release\\modulo.dll" STRING,STRING,STRING,STRING
DECLARE STRING extraer_contactos_grupos IN "C:\\rust\\modulo\\target\\i686-pc-windows-gnu\\release\\modulo.dll" STRING,STRING,STRING
DECLARE STRING convertir_base64_mimetype IN "C:\\rust\\modulo\\target\\i686-pc-windows-gnu\\release\\modulo.dll" STRING,STRING
DECLARE STRING buscar_mensajes IN "C:\\rust\\modulo\\target\\i686-pc-windows-gnu\\release\\modulo.dll" STRING,STRING,STRING
DECLARE STRING enviar_archivo IN "C:\\rust\\modulo\\target\\i686-pc-windows-gnu\\release\\modulo.dll" STRING,STRING,STRING,STRING,STRING,STRING
DECLARE STRING extraer_participantes_de_un_grupo IN "C:\\rust\\modulo\\target\\i686-pc-windows-gnu\\release\\modulo.dll" STRING,STRING,STRING
DECLARE STRING crear_grupo IN "C:\\rust\\modulo\\target\\i686-pc-windows-gnu\\release\\modulo.dll" STRING,STRING,STRING,STRING
DECLARE STRING agregar_participante IN "C:\\rust\\modulo\\target\\i686-pc-windows-gnu\\release\\modulo.dll" STRING,STRING,STRING,STRING
DECLARE STRING eliminar_participante IN "C:\\rust\\modulo\\target\\i686-pc-windows-gnu\\release\\modulo.dll" STRING,STRING,STRING,STRING
DECLARE STRING salir_del_grupo IN "C:\\rust\\modulo\\target\\i686-pc-windows-gnu\\release\\modulo.dll" STRING,STRING,STRING



*crearlinea = crearLinea("3001","127.0.0.1","cristian")
*?crearlinea


*iniciarLinea = iniciar("127.0.0.1","3001")
*?iniciarLinea



*extraer_q = extraer_qr("127.0.0.1","3001")
*?extraer_q



enviarMensaje = enviar_mensaje("127.0.0.1","3001","DESDE DLL VFP9","56964954617@c.us")
?enviarMensaje




*archivo_base64 = convertir_base64_mimetype("D:\\img\\cv.pdf","base64")
*mimetype = convertir_base64_mimetype("D:\\img\\cv.pdf","mimetype")


*enviarArchivo = enviar_archivo("127.0.0.1","3002","51929953814@c.us",archivo_base64,"mipdfdf.pdf",mimetype)
*?enviarArchivo





*contactos/grupos  => parametros
*extraerContactGroups = extraer_contactos_grupos("127.0.0.1","3001","grupos")  
*?extraerContactGroups
*_cliptext = extraerContactGroups




*extraerContactosGrupo = extraer_participantes_de_un_grupo("127.0.0.1","3001","120363337291459176@g.us")
*?extraerContactosGrupo
*_cliptext = extraerContactosGrupo



*buscarMensajes = buscar_mensajes("127.0.0.1","3001","ss")
*?buscarMensajes
*_cliptext = buscarMensajes


*crearGrupooo = crear_grupo("127.0.0.1","3001","matias-grupo","51946719018@c.us")
*?crearGrupooo


*agregarGrupoUsuario = agregar_participante("127.0.0.1","3001","120363389068659925@g.us","51988714360@c.us")
*?agregarGrupoUsuario


*eliminarGrupoUsuario = eliminar_participante("127.0.0.1","3001","120363389068659925@g.us","51988714360@c.us")
*?eliminarGrupoUsuario 


*salirDelGrupo = salir_del_grupo("127.0.0.1","3001","120363389068659925@g.us")
*?salirDelGrupo 





















