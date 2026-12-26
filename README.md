# VxPanel – Website

Landingpage für **VxPanel**, das geplante Control Panel für Gameserver, Anwendungen und eigene Infrastruktur (VPS/Rootserver bei Bedarf).

Die Seite ist eine reine statische Website: **kein Build-Schritt, kein Framework, keine externen Schriften, keine CDNs, kein Tracking**. Sie lädt nur lokale Dateien und lässt sich überall hosten, wo statische Dateien ausgeliefert werden.

> **Stand:** Das Hauptpanel ist noch in Entwicklung. Die Website zeigt eine Vorschau. Alle Oberflächen, Spiele, Konfigurationen und Zahlen auf der Seite sind klar als Beispiele bzw. Demo-Daten gekennzeichnet.

---

## Aufbau

```text
.
├── index.html                 Startseite (Hero, Funktionen, Panel-Vorschau, VPS, Spiele, Zugang, FAQ)
├── impressum.html             Impressum (§ 5 DDG), Stand Dezember 2026
├── datenschutz.html           Datenschutzerklärung, Stand Dezember 2026
├── agb.html                   AGB-Entwurf, Stand Dezember 2026 (vor dem Livegang prüfen lassen)
├── assets/
│   ├── css/
│   │   ├── base.css           Grundwerte/Farben (:root), Header, Hero, Ticker
│   │   ├── features.css       Feature-Bento
│   │   ├── panel.css          Panel-Vorschau
│   │   ├── sections.css       VPS, Spiele, Zugang, FAQ, Footer, Rechtliches
│   │   └── responsive.css     Animationen, Media Queries, reduzierte Bewegung, Druck
│   ├── js/site-data.js        zentrale Inhalte: Links, Spiele, VPS-Beispiele
│   ├── js/app.js              Navigation, Filter, Tabs, Links, Scroll-Animationen
│   └── img/                   Logo-Marke, Favicon (SVG + PNG) und Apple-Touch-Icon
├── .github/workflows/pages.yml  automatische Veröffentlichung auf GitHub Pages
├── netlify.toml               Konfiguration für Netlify (Header, Cache)
├── vercel.json                Konfiguration für Vercel (Header, Cache)
├── LICENSE                    Apache License 2.0 (unverändert)
└── README.md
```

Jede Seite enthält oben in der Statusleiste und unten im Footer die Watermark **„Made By Vxlancity“** mit Link auf <https://github.com/Vxlancity>. Im Footer jeder Seite stehen außerdem **Impressum**, **Datenschutz** und **AGB** – auf dem Handy ohne Aufklappmenü, also mit einem Klick erreichbar.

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
  - Solange ein Feld leer (`""`) ist, bleibt der zugehörige Bereich als **„Bald verfügbar“** markiert und die Buttons in den Zugangs-Karten sind deaktiviert. Sobald du eine Adresse einträgst, werden die Buttons automatisch aktiv und öffnen den Link in einem neuen Tab. Das gilt auch für den „Panel-Login“-Button im Header.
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
- **Footer:** Links, Copyright und Lizenzhinweis. Der Footer ist auf allen vier Seiten gleich aufgebaut. Wenn du dort etwas änderst, ziehe die Änderung auf `impressum.html`, `datenschutz.html` und `agb.html` nach.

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

### 4. Rechtliches: `impressum.html`, `datenschutz.html`, `agb.html`

- **`impressum.html`** enthält die Angaben gemäß § 5 DDG (Andrew Bressel, Hauptstraße 68, 29559 Wieren, Deutschland, E-Mail bresselandrew61@gmail.com), die Verantwortlichkeit für den Inhalt, Haftungsausschlüsse und das Urheberrecht.
- **`datenschutz.html`** beschreibt ehrlich, was tatsächlich passiert: Hosting über GitHub Pages (oder Netlify/Vercel, falls du umstellst), Server-Logfiles, Systemschriften ohne externe requests, keine Cookies, kein Tracking, kein Cookie-Banner. Wenn du einen Hoster wechselst, musst du den Abschnitt „Hosting und Server-Logfiles“ anpassen.
- **`agb.html`** ist ein **Entwurf** (Stand Dezember 2026) und oben sowie unten klar als solcher gekennzeichnet. Preise, Laufzeiten und Zahlungsarten sind noch nicht fest und müssen vor dem Livegang ergänzt und rechtlich geprüft werden.

Wenn du das Panel live schaltest (Login, Discord, Bestellungen, Zahlungen), müssen Datenschutzerklärung und AGB erweitert werden (z. B. Konto-, Bestell- und Zahlungsdaten, Zahlungsdienstleister). Das ist keine Rechtsberatung.

### 5. Favicon und Apple-Touch-Icon

- `assets/img/favicon.svg` – modernes Tab-Icon.
- `assets/img/favicon-32.png` – PNG-Fallback (32 × 32).
- `assets/img/apple-touch-icon.png` – Icon für iOS-Homescreens (180 × 180, volle Fläche ohne Transparenz).

Alle drei sind eigene, aus dem Logo abgeleitete Dateien und in allen vier HTML-Seiten eingebunden.

---

## Veröffentlichen

### GitHub Pages (Workflow liegt bereit)

Der Workflow `.github/workflows/pages.yml` ist enthalten. Er prüft zuerst, ob GitHub Pages im Repository auf **GitHub Actions** gestellt ist. Nur dann wird veröffentlicht; sonst endet der Lauf mit einem Hinweis und ohne Fehler.

GitHub Pages ist im GitHub-Free-Plan nur für **öffentliche** Repositories verfügbar. Das Repository muss also öffentlich sein (oder du nutzt einen Plan, der Pages für private Repositories enthält).

Danach einmalig:

1. Im Repository **Settings → Pages** öffnen.
2. Unter **Build and deployment → Source** die Option **GitHub Actions** wählen.
3. Auf `main` pushen oder unter **Actions → Website auf GitHub Pages veröffentlichen → Run workflow** manuell starten.

Die Seite läuft dann unter `https://vxlancity.github.io/VxPanel-Website/`. Alle Pfade sind relativ, damit das Projekt auch in einem Unterordner funktioniert. Ist Pages einmal aktiv, veröffentlicht jeder weitere Push auf `main` automatisch.

**HTTPS:** GitHub Pages liefert die Seite automatisch über HTTPS aus und leitet HTTP auf HTTPS um. Sobald du eine **eigene Domain** oder einen **eigenen Hoster** nutzt, musst du dort ein SSL-Zertifikat aktivieren und HTTPS erzwingen (z. B. „Force HTTPS“ bei Netlify, „HTTPS Only“ bzw. Redirect bei Vercel). Trage die Domain unter **Settings → Pages → Custom domain** ein und richte sie beim Domain-Anbieter ein.

### Netlify

`netlify.toml` ist enthalten. In Netlify das Repository verbinden (das geht auch mit privaten GitHub-Repositories), als Publish-Verzeichnis wird `.` genutzt, ein Build-Befehl ist nicht nötig. Netlify liefert HTTPS automatisch; die Option **Force HTTPS** kannst du zusätzlich aktivieren.

### Vercel

`vercel.json` ist enthalten. In Vercel das Repository importieren (auch privat möglich); das Framework-Preset kann auf „Other“ stehen bleiben, Output-Verzeichnis ist das Projekt-Root. Vercel liefert HTTPS automatisch.

### Sicherheits- und Cache-Header

`netlify.toml` und `vercel.json` setzen für alle Seiten:

- `Content-Security-Policy` (nur eigene Quellen, keine externen Skripte, Schriften oder Bilder),
- `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Referrer-Policy: strict-origin-when-cross-origin`, `Permissions-Policy`,
- `Strict-Transport-Security` (HSTS) und `Cross-Origin-Opener-Policy`,
- `Cache-Control: no-cache` für HTML, damit Änderungen sofort ankommen, und längere Cache-Zeiten für `/assets/` (`max-age=3600`, Bilder `max-age=86400`).

**GitHub Pages erlaubt keine eigenen Header.** Dort gelten die Vorgaben von GitHub; CSP, HSTS und eigene Cache-Regeln sind nur bei Netlify, Vercel oder einem eigenen Server möglich.

### Auftragsverarbeitung (AVV)

- **GitHub Pages:** GitHub bietet das *Data Processing Addendum (GitHub-DPA)* für die Auftragsverarbeitung an. Es gilt für GitHub-Konten und deckt auch GitHub Pages ab. Zeichne es ab bzw. akzeptiere es über dein GitHub-Konto und bewahre es auf.
- **Netlify / Vercel:** Auch dort gibt es ein Data Processing Addendum; schließe es im jeweiligen Konto ab.
- **Eigener Webhoster:** Schließe vor dem Livegang einen Vertrag zur Auftragsverarbeitung nach Art. 28 DSGVO (AVV) mit dem Hoster ab. Ohne AVV darfst du dort keine personenbezogenen Daten (auch keine IP-Adressen in Logfiles) verarbeiten lassen.

Das ist keine Rechtsberatung; prüfe den AVV im Zweifel mit einem Anwalt oder einer Verbraucherzentrale.

### Andere Hoster

Den kompletten Ordner hochladen (ohne `.github`). Es gibt keine Server-Logik und keine Datenbank.

---

## Datenschutz & externe Anfragen

Die Seite erzeugt **keine externen Netzwerkanfragen**. Es gibt keine Google Fonts, kein Google Analytics, keine CDNs und keine Karten-Dienste. Schriften sind Systemschriften; Logos, Icons und Favicons liegen als lokale Dateien im Repo. Das kann im Browser unter Entwicklertools → Netzwerk geprüft werden: Alle Anfragen gehen an die eigene Domain.

Es werden **keine Cookies** gesetzt – deshalb gibt es auch keinen Cookie-Banner.

---

## Barrierefreiheit & Tempo

- Semantisches HTML, „Zum Inhalt springen“-Link, sichtbare Fokus-Stile.
- Mobile Navigation mit `aria-expanded`, Panel-Tabs mit Tastatursteuerung (Pfeiltasten, Pos1, Ende), Filter mit `aria-pressed`.
- FAQ ohne JavaScript nutzbar (`<details>`).
- Animationen werden bei `prefers-reduced-motion` abgeschaltet.
- Keine externen Schriften, Skripte, Bilder oder Tracker; nur lokale CSS-/JS-Dateien und kleine SVGs/PNGs.

---

## Lizenz & Credits

- © 2026 Vxlancity
- Lizenziert unter der **Apache License 2.0** – siehe [`LICENSE`](LICENSE). Die Lizenzdatei bleibt unverändert im Repository.
- Website und Design: **Made By Vxlancity** – <https://github.com/Vxlancity>
