clear
fecha='01/01/2019'
fechanueva=Ctod(fecha)
anioInicial=Year(fechanueva)
anioFinal=Year(Date())
mesInicial=Month(fechanueva)
mesFinal=Month(Date())
difAnio=anioFinal-anioInicial
If difAnio>0
	mesFinal=mesFinal+(difAnio*12)
ENDIF
IF mesInicial=1
mesInicial=0
ENDIF

For i=mesInicial To mesFinal-1
	? Gomonth(fechanueva, i)
Endfor
nmeses=mesFinal- mesInicial

