"""Run with python3 -m unittest discover -s Website."""
from html.parser import HTMLParser
from pathlib import Path
import json
import subprocess
import sys
import unittest

ROOT = Path(__file__).resolve().parent


class Page(HTMLParser):
    def __init__(self, path):
        super().__init__()
        self.elements = []
        self.feed(path.read_text(encoding='utf-8'))

    def handle_starttag(self, tag, attrs):
        self.elements.append((tag, dict(attrs)))

    def attribute(self, tag, key, value, attribute):
        return next(attrs[attribute] for name, attrs in self.elements
                    if name == tag and attrs.get(key) == value)


class WebsiteTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        subprocess.run([sys.executable, str(ROOT/'build.py')], check=True, capture_output=True)

    def test_main_routes_are_arabic(self):
        for route in ('index.html', 'help/mac/index.html', '404.html'):
            page = Page(ROOT/'dist'/route)
            self.assertIn(('html', {'lang': 'ar', 'dir': 'rtl'}), page.elements)

    def test_language_links_keep_the_current_page(self):
        arabic = Page(ROOT/'dist/help/mac/index.html')
        english = Page(ROOT/'dist/en/help/mac/index.html')
        self.assertEqual(arabic.attribute('a', 'class', 'language-switch', 'href'), '/en/help/mac')
        self.assertEqual(english.attribute('a', 'class', 'language-switch', 'href'), '/help/mac')
        self.assertIn(('html', {'lang': 'en', 'dir': 'ltr'}), english.elements)

    def test_existing_arabic_links_remain_usable(self):
        page = Page(ROOT/'dist/ar/help/mac/index.html')
        self.assertEqual(page.attribute('link', 'rel', 'canonical', 'href'),
                         'https://viewer.dalseen.sa/help/mac')
        self.assertEqual(page.attribute('a', 'class', 'language-switch', 'href'), '/en/help/mac')

    def test_downloads_prioritize_common_installers(self):
        releases = json.loads((ROOT/'releases.json').read_text())
        for route in ('download', 'en/download', 'ar/download'):
            html = (ROOT/'dist'/route/'index.html').read_text()
            page = Page(ROOT/'dist'/route/'index.html')
            installers = [attrs['href'] for tag, attrs in page.elements
                          if tag == 'a' and attrs.get('class') == 'button'
                          and attrs.get('href', '').startswith('/assets/downloads/')]
            self.assertIn('<details class="all-downloads" open>', html)
            self.assertIn('id="recommended-link" class="button" hidden', html)
            self.assertEqual(len(installers), 5)
            for suffix in ('-x86_64.exe', '-aarch64.dmg', '-x86_64.dmg',
                           '-x86_64.deb', '-universal-signed.apk'):
                self.assertTrue(any(url.endswith(suffix) for url in installers))
            self.assertNotIn('<details class="download-options" open', html)
            self.assertTrue(all(item['url'] in html for item in releases))

    def test_installers_are_hosted_with_the_website(self):
        for item in json.loads((ROOT/'releases.json').read_text()):
            self.assertTrue(item['url'].startswith('/assets/downloads/'))
            installer = ROOT/'dist'/item['url'].lstrip('/')
            self.assertTrue(installer.is_file(), item['url'])
            self.assertGreater(installer.stat().st_size, 0)
