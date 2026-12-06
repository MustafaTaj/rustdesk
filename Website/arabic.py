"""Arabic rendering for the static website; shared markup stays in build.py."""
from html import escape
from html.parser import HTMLParser
import json
from pathlib import Path

TRANSLATIONS = json.loads(Path(__file__).with_name('ar.json').read_text(encoding='utf-8'))
UNCHANGED = {'DAL ', 'Viewer', 'D', 'A', 'W', 'L', 'm', 'macOS', 'Linux', 'Windows', 'Android', 'Wayland', 'X11', 'x11', 'wayland', 'GNOME on Xorg', 'Plasma (X11)', 'echo "$XDG_SESSION_TYPE"', 'العربية'}


def translate(text):
    if text in TRANSLATIONS:
        return TRANSLATIONS[text]
    if text.endswith(' · DAL Viewer'):
        return translate(text.removesuffix(' · DAL Viewer')) + ' · DAL Viewer'
    if text.startswith('Download '):
        return text.replace('Download ', 'تنزيل ', 1)
    if text in UNCHANGED or not any(c.isalpha() for c in text):
        return text
    raise ValueError(f'Missing Arabic translation: {text!r}')


class ArabicPage(HTMLParser):
    def __init__(self, path, language):
        super().__init__(convert_charrefs=True)
        self.path = path
        self.language = language
        self.parts = []

    def handle_decl(self, decl):
        self.parts.append(f'<!{decl}>')

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        if tag == 'html':
            attrs.update(lang=self.language, dir='rtl' if self.language == 'ar' else 'ltr')
        if tag == 'pre':
            attrs['dir'] = 'ltr'
        if attrs.get('class') == 'language-switch':
            other = 'en' if self.language == 'ar' else 'ar'
            attrs.update(href=route(self.path, other), lang=other, hreflang=other)
        elif tag == 'a' and attrs.get('href', '').startswith('/') and not attrs['href'].startswith('/assets/'):
            attrs['href'] = route(attrs['href'], self.language)
        if tag == 'link' and attrs.get('rel') == 'canonical':
            attrs['href'] = 'https://viewer.dalseen.sa' + route(self.path, self.language)
        if tag == 'link' and attrs.get('rel') == 'alternate':
            attrs['href'] = 'https://viewer.dalseen.sa' + route(self.path, attrs['hreflang'])
        if self.language == 'ar':
            for key in ('alt', 'aria-label'):
                if attrs.get(key):
                    attrs[key] = translate(attrs[key])
            if tag == 'meta' and attrs.get('name') == 'description':
                attrs['content'] = translate(attrs['content'])
        self.parts.append('<' + tag + ''.join(f' {k}' if v is None else f' {k}="{escape(v, quote=True)}"' for k, v in attrs.items()) + '>')

    def handle_endtag(self, tag):
        self.parts.append(f'</{tag}>')

    def handle_data(self, text):
        self.parts.append(escape(('English' if self.language == 'ar' else 'العربية') if text == 'العربية' else translate(text) if self.language == 'ar' else text))


def route(path, language):
    if path == '/404':
        path = '/404.html'
    return ('/en' if language == 'en' else '') + path


def localize(html, path, language='ar'):
    page = ArabicPage(path, language)
    page.feed(html)
    return ''.join(page.parts)
