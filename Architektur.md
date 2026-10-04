# Architektur

<pre>
    [Datenbank]
        ^__callable statements, result set;
        |
    [Server-socket]
        |
        |--JSON(resultsets)
        v
    {Netzwerk} http over tls
        ^
        |__JSON(Datas) bsp. username, passwort.hash / crud ops an Datenbank
        |
        |--Daten fuer die Frontend ausgabe
        v
    [Client-socket]
        ^
        |__DATAS
        |
        |--DATAS
        v
    [Frontend]
</pre>
<br>
<hr>