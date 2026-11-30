"""Local guard tests; no Cloudflare credential or network access."""
from pathlib import Path
import contextlib
import importlib.util
import io
import shutil
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

ROOT=Path(__file__).resolve().parents[1]
spec=importlib.util.spec_from_file_location('release_checker',ROOT/'tools/check_release.py')
checker=importlib.util.module_from_spec(spec)
spec.loader.exec_module(checker)

class DeployGuards(unittest.TestCase):
    def setUp(self):
        self.temp=tempfile.TemporaryDirectory()
        self.root=Path(self.temp.name)
        for name in ['index.html','es','pt','fr','de','hi','about.html','disclaimer.html','privacy-policy.html','sitemap.xml','images','_headers','robots.txt','llms.txt','functions']:
            src=ROOT/name
            if src.is_dir(): shutil.copytree(src,self.root/name)
            else: shutil.copy2(src,self.root/name)
        # Explicit test-only middleware placeholder, never deployed or executed.
        (self.root/'functions/_middleware.js').write_text('// Test fixture only',encoding='utf-8')
    def tearDown(self): self.temp.cleanup()
    def run_check(self):
        with patch.object(sys,'argv',['check_release.py',str(self.root)]),contextlib.redirect_stdout(io.StringIO()):
            checker.main()
    def test_complete_offline_fixture(self): self.run_check()
    def test_rejects_title_in_body(self):
        path=self.root/'about.html'
        text=path.read_text(encoding='utf-8')
        text=text.replace('<title>','<!--').replace('</title>','-->').replace('<body>','<body><title>About The Genius Song and This Site</title>')
        path.write_text(text,encoding='utf-8')
        with self.assertRaises(AssertionError): self.run_check()
    def test_rejects_missing_middleware(self):
        (self.root/'functions/_middleware.js').unlink()
        with self.assertRaisesRegex(AssertionError,'Incomplete production artifact'): self.run_check()
    def test_rejects_bad_canonical(self):
        path=self.root/'about.html'
        path.write_text(path.read_text(encoding='utf-8').replace('rel="canonical" href="https://thegeniussong-usa.cc/about"','rel="canonical" href="https://thegeniussong-usa.cc/about.html"'),encoding='utf-8')
        with self.assertRaisesRegex(AssertionError,'canonical'): self.run_check()
    def test_body_comparison_does_not_ignore_claim_changes(self):
        self.assertNotEqual(checker.body('<body><p>Price $39</p></body>'),checker.body('<body><p>Price $99</p></body>'))
    def test_powershell_refuses_original_repository_before_token_prompt(self):
        result=subprocess.run(['powershell','-NoProfile','-ExecutionPolicy','Bypass','-File',str(ROOT/'tools/deploy-live.ps1'),'-SourceDirectory',str(ROOT),'-CheckOnly'],capture_output=True,text=True)
        self.assertNotEqual(result.returncode,0)
        self.assertIn('Wrong repository',result.stdout+result.stderr)
        self.assertNotIn('Cloudflare token for this account',result.stdout)

if __name__=='__main__': unittest.main()
