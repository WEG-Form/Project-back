# Backend state

- **Current scope** — Java and Spring Boot modular monolith, REST API, security, MySQL, Flyway migrations, audit and traceability, OpenAPI, backend tests, Docker, and backend CI. Shared project references and validation reports are in `docs/`.
- **Git** — Empty private `main`; no prior history or remote refs. Ana's login, verified email, and push permission were confirmed. Repo-scoped HTTPS credentials and identity hooks are configured; `node scripts/git-preflight.mjs` passes. Branch protection/rulesets are unavailable for private repos on the current plan.
- **Validation** — Gitleaks passed across 109 eligible files. Maven `verify` passed five tests; six opt-in MySQL integration tests were skipped. Trivy found zero high/critical issues in the backend image. The pinned MySQL image has 2 critical and 42 high findings, preserving the distribution block.
- **Pending** — Hosted CI, isolated MySQL tests, and industrial authorization.
