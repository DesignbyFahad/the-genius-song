# On-page SEO repair

Branch: `fix/on-page-seo`. Baseline: `f0476d1`. Checked 2026-11-30.
No production deployment, main-branch push, external validator submission, or Cloudflare configuration mutation was performed.

## Source and cause

The sole commit reachable in this repository contains six landing pages and `functions/go.js`, but no legal pages, build scripts, Wrangler configuration, `_redirects`, or global middleware. History searches for about/privacy/disclaimer files return nothing. `go.js` only handles the affiliate redirect and click logging; it cannot create these legal pages.

A matching generator was found outside this repository in the older local Affiliate Automation workspace:

- `pipeline/run_pipeline.py`, `generate_support_files()` (starts at line 1611).
- `_SUPP_HEAD` around lines 1897–1908 ends with `</head><body><div class="wrap">` and the back link.
- Legal-page writers around lines 1911–1986 append `<title>` **after** that prefix. The privacy writer's `.replace("<title>", ...)` has no effect because the prefix contains no title.
- `pipeline/functions/_middleware.js`, line 78, adds `data-ab` to the body. It does not relocate the title.

The generated template, inline CSS, headings and live legal content match this pattern. The repository itself is not sufficient to reproduce the live deployment: its landing pages and hostnames differ from the live HTML. We have not established which Cloudflare project/deployment or external job currently supplies production; that requires checking the Pages deployment's source, branch, build command and output directory. We did not guess a Worker or claim authenticated access to those settings.

The generator must eventually be changed in that external file to accept title/description/canonical parameters **before closing the head**, then append only page content after opening the body. This change is not made outside the requested repository. Until that is done, do not regenerate over these committed pages with the old pipeline.

## Files changed

| Files | Changes |
| --- | --- |
| `about.html`, `disclaimer.html`, `privacy-policy.html` | New committed sources copied from the live legal pages. Existing body wording, dates, CSS and disclosures preserved exactly except removing the misplaced title. Added head-only unique titles/descriptions, canonical clean URLs, Open Graph and AboutPage/WebPage JSON-LD. No reviews or ratings added. |
| `index.html`, `es/index.html`, `pt/index.html`, `fr/index.html`, `de/index.html`, `hi/index.html` | Unique bounded metadata; localized metadata and correct document language; self-canonicals, social image and identity/hreflang URLs on the actual domain; footer links to clean legal URLs. Existing claims, H1 wording, prices, affiliate targets, review data and scripts preserved. Fixed duplicate FAQ `id` and supplied image roles for existing ARIA labels; removed redundant JavaScript type attributes. |
| `sitemap.xml` | Correct origin, six landing-page self-canonicals and three legal clean URLs, exactly once each. Existing landing-page lastmod values not falsified. |
| `llms.txt`, `llms-full.txt` | Correct publisher origin; `llms.txt` lists all nine canonical pages. Existing product/disclosure wording retained. |
| `robots.txt` | Only the sitemap's hostname changed. Crawl directives unchanged. |
| `tools/check_seo.py` | Dependency-free offline checks for metadata length/uniqueness, head placement, one H1, languages, social metadata, parsed JSON-LD, sitemap equality, original body/offer preservation and legal-content hashes. |
| `SEO-REPORT.md` | Evidence, limitations and verification instructions. |

`_headers` and `functions/go.js` are unchanged. Existing robots meta directives and executable tracker scripts are not weakened, removed or expanded.

## URL policy

Legal canonical URLs are `/about`, `/disclaimer`, `/privacy-policy`. Locale landing pages retain trailing-slash directory URLs. Cloudflare Pages already provides the single `.html` → clean-path 308; no conflicting reverse or duplicate `_redirects` rule is introduced. See [Cloudflare serving-pages documentation](https://developers.cloudflare.com/pages/configuration/serving-pages/).

The live sitemap has eight entries and omits `/hi/`. The repository already contains a Hindi page; this repair audits all **nine source HTML files** and lists all nine canonical routes. The current live `/hi/` responds with the English root content, consistent with Pages SPA fallback, rather than the repository's Hindi source. A response code alone does not prove it is deployed correctly.

## Verification

Local regression command:

```text
python -X utf8 tools/check_seo.py
PASS: 9 pages; unique titles/descriptions; exact sitemap; unchanged content, offers, affiliate function and security/index rules.
```

The optional `--evidence DIRECTORY` run also compared all three legal bodies and inline CSS to downloaded live responses. All matched, excluding the removed title and surrounding formatting.

| Source | Title characters | Description characters | H1 |
| --- | ---: | ---: | ---: |
| `/` | 46 | 140 | 1 |
| `/es/` | 54 | 152 | 1 |
| `/pt/` | 54 | 145 | 1 |
| `/fr/` | 52 | 144 | 1 |
| `/de/` | 52 | 145 | 1 |
| `/hi/` | 52 | 149 | 1 |
| `/about` | 52 | 140 | 1 |
| `/disclaimer` | 54 | 148 | 1 |
| `/privacy-policy` | 54 | 148 | 1 |

### Requested curl/grep checks

On Windows, `curl.exe` and Git's `usr/bin/grep.exe` were used with the requested patterns. Live responses were downloaded using `curl.exe -sS -L -A "Mozilla/5.0" -o FILE URL`. No production fix is claimed: the live results below remain defective until an approved deployment.

Live byte-offset output:

```text
about:          863:</head>  870:<body  954:<title
disclaimer:     868:</head>  875:<body  959:<title
privacy-policy: 872:</head>  879:<body  963:<title
```

Live title output:

```html
<title>About This Site — The Genius Song</title>
<title>Disclaimer — The Genius Song</title>
<title>Privacy Policy — The Genius Song</title>
```

Live description grep: no matches on any of the three pages. Their canonicals still end in `.html`.

Branch-source grep output (UTF-8 byte offsets, then exact title/description/canonical matches):

```text
about.html
137:<title
2183:</head>
2191:<body
<title>About The Genius Song: This Site and Its Disclosures</title>
<meta name="description" content="Learn about this independent The Genius Song affiliate site, its stated content standards, editorial information and commission disclosures."
<link rel="canonical" href="https://thegeniussong-usa.cc/about"

disclaimer.html
137:<title
2231:</head>
2239:<body
<title>The Genius Song Disclaimer: Affiliate and Advice Terms</title>
<meta name="description" content="Read The Genius Song site disclaimers covering affiliate commissions, informational content, individual results, pricing and third-party trademarks."
<link rel="canonical" href="https://thegeniussong-usa.cc/disclaimer"

privacy-policy.html
137:<title
2253:</head>
2261:<body
<title>The Genius Song Privacy Policy: Data and Third Parties</title>
<meta name="description" content="Read this site’s privacy policy covering analytics, affiliate links, third-party cookies, session storage, stated data practices and visitor rights."
<link rel="canonical" href="https://thegeniussong-usa.cc/privacy-policy"
```

Actual live curl output:

```text
200 https://thegeniussong-usa.cc/about redirects=1
200 https://thegeniussong-usa.cc/disclaimer redirects=1
200 https://thegeniussong-usa.cc/privacy-policy redirects=1
```

Each first response from `.html` is `308 Permanent Redirect`, with Location `/about`, `/disclaimer`, `/privacy-policy` respectively. Each clean destination returns 200 without another redirect. The existing `/images/product-box.png` also returns 200.

### HTML validation

Nu HTML Checker `26.11.28 (a0cdb41)` downloaded from the official validator/validator release and run **locally**, including its bundled runtime:

```text
vnu.bat --format json --skip-non-html .
exit code: 0
HTML errors: 0
Warnings: 3
```

The output above is the first clean full run. Nu's heuristic language detection varied across repeated identical runs: three warnings initially, two on the pre-commit run, and one (Hindi) on the following run. All runs had zero HTML errors. Spanish, French and Hindi were the documents flagged as predominantly English. Existing translated headings and page-language identity were preserved; fully translating the body would violate this task's no-substance-change boundary. No validator errors were suppressed. Initially the validator reported 30 existing errors (duplicate FAQ id attributes and generic divs with ARIA labels); these are repaired structurally.

JSON-LD parses as JSON on every page; this is not a Google rich-results eligibility or factual-accuracy certification. New legal markup is only AboutPage/WebPage. Existing product review/rating/medical assertions and the affiliate destination in existing Offer objects were not altered or independently endorsed.

## Deployment and remaining work

1. Review this branch diff. No main push or PR was performed.
2. Inspect the actual Pages deployment source/build settings and any direct-upload job; the checked-out repository is stale relative to production. Do **not** blindly deploy its older landing-page body over the current site. Apply these metadata changes to the authoritative landing-page revision, or explicitly reconcile the source drift first.
3. Ensure the deployment artifact includes the three new legal source pages and corrected sitemap/llms files. Preserve existing production middleware/bindings/security settings; this branch does not reconstruct them.
4. Fix the external generator before resuming regeneration, or make this repository's committed files authoritative.
5. After an approved deployment, rerun the live curl/grep checks above, verify all nine served canonicals and content, inspect HTTPS/security/indexing headers, and resubmit the updated sitemap. No search submission was made by this repair.
6. Translation and verification of existing testimonials, author credentials, medical claims and privacy-policy accuracy require separate editorial/compliance approval. They are not changed here.
