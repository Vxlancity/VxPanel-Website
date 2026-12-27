# VxPanel – Website

Product website for **VxPanel**, a free, self-hosted control panel for game servers.
The website is a pure static site: **no build step, no framework, no external fonts, no CDNs, no tracking**. It only loads local files.

> **Status:** VxPanel is in development and nothing is finished yet. The first release focuses on users, roles and team permissions. The website reflects that status: the install command is marked as **coming soon**, and there are no claims about dates or features that do not exist yet.

Live site: <https://vxlancity.github.io/VxPanel-Website/>

---

## Structure

```text
.
├── index.html                 Landing page (hero + release pass, ticker, features, install, roadmap, license, FAQ)
├── license.html               The VxPanel License 1.0 (styled page)
├── impressum.html             Impressum (§ 5 DDG), last updated December 2026
├── datenschutz.html           Privacy Policy, last updated December 2026
├── agb.html                   Terms of Use (AGB), last updated December 2026
├── install.sh                 Installer script (in the repo, not linked on the site yet)
├── assets/
│   ├── css/
│   │   ├── base.css           Tokens (:root), fonts, reset, badges, buttons, header, footer, reveal, legal and license pages
│   │   ├── sections.css       Hero, release pass, ticker, bento features, install card, roadmap, license section, FAQ
│   │   └── responsive.css     Media queries, reduced motion, print
│   ├── fonts/                 Space Grotesk and JetBrains Mono (woff2, latin) + OFL texts
│   ├── js/app.js              Navigation, header state, scrollspy and scroll reveal
│   └── img/                   Logo mark, favicon (SVG + PNG) and Apple touch icon
├── .github/workflows/pages.yml  Automatic deploy to GitHub Pages
├── netlify.toml               Netlify config (headers, cache)
├── vercel.json                Vercel config (headers, cache)
├── LICENSE                    VxPanel License 1.0
└── README.md
```

Every page has the same header and footer. The footer links **Impressum**, **Privacy Policy** and **Terms of Use** on every page. All internal paths are relative, so the site also works in a subfolder.

The HTML files load the stylesheets and script with a version query (`assets/css/base.css?v=5`). Bump this number on every page when you change CSS or JS, so browsers and the GitHub Pages cache fetch the new files.

---

## Run locally

```bash
python3 -m http.server 4173
```

Then open <http://localhost:4173>. Any other static file server works too.

---

## Install command: coming soon

VxPanel has not been released yet, so the site shows **no install command**. The install section (`id="install"` on `index.html`) explains that the command is coming soon and links to the roadmap.

When the first release is ready:

1. Publish the panel repository (`https://github.com/Vxlancity/VxPanel.git`, branch `main` by default).
2. Replace the content of the `.soon-card` block in `#install` with the install command and a copy button (or a link to the repository).
3. Update the header button, the hero, the release pass (`.pass`), the FAQ answers about installing and supported systems, and the status wording from “In development” to the new state.
4. Update the “Last updated” date on the legal pages if their content changes.

`install.sh` is already in the repository and is deployed with the site, but nothing on the website links to it yet.

What the script does (for later):

1. Checks that it runs as root on Linux with Ubuntu 22.04/24.04 LTS or Debian 11/12/13.
2. Installs missing packages (`git`, `curl`) with `apt-get`.
3. Clones the VxPanel panel repository into `/opt/vxpanel`.
4. Runs `setup.sh` or `install.sh` from the panel repository if it ships one. The panel setup reads its input from the terminal (`/dev/tty`), so interactive prompts work even when the installer is started through `curl … | bash`.

Until the panel repository is public, the script stops with a clear message. Options: `--dir DIR`, `--branch NAME`, `--repo URL`, `--skip-deps`, `--help`. Test the syntax with `bash -n install.sh`.

---

## Editing content

### Landing page: `index.html`

All texts are written directly in the HTML, in clearly marked sections:

- **Hero**: top meta line (`.hero-top`), oversized claim (`.hero-title`), intro, buttons, fact list (`.hero-facts`) and the lime release pass (`.pass`, right side) with the v1.0 scope.
- **Ticker**: decorative, slowly scrolling band of scope words. It is `aria-hidden="true"`; the list is duplicated so the loop is seamless. Keep both copies identical.
- **Features** (`#features`): a 12-column bento grid (`.bento`): users, roles and teams (first release, with a small ledger), game servers, files, configs and backups (planned), plus a lime teaser tile that links to the roadmap.
- **Install** (`#install`): “Nothing to install just yet” copy and the `.soon-card` with “Coming soon”, a status row (`.soon-meta`) and the target systems.
- **Roadmap** (`#roadmap`): sticky intro plus a release ledger (`.rel--now` for v1.0, `.rel` for the planned steps).
- **License** (`#license`): three license points, the licence key reservation (`.legal-note`) and a link to `license.html`.
- **FAQ** (`#faq`): one `<details>` block per question, styled as cards.

Every landing section starts with a `.rail` (index, name, short note) and a `.section-title` (with `.accent` spans in lime).

If you change the header or footer in `index.html`, copy the same change to `license.html`, `impressum.html`, `datenschutz.html` and `agb.html`. The oversized “VxPanel” wordmark at the bottom of the footer is generated in CSS (`.site-footer::after` in `base.css`), so it appears on every page without extra markup.

### Colors and fonts: `assets/css/base.css`

All tokens are in `:root`:

| Variable | Meaning | Default |
| --- | --- | --- |
| `--bg`, `--bg-deep`, `--bg-footer` | Page and section backgrounds | `#0a0d0c` / `#070908` / `#060807` |
| `--surface`, `--surface-2` | Cards and panels | `#101512` / `#151b17` |
| `--line`, `--line-strong`, `--line-bright` | Borders | off-white at 9 % / 17 % / 32 % |
| `--text`, `--text-soft`, `--muted`, `--dim` | Text colors | `#f2f5ee` / `#b9c2b5` / `#8d988a` / `#758074` |
| `--accent`, `--accent-strong`, `--accent-soft`, `--accent-line` | Lime accent and tints | `#c8f169` / `#d9fb8f` / 10 % / 36 % |
| `--radius-sm`, `--radius`, `--radius-lg`, `--radius-pill` | Corner radii | 10 / 16 / 24 / 999 px |
| `--font-sans`, `--font-mono` | Font families | Space Grotesk, JetBrains Mono (local files) |

The look is dark, editorial and technical with one lime accent: near-black green surfaces, a giant Space Grotesk claim with a lime second line, a solid lime release pass, a faint dot grid and glow behind the hero, mono section rails, pill buttons, rounded panels, a slow scope ticker and an outlined footer wordmark. No blue or cyan tones are used.

### License: `LICENSE`, `license.html`

`LICENSE` holds the canonical **VxPanel License 1.0** text. `license.html` shows the same text as a styled page with a short summary. Section 7 (“Licence key”) records that VxPanel stays free of charge and that a licence key system may be added later, only for security and fairness; the landing page (`#license` and FAQ) repeats this in short. If you change the license, update both files, bump the version and date, and check the FAQ and footer references.

### Legal pages

- `impressum.html` – information pursuant to § 5 DDG: Andrew Bressel, Hauptstraße 68, 29559 Wieren, Germany, email bresselandrew61@gmail.com, plus liability and copyright notes.
- `datenschutz.html` – describes what actually happens: hosting with GitHub Pages, server log files, no cookies, no tracking, local fonts, email contact via Google, rights under the GDPR.
- `agb.html` – terms for the website and the free software. The site sells nothing; the VxPanel License governs the software.

If you change the hoster or add features that process personal data (accounts, payments, analytics), update the privacy policy and terms before you ship. This is not legal advice.

### Fonts

Space Grotesk (text and headings) and JetBrains Mono (labels, numbers, code) are bundled as local `woff2` files (latin subset, variable fonts) in `assets/fonts/`. Both are licensed under the SIL Open Font License 1.1; the licence texts are `assets/fonts/SpaceGrotesk-OFL.txt` and `assets/fonts/JetBrainsMono-OFL.txt`. The page loads no fonts from Google or other third parties. `index.html` preloads the Space Grotesk file.

### Icons

- `assets/img/logo-mark.svg` – brand mark used in header and footer.
- `assets/img/favicon.svg` and `favicon-32.png` – tab icon.
- `assets/img/apple-touch-icon.png` – iOS home screen icon (180 × 180, opaque).

All icons are original files derived from the VxPanel mark. The inline SVG sprite in each page holds the small interface icons (`<use href="#i-...">`).

---

## Deploying

### GitHub Pages (current setup)

The repository is public and GitHub Pages is set to **GitHub Actions**. The workflow `.github/workflows/pages.yml` runs on every push to `main` and deploys the repository root to <https://vxlancity.github.io/VxPanel-Website/>.

You can also start it manually: **Actions → Website auf GitHub Pages veröffentlichen → Run workflow**. If Pages is ever switched off, set **Settings → Pages → Source** back to **GitHub Actions**.

Because the whole repository root is deployed, `install.sh` is technically reachable at `/install.sh`, but the website does not link to it yet.

**Custom domain / other hoster:** GitHub Pages provides HTTPS automatically. If you add a custom domain, set it under **Settings → Pages → Custom domain** and enable **Enforce HTTPS**. On Netlify or Vercel, enable HTTPS and **Force HTTPS**.

### Netlify and Vercel

`netlify.toml` and `vercel.json` deploy the repository root without a build step. Both set:

- `Content-Security-Policy` (own sources only),
- `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Referrer-Policy: strict-origin-when-cross-origin`, `Permissions-Policy`,
- `Strict-Transport-Security` (HSTS) and `Cross-Origin-Opener-Policy`,
- `Cache-Control: no-cache` for HTML pages and longer cache times for `/assets/`.

**GitHub Pages does not allow custom headers.** CSP, HSTS and custom cache rules only apply on Netlify, Vercel or your own server.

### Data processing agreements (AVV / DPA)

- **GitHub Pages:** GitHub’s privacy statement and terms of service apply to GitHub Pages, including public repositories on free accounts. GitHub offers a *Data Processing Addendum (GitHub-DPA)* for its enterprise offerings (Enterprise Cloud, Enterprise, Teams, Copilot); for a public Pages site, no separate acceptance step is required.
- **Netlify / Vercel:** each offers its own Data Processing Addendum; accept it in the respective account.
- **Own hoster:** sign a data processing agreement under Art. 28 GDPR before going live.

---

## Privacy & external requests

The site makes **no external network requests**: no Google Fonts, no analytics, no CDNs, no maps. Fonts, icons and images are local files. You can verify this in the browser dev tools under Network: every request goes to your own domain.

The site sets **no cookies** and stores nothing in local storage, so there is no cookie banner.

---

## Accessibility & performance

- Semantic HTML, a skip link on every page and visible focus styles.
- Mobile navigation with `aria-expanded`, `aria-controls`, Escape to close and click-outside to close.
- Scrollspy marks the section in the main navigation with `.is-active` and `aria-current="location"` (landing page only) and clears it in the hero.
- FAQ uses native `<details>` elements and works without JavaScript.
- The ticker is decorative and hidden from screen readers. Animations (status pulse, caret blink, ticker, reveal, FAQ fade) are disabled with `prefers-reduced-motion`; a print stylesheet is included.
- No external resources; only local CSS, JS, two preloaded font files and small images. No images or screenshots of the panel are embedded.

---

## License & credits

- © 2026 Vxlancity (Andrew Bressel)
- VxPanel software and this website are provided under the **VxPanel License 1.0** – see [`LICENSE`](LICENSE) and the [license page](https://vxlancity.github.io/VxPanel-Website/license.html).
- Website and design: **Made by Vxlancity** – <https://github.com/Vxlancity>
