# Architektur

<pre>
    [Datenbank]
        ^
        |__callable statements, result set, JDBC; UDP
        |
    [Backend]    //included server-socket
        ^
        |--daten 
        |--JSON(resultsets) 
        v
    /||\\/|\|\
    {Netzwerk} http over tls TCP -Wurmloch
    \||\//\|\/
        ^
        |__Daten {aktuelle berechtigungen, Cstmt id oder name, status}
        |
        |--Daten fuer die Frontend ausgabe(JSON)
        v
    [Client-sockets] -Schueler / -Lehrer / -Secreteriat&Abteilungsleiter AUFGABE: JSON empfangen, 
        ^                            entpacken und daten an das jeweilige frontend socket senden.
        |
        |__DATAS UDP von/an (ip a) als daten bsp.{23, tim, ita41, et, 2, 1, 2}
        v
    [Frontend-socket](ip a:xxx.xxx.xxx.xxx/xx)
        ^
        |__DATAS UDP
        |--Berechtigungsmatrix als algoritmus matrix -> privilegien fuer cud und r
        |--DATAS UDP
        v
    [Frontend]
</pre>
<br>
<hr>
<br>
<h3>Benoetigte Sockets</h3>
<br>
<p>-1. Server socket</p>
<p> __|---berechtigungs-check matrix</p>
<p>-2. Client_Schueler socket--------|</p>
<p>-3. Client_Lehrer socket------------|----5.Frontend_socket--berechtigungs-check--FRONTEND</p>
<p>-4. Client_Secretery socket-------|</p>
<br>
<hr>
<br>
<p>Was ist sicherer?</p>
<p>1. Rollen & rechtevergabe in der Datenbank?</p>
<p>2. Rechte auf minimum begraenzen und Rechte vergabe ueber den Socket steuern?</p>
<br>
<hr>
