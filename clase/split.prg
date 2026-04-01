CLEAR
#define CRLF chr(13)+chr(10)
lcstring = [2/2/2022 16:08:59]
lcstring = strtran(lcstring, " ", CRLF)+CRLF
alines( aStr, lcstring)
?CTOD(astr(1))
?astr(2)
