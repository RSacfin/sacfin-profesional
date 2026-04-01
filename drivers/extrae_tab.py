import camelot
import sys

# Recibe parámetros
archivo_pdf = sys.argv[1]
archivo_csv = sys.argv[2]

# Extrae tablas de todas las páginas
tablas = camelot.read_pdf(archivo_pdf, pages='all')

# Guarda la primera tabla como CSV (puedes exportar todas si deseas)
if tablas.n > 0:
    tablas[0].to_csv(archivo_csv)
    print("CSV generado:", archivo_csv)
else:
    print("No se detectaron tablas.")
