# Netzkino HD

English: [README.en.md](README.en.md)

Netzkino HD ist ein Plugin für
[Neutrino](https://github.com/tuxbox-neutrino/neutrino), die Software,
die auf vielen Linux-Set-Top-Boxen läuft. Es zeigt die Filme von
[Netzkino](https://www.netzkino.de), einem deutschen Streaming-Angebot.
Du suchst dir in einer Kategorie einen Film aus, liest, worum es geht,
und siehst ihn dir an oder lädst ihn auf die Festplatte der Box. Ein
Konto bei Netzkino brauchst du dafür nicht.

Menüs und Meldungen des Plugins sind deutsch, auch wenn Neutrinos Menüs
eine andere Sprache haben.

## Das brauchst du

- Eine Box mit Neutrino, das Lua-Plugins ausführt, ab Lua-API 1.78. Die
  hat Neutrino seit Oktober 2017.
- Eine Internetverbindung an der Box. Das Plugin lädt die Filmliste bei
  jedem Start neu, und die Filme kommen von den Servern von Netzkino.
- Das Lua-Modul `json` auf der Box und, um Filme herunterzuladen, das
  Programm `curl`. Ein Image ist die vollständige Software einer Box;
  die Images aus der
  [Build-Umgebung](https://github.com/tuxbox-neutrino/build-environment)
  des Projekts haben beides.
- Zum Herunterladen eine Festplatte oder einen USB-Stick an der Box, mit
  viel freiem Platz. Rechne mit etwa 6 GB für einen Film; in zwei
  Stichproben waren die Filme zwischen 1 und 23 GB groß. Das Dateisystem
  FAT32 passt dafür schlecht: Es nimmt nur Dateien bis 4 GB auf und
  keine mit Doppelpunkt oder Fragezeichen im Namen.

## Installieren

### Mit der Paketverwaltung

Für eine Box, deren Image Pakete anbietet; die Images aus der oben
genannten Build-Umgebung tun das. Das Paket heißt `netzkino`.

Am Fernseher öffnest du das Hauptmenü und gehst zu **Service** →
**Software-Aktualisierung** → **Paketverwaltung**. Dort steht `netzkino`
unter **verfügbare Plugins**. Wähle es, drücke **OK** und wähle
**Installieren**.

Oder vom Rechner aus, über SSH, das dir eine Kommandozeile auf der Box
gibt. Dieser Befehl holt die Liste der verfügbaren Pakete
(`opkg update`) und installiert dann das Paket und die Pakete, von
denen es abhängt (`opkg install`). Wie du ihn eingibst, steht im
nächsten Abschnitt:

```bash
ssh root@<box-ip> "opkg update && opkg install netzkino"
```

Ist das Paket installiert, geht es unter [Prüfen](#prüfen) weiter; den
Abschnitt „Von Hand“ brauchst du dann nicht.

### Befehle vom Rechner aus

Gib die Befehle dieser Seite in einem Terminal auf deinem Rechner ein.
Jedes `<…>` darin steht für einen Wert von dir. Ersetze es als Ganzes,
auch die beiden spitzen Klammern: Mit `<box-ip>`, der Adresse der Box
in deinem Netz, wird aus `ssh root@<box-ip>` zum Beispiel
`ssh root@192.168.1.20`. Neutrino zeigt die Adresse im Hauptmenü unter
**Einstellungen** → **Netzwerk**.

Die Befehle sind für eine Shell wie bash geschrieben, die übliche in
einem Linux-Terminal. Ein `\` am Zeilenende setzt den Befehl in der
nächsten Zeile fort. PowerShell und die Eingabeaufforderung von Windows
kennen das nicht; dort haben wir die Befehle nicht ausprobiert.

`root` ist das Administratorkonto der Box. Die Images aus der
Build-Umgebung setzen dafür kein Passwort; ssh fragt also nur danach,
wenn du eines gesetzt hast. Beim ersten Verbinden fragt ssh, ob du der
Box vertraust; tippe `yes` und drücke Enter.

### Von Hand

Für eine Box, bei der der Menüpunkt **Paketverwaltung** fehlt oder
`netzkino` nicht darin steht. Du brauchst `git` und ein SSH-Programm mit
`scp` auf deinem Rechner. Wie du die Befehle eingibst, steht unter
[Befehle vom Rechner aus](#befehle-vom-rechner-aus).

1. Hole dieses Repository, also den Ordner mit den Dateien des Plugins,
   auf deinen Rechner:

   ```bash
   git clone https://github.com/tuxbox-neutrino/plugin-lua-netzkino.git
   cd plugin-lua-netzkino
   ```

2. Finde heraus, wo deine Box nach Plugins sucht:

   ```bash
   ssh root@<box-ip> ls -d /etc/neutrino/config /var/tuxbox/config
   ```

   Der Befehl nennt das Verzeichnis, das die Box hat, und meldet für das
   andere „No such file or directory“. Nennt er `/etc/neutrino/config`,
   ist `<plugin-verzeichnis>` im nächsten Schritt
   `/etc/neutrino/plugins`. Nennt er `/var/tuxbox/config`, ist es
   `/var/tuxbox/plugins`.

3. Kopiere das Plugin dorthin. Der erste Teil des Befehls legt das
   Verzeichnis an, falls es fehlt, der zweite kopiert die Dateien:

   ```bash
   ssh root@<box-ip> mkdir -p <plugin-verzeichnis> && \
       scp -r plugin/* root@<box-ip>:<plugin-verzeichnis>/
   ```

4. Sorge dafür, dass die Box das Lua-Modul `json` und das Programm
   `curl` hat. Auf einem Image mit Paketen installiert dieser Befehl,
   was davon fehlt:

   ```bash
   ssh root@<box-ip> "opkg update && opkg install lua-json curl"
   ```

   Auf einem Image ohne Pakete geht das nicht. Mach dann mit Schritt 5
   weiter und starte das Plugin: Fehlt `json`, erscheint „Lua Script
   Error“. Fehlt `curl`, spielt das Plugin Filme ab, lädt aber keine
   herunter. Frage in beiden Fällen dort nach, wo du das Image her hast.

5. Am Fernseher öffnest du das Hauptmenü und wählst **Service** →
   **Plugins neu laden**.

### Prüfen

Öffne das Hauptmenü und wähle **Multimedia**, oder drücke dort die
blaue Taste. Das Menü führt das Plugin als „Netzkino HD“. Mit englischen
Menüs steht es unter **Media**. Fehlt es, öffne das Hauptmenü und wähle
**Service** → **Plugins neu laden**.

## Benutzen

Starte „Netzkino HD“ aus dem Menü **Multimedia**. Die Box zeigt
„Kategorien werden geladen ...“ und dann die Kategorien, zum Beispiel
Actionkino, Kinderkino und Themenkino. Die Zahl hinter einer Kategorie
sagt, wie viele Filme sie hat. **OK** öffnet eine Kategorie, **Exit**
beendet das Plugin.

Eine Kategorie zeigt ihre Filme in einer Liste, bis zu zehn auf einer
Seite:

| Taste | Was sie in der Filmliste tut |
|---|---|
| OK | öffnet den gewählten Film |
| 1 bis 9 und 0 | öffnet den Film mit dieser Ziffer |
| Blau oder Rechts | blättert zur nächsten Seite |
| Gelb oder Links | blättert zur vorherigen Seite |
| Exit | führt zu den Kategorien zurück |
| Menü | beendet das Plugin |

Ein geöffneter Film zeigt sein Titelbild und eine Beschreibung:

| Taste | Was sie bei einem Film tut |
|---|---|
| Rot oder OK | spielt den Film ab |
| Grün | lädt den Film herunter |
| Hoch, Runter | verschiebt eine lange Beschreibung |
| Exit | führt zur Filmliste zurück |
| Menü | beendet das Plugin |

### Einen Film herunterladen

Öffne den Film und drücke **Grün**. Die Box zeigt etwa zwei Sekunden
lang „Download: …“ mit dem Titel des Films und lädt ihn dann im
Hintergrund. Du kannst weitere Filme dazu laden, und du kannst das
Plugin beenden; die Downloads laufen weiter.

Der Film liegt danach im Aufnahmeverzeichnis der Box. Die Datei heißt
wie der Film und endet auf `.mp4`; ein Schrägstrich im Titel wird im
Dateinamen zu einem Bindestrich. Welcher Ordner das Aufnahmeverzeichnis
ist, siehst du im Hauptmenü unter **Einstellungen** → **Aufnahme** →
**Aufnahmeverzeichnis**.

Wenn der Film fertig geladen ist, erscheint keine Meldung. Bricht der
Download ab, zeigt die Box „Download fehlgeschlagen: …“, außer sie ist
gerade im Standby. Ob der Film noch lädt, siehst du so: Öffne ihn noch
einmal und drücke **Grün**.

- „Wird schon geladen: …“ heißt, der Download läuft noch.
- „Download: …“ heißt, er lief nicht mehr. Fehlt noch etwas, zum
  Beispiel weil die Box zwischendurch aus war, lädt das Plugin jetzt den
  Rest. Kommt beim nächsten Versuch wieder „Download: …“ und dazwischen
  keine Fehlermeldung, ist der Film vollständig. Lass die Box dazwischen
  an; im Standby zeigt sie keine Meldung. Liegt gar keine Datei im
  Ordner, lies unter
  [Wenn etwas nicht klappt](#wenn-etwas-nicht-klappt) weiter.

### Einen heruntergeladenen Film ansehen

Öffne das Hauptmenü und gehe zu **Multimedia** → **Mediaplayer** →
**Multiformat-Videowiedergabe**. Gehe in den Ordner, in den das Plugin
die Filme lädt, wähle die Datei und drücke **OK**.

Die Liste **Meine Aufnahmen**, ebenfalls unter **Mediaplayer**, zeigt
solche Filme erst, wenn du es einstellst: Drücke dort die Taste
**Menü**, wähle **Einstellungen** und schalte **Nur Aufnahmen zeigen**
aus.

### Filme in einen anderen Ordner laden

Das Plugin kann die Filme auch in einen anderen Ordner als das
Aufnahmeverzeichnis laden. Den Ordner liest es aus der Datei
`netzkino.conf`, die es nach der Installation noch nicht gibt. Du legst
sie vom Rechner aus an; wie du die Befehle dafür eingibst, steht unter
[Befehle vom Rechner aus](#befehle-vom-rechner-aus).

Sieh zuerst nach, in welchem Verzeichnis deine Box die Einstellungen
hat:

```bash
ssh root@<box-ip> ls -d /etc/neutrino/config /var/tuxbox/config
```

Das Verzeichnis, das der Befehl ohne Fehlermeldung nennt, ist
`<config-verzeichnis>` im nächsten Befehl. Er legt die Datei an; eine
vorhandene überschreibt er:

```bash
ssh root@<box-ip> \
    "echo 'download_path=<ordner>;' > <config-verzeichnis>/netzkino.conf"
```

`<ordner>` ist ein Ordner auf der Box, den es schon gibt, zum Beispiel
`/media/hdd/filme`. Das Semikolon dahinter gehört dazu. Der neue Ordner
gilt ab dem nächsten Download.

Löschst du die Datei, nimmt das Plugin wieder das Aufnahmeverzeichnis:

```bash
ssh root@<box-ip> rm <config-verzeichnis>/netzkino.conf
```

## Wenn etwas nicht klappt

**„Die Kategorien konnten nicht geladen werden.“** oder **„Die Filme
konnten nicht geladen werden.“** Die Box hat vom Server
`api.netzkino.de.simplecache.net` keine Filmliste bekommen. Prüfe, ob
die Box das Internet erreicht, und starte das Plugin noch einmal.

**„Download fehlgeschlagen: …“** Der Film ist nicht vollständig
angekommen. Prüfe, ob es den Ordner für die Filme gibt, ob dort genug
Platz frei ist und ob die Box das Internet erreicht. Öffne dann den Film
noch einmal und drücke **Grün**; das Plugin lädt weiter, wo der Download
aufgehört hat. Auf einem Datenträger mit FAT32 scheitert jeder Film über
4 GB und jeder mit Doppelpunkt oder Fragezeichen im Titel; dafür
brauchst du einen mit einem anderen Dateisystem, zum Beispiel ext4.
Stimmt das alles und kommt die Meldung trotzdem jedes Mal sofort wieder,
fehlt der Film wohl auf dem Server. Bei einzelnen Filmen der Liste ist
das so; sie lassen sich auch nicht abspielen.

**„Download: …“ erscheint, aber weder eine Datei noch eine
Fehlermeldung kommt.** Der Box fehlt wohl das Programm `curl`, das auch
die Fehlermeldung schickt. Installiere es wie in Schritt 4 unter
[Von Hand](#von-hand).

**„Lua Script Error“ mit dem Modul `json`.** Der Box fehlt das
Lua-Modul, mit dem das Plugin die Filmliste liest. Installiere es wie in
Schritt 4 unter [Von Hand](#von-hand) und starte das Plugin noch einmal.

Steht das Problem nicht hier, melde es als *Issue*, also als
öffentliche Meldung im Repository des Plugins auf GitHub: Öffne
[github.com/tuxbox-neutrino/plugin-lua-netzkino/issues](https://github.com/tuxbox-neutrino/plugin-lua-netzkino/issues)
und wähle **New issue**. Dafür brauchst du ein kostenloses
GitHub-Konto; du bekommst es unter
[github.com/signup](https://github.com/signup). Nenne deine Box, Name
und Version deines Images, den Film, was du getan hast und was die Box
angezeigt hat. Name und Version des Images zeigt Neutrino im Hauptmenü
unter **Information** → **Imageinfo**.

## Für Entwickler und Paketbauer

| Datei | Was sie ist |
|---|---|
| `plugin/netzkino.lua` | das Plugin |
| `plugin/netzkino.cfg` | die Beschreibung, die Neutrino liest: Name, Typ, Menü, Icon |
| `plugin/netzkino.png` | das Icon, das die Beschreibung nennt |
| `plugin/netzkino/VERSION` | die Version; sie steht nur hier |
| `tests/run_tests.lua` | Tests, die ohne Box laufen |

Das Makefile installiert das Plugin in einen Verzeichnisbaum, so wie ein
Paketbau ihn braucht:

```bash
make install DESTDIR=$PWD/dist
```

Das legt die drei Dateien und den Ordner `netzkino/` nach
`dist/usr/share/tuxbox/neutrino/luaplugins/` und verlinkt sie aus
`dist/usr/share/tuxbox/neutrino/plugins/`. `PREFIX`, `PLUGIN_SUBDIR` und
`LUAPLUGIN_SUBDIR` wählen andere Pfade. Sind beide Unterordner gleich,
werden die Dateien einmal installiert und nichts verlinkt.

`make check` lässt `luajit` das Plugin einlesen und startet dann die
Tests. Sie brauchen weder eine Box noch das Internet und prüfen
Filmliste, Dateinamen, Downloads und Meldungen. Du brauchst dafür einen
Linux-Rechner mit `luajit`.

Jeder Push nach `master` erhöht die letzte Zahl in
`plugin/netzkino/VERSION`, außer er ändert nur Dateien unter `.github/`.
Das erledigt der Workflow „Plugin Version Bump“ mit einem eigenen
Commit; hole ihn deshalb mit `git pull`, bevor du wieder pushst. Den
Workflow „Package Plugin“ startest du von Hand; er setzt den Tag für die
Version und legt ein Archiv der Quellen bei seinem Lauf ab.

Das Paket entsteht aus dem Rezept `netzkino_git.bb` in
[meta-neutrino](https://github.com/tuxbox-neutrino/meta-neutrino/tree/master/recipes-neutrino/neutrino-plugins-lua).

## Autoren und Lizenz

Marc Szymkowiak („Ezak91“) hat das Plugin 2014 geschrieben, andere haben
es weitergeführt. Der Kopf von `plugin/netzkino.lua` nennt sie, hier
ohne die E-Mail-Adresse:

```
Copyright (c) 2014 Marc Szymkowiak 'Ezak91'
for release-version

Copyright (c) 2014 micha_bbg, svenhoefer, bazi98 an many other db2w-user
with hints and codesniplets for db2w-Edition

Copyright (C) 2026 Tuxbox-Project (fixes)
```

Das Plugin steht unter der MIT-Lizenz; siehe `LICENSE`. Es ist kein
Angebot von Netzkino.
