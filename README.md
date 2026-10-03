# Notenverwaltung

<p>Wie am besten damit arbeiten?</p>

<p><b>./Datenbank/Datenbank_einpflegen/insertscript</b></p>
<br>
<p>Prozeduren steuern die ablauefe, trigger protokolieren, views zeigen Datensaetze</p>
<br>
<p><b>Segmentierung des gesammtprojektes:</b></p>
<p>Datenbank -kommuniziert mit-- Server Socket -> daten ins netzwerk</p>
<p>---> Schueler Pc's haben einen eigenen Socket</p>
<p>---> Lehrer Pc's haben einen eigenen Socket</p>
<p>---> Das Secreteriat hat einen eigenen Socket</p>


<p><b>Frontend:</b></p>
<br>
<p>---> Schueler Frontend kommuniziert mit Schueler Socket</p>
<p>---> Lehrer Frontend kommuniziert mit Lehrer Socket</p>
<p>---> Secreteriat Frontend kommuniziert mit Sec. Socket</p>
