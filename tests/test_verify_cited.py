"""Exercise citation checking through its public CLI using real temporary files."""
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

SCRIPT = Path(__file__).resolve().parents[1] / 'tools' / 'verify-cited.py'


class VerifyCitedTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        (self.root / 'src').mkdir()
        self.real = self.root / 'src' / 'real.py'
        self.real.write_text('first\nsecond', encoding='utf-8')
        self.md = self.root / 'report.md'

    def run_check(self, text, *extra, explicit_root=True):
        self.md.write_text(text, encoding='utf-8')
        return subprocess.run(
            [sys.executable, str(SCRIPT), str(self.md), *extra,
             *(['--root', str(self.root)] if explicit_root else [])],
            cwd=self.root, env=dict(os.environ, HOME=str(self.root)),
            capture_output=True, text=True, check=False,
        )

    def test_required_mixed_report(self):
        result = self.run_check(
            '`src/real.py:2`\nsrc/fake.py:1\n`src/real.py:3`\n'
            'https://example.com/fake.py\n`src/*.py`\n')
        self.assertEqual(result.returncode, 1, result.stderr)
        self.assertEqual(result.stdout.splitlines(), [
            f'MISSING src/fake.py ({self.md}:2)',
            f'BADLINE src/real.py:3 ({self.md}:3)',
            'verify-cited: 3 cited, 1 missing',
        ])

    def test_absolute_home_ranges_and_default_root(self):
        result = self.run_check(
            f'`{self.real}:1-2` ~/src/real.py:2 src/real.py:1\n',
            explicit_root=False)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stdout, 'verify-cited: 3 cited, 0 missing\n')

    def test_markdown_punctuation_and_skips(self):
        result = self.run_check(
            '[code](src/real.py:2), **src/missing.py:8**\n'
            '`src/<name>.py` src/file?.py https://example.com/a.py\n'
            '(<placeholder>/fake.py) `sigmap verify answer.md`\n')
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stdout, 'verify-cited: 1 cited, 0 missing\n')

    def test_range_end_and_empty_file(self):
        self.real.write_text('')
        result = self.run_check('src/real.py:1 src/real.py:1-5')
        self.assertEqual(result.returncode, 1)
        self.assertEqual(result.stdout.count('BADLINE '), 2)
        self.assertTrue(result.stdout.endswith('2 cited, 0 missing\n'))

    def test_multiple_reports_and_quoted_spaces(self):
        (self.root / 'src' / 'a file.py').write_text('ok\n')
        other = self.root / 'other.md'
        other.write_text('src/absent.py')
        result = self.run_check('`src/a file.py:1`', str(other))
        self.assertEqual(result.returncode, 1)
        self.assertIn(f'MISSING src/absent.py ({other}:1)', result.stdout)
        self.assertTrue(result.stdout.endswith('2 cited, 1 missing\n'))

    def test_fragment_suffix_checks_underlying_path(self):
        result = self.run_check('`src/real.py#L3` src/real.py#L1 [code](src/real.py#L2)')
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stdout, 'verify-cited: 3 cited, 0 missing\n')
        result = self.run_check('src/missing.py#L3')
        self.assertEqual(result.returncode, 1)
        self.assertIn('MISSING src/missing.py ', result.stdout)

    def test_unreadable_report_fails(self):
        result = self.run_check('', str(self.root / 'absent.md'))
        self.assertEqual(result.returncode, 1)
        self.assertIn('absent.md', result.stderr)


if __name__ == '__main__':
    unittest.main()
