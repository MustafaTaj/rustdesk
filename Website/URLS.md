# DAL Viewer website URL tracker

The product website will be built in this directory. All routes below are implemented locally. Deployment to viewer.dalseen.sa is pending.

## Product website routes

The homepage at https://viewer.dalseen.sa/ is also built locally. Downloads serve the nightly installers from the website’s own `/assets/downloads/` directory. The changelog remains empty until verified release notes are supplied.

| URL | Purpose | App entry points | Status |
| --- | --- | --- | --- |
| https://viewer.dalseen.sa/download | Product downloads | Desktop download card, mobile update banner, legacy download card | Built locally; not deployed |
| https://viewer.dalseen.sa/changelog | Release notes | Desktop update card | Built locally; not deployed |
| https://viewer.dalseen.sa/help | Help index | Remote message-box documentation link | Built locally; not deployed |
| https://viewer.dalseen.sa/help/mac | macOS permission instructions | Desktop permission cards, legacy permission help | Built locally; not deployed |
| https://viewer.dalseen.sa/help/linux | Linux / X11 and Wayland troubleshooting | Desktop help cards, native connection errors, legacy help, remote message-box help | Built locally; not deployed |
| https://viewer.dalseen.sa/help/login | Linux login-screen troubleshooting | Desktop help cards, native connection errors | Built locally; not deployed |
| https://viewer.dalseen.sa/help/keyboard | Wayland keyboard troubleshooting | Remote-session keyboard help | Built locally; not deployed |

## Existing corporate website destinations

These are app destinations on the corporate website, not pages to build here.

| URL | Purpose |
| --- | --- |
| https://platform.dalseen.sa/ar/about | About / Website links; visible domain: dalseen.sa |
| https://platform.dalseen.sa/ar/ | Powered by DAL Viewer footer |
| https://platform.dalseen.sa/ar/legal#privacy | Privacy Statement and installer privacy links |

## Removed links

The public-server setup hint and its Pricing / server setup links were removed from the current desktop and legacy interfaces. No replacement page is needed.

## Arabic routes

The product routes above now serve Arabic by default. English equivalents live under `/en` (homepage: `/en/`). Existing `/ar` routes remain Arabic aliases. Language links preserve the current page; `/404.html` is Arabic and `/en/404.html` is English. These routes are built locally and are not deployed.
