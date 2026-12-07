# DAL Viewer website

A standalone static website for `viewer.dalseen.sa`. Source and output stay within `Website/`; the desktop app does not need to build it. No package install, external font service, analytics, or server application is required. The website works without JavaScript.

## Build and preview

From the repository root, with Python 3:

```sh
python3 Website/build.py
python3 -m http.server 4173 --bind 127.0.0.1 --directory Website/dist
```

Open http://127.0.0.1:4173. Stop the preview with Ctrl+C.

`build.py` contains the shared template, page content, and route definitions. `assets/style.css` contains the responsive styles and motion. The homepage uses short CSS entrance animations for the introduction, home screenshot, setup steps, and help section. Animations are disabled for reduced-motion preferences; no content depends on animation to become visible. The logo is a local copy of the app's DAL logo. Generated `dist/` files are ignored by Git.

## Pages

See [URLS.md](URLS.md) for routes and their app entry points. The site includes a product homepage, downloads, changelog, help index, four help articles, and a custom 404 page. Corporate About and Privacy links continue to use the existing corporate website.

## Release content

Downloads serve local copies of the 1.0.0 nightly installers from `/assets/downloads/`, with common installers shown first: Windows EXE, Apple silicon and Intel Mac DMGs, Ubuntu / Debian DEB, and the universal Android APK. Other architectures and package formats are available under native “More download options” disclosures, without JavaScript. Modern Web Guidance informed this simpler download flow. All 26 installers were downloaded from the upstream nightly release and verified against its published SHA-256 digests. The files total about 821 MiB and are copied into `dist/assets/downloads/` by the build. Deploy that directory with the site so customers download directly from the website. When updating builds, replace the local files and update `releases.json`, then rebuild. Release notes remain unpublished until verified notes are supplied. Each entry uses these fields:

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

`assets/app-display.png` and `assets/app-settings.png` are edited 1611 × 976 captures of the current local DAL Viewer macOS debug build, showing the new sidebar and card-based Display and General settings. No session access credentials are shown. The image editing tool removed the Codex cursor, glow, and purple AI control badge. The hero uses a fresh capture of the home screen; the app settings showcase has been removed. Refresh these captures when the app interface changes.

## Product positioning

DAL Viewer is a product of DAL SEEN for DAL SEEN customers who need technical support. Website copy describes customer support sessions and directs customers to the DAL SEEN support team for installation and connection instructions.

## Arabic

Arabic is the default at `/` and all unprefixed routes, including help articles and the 404 page. English pages live under `/en/`. Existing `/ar/` links remain available as aliases with canonical links to the default routes. The language switcher keeps the current page. Arabic uses right-to-left layout, localized image descriptions and screenshot captions, while app screenshots retain their original UI language. `ar.json` contains translations; `arabic.py` renders them from the shared page markup and rejects missing translations during the build. Both languages are included in the sitemap and alternate-language links. Modern Web Guidance informed RTL spacing and typography.

The hero image `assets/app-home-current.png` comes from a fresh local build of the current source, showing Devices, connection controls, This device, and Recent sessions. The image editing tool hid private device details for website use; the unedited capture is not included in the website.

Arabic pages use the locally bundled Tajawal font in regular, medium, and bold weights (`assets/fonts/Tajawal-*.ttf`), distributed under the SIL Open Font License in `assets/fonts/OFL-Tajawal.txt`.

Screenshot cleanup used the built-in imagegen tool with this prompt: remove only the purple AI control badge in the upper-left corner, fill with the surrounding title-bar background, and preserve the app interface and privacy redactions. Cleaned assets: `app-home-current.png`, `app-display.png`, `app-settings.png`, and the older `app-home.png`.

The homepage uses direct product descriptions and setup instructions, with a straight home screenshot, short entrance animations, and no app settings section, decorative badges, orbital lines, slogans, or update promotion. Modern Web Guidance informed the heading sizes and readable line wrapping.

The downloads page detects the browser platform locally and presents one primary download. Client Hints select architecture when available; Macs without chip information show an explicit chip selector. iOS has no installer and gets an availability message. Unknown devices and browsers without JavaScript retain the full list. Other installers are collapsed below a successful recommendation. CSS and download-script URLs include content hashes to refresh cached assets.
