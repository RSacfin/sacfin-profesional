*--- Muestra un menú en la barra de tareas del Windows y un balloon-tip. El balloon-tip es mostrado múltiples veces. El icono del menú está siempre visible.
Clear
Close All
Clear All
Public conexint, ctacobros, ctacobrost, tcversion, responseserver, responseapp
m.lcpath = Addbs(Justpath(Sys(16,1)))
Set Default To (m.lcpath)
Set Path To Home()+"CLASE",;
   HOME()+"\REPORTES",;
   HOME()+"\FORMS",;
   HOME()+"\IMAGES",;
   HOME()+"\STYLES",;
   HOME()+"\PIC",;
   HOME()+"\BMP",;
   HOME()+"\FORMAS";
   HOME()+"\TOKENS";
   HOME()+"\DATA";
   Set Classlib To ..\clase\_ssclasses.vcx
Set Procedure To ..\clase\wsdata Additive
Set Procedure   To ..\clase\json.prg Additive

*Agetfileversion(afiles,"SACFIN.EXE")
*tcversion =Alltrim(afiles(4))
*tcversion=Val(Strtran(tcversion, '.', '' ))
#include "CLASE\CLASE.H"
_Screen.Caption='Sacfin Web Pro'
Set Decimals To 4
Set Date To Mdy
*-----------------
*-- DECLARE DLL statements for reading/writing to private INI files
Declare Integer GetActiveWindow  In user32
Declare Integer GetPrivateProfileString In Win32API  As GetPrivStr ;
   String cSection, String cKey, String cDefault, String @cBuffer, ;
   Integer nBufferSize, String cINIFile

Declare Integer WritePrivateProfileString In Win32API As WritePrivStr ;
   String cSection, String cKey, String cValue, String cINIFile

Private pctextoballoon, posystray, potimer, handle_conexion_x, potimer1, potimer2, potimer3, potimer4, potimer5, potimer6
Do sets_iniciales
Do declarar_funciones_api
#Define icono_nada  0
#Define icono_info  1
#Define icono_aviso 2
#Define icono_error 3
Do Form ..\formas\boss
Read Events                         && Procesa los eventos, o sea que le permite al usuario elegir opciones del menú
Return

Procedure declarar_funciones_api

   Declare Integer ShellExecute In SHELL32.Dll ;
      INTEGER nWinHandle , ;
      STRING  cOperation , ;
      STRING  cFileName  , ;
      STRING  cParameters, ;
      STRING  cDirectory , ;
      INTEGER nShowWindow
   Declare Integer URLDownloadToFile In urlmon.Dll;
      INTEGER pCaller, String szURL, String szFileName,;
      INTEGER dwReserved, Integer lpfnCB


Endproc

Procedure sets_iniciales

   Set Century On
   Set Date    Dmy
   Set Safety  Off
   Set Talk    Off


Endproc
Function registrarocxdll
   Lparameters tcnombrearchivo
   Local lncantidadarchivos, lni, lcarchivo, llregistracionok

   llregistracionok = .F.

   If Empty(tcnombrearchivo)
      *--- Se registran todos los .OCX
      lncantidadarchivos = Adir(laarchivos, "*.OCX")
      If lncantidadarchivos > 0
         llregistracionok = .T.
         lni = 1
         Do While lni <= lncantidadarchivos .And. llregistracionok
            lcarchivo = Alltrim(laarchivos[lnI, 1])
            llregistracionok = regsvr32(lcarchivo)
            lni = lni + 1
         Enddo
      Endif
      *--- Se registran todos los .DLL
      lncantidadarchivos = Adir(laarchivos, "*.DLL")
      If lncantidadarchivos > 0
         llregistracionok = .T.
         lni = 1
         Do While lni <= lncantidadarchivos .And. llregistracionok
            lcarchivo = Alltrim(laarchivos[lnI, 1])
            llregistracionok = regsvr32(lcarchivo)
            lni = lni + 1
         Enddo
      Endif
   Endif

   If !Empty(tcnombrearchivo) .And. Inlist(Justext(tcnombrearchivo), "DLL", "OCX")
      llregistracionok = regsvr32(tcnombrearchivo)
   Endif

   Return(llregistracionok)
   *
   *
Function regsvr32
   Lparameters tcnombrearchivoregistrar
   Local lccomando

   lccomando = "REGSVR32 /s " + tcnombrearchivoregistrar

   Run /N &lccomando

   Return(.T.)


   ** API movefile
Function api_move(lcorig,lcdest)

   Declare SHORT MoveFile In Win32API String, String
   =movefile(lcorig,lcdest)
   Release movefile
Endfunc


** VFP MoveFiles
Function vfp_move(M.lcorig,M.lcdest)

   Local M.lcorig2, M.lcdest2, M.oldsafety

   m.lcorig2 = Addbs(M.lcorig)+'*.*'
   m.lcdest2 = Addbs(M.lcdest)+'*.*'

   If !Directory(M.lcdest)
      *Messagebox('Creando el directorio de destino')
      Md (M.lcdest)   && Paso 1
   Endif

   m.oldsafety = Set('safety')
   Set Safety Off

   *	Messagebox('Copiando archivos al destino')
   * copy files (M.lcOrig2) to (M.lcDest2)   && Paso 2
   cmd="run /n XCOPY "+(M.lcorig2)+" "+(M.lcdest2)+" /y /e"
   &cmd

   *	Messagebox('Limpiando el origen')
   *	Erase (M.lcorig2)    && Paso 3
   *	Set Safety &oldsafety.
   *	Rd (M.lcorig)

Endfunc



Function readxml
   Lparameters pcxmlfile
   Local oxml, orootnode, cparentname, cvalue, cname, ntype, nnumnodes, ;
      croottagname, onodelist, onode, bhaschild, ctagname, ;
      ochildnodelist, nchildlen, npass, ochildnode, oattributelist, ;
      ctextdata, ntextdatalen, cattrname, cattrvalue, nnumattr
   Create Cursor websri(etiqueta c(100), valor c(180))
   * Start out by creating the actual xml parser object
   oxml = Createobject('MSXML2.DomDocument')

   * Wait for the document to be parsed and loaded
   oxml.Async = .F.

   * Load the document into the object, if this was a stream instead
   * of a file name, we would use loadXML(cCharStream)
   oxml.Load(pcxmlfile)

   * Get the root element
   orootnode = oxml.documentelement

   * What is the root tag name?
   croottagname = orootnode.tagname
   * Get all the nodes in the document with the special '*'
   * parameter, we could just pass in a tag name to get the
   * node list for that specific tag
   onodelist = orootnode.getelementsbytagname("*")

   * How many nodes did we retrieve
   nnumnodes = onodelist.Length

   * Go through all the nodes in the NodeList.
   * Note that Attribute and Character/Text Data is NOT
   * counted as part of this list, you must get that data
   * separately, this list only contains tag elements
   * Note that this uses C like array positioning by
   * starting at zero
   For npos = 0 To (nnumnodes-1) Step 1
      * Get the next node in the list
      onode = onodelist.Item(npos)

      * What is the value of this node, if it is an element
      * then this value is the tag name
      cparentname = onode.nodename
      * WAIT WINDOW cParentName
      * Does this node have any children?
      bhaschild = onode.haschildnodes()
      * What is the node type, element or text?
      ntype = onode.nodetype

      If ntype = 1
         * This is an element/tag so it may have
         * attributes.  We can get those attributes
         * by name or in a list.
         * Since this example function traverses thru
         * the xml tree, it would not be very efficient
         * to query every single node for a particular
         * attribute, this is just to show how it could
         * be done.

         * if the attribute does not exist, returns .NULL.
         * otherwise we get the attribute value
         cattrvalue = onode.getattribute("my_attribute")

         * We could also get a NamedNodeMap accessing
         * the attributes property
         oattributelist = onode.Attributes

         * how many attributes do we have
         nnumattr = oattributelist.Length

         * Get the attribute using the list
         cattrvalue = oattributelist.getnameditem("my_attribute")
      Endif

      If bhaschild
         * Ok, we know we have children but what type are they?
         * Just test the first one to see if it is something
         * other than an element and if so, get it
         If onode.firstchild.nodetype != 1
            * We know we have something other than an element, get
            * the tag name of the element we are parsing
            ctagname = onode.tagname


            * Get the node list and determine how man child
            * nodes this element has
            ochildnodelist = onode.childnodes
            nchildlen = ochildnodelist.Length

            * Go through all child nodes and grab the non-element
            * data to do with what you like
            For npass = 0 To (nchildlen-1) Step 1
               ochildnode = ochildnodelist.Item(npass)
               cvalue = ochildnode.nodevalue
               cname = ochildnode.nodename
               ntype = ochildnode.nodetype
               bhaschild = ochildnode.haschildnodes()
               Insert Into websri(etiqueta,valor) Values(cparentname,cvalue)
               *IF cParentName ='NOMBRE_COMERCIAL'
               *  thisform.text2.value=cValue
               *ENDIF
               * For now just look for text types, other
               * types can be added later if needed
               Do Case
                  Case ntype = 3
                     * Text node
                     ctextdata = ochildnode.Data
                     ntextdatalen = ochildnode.Length
                  Case ntype = 4
                     * CData Section node
                     ctextdata = ochildnode.Data
                     ntextdatalen = ochildnode.Length
                  Otherwise
                     * Some other node we don't care about
                     * right now
               Endcase
            Endfor
         Endif
      Endif
   Endfor
   Return 0
Endfunc
