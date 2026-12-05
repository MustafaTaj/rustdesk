# DAL Viewer website

A standalone static website for `viewer.dalseen.sa`. Source and output stay within `Website/`; the desktop app does not need to build it. No package install, external fonts, analytics, or server application is required. A small optional JavaScript file powers the homepage screenshot selector; page content and navigation work without it.

## Build and preview

From the repository root, with Python 3:

```sh
python3 Website/build.py
python3 -m http.server 4173 --bind 127.0.0.1 --directory Website/dist
```

Open http://127.0.0.1:4173. Stop the preview with Ctrl+C.

`build.py` contains the shared template, page content, and route definitions. `assets/style.css` contains the responsive styles and motion. `assets/site.js` switches between the two actual app captures. Animations respect reduced-motion preferences; decorative scroll reveals progressively enhance supported browsers. The logo is a local copy of the app's DAL logo. Generated `dist/` files are ignored by Git.

## Pages

See [URLS.md](URLS.md) for routes and their app entry points. The site includes a product homepage, downloads, changelog, help index, four help articles, and a custom 404 page. Corporate About and Privacy links continue to use the existing corporate website.

## Release content

No public installer URLs or verified release notes were supplied, so none are invented. Downloads show availability explicitly. Add actual published installers to `releases.json`, then rebuild. Each entry uses these fields:

```json
{
  "platform": "Windows",
  "version": "actual published version",
  "architecture": "x86_64",
  "url": "https://viewer.dalseen.sa/files/actual-installer.exe"
}
```

Supported platform labels are `Windows`, `macOS`, `Linux`, and `Android`. Use trusted HTTPS URLs. If hosting files locally, place them under `assets/` and use `/assets/...` URLs. Add verified release notes to the changelog content in `build.py` before announcing a release. No version numbers or release dates are inferred from the source repository.

## Deployment

Upload the **contents** of `dist/` to a static host for `viewer.dalseen.sa`. Configure HTTPS and directory index serving: `/help/mac` must resolve to `/help/mac/index.html`, and similarly for all route directories. A trailing-slash redirect is fine. Configure the host to serve `404.html` for missing paths with HTTP status 404; do not rewrite all missing routes to the homepage.

DNS and hosting have not been changed. The generated canonical URLs, robots.txt, and sitemap.xml already target `https://viewer.dalseen.sa`.

## Verification

The site was built and its internal links and local assets were checked. Representative pages were reviewed in a local browser. Modern Web Guidance informed responsive typography, semantic navigation, current-page indicators, and keyboard focus styles. Navigation remains visible and wraps on narrow screens without JavaScript. Help content should be reviewed against the supported operating-system versions before publication.

## Product screenshots

`assets/app-display.png` and `assets/app-settings.png` are actual captures of the local DAL Viewer macOS debug build. They show Display and General preferences, with no live access ID or password included. The homepage labels the captures and lets visitors switch between them. Refresh these captures when the app interface changes.

The hero uses `assets/app-home.png`, captured from the local app Home screen. The image-editing tool obscured the access ID and password; the caption explicitly identifies the redaction. Settings and Display captures remain in the secondary interactive showcase.
