# Repository working rules

- Read `CONTEXT.md` before work. Update it before every commit/push and after a release attempt; include tests, actual deployment state and remaining blockers.
- GitHub is source backup only. Stay on a feature branch; no push/merge to main without explicit authorization.
- Do not deploy this older checkout wholesale over production. Resolve the source drift and verify the complete release artifact and Cloudflare Pages target first, as documented in `CONTEXT.md`.
- Use locally initiated deployment with project-scoped credentials, not the shared Wrangler login. Never open/print credentials or add secrets to Git.
- For this metadata-only repair preserve claims, prices, affiliate links, legal wording, security headers and robots settings. Run `python -X utf8 tools/check_seo.py`; validate changed HTML locally before release.
