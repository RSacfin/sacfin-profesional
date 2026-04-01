LOCAL lcCadenaA as string, lcCadenaB as String
SET CLASSLIB TO "blowfish.vcx"


*!* EJEMPLO Codificar y Decodificar

o=CREATEOBJECT('blowfish.blowfish')
lcCadenaA=o.Codificar('Mi Cadena A Encriptar')
? lcCadenaA && Retorna "4D6920436164656E61206120456E63726970746172"
? o.Decodificar(lcCadenaA) && Retorna MiNombre




*!* EJEMPLO CodificarSimple y DecodificarSimple 

lcCadenaA=o.CodificarSimple('Mi cadena a encriptar','MiContraseña') 
? lcCadenaA && Retorna "9AD263D2CFD8D7CFD485526DCEB1D2E0DDE2D5D4D7"
? o.DecodificarSimple(lcCadenaA,'MiContraseña')  && Retorna MiNombre



*!* EJEMPLO CodificarBlowfish y DecodificarBlowfish

lcCadenaA=o.CodificarBlowfish('MI CADENA A ENCRIPTAR','MiContraseña') 
? lcCadenaA && Retorna "BF5E4F0609B44091C9954E12C5E917886A07E7AB9C3F096C6ECE1610BBA712606ECE1610BBA712606ECE1610BBA712606ECE1610BBA7 12606ECE1610BBA712605D 46408A59B1335D"
?o.DecodificarBlowfish(lcCadenaA,'MiContraseña')  && Retorna MiNombre