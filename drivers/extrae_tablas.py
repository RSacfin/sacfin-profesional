import camelot

archivo_pdf = "D:/sacfinsql/pdf/internacional.pdf"
tablas = camelot.read_pdf(archivo_pdf, pages='all', flavor='stream')

if tablas:
    tablas.export("D:/sacfinsql/pdf/salidapy.csv", f='csv', compress=False)
else:
    print("No se detectaron tablas.")
