# Notenverwaltung

<h3>Wie am besten damit arbeiten?</h3>
<p>les dir am besten zuerst das insert script durch und versuch die Datenbank zu verstehen.</p>
<p>danach kannst du die Prozeduren anpassen.</p>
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


<p><b>Aktuell in bearbeitung:</b></p>
<p>-Datenbank logik(prozeduren, trigger, views)  - Online</p>
<p>-Sockets  - Offline</p>
<p>-Frontend  - Offline</p>
<p>-Webinterface  - Offline</p>
