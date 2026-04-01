CLEAR 
LOCAL loJson
LOCAL lcJsonStr
LOCAL lnSuccess
LOCAL loTagsArray
LOCAL lnArraySize
LOCAL i
LOCAL lcSValue
LOCAL lnIValue

loJson = CreateObject('Chilkat_9_5_0.JsonObject')

lcJsonStr = FILETOSTR('lecturas.json')

lnSuccess = loJson.Load(lcJsonStr)
IF (lnSuccess <> 1) THEN
    ? loJson.LastErrorText
    RELEASE loJson
    CANCEL
ENDIF

* Get the "tags" array, which contains "home", 22, "green"
loTagsArray = loJson.ArrayOf("data")
IF (loJson.LastMethodSuccess = 0) THEN
    ? "tags member not found."
    RELEASE loJson
    CANCEL
ENDIF

* Get the value at each array index. 
* Output will be:
* [0] = home
* [0] as integer = 0
* [1] = 22
* [1] as integer = 22
* [2] = green
* [2] as integer = 0
CREATE  CURSOR clientes(id c(50), public_id n(8), custom_id c(20),  name_cliente c(150),;
email c(150), cpassword c(20), address c(150),phone c(20), phone_mobile c(10), phone_mobile_verified c(10),;
national_identification_number c(13), city c(50), state c(50), cdetails c(50),;
collector_id c(50),seller_id c(50), neighborhood_id c(50), created_at c(50), updated_at c(50),;
link_mobile_login c(150))
lnArraySize = loTagsArray.Size

FOR i = 0 TO lnArraySize - 1
lojsonchild= loTagsArray.objectat(i)
INSERT INTO clientes(id, public_id,custom_id, name_cliente, email, cpassword , address, phone ,phone_mobile,;
phone_mobile_verified , national_identification_number ,city , state , cdetails ,collector_id ,;
seller_id , neighborhood_id , created_at , updated_at , link_mobile_login ) values(;
lojsonchild.stringof("id"),;
lojsonchild.intof("public_id"),;
lojsonchild.stringof("custom_id"),;
lojsonchild.stringof("name"),;
lojsonchild.stringof("email"),;
lojsonchild.stringof("password"),;
lojsonchild.stringof("address"),;
lojsonchild.stringof("phone"),;
lojsonchild.stringof("phone_mobile"),;
lojsonchild.stringof("phone_mobile_verified"),;
lojsonchild.stringof("national_identification_number"),;
lojsonchild.stringof("city"),;
lojsonchild.stringof("state"),;
lojsonchild.stringof("details"),;
lojsonchild.stringof("collector_id"),;
lojsonchild.stringof("seller_id"),;
lojsonchild.stringof("neighborhood_id"),;
lojsonchild.stringof("created_at"),;
lojsonchild.stringof("updated_at"),;
lojsonchild.stringof("link_mobile_login"))

lcSValue = loTagsArray.StringAt(i)


NEXT

RELEASE loTagsArray
RELEASE loJson
SELECT clientes
BROWSE
