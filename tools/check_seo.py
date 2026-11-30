"""Offline SEO regression checks; no dependencies, network, or model calls.

Run: python -X utf8 tools/check_seo.py
Optional: --evidence DIRECTORY compares new legal pages to saved live responses.
"""
from pathlib import Path
from html.parser import HTMLParser
from html import unescape
import argparse
import hashlib
import json
import re
import subprocess
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
ORIGIN = 'https://thegeniussong-usa.cc'
BASELINE = 'f0476d1'
LEGAL_BODY_HASHES = {
    'about.html': '012380a5cef5f6f5dea3fd863d147a29e79c21799183810d9e783ebae8046919',
    'disclaimer.html': '431bcad387d06cb5b0f71853f9bd07d634e02b149687a900b69245368ea876e0',
    'privacy-policy.html': '4a429685db9279222323cc982d58c99d2465efa9dff82f546c96f340d17ccbb7',
}
PAGES = {'index.html': ('en', '/'), **{
    f'{lang}/index.html': (lang, f'/{lang}/') for lang in ['es','pt','fr','de','hi']
}, **{f'{slug}.html': ('en', f'/{slug}') for slug in ['about','disclaimer','privacy-policy']}}

class Document(HTMLParser):
    def __init__(self, source, strict=True):
        super().__init__(convert_charrefs=True)
        self.strict = strict
        self.tags = []
        self.feed(source)
    def handle_starttag(self, tag, attrs):
        assert not self.strict or len(attrs) == len(dict(attrs)), f'Duplicate attribute on {tag}: {attrs}'
        self.tags.append((tag, dict(attrs)))
    def elements(self, tag, **attrs):
        return [a for t,a in self.tags if t == tag and all(a.get(k) == v for k,v in attrs.items())]

def previous(path):
    return subprocess.check_output(['git','show',f'{BASELINE}:{path}'],cwd=ROOT).decode('utf-8')

def body(source):
    return re.search(r'<body\b[^>]*>(.*?)</body>', source, re.S | re.I)[1].strip()

def normalize_body(source):
    value = body(source).replace('\r\n','\n')
    # Only these exact navigation/attribute changes are permitted in old pages.
    value = value.replace('https://the-genius-song-usa.com','https://thegeniussong-usa.cc')
    value = value.replace(' role="img"','').replace(' id="genius-song-faqs"','')
    value = re.sub(r'\n      <li><a href="/(?:about|disclaimer|privacy-policy)">(?:About this site|Disclaimer|Privacy policy)</a></li>', '', value)
    return value

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('--evidence',type=Path)
    args=parser.parse_args()
    titles, descriptions, urls = set(), set(), set()
    for path,(lang,route) in PAGES.items():
        source=(ROOT/path).read_text(encoding='utf-8')
        doc=Document(source)
        raw=source.encode('utf-8')
        title_matches=list(re.finditer(r'<title>([^<]*)</title>',source,re.I))
        assert len(title_matches)==1, (path,'title count')
        title=unescape(title_matches[0][1])
        assert source.index('<head>') < title_matches[0].start() < source.index('</head>') < source.index('<body'), path
        assert 30<=len(title)<=60, (path,len(title))
        assert title not in titles, (path,'duplicate title')
        titles.add(title)
        descs=doc.elements('meta',name='description')
        assert len(descs)==1, path
        desc=descs[0]['content']
        assert 80<=len(desc)<=160, (path,len(desc))
        assert desc not in descriptions, (path,'duplicate description')
        descriptions.add(desc)
        canonical=doc.elements('link',rel='canonical')
        assert len(canonical)==1 and canonical[0]['href']==ORIGIN+route,path
        urls.add(ORIGIN+route)
        assert len(doc.elements('h1'))==1,path
        assert doc.elements('html')==[{'lang':lang}],path
        for key,expected in [('og:title',title),('og:description',desc),('og:url',ORIGIN+route),('og:image',ORIGIN+'/images/product-box.png')]:
            tags=doc.elements('meta',property=key)
            assert len(tags)==1 and tags[0]['content']==expected,(path,key)
        assert (ROOT/'images/product-box.png').is_file()
        blocks=[json.loads(s) for s in re.findall(r'<script type="application/ld\+json">(.*?)</script>',source,re.S)]
        page=[b for b in blocks if b.get('@type') in ('WebPage','AboutPage')]
        assert len(page)==1 and page[0]['url']==ORIGIN+route and page[0]['inLanguage']==lang,path
        if path.count('/') or path=='index.html':
            old=previous(path)
            assert normalize_body(old)==normalize_body(source),(path,'body content changed')
            # Existing trackers/scripts and offer/ratings/claims remain byte-for-byte equivalent data.
            old_blocks=[json.loads(s) for s in re.findall(r'<script type="application/ld\+json">(.*?)</script>',old,re.S)]
            old_product=next(b for b in old_blocks if b.get('@type')=='Product')
            product=next(b for b in blocks if b.get('@type')=='Product')
            for key in ['offers','review','aggregateRating','description']:
                assert old_product[key]==product[key],(path,key)
            assert doc.elements('meta',name='robots')==Document(old,strict=False).elements('meta',name='robots'),path
        else:
            assert hashlib.sha256(body(source).encode()).hexdigest()==LEGAL_BODY_HASHES[path],(path,'legal wording changed')
            assert len(blocks)==1 and not any(k in page[0] for k in ['review','aggregateRating']),path
            if args.evidence:
                old=(args.evidence/(path+'.html')).read_text(encoding='utf-8')
                original=re.sub(r'<title>.*?</title>','',body(old),flags=re.S)
                assert original==body(source),(path,'legal wording changed')
                assert re.search(r'<style>.*?</style>',old,re.S)[0]==re.search(r'<style>.*?</style>',source,re.S)[0],path
                print(f'  Legal body preserved: SHA256 {hashlib.sha256(original.encode()).hexdigest()}')
        offsets=', '.join(f'{tag}={raw.index(tag.encode())}' for tag in ['<title','</head>','<body'])
        print(f'{path}: title={len(title)} description={len(desc)} H1=1 lang={lang} canonical={ORIGIN+route} {offsets}')
    sitemap=ET.parse(ROOT/'sitemap.xml')
    listed=[n.text for n in sitemap.findall('.//{http://www.sitemaps.org/schemas/sitemap/0.9}loc')]
    assert len(listed)==len(set(listed)) and set(listed)==urls,'Sitemap must exactly match canonical pages'
    llms=(ROOT/'llms.txt').read_text(encoding='utf-8')
    assert all(url in llms for url in urls),'llms.txt missing canonical URLs'
    assert (ROOT/'_headers').read_text(encoding='utf-8')==previous('_headers').replace('\r\n','\n'),'Security headers changed'
    robots=(ROOT/'robots.txt').read_text(encoding='utf-8')
    assert robots==previous('robots.txt').replace('\r\n','\n').replace('https://the-genius-song-usa.com',ORIGIN),'Robots rules changed'
    assert (ROOT/'functions/go.js').read_text(encoding='utf-8')==previous('functions/go.js').replace('\r\n','\n'),'Affiliate function changed'
    print(f'PASS: {len(PAGES)} pages; unique titles/descriptions; exact sitemap; unchanged content, offers, affiliate function and security/index rules.')

if __name__=='__main__':
    main()
