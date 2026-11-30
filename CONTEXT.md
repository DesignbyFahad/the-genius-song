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

## 2026-11-30 — Actual Pages source identified

- Owner's Cloudflare screenshot confirms account `d6245c9ec7e30ac1d307ab88b80230e8`, Pages project `the-genius-song`, Pages hostname `the-genius-song-7va.pages.dev`, and linked Git repository **`affiliate-auto/the-genius-song`**. This differs from the originally requested `DesignbyFahad/the-genius-song`.
- Read-only GitHub inspection confirms the linked repository exists, its default branch is `main`, and its latest commit is `2862493ad0f5463e51b6c73bd76d520c3588789e` (freshness-signal fix, matching the screenshot's commit subject).
- That repository already contains `about.html`, `disclaimer.html`, `privacy-policy.html`, `feed.xml`, `og-image.png` and `functions/`. Its contents must be inspected and reconciled before production release. Default branch alone is not proof of the Pages production-branch setting.
- No changes were made to the linked repository. No token was read, no Pages project was created and no deployment was run. Owner confirmation to move implementation to the actual linked repository is the next step; the original task named a different repository explicitly.
- The earlier statement that the target repo has no legal pages remains correct for `DesignbyFahad/the-genius-song`, not for the newly identified production-linked repo. Do not deploy the original checkout or claim the original branch is already production-ready.

## 2026-11-30 — Guarded PowerShell deployment script delivered

- Added `tools/deploy-live.ps1`, `tools/check_release.py`, `tools/test_deploy_guards.py` and local cache/credential exclusions. The script can be launched with its absolute path and no placeholder arguments; it prompts for the complete reconciled checkout of `affiliate-auto/the-genius-song`.
- Uses the confirmed fixed account/project/domain, checks the existing project's domain/source through a read-only API lookup, and uses the production branch returned by Cloudflare rather than assuming main. No create-project command exists. A hidden runtime token prompt and restored process environment avoid the shared Wrangler login; no local credential file is read by this script.
- Requires clean committed feature-branch source, an updated committed CONTEXT.md, and the exact source commit already backed up to the branch. SEO/sitemap completeness, middleware presence and live body-drift checks run before upload. Tracked source is archived into an isolated artifact so ignored keys are not uploaded. A final explicit domain confirmation precedes the upload.
- On an upload result, appends the actual result/uncertainty to the selected source checkout's CONTEXT.md, commits and backs it up only to its current feature branch. Post-upload served metadata/body verification is distinct from Wrangler success; failures never trigger an automatic repeat upload. A context/backup failure after upload is an error, not proof the upload failed.
- Verification: six local guard tests pass and PowerShell syntax parsing passes. Tests use a mock middleware fixture; no credential, provider lookup or production upload was used. The original checkout is intentionally refused as the wrong origin, and its missing middleware also fails completeness checks.
- Still pending: owner-authorized port of SEO repairs into the linked production repo, full artifact validation and real credential/provider execution. Delivering this script does not mark those prerequisites complete or claim the site is fixed live.

## 2026-11-30 — Production reconciliation authorised and completed locally

- Owner authorised all necessary source reconciliation, local release and source backup, plus shared-generation fixes for future websites. The correct production checkout now exists at `C:\Ai Projects\AA\AA Codex\the-genius-song-production`, origin affiliate-auto/the-genius-song, branch fix/production-seo.
- All eight production pages are corrected while preserving the current live bodies, middleware, claims, prices, affiliate paths, legal wording and security/index controls. Eight live body comparisons pass and Nu reports zero errors/warnings. The legacy generator and active dashboard renderer/readiness safeguards are fixed and tested in their respective feature branches; those have separate deployment states.
- The old tools/deploy-live.ps1 is now a forwarding wrapper to the prepared production checkout. It no longer prompts for a nonexistent/reconciled folder, and still rejects the old checkout when explicitly supplied. No literal placeholder project or automatic project creation is used.
- The production helper privately tested the existing project with the designated .cloudflare.local identity; Cloudflare returned HTTP 401 before upload. No shared login or alternate secret was used. All repairs are source-only until the owner privately corrects that credential and the prepared local release succeeds with published verification.
