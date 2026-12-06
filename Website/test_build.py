"""Run with python3 -m unittest discover -s Website."""
from html.parser import HTMLParser
from pathlib import Path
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
