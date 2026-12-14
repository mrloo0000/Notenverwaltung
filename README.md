# Notenverwaltung

<h3>Wie am besten damit arbeiten?</h3>
<p>les dir am besten zuerst das insert script durch und versuch die Datenbank zu verstehen.</p>
<p>danach kannst du die Prozeduren anpassen.</p>
<p><b>./Datenbank/1.Datenbank_Einpflegen/insertscript</b> -- Grundgeruest und berechtigungen</p>
<p><b>./Datenbank/1.Datenbank_Einpflegen/crud</b> -- rechteverwaltung fuer Create / Read / Update / Delete Ops an der Datenbank</p>
<br>
<p>Prozeduren steuern die ablauefe, trigger protokolieren, views zeigen Datensaetze</p>
<hr>
<br>
<h3><b>Segmentierung des gesammtprojektes:</b></h3>
<p>Datenbank -kommuniziert mit-- Server Socket -> daten ins netzwerk</p>
<p>---> Schueler Pc's haben einen eigenen Socket</p>
<p>---> Lehrer Pc's haben einen eigenen Socket</p>
<p>---> Das Secreteriat hat einen eigenen Socket</p>
<hr>
<br>
<h3><b>Frontend:</b></h3>
<p>---> Schueler Frontend kommuniziert mit Schueler Socket</p>
<p>---> Lehrer Frontend kommuniziert mit Lehrer Socket</p>
<p>---> Secreteriat Frontend kommuniziert mit Sec. Socket</p>
<hr>
<br>
<h3><b>Prototypen:</b></h3>
<p>-Java Backend mit Session konstruktor</p>
<p>-- Der Prototyp wird irgendwann ueberarbeitet und ist nur ein kleines beispiel wie Java mit einer Datenbank kommunizieren koennte LOL</p>
<hr>
<br>

<h3><b>Aktuell in bearbeitung:</b></h3>
<p>-Datenbank logik(prozeduren, trigger, views)  - Online</p>
<p>-Sockets  - Offline</p>
<p>-Frontend  - Offline</p>
<p>-Webinterface  - Offline</p>
<hr>
<br>
