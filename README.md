# VxPanel – Website

Landingpage für **VxPanel**, das geplante Control Panel für Gameserver, Anwendungen und eigene Infrastruktur (VPS/Rootserver bei Bedarf).

Die Seite ist eine reine statische Website: **kein Build-Schritt, kein Framework, keine externen Schriften, kein Tracking**. Sie lädt nur lokale Dateien und lässt sich überall hosten, wo statische Dateien ausgeliefert werden.

> **Stand:** Das Hauptpanel ist noch in Entwicklung. Die Website zeigt eine Vorschau. Alle Oberflächen, Spiele, Konfigurationen und Zahlen auf der Seite sind klar als Beispiele bzw. Demo-Daten gekennzeichnet.

---

## Aufbau

```text
.
├── index.html                 Startseite (Hero, Funktionen, Panel-Vorschau, VPS, Spiele, Zugang, FAQ)
├── impressum.html             Platzhalter für das Impressum
├── datenschutz.html           Platzhalter für die Datenschutzerklärung
├── assets/
│   ├── css/
│   │   ├── base.css           Grundwerte/Farben (:root), Header, Hero, Ticker
│   │   ├── features.css       Feature-Bento
│   │   ├── panel.css          Panel-Vorschau
│   │   ├── sections.css       VPS, Spiele, Zugang, FAQ, Footer, Rechtliches
│   │   └── responsive.css     Animationen, Media Queries, reduzierte Bewegung, Druck
│   ├── js/site-data.js        zentrale Inhalte: Links, Spiele, VPS-Beispiele
│   ├── js/app.js              Navigation, Filter, Tabs, Links, Scroll-Animationen
│   └── img/                   Logo-Marke und Favicon (SVG)
├── .github/workflows/pages.yml  automatische Veröffentlichung auf GitHub Pages
├── netlify.toml               Konfiguration für Netlify
├── vercel.json                Konfiguration für Vercel
├── LICENSE                    Apache License 2.0 (unverändert)
└── README.md
```

Jede Seite enthält oben in der Statusleiste und unten im Footer die Watermark **„Made By Vxlancity“** mit Link auf <https://github.com/Vxlancity>.

---

## Lokal starten

Im Projektordner:

```bash
python3 -m http.server 4173
```

Danach <http://localhost:4173> öffnen. Alternativ geht jeder andere einfache Webserver, zum Beispiel:

```bash
npx serve .
```

Ein Doppelklick auf `index.html` funktioniert meistens auch, für ein realistisches Verhalten (Links, Pages-Pfade) ist der lokale Server aber besser.

---

## Inhalte ändern

### 1. Links, Spiele und VPS-Beispiele: `assets/js/site-data.js`

Die Datei ist kommentiert und enthält drei Bereiche:

- **`links`**
  - `panel`: Adresse des Panel-Logins, z. B. `"https://panel.vxpanel.de"`.
  - `discord`: Einladungslink zum Discord, z. B. `"https://discord.gg/xxxxxxxx"`.
  - Solange ein Feld leer (`""`) ist, bleibt der zugehörige Bereich als **„Bald verfügbar“** markiert und die Buttons in der Zugangs-Karte sind deaktiviert. Sobald du eine Adresse einträgst, werden die Buttons automatisch aktiv und öffnen den Link in einem neuen Tab. Das gilt auch für den „Panel-Login“-Button im Header.
- **`gameCategories` und `games`**
  - Die Kategorien erscheinen automatisch als Filter über der Spiele-Auswahl.
  - Jedes Spiel hat `name`, `category`, `detail`, `glyph` (Kürzel auf der Kachel) und `tone` (1–6 für die Farbvariante).
  - Die Liste ist eine Beispielauswahl. Bitte vor dem Start durch die tatsächlich unterstützten Titel ersetzen oder den Hinweis „Beispielauswahl“ stehen lassen, solange sie nicht final ist.
- **`vpsPlans`**
  - Beispielhafte Konfigurationen für den VPS-/Rootserver-Bereich. `price` ist bewusst „Preis folgt“. Echte Preise erst eintragen, wenn sie feststehen; die Kennzeichnung „Beispiel“ ggf. anpassen.

### 2. Texte, FAQ und Struktur: `index.html`

Alle übrigen Texte stehen direkt und lesbar im HTML:

- **Hero:** Claim, Einleitungstext und Buttons im Abschnitt `<!-- HERO -->`.
- **Funktionen:** die sieben Karten im Abschnitt `<!-- FEATURES -->`.
- **Panel-Vorschau:** die vier Bereiche Übersicht, Konsole, Backups und Dateien im Abschnitt `<!-- PANEL-VORSCHAU -->`. Die Werte dort sind Demo-Daten.
- **VPS/Rootserver:** Einleitung und Listen im Abschnitt `<!-- VPS / ROOT -->`. Die Karten selbst kommen aus `site-data.js`.
- **Spiele & Aktionen:** Überschrift, Hinweis und das Aktionspanel im Abschnitt `<!-- SPIELE -->`.
- **Bald verfügbar:** Texte und Karten im Abschnitt `<!-- BALD VERFÜGBAR -->`.
- **FAQ:** die Fragen und Antworten im Abschnitt `<!-- FAQ -->` (jeweils ein `<details>`-Block).
- **Footer:** Links, Copyright und Lizenzhinweis.

### 3. Farben und Design: `assets/css/base.css`

Die Grundwerte stehen in `assets/css/base.css` in `:root`. Für einen neuen Look reichen meist diese Variablen:

| Variable | Bedeutung | Standard |
| --- | --- | --- |
| `--bg` | Seitenhintergrund | `#04090f` |
| `--surface`, `--surface-2`, `--surface-3` | Karten und Flächen | dunkle Blautöne |
| `--cyan`, `--cyan-bright`, `--cyan-deep` | Hauptakzent | `#4cdcf6` / `#8cefff` / `#0aa8cc` |
| `--amber` | Hinweise, „Bald verfügbar“, Demo-Markierungen | `#ffb454` |
| `--green` | Status „läuft“ / „gesichert“ | `#58e3a4` |
| `--text`, `--text-soft`, `--muted` | Schriftfarben | helle Blau-/Grautöne |
| `--font-sans`, `--font-mono` | Schriftfamilien | Systemschriften (keine externen Downloads) |

Die Spielkacheln haben zusätzlich sechs eigene Farbvarianten (`.tone-1` bis `.tone-6`) in `assets/css/sections.css`. Die übrigen Dateien bauen darauf auf: `features.css` (Feature-Karten), `panel.css` (Panel-Vorschau), `sections.css` (VPS, Spiele, Zugang, FAQ, Footer, Rechtliches) und `responsive.css` (Animationen, Media Queries, Druck). Die Reihenfolge im HTML nicht ändern.

### 4. Impressum und Datenschutz

`impressum.html` und `datenschutz.html` sind leere Platzhalter im Seitendesign. Vor dem Livegang die Kommentare `<!-- Platzhalter: ... -->` durch die vollständigen Texte ersetzen. Es sind bewusst keine Firmen-, Adress- oder Kontaktdaten erfunden.

Rechtliche Hinweise sind keine Rechtsberatung; die endgültigen Texte sollte Vxlancity selbst prüfen bzw. prüfen lassen.

---

## Veröffentlichen

### GitHub Pages (Workflow liegt bereit)

Der Workflow `.github/workflows/pages.yml` ist enthalten. Er prüft zuerst, ob GitHub Pages im Repository auf **GitHub Actions** gestellt ist. Nur dann wird veröffentlicht; sonst endet der Lauf mit einem Hinweis und ohne Fehler.

**Wichtig für den aktuellen Stand:** Das Repository ist privat. Im GitHub-Free-Plan ist GitHub Pages für private Repositories nicht verfügbar (Stand: Dezember 2026). Damit der Workflow veröffentlichen kann, muss einer dieser Punkte erfüllt sein:

- Das Repository auf öffentlich stellen (**Settings → General → Danger Zone → Change visibility**), oder
- einen GitHub-Plan nutzen, der GitHub Pages für private Repositories enthält.

Danach einmalig:

1. Im Repository **Settings → Pages** öffnen.
2. Unter **Build and deployment → Source** die Option **GitHub Actions** wählen.
3. Auf `main` pushen oder unter **Actions → Website auf GitHub Pages veröffentlichen → Run workflow** manuell starten.

Die Seite läuft dann unter `https://vxlancity.github.io/VxPanel-Website/`. Alle Pfade sind relativ, damit das Projekt auch in einem Unterordner funktioniert. Ist Pages einmal aktiv, veröffentlicht jeder weitere Push auf `main` automatisch.

Für eine eigene Domain (z. B. `vxpanel.de`) unter **Settings → Pages → Custom domain** eintragen und beim Domain-Anbieter einrichten. Optional kann eine `CNAME`-Datei mit der Domain ins Repository.

### Netlify

`netlify.toml` ist enthalten. In Netlify das Repository verbinden (das geht auch mit privaten GitHub-Repositories), als Publish-Verzeichnis wird `.` genutzt, ein Build-Befehl ist nicht nötig.

### Vercel

`vercel.json` ist enthalten. In Vercel das Repository importieren (auch privat möglich); das Framework-Preset kann auf „Other“ stehen bleiben, Output-Verzeichnis ist das Projekt-Root.

### Andere Hoster

Den kompletten Ordner hochladen (ohne `.github`). Es gibt keine Server-Logik und keine Datenbank.

---

## Barrierefreiheit & Tempo

- Semantisches HTML, „Zum Inhalt springen“-Link, sichtbare Fokus-Stile.
- Mobile Navigation mit `aria-expanded`, Panel-Tabs mit Tastatursteuerung (Pfeiltasten, Pos1, Ende), Filter mit `aria-pressed`.
- FAQ ohne JavaScript nutzbar (`<details>`).
- Animationen werden bei `prefers-reduced-motion` abgeschaltet.
- Keine externen Schriften, Skripte, Bilder oder Tracker; nur lokale CSS-/JS-Dateien und zwei kleine SVGs.

---

## Lizenz & Credits

- © 2026 Vxlancity
- Lizenziert unter der **Apache License 2.0** – siehe [`LICENSE`](LICENSE). Die Lizenzdatei bleibt unverändert im Repository.
- Website und Design: **Made By Vxlancity** – <https://github.com/Vxlancity>
