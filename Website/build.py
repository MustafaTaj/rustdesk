"""Build the dependency-free DAL Viewer website into dist/."""
from pathlib import Path
from html import escape
import json
import shutil
import hashlib

ROOT = Path(__file__).resolve().parent
OUT = ROOT / 'dist'
STYLE_VERSION = hashlib.sha256((ROOT/'assets/style.css').read_bytes()).hexdigest()[:12]
DOWNLOAD_VERSION = hashlib.sha256((ROOT/'assets/download.js').read_bytes()).hexdigest()[:12]

TOPICS = [
    ('mac', 'macOS permissions', 'Give DAL Viewer permission to share your screen and control input.', 'macOS'),
    ('linux', 'Linux & X11', 'Understand your display session and get screen sharing working.', 'Linux'),
    ('login', 'Linux login screen', 'Connect when a Linux computer is at its sign-in screen.', 'Linux'),
    ('keyboard', 'Wayland keyboard input', 'Understand the consent prompt before allowing remote typing.', 'Wayland'),
]

def link(url, label, cls=''):
    return f'<a class="{cls}" href="{url}">{label}</a>'

def cards():
    return '<div class="topic-grid">' + ''.join(f'<a class="topic" href="/help/{slug}"><span class="eyebrow">{tag}</span><h3>{title}</h3><p>{desc}</p><span class="text-link">Read guide</span></a>' for slug, title, desc, tag in TOPICS) + '</div>'

def banner(kicker, title, description):
    return f'<div class="page-heading"><span class="eyebrow">{kicker}</span><h1>{title}</h1><p class="lead">{description}</p></div>'

def layout(path, title, description, body):
    active = '/help' if path.startswith('/help') else path
    nav = ''.join(f'<a href="{url}"'+(' aria-current="page"' if active == url else '')+f'>{label}</a>' for url,label in [('/', 'Overview'),('/download','Downloads'),('/changelog','Changelog'),('/help','Help center')])
    return f'''<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><meta name="description" content="{escape(description, quote=True)}"><meta name="theme-color" content="#106f63"><title>{escape(title)} · DAL Viewer</title><link rel="icon" href="/assets/logo.svg" type="image/svg+xml"><link rel="stylesheet" href="/assets/style.css?v={STYLE_VERSION}"><link rel="canonical" href="https://viewer.dalseen.sa{path}"><link rel="alternate" hreflang="en" href="https://viewer.dalseen.sa{path}"><link rel="alternate" hreflang="ar" href="https://viewer.dalseen.sa{'/ar/' if path == '/' else '/ar/404.html' if path == '/404' else '/ar' + path}"></head>
<body><a class="skip" href="#main">Skip to content</a><header><div class="shell header-inner"><a class="brand" href="/" aria-label="DAL Viewer home"><img src="/assets/logo.svg" alt="" width="34" height="36"><span>DAL <b>Viewer</b></span></a><nav aria-label="Main navigation">{nav}</nav><a class="language-switch" href="{'/ar/' if path == '/' else '/ar/404.html' if path == '/404' else '/ar' + path}" lang="ar" hreflang="ar">العربية</a><a class="company" href="https://platform.dalseen.sa/ar/">By DAL SEEN</a></div></header><main id="main" class="shell">{body}</main><footer><div class="shell footer-inner"><div><a class="brand" href="/">DAL <b>Viewer</b></a><p>Remote support for our customers.</p></div><div class="footer-links"><a href="https://platform.dalseen.sa/ar/about">About DAL SEEN</a><a href="https://platform.dalseen.sa/ar/legal#privacy">Privacy</a><a href="/help">Help center</a><span>A product of DAL SEEN</span></div></div></footer></body></html>'''

home = '''<section class="product-hero"><div class="hero-copy"><span class="eyebrow">DAL VIEWER / CUSTOMER SUPPORT</span><h1>Remote support for DAL SEEN customers</h1><p class="lead">Share your screen with the DAL SEEN support team to get help with a technical issue.</p><div class="actions"><a class="button" href="/download">Download for support</a><a class="quiet-link" href="/help">Setup guides</a></div></div><div class="hero-visual"><figure class="product-shot"><img src="/assets/app-home-current.png?v=2" width="1611" height="976" fetchpriority="high" alt="DAL Viewer home screen with connection controls; access details hidden"><figcaption>DAL Viewer · Home screen · Access details hidden</figcaption></figure></div></section><section class="getting-started"><div><h2>Start a support session</h2><a class="button secondary" href="/download">Downloads</a></div><ol class="steps"><li><span>Install DAL Viewer</span><p>Use the download or installer provided by our support team for your computer.</p></li><li><span>Check permissions</span><p>Open the app and review the screen-sharing and input permissions needed for support.</p></li><li><span>Start your support session</span><p>Follow your support contact’s instructions to connect and approve the session.</p></li></ol></section><section class="section help-section"><div class="section-top"><div><h2>Setup guides</h2></div><a class="text-link" href="/help">All setup guides</a></div>''' + cards() + '''</section>'''

releases = json.loads((ROOT / 'releases.json').read_text())
platforms = [('Windows','Windows desktop'),('macOS','Mac computers'),('Linux','Linux desktop'),('Android','Android devices')]
downloads = '<div class="download-page">' + banner('GET THE APP', 'Download DAL Viewer', 'Choose your device below. Download the app, open it, and follow your support contact’s instructions.')
if not releases:
    downloads += '<div class="notice"><strong>Downloads are not available yet.</strong><p>No public installers have been published on this website. Contact our support team for the installer and setup instructions for your device.</p></div>'
downloads += '''<section class="recommended-download" hidden aria-labelledby="recommended-title"><div class="recommendation-copy"><span class="eyebrow">FOR YOUR DEVICE</span><h2 id="recommended-title"></h2><p id="recommended-description"></p></div><div class="recommendation-action"><label class="chip-choice" hidden>Mac chip<select id="download-chip"><option value="aarch64">Apple silicon (M-series)</option><option value="x86_64">Intel</option></select></label><a id="recommended-link" class="button" hidden></a><p id="recommended-note" class="quiet"></p></div></section><details class="all-downloads" open><summary>Downloads for other devices and versions</summary><div class="download-grid download-picker">'''
primary_downloads = {
    'Windows': [('-x86_64.exe', 'Download for Windows')],
    'macOS': [('-aarch64.dmg', 'Download for Apple silicon'), ('-x86_64.dmg', 'Download for Intel Mac')],
    'Linux': [('-x86_64.deb', 'Download for Ubuntu / Debian')],
    'Android': [('-universal-signed.apk', 'Download for Android')],
}
download_hints = {
    'Windows': 'For most Windows computers.',
    'macOS': 'Find your chip in Apple menu → About This Mac.',
    'Linux': 'Ubuntu / Debian on Intel or AMD computers.',
    'Android': 'One download for Android phones and tablets.',
}
platform_icons = {
    'Windows': '<path d="M3 4h8v8H3zm10 0h8v8h-8zM3 14h8v8H3zm10 0h8v8h-8z" fill="currentColor" stroke="none"/>',
    'macOS': '<rect x="4" y="3" width="16" height="13" rx="2"/><path d="M2 20h20l-2-4H4z"/>',
    'Linux': '<rect x="3" y="4" width="18" height="16" rx="3"/><path d="m7 9 3 3-3 3m6 0h4"/>',
    'Android': '<rect x="6" y="2" width="12" height="20" rx="3"/><path d="M10 5h4m-3 14h2"/>',
}
for platform, description in platforms:
    items = [x for x in releases if x['platform'] == platform]
    icon = f'<svg viewBox="0 0 24 24" width="28" height="28" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">{platform_icons[platform]}</svg>'
    downloads += f'<section class="download-card" data-platform="{platform}"><div class="download-card-heading"><span class="platform-icon">{icon}</span><h2>{platform}</h2></div>'
    if items:
        downloads += f'<p class="download-hint">{escape(download_hints[platform])}</p>'
        downloads += '<div class="download-actions">'
        primary_urls = set()
        for suffix, label in primary_downloads[platform]:
            for item in items:
                if item['url'].endswith(suffix):
                    primary_urls.add(item['url'])
                    detail = 'M1, M2, M3, M4…' if suffix == '-aarch64.dmg' else 'Intel' if suffix == '-x86_64.dmg' else '64-bit · EXE' if platform == 'Windows' else '64-bit · DEB' if platform == 'Linux' else 'Universal · APK'
                    downloads += '<div class="download-choice">' + link(escape(item['url'], quote=True), label, 'button') + f'<span class="download-format" dir="ltr">{detail}</span></div>'
        downloads += '</div>'
        other_items = [item for item in items if item['url'] not in primary_urls]
        if other_items:
            downloads += '<details class="download-options"><summary>More download options</summary><ul>'
            for item in other_items:
                downloads += '<li>' + link(escape(item['url'], quote=True), f'Download {escape(item["architecture"])}') + '</li>'
            downloads += '</ul></details>'
    else:
        downloads += '<span class="availability">Awaiting release</span>'
    downloads += '</section>'
downloads += f'</div></details><script src="/assets/download.js?v={DOWNLOAD_VERSION}" defer></script><section class="section"><h2>Before you connect</h2><div class="two-col"><div><h3>Using a managed installation?</h3><p>Use the installer and connection settings provided by your support contact. Share session access details only with your verified support contact.</p></div><div><h3>Check your permissions</h3><p>macOS permissions and Linux display sessions can affect screen sharing and keyboard control.</p><a class="text-link" href="/help">Read the setup guides</a></div></div></section>'
changelog = banner('RELEASE NOTES', 'Changelog', 'Product updates, improvements, and fixes for DAL Viewer.') + '<section class="empty-state"><span class="eyebrow">NO RELEASES PUBLISHED</span><h2>Release notes are not available yet.</h2><p>Verified release notes will appear here alongside published DAL Viewer builds.</p><a class="button secondary" href="/download">View downloads</a></section>'
help_index = banner('HELP CENTER', 'Help center', 'Setup instructions for screen sharing, permissions, and keyboard input.') + cards() + '<section class="cta"><div><h2>Contact support</h2><p>Contact our support team with the error message, app version, and operating system. Keep passwords and access codes out of support reports.</p></div><a class="button secondary" href="https://platform.dalseen.sa/ar/about">About DAL SEEN</a></section>'
articles = {
'mac': ('Enable the permissions your session needs.', '''<p>On the Mac you want to access, open DAL Viewer and follow any permission prompts. Permission is granted on that Mac, not on the computer connecting to it.</p><h2>Allow screen sharing</h2><ol><li>Open <strong>System Settings → Privacy &amp; Security</strong>.</li><li>Find <strong>Screen Recording</strong> or <strong>Screen &amp; System Audio Recording</strong>, depending on your macOS version.</li><li>Enable DAL Viewer. If macOS requests it, quit and reopen the app.</li></ol><h2>Allow keyboard and mouse control</h2><p>In <strong>Privacy &amp; Security → Accessibility</strong>, enable DAL Viewer. If the app requests Input Monitoring, review and grant that permission there too.</p><h2>If the screen is still blank</h2><p>Confirm you enabled the installed copy of DAL Viewer. Reopen the app and reconnect. On a managed Mac, your administrator may need to approve these permissions.</p>'''),
'linux': ('Check the session on the remote Linux computer.', '''<p>Linux desktops can use X11 or Wayland. Display capture and remote input depend on the desktop environment and session type.</p><h2>Find your session type</h2><p>Run this in a terminal on the remote computer, inside its desktop session:</p><pre><code>echo "$XDG_SESSION_TYPE"</code></pre><p>The result is usually <code>x11</code> or <code>wayland</code>. An empty result does not identify the session; check your desktop’s settings.</p><h2>If DAL Viewer reports “X11 required”</h2><ol><li>Save your work before signing out.</li><li>At the Linux sign-in screen, open the session selector. It may be a gear icon.</li><li>Choose an X11 session, such as <strong>GNOME on Xorg</strong> or <strong>Plasma (X11)</strong>, if available.</li><li>Sign in and retry the connection.</li></ol><p>Session names and availability vary by distribution. Ask your administrator if X11 is not offered.</p><h2>When using Wayland</h2><p>If a screen-sharing prompt appears, choose the display you want to share and approve the request locally. Some setups require a person at the remote computer to complete this step.</p><div class="notice"><strong>Keyboard input has a separate consent prompt.</strong><p>Read the <a href="/help/keyboard">Wayland keyboard guide</a> before enabling remote typing.</p></div>'''),
'login': ('Understand access before a Linux user signs in.', '''<p>A Linux sign-in screen is a separate environment from the user’s desktop. A successful connection after sign-in does not guarantee access to the login screen.</p><h2>“Login screen using Wayland is not supported”</h2><p>When DAL Viewer shows this error, that login screen cannot be accessed through the current Wayland setup. Retrying the same connection does not change the display session.</p><h2>Get back to a desktop session</h2><ol><li>Have someone sign in locally on the remote computer.</li><li>Choose an X11 desktop session if the app requires it.</li><li>Open DAL Viewer and reconnect.</li></ol><h2>Need access before sign-in?</h2><p>Ask your Linux administrator to review the display manager, session configuration, and DAL Viewer service installation. Configuration differs by distribution; there is no universal setting to change here.</p><p>Save work and arrange local access before changing the display manager or restarting the computer.</p><a class="text-link" href="/help/linux">Check Linux and X11 setup</a>'''),
'keyboard': ('Review the prompt before you allow remote typing.', '''<p>DAL Viewer may ask for explicit consent before enabling keyboard input on a remote Wayland computer.</p><div class="notice"><strong>Other apps may be able to read what you type.</strong><p>This can include passwords. Only allow keyboard input when you trust the remote computer and the apps running on it.</p></div><h2>Understand your choice</h2><ul><li><strong>Allow input:</strong> permits keyboard input for the remote connection.</li><li><strong>Remember the choice:</strong> if offered and selected, saves the choice for that remote peer.</li><li><strong>Cancel:</strong> leaves keyboard input disabled.</li></ul><h2>If the keyboard does not respond</h2><ol><li>Check whether a consent dialog is waiting in DAL Viewer.</li><li>Review the computer or connection named in the prompt.</li><li>Allow input only if you accept the warning.</li><li>If input still fails, check the remote desktop’s permission prompts and session type.</li></ol><p>Enabling input does not remove the Wayland limitation described above. If you do not trust the remote environment, keep keyboard input disabled.</p><a class="text-link" href="/help/linux">Read about Linux display sessions</a>'''),
}
downloads += '</div>'

pages = {'/': ('Customer support by DAL SEEN', 'DAL Viewer provides remote technical support for DAL SEEN customers. Find downloads and support setup guides.', home), '/download': ('Downloads','Download availability for DAL Viewer.',downloads), '/changelog': ('Changelog','DAL Viewer release notes.',changelog), '/help': ('Help center','Set up DAL Viewer permissions and troubleshoot remote access.',help_index)}
for slug,title,description,tag in TOPICS:
    subtitle,content = articles[slug]
    sidebar = '<aside><span class="eyebrow">IN THIS HELP CENTER</span><nav aria-label="Help topics">' + ''.join(f'<a href="/help/{s}"'+(' aria-current="page"' if s==slug else '')+f'>{t}</a>' for s,t,_,_ in TOPICS) + '</nav><a class="text-link" href="/help">All help topics</a></aside>'
    body = '<div class="breadcrumb"><a href="/help">Help center</a><span>/</span>'+title+'</div><div class="article-layout"><article>'+banner(tag,title,subtitle)+content+'</article>'+sidebar+'</div>'
    pages['/help/'+slug] = (title,description,body)
from arabic import localize

OUT.mkdir(exist_ok=True)
shutil.copytree(ROOT/'assets', OUT/'assets', dirs_exist_ok=True)
for path,(title,desc,body) in pages.items():
    html = layout(path,title,desc,body)
    for prefix, language in [('', 'ar'), ('en', 'en'), ('ar', 'ar')]:
        target = OUT/prefix/path.strip('/')/'index.html'
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_text(localize(html, path, language), encoding='utf-8')
not_found = layout('/404','Page not found','This page could not be found.',banner('404','Page not found','The page you’re looking for is not here.')+'<a class="button" href="/help">Visit the help center</a>')
for prefix, language in [('', 'ar'), ('en', 'en'), ('ar', 'ar')]:
    (OUT/prefix/'404.html').write_text(localize(not_found, '/404', language), encoding='utf-8')
(OUT/'robots.txt').write_text('User-agent: *\nAllow: /\nSitemap: https://viewer.dalseen.sa/sitemap.xml\n')
sitemap_paths = list(pages) + ['/en/' if p == '/' else '/en' + p for p in pages]
(OUT/'sitemap.xml').write_text('<?xml version="1.0" encoding="UTF-8"?><urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">'+''.join(f'<url><loc>https://viewer.dalseen.sa{p}</loc></url>' for p in sitemap_paths)+'</urlset>')
print(f'Built {len(pages) * 2} Arabic/English pages, Arabic aliases, and localized 404s into {OUT}')
