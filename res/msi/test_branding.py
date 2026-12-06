import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from preprocess import replace_app_name_in_langs


class BrandingTests(unittest.TestCase):
    def test_shortcut_labels_use_display_name(self):
        for app_name, display_name in [('dalviewer', 'DAL Viewer'), ('Custom Client', 'Custom Client')]:
            with self.subTest(app_name=app_name), tempfile.TemporaryDirectory() as directory:
                root = Path(directory)
                language = root / 'Package' / 'Language' / 'Package.en-us.wxl'
                language.parent.mkdir(parents=True)
                language.write_text('<String Id="SC_Client" Value="RustDesk" />', encoding='utf-8')
                with patch.object(sys, 'argv', [str(root / 'preprocess.py')]):
                    replace_app_name_in_langs(app_name)
                self.assertEqual(
                    language.read_text(encoding='utf-8'),
                    f'<String Id="SC_Client" Value="{display_name}" />',
                )


if __name__ == '__main__':
    unittest.main()
