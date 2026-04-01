************
* Este programa convierte un número natural a letras (incluido el cero).
* Es decir, devuelve su correspondiente lectura.
****
* Nota:
* No es recomendable tratar de traducir un número demasiado grande,
* ya que dado las limitaciones existentes, el resultado no sería el esperado.
*
* Trate sólamente con números menores a los billones.
****************************************************************************

para nNumero, nTipoSal1
****
priv all
mnum=INT(nNumero)
mdec=RIGHT(STR(nNumero-mnum,12,2),2)+'/100 USD XXXXXXXXXXXXXXXXXXXXXXXXXXXX'

****
if set('talk')='ON'
   set talk off
   cTalk='ON'
else
   cTalk='OFF'
endif
****
dime ;
cUnidades[9]
*
cUnidades[1]='UN'
cUnidades[2]='DOS'
cUnidades[3]='TRES'
cUnidades[4]='CUATRO'
cUnidades[5]='CINCO'
cUnidades[6]='SEIS'
cUnidades[7]='SIETE'
cUnidades[8]='OCHO'
cUnidades[9]='NUEVE'
****
dime ;
cDecenas [9]
*
cDecenas [1]='DIEZ'
cDecenas [2]='VEINTE'
cDecenas [3]='TREINTA'
cDecenas [4]='CUARENTA'
cDecenas [5]='CINCUENTA'
cDecenas [6]='SESENTA'
cDecenas [7]='SETENTA'
cDecenas [8]='OCHENTA'
cDecenas [9]='NOVENTA'
****
dime ;
cPeriodo[13]
*
cPeriodo[ 1]='' && UNIDADES
cPeriodo[ 2]='MI'
cPeriodo[ 3]='BI'
cPeriodo[ 4]='TRI'
cPeriodo[ 5]='CUATRI'
cPeriodo[ 6]='QUINTI'
cPeriodo[ 7]='SEXTI'
cPeriodo[ 8]='SEPTI'
cPeriodo[ 9]='OCTA'
cPeriodo[10]='NONA'
cPeriodo[11]='DECA'
cPeriodo[12]='ENDECA'
cPeriodo[13]='DODECA'
*
* ...
* y bueno... más allá de los dodecallones... qué sigue?, yo ya no sé ;P
****
nPerDef=alen(cPeriodo)

for i=2 to nPerDef
    cPeriodo[i]=iif(type('cPeriodo[i]')='C' and !empt(cPeriodo[i]), ;
                    cPeriodo[i]+'LLON', ;
                    'PER'+ltri(str(i))  )
endfor
****
if type('nNumero')#'N' or nNumero<0
   nNumero=0
endif

nTotDig=CifrEnte(nNumero)
nNumPer=int(nTotDig/6)
if nTotDig%6>0
   nNumPer=nNumPer+1
endif
****
if nNumPer>nPerDef
   for i=nPerDef+1 to nNumPer
       dime cPeriodo[i]
       cPeriodo[i]='PER'+ltri(str(i))
   endfor
endif
****
cNumCad=tran(nNumero,'@l '+repl('999999',nNumPer))
nPos   =1
cTexto =''
*
if nNumero>0
   for i=nNumPer to 1 step -1
       ****
       xNumero=val(subs(cNumCad,nPos  ,6))
       nClase1=val(subs(cNumCad,nPos  ,3))
       nClase2=val(subs(cNumCad,nPos+3,3))
       nPos   =nPos+6
       *
       if nClase1>0
          if !empt(cTexto)
             cTexto=cTexto+' '
          endif
          if nClase1>1
             cTexto=cTexto+ntox(nClase1)+' '
          endif
          cTexto=cTexto+'MIL'
       endif
       if nClase2>0
          if !empt(cTexto)
             cTexto=cTexto+' '
          endif
          cTexto=cTexto+ntox(nClase2)
       endif
       ****
       if xNumero>0 and i>1
          cTexto=cTexto+' '+cPeriodo[i]
          if xNumero>1
             cTexto=cTexto+'ES'
          endif
       endif
       ****
   endfor
else
   cTexto='CERO'
endif
****
x   =nNumero/100
nNum=(x-int(x))*100
****
if inli(nNum,1,21,31,41,51,61,71,81,91)
   if type('nTipoSal1')#'N' or !inli(nTipoSal1,0,1)
      nTipoSal1=0 && UN (por omisi¢n)
   endif
   if nTipoSal1=1
      cTexto=cTexto+'O'
   endif
endif
****
if cTalk='ON'
   set talk on
endif
****
retu cTexto+" "+mdec

****************
func ntox
para nNum
cCad =tran(nNum,'999.99')
nCent=val(subs(cCad,1,1))
nDece=val(subs(cCad,2,1))
nUnid=val(subs(cCad,3  ))
****
cNumx=''
nDUni=val(subs(cCad,2  ))
****
if nCent>0
   do case
      case nCent=1
           cNumx='CIEN'
           if nDUni>0
              cNumx=cNumx+'TO'
           endif
      case nCent=5
           cNumx='QUINIENTOS'
      case nCent=7
           cNumx='SETECIENTOS'
      case nCent=9
           cNumx='NOVECIENTOS'
      othe
           cNumx=cUnidades[nCent]+'CIENTOS'
   endcase
   if nDUni>0
      cNumx=cNumx+' '
   endif
endif
****
do case
   case betw(nDUni,11,15)
        do case
           case nDUni=11
                cNumx=cNumx+'ONCE'
           case nDUni=12
                cNumx=cNumx+'DOCE'
           case nDUni=13
                cNumx=cNumx+'TRECE'
           case nDUni=14
                cNumx=cNumx+'CATORCE'
           case nDUni=15
                cNumx=cNumx+'QUINCE'
        endcase
   othe && Entonces aqu¡ "nDUni" est  entre 0 y 10; y, 16 y 99
        if nDece>0
           cNumx=cNumx+cDecenas[nDece]
        endif
        if nUnid>0
           if nDece>0
              cNumx=stuf(cNumx,len(cNumx)+1,0,iif(nDece>1,'','C')+' Y ')
           endif
           cNumx=cNumx+cUnidades[nUnid]
        endif
endcase
****
retu cNumx

****
func CifrEnte
para nNumero
priv all

if type('nNumero')#'N'
   nNumero=0
endif

n=1
nNumero=abs(nNumero)
if nNumero>1
   do while .t.
      if nNumero>=10^(n-1) and nNumero<10^n
         exit
      else
         n=n+1
      endif
   enddo
endif

retu n
****


RETURN

