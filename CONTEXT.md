# The Genius Song — working context

## Standing working rules

- Update this file before every commit/push and after any deployment attempt. Record what changed, verification, the actual deployed state and unresolved prerequisites.
- Work on a feature/backup branch. Do not push or merge main without a separate explicit instruction.
- GitHub is a source backup, not the deployment executor. Production uploads are initiated locally from the PC using project-scoped Cloudflare credentials, never another application's cached Wrangler login.
- Never print credentials or commit local secrets. No remote model/validator service submissions are required for the SEO repair.
- Preserve all claims, prices, affiliate destinations, legal wording, security headers and index/noindex settings in metadata-only work.

## 2026-11-30 — SEO repair and requested release command

Repository: `DesignbyFahad/the-genius-song`. Branch: `fix/on-page-seo`.
Production domain: `https://thegeniussong-usa.cc`.
Local checkout: `C:\Ai Projects\AA\AA Codex\the-genius-song-seo`.

### Changes and verification

- Added legal-page sources preserving the live bodies/CSS, with titles inside head, descriptions, clean-path canonicals, Open Graph and AboutPage/WebPage metadata.
- Corrected landing-page metadata, canonical/hreflang/social identity, sitemap and llms links; fixed validator-reported structural defects. No affiliate function, security-header or product-claim changes.
- Added dependency-free `tools/check_seo.py`; all nine source HTML pages pass. Legal bodies are protected with SHA256 regression checks.
- Local Nu HTML Checker 26.11.28 reports zero errors. Language-detection warnings vary across runs for partially translated pages. Full evidence and source inventory: `SEO-REPORT.md`.
- Initial repair commits: `87d1544`, `e564270`.
- Added this context file and `AGENTS.md` to persist the owner's instruction to update context on every change and release.

### Source provenance

The target repo baseline `f0476d1` contains only the older landing pages and `functions/go.js`; there is no legal-page generator or global middleware. Matching external source was found in the older local Affiliate Automation workspace's `pipeline/run_pipeline.py`, `generate_support_files()`: the supplementary prefix opens body before each writer appends title. Its `pipeline/functions/_middleware.js` only injects `data-ab`.

### Deployment status and blocker

No production upload has been performed. The owner requested a PowerShell direct-live deployment command and GitHub backup. Backup is to this feature branch only; it is not main approval.

**Do not run `wrangler pages deploy .` from this checkout.** Its landing-page body differs from live production, and it lacks production middleware. A full Pages upload would replace—not patch—the live artifact. The active Cloudflare Pages project name/account and authoritative complete production artifact directory have not been established. Do not infer them from the GitHub repository name or use the dashboard Worker's release script: that deploys a different application.

Required next step: identify the active Pages deployment and complete authoritative release source/artifact, apply this SEO diff to it without changing body claims or losing runtime functions, validate that reconciled artifact, then supply/run a PC deployment command against the verified Pages project and its actual production branch. The requested token was previously rejected with HTTP 401; this task has not reverified or read it.

The reviewed Wrangler syntax is `wrangler pages deploy <VERIFIED_ARTIFACT_DIRECTORY> --project-name <VERIFIED_PROJECT> --branch <PROJECT_PRODUCTION_BRANCH>`. That is a syntax reference, not a runnable approved release command. Passing `--branch main` selects Pages production when that is the project's production branch; it does not push Git main.

After upload: record the deployment ID/time/source revision, verify actual served HTML/canonicals/redirects/headers and update this context before the next backup. Never report source-only tests as production verification.
