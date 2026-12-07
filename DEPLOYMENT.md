# Deployment

## V1 acceptance deployment

Local Docker Compose only.

Required services:

- `db`: PostgreSQL 17 + pgvector;
- `backend`: FastAPI;
- `frontend`: built/served SPA or dev server for local demo.

Optional operational command/profile:

- `ingest`: one-shot knowledge ingestion.

## Explicitly not required for V1

- GCP;
- Kubernetes;
- managed PostgreSQL;
- load balancer;
- production TLS termination;
- autoscaling;
- high availability.

The architecture should not preclude a later GCP VM/container deployment, but no cloud abstraction work should be added solely for hypothetical deployment.

## Production deployment (Cloud Run + Firebase Hosting + Neon)

> **RETIRED 2026-12-07 (`DECISIONS.md` D-048).** The production platform is
> off the air. `https://plataforma-atendimento-prod.web.app/` and
> `https://customer-care-prod.web.app/` now answer `302` on every path to the
> successor chat, `https://dfptbjfoo9gkv.cloudfront.net/` (the `mvp_pa3`
> assistant, on AWS). In GCP project `customer-care-prod`: a project-delete
> *lien* was created (origin `owner-redirecionamento`); Cloud Run service
> `customer-care-backend`, Artifact Registry repo `cloud-run-source-deploy`,
> bucket `run-sources-customer-care-prod-us-east1` and the four Secret Manager
> secrets were deleted; billing was unlinked (Hosting stays on the free plan).
> **Never delete the project or the two Hosting sites** — the `*.web.app`
> address is published and cannot be recreated elsewhere. `firebase.json` now
> holds only the redirect config; `deploy/*.sh` exit immediately. The Neon
> database and Langfuse Cloud project were deleted by the Owner from their own
> consoles on 2026-12-07; the project is on the Spark (free) plan. Everything
> below is historical.

Decided 2026-08-17 (see `DECISIONS.md` D-029). **Data remains synthetic/demo
only** — this is infrastructure only, not a change to Constitution Article VI
("V1 uses synthetic/demo data only"). Deploying real patient/customer data
requires a constitution amendment and the dedicated privacy/security/legal
review `SECURITY.md` already requires; that is a separate, larger decision,
not part of this runbook.

### Architecture

```
Browser --HTTPS--> Firebase Hosting (*.web.app, free managed TLS)
                      |-- static files: frontend/dist (built SPA)
                      '-- rewrite /api/** --> Cloud Run service (same-origin
                          from the browser's perspective; no CORS needed,
                          same shape as today's nginx same-origin proxy)

Cloud Run (customer-care-backend, region us-east1, min-instances=0)
  --DATABASE_URL (public internet, sslmode=require)--> Neon serverless Postgres (us-east-1, N. Virginia)
  --OPENAI_API_KEY--> OpenAI API (unchanged from local dev)
```

**Region choice (2026-08-17):** Cloud Run's Always Free tier is restricted to
exactly three regions — `us-central1`, `us-east1`, `us-west1` (deploying
elsewhere works but is billed from the first request, not covered by the
free allotment). Target audience is majority Brazil, so `us-east1` (South
Carolina) was chosen over `us-central1`/`us-west1` as the free-tier-eligible
region geographically closest to it. Neon's project region was set to N.
Virginia (`us-east-1`) — the closest of Neon's three offered US regions
(N. Virginia/Ohio/Oregon) to both Brazil and to `us-east1`, keeping the
Cloud Run↔Neon hop short too.

Neon is an independent company, not a GCP product — the connection crosses
the public internet (TLS-encrypted), not a GCP private VPC. `database.py`'s
existing `pool_pre_ping=True` already handles Neon's compute
autosuspend/resume transparently — no code change was needed for that.

**Incident (2026-08-17, fixed same day): `prompts/rag_answer.md` was
unreachable in production, breaking every LLM-composed draft.** Local
docker-compose serves `prompts/` to the backend via a live read-only bind
mount (`./prompts:/workspace/prompts:ro`); Cloud Run has no equivalent for
our own repo files, and the original `deploy-backend.sh` used `--source
./app` as the Cloud Build context, which never included the sibling
`prompts/` directory at all. Every admin-Q&A LLM-generation request 500'd
with `RuntimeError: Prompt not found: rag_answer.md` — caught only by
testing the actual draft-generation endpoint post-deploy, not by `/health`
or `/ready`, which don't touch `load_prompt()`. Fixed by adding a
repo-root-level `Dockerfile` (Cloud Run only; local docker-compose still
builds `app/Dockerfile` unchanged) that `COPY prompts/ /workspace/prompts/`
at build time, changing `deploy-backend.sh` to `--source .`, and adding
`.gcloudignore` to keep the wider upload scoped to `app/`+`prompts/` only.
**A second self-inflicted bug during that same fix**: the first
`.gcloudignore` draft had an unanchored `*.md` line, which — per
`.gitignore`-pattern semantics — matched `prompts/rag_answer.md` too and
silently re-excluded it; fixed by anchoring to `/*.md` (repo root only).
Verified by actually calling `POST .../drafts` end-to-end against
production after the fix, not just re-checking `/health`/`/ready`.
**Lesson for future changes to this repo's deploy tooling: `/health` and
`/ready` do not exercise `load_prompt()` — always smoke-test an actual
draft-generation call after any change to what the Cloud Run build
includes.**

**Incident (2026-08-27, fixed same session — feature 012 / D-044): a
long-running `bootstrap_seed` transaction against Neon took the whole
backend down.** The wide agenda seed (`python -m
customer_care.scheduling.bootstrap_seed`) run locally against the remote
Neon DB is *slow* — thousands of individual `INSERT ... ON CONFLICT`
round-trips in one transaction that only commits at the end. While it was
open (~50 min), feature 012's `ensure_generalist_floor()` — called on
every `GET /operator/conversations` poll — blocked on a `pg_advisory_xact_lock`
behind it, one held DB connection per stuck poll, until the SQLAlchemy
`QueuePool` (size 5 + overflow 10) was exhausted and *every* endpoint
started returning `sqlalchemy.exc.TimeoutError: QueuePool ... timed out`
500s. `ensure_generalist_floor()` was hardened (non-blocking
`pg_try_advisory_xact_lock`, debounce-checkpoint-commit before any write,
`lock_timeout`/`statement_timeout` caps) so it can no longer stall the
poll path. **Lessons:** (1) do not run the wide seed from a machine far
from the DB in one giant transaction — run it from close to Neon, or seed
via the operator "Garantir disponibilidade" button and let AC-2 top up;
(2) any code added to the `list_conversations()` / conversation-detail
poll path must be non-blocking and time-bounded — those polls run
constantly and hold a pooled connection for their whole duration.

Supabase is intentionally not used: its free tier fully pauses the project
after a period of inactivity (manual unpause required), which is incompatible
with a `min-instances=0` backend that itself scales to zero.

### Cost expectations

Expected to stay within free tiers for demo/pilot-level traffic:

- **Cloud Run**: requires a GCP billing account on file even to use its free
  tier (no way around this), but should not be charged if usage stays within
  the free monthly request/compute allotment. A budget alert is set up
  during provisioning as a safety net.
- **Neon**: free plan, no card required historically — verify current limits
  on neon.tech before relying on this, terms change.
- **Firebase Hosting (Spark/free plan)**: no card required.
- **OpenAI API**: not new — already billed today for local dev/testing;
  production traffic volume may increase this, independent of the
  infrastructure choice above.

### One-time provisioning (requires your own login/credentials — cannot be done unattended)

1. Install CLIs if not already present: `npm install -g firebase-tools`;
   GCP's standalone `gcloud` installer (no root needed) from
   `cloud.google.com/sdk/docs/install`.
2. `gcloud auth login`; create a dedicated GCP project (`gcloud projects
   create <PROJECT_ID>`) rather than reusing the account's auto-created
   default project; `gcloud config set project <PROJECT_ID>`; link a billing
   account (`gcloud billing projects link <PROJECT_ID>
   --billing-account=<ACCOUNT_ID>`, required even to stay within the free
   tier — see `gcloud billing accounts list`).
3. `gcloud services enable run.googleapis.com cloudbuild.googleapis.com
   secretmanager.googleapis.com firebase.googleapis.com
   cloudresourcemanager.googleapis.com`. All five were needed in practice,
   not just the three Cloud Run/Build/Secret Manager APIs — Firebase
   provisioning (step 6) failed with an opaque `403 PERMISSION_DENIED` until
   the last two were also enabled.
4. Set a budget alert (GCP Console → Billing → Budgets & alerts) — e.g. warn
   at US$1 — as a safety net, not because charges are expected. If the
   console asks you to scope the alert to specific services, don't narrow it
   to just Cloud Run — leave it unscoped (whole project) or select all
   listed services, so it also catches Cloud Build/Secret Manager spend.
5. Create a Neon project (neon.tech). Match Postgres major version to what's
   used locally (17, not whatever default Neon offers) to remove a variable
   from the first production deploy. **Turn Neon Auth OFF** — the app has its
   own operator/customer auth, Neon's built-in auth would be unused surface
   area. Pick the Neon region closest to your actual users (not necessarily
   closest to the Cloud Run region — see the region-choice note above for
   why Cloud Run region wins that tradeoff). Then, in Neon's SQL Editor:
   `CREATE EXTENSION IF NOT EXISTS vector;`. Copy the connection string from
   "Connection Details" and add `?sslmode=require` if not already present.
6. Add Firebase to the **same** GCP project — `firebase login`, then
   `firebase projects:addfirebase <PROJECT_ID>`. **In practice this CLI
   command kept failing with `403 PERMISSION_DENIED` even as project Owner,
   with all of step 3's APIs enabled, and after a full `firebase logout` +
   `firebase login --reauth`** — cause not identified. The reliable
   workaround: go to console.firebase.google.com → "Add project" → select
   the existing GCP project from the list (do not create a new one) → finish
   the wizard (Analytics is optional, fine to skip). Once the Firebase
   project exists (`firebase projects:list` shows it), `firebase use --add`
   from the repo root works normally and generates the local (gitignored)
   `.firebaserc`.
7. Generate **fresh** production secrets — do not reuse local `.env` values:
   `python3 -c "import secrets; print(secrets.token_urlsafe(32))"` (run
   twice, once for `ANONYMOUS_TOKEN_PEPPER`, once for `OPERATOR_AUTH_SECRET`;
   same command, a third time, for the operator account's password in step 2
   of Deploy below — don't reuse a memorable/guessable password since this
   account is reachable from a real public URL).
8. Export `DATABASE_URL` (with `+psycopg` after `postgresql`, matching
   SQLAlchemy's driver syntax — Neon's own connection string doesn't include
   it), `OPENAI_API_KEY`, `ANONYMOUS_TOKEN_PEPPER`, `OPERATOR_AUTH_SECRET` in
   your shell, then run `deploy/create-secrets.sh` (creates the four Secret
   Manager secrets and grants Cloud Run access).

### Deploy

1. `deploy/init-database.sh` (same four env vars exported as above) — applies
   migrations and ingests the synthetic corpus into Neon. Safe to rerun
   (idempotent, same content-hash re-embed guarantee as local ingestion).
   Note its `--corpus-root` default (`/workspace/documents`) only applies
   inside the Docker image; running this locally against a remote database
   needs `--corpus-root ../documents` (relative to `app/`) instead.
2. Seed one production operator account explicitly:
   `python -m customer_care.auth.seed_operator --email ... --password ...`
   (use one of step 7's generated secrets as the password, not something
   memorable — this account is reachable from the public URL).
3. `deploy/deploy-backend.sh` — builds `app/Dockerfile` via Cloud Build and
   deploys to Cloud Run (`--source`, no local Docker build needed). Verify
   with `curl <service-url>/health` and `curl <service-url>/ready` (the
   latter also confirms Neon connectivity) before moving on.
4. `deploy/deploy-frontend.sh` — builds the SPA and deploys to Firebase
   Hosting. Verify the `/api/**` rewrite actually reaches Cloud Run (not
   just that the static SPA loads) with e.g. `curl -X POST
   https://<project>.web.app/api/v1/public/conversations`.
5. Reset any conversations created during steps 3-4's `curl` validation
   (`TRUNCATE customer_service.audit_events, message_selections,
   message_citations, ai_generation_sources, ai_generations, retrieval_hits,
   retrieval_runs, messages, conversation_assignments, conversations
   CASCADE;` against Neon) so the operator's queue starts empty for real use.

`deploy/deploy-backend.sh`'s `SERVICE_NAME`/`REGION` must stay in sync with
`firebase.json`'s `hosting.rewrites[].run.serviceId`/`region` — they're
independent files today (Cloud Run has no native awareness of the Firebase
rewrite), so a rename requires updating both.

### Housekeeping: Artifact Registry cleanup policy (one-time)

Every `deploy/deploy-backend.sh` run leaves a new container image version in
the `cloud-run-source-deploy` repository that Cloud Build creates on first
deploy; nothing deletes old versions automatically. Artifact Registry's free
tier is only 0.5GB of storage, so this is the most likely of everything in
this runbook to silently start costing money after repeated redeploys — not
traffic, storage. One-time fix, run once per project:

```
gcloud artifacts repositories set-cleanup-policies cloud-run-source-deploy \
  --location=<REGION> --project=<PROJECT_ID> \
  --policy=deploy/artifact-cleanup-policy.json --no-dry-run
```

The policy (`deploy/artifact-cleanup-policy.json`) always keeps the 2 most
recent image versions regardless of age — one live, one rollback target; no
expectation of reusing anything older than that — and deletes anything older
than 30 days beyond those 2. At ~100MB/image this caps growth around
200-250MB, comfortably under the 0.5GB free tier. Test with `--dry-run`
instead of `--no-dry-run` first if you ever change the policy, to preview
what would be deleted before committing to it.

### Custom `*.web.app` subdomain (optional, one-time)

The default Hosting site's subdomain is always the project ID
(`customer-care-prod.web.app`) and can't be renamed in place. To use a
different `*.web.app` subdomain instead, add a second Hosting **site** to
the same Firebase project — free, no new GCP project/billing/Cloud Run
duplication needed:

```
firebase hosting:sites:create <desired-site-id> --project <PROJECT_ID>
firebase target:apply hosting production <desired-site-id> --project <PROJECT_ID>
firebase use --add <PROJECT_ID> --alias default   # re-run: target:apply can blank out .firebaserc's "projects" key
```

Then add `"target": "production"` to `firebase.json`'s `hosting` block
(alongside the existing `public`/`rewrites` keys) so `deploy-frontend.sh`
deploys to the named site instead of the project's default one. Site IDs are
globally unique across all Firebase users (like project IDs) — expect your
first choice to sometimes already be taken; the CLI suggests an available
variant when that happens.

This project uses site `plataforma-atendimento-prod`
(`https://plataforma-atendimento-prod.web.app`). The original default site
(`customer-care-prod.web.app`) still exists — **Firebase does not allow
deleting a project's default Hosting site**, full stop, no override flag for
it. Since it can't be removed, it's repointed at a small static redirect
page instead of the real app: `firebase.json`'s `hosting` array has a second
entry (`target: legacy`, `public: deploy/legacy-redirect`) that's deployed
independently with `firebase deploy --only hosting:legacy`. Regular
`deploy/deploy-frontend.sh` runs only touch the `production` target/site;
the legacy redirect page is static and never needs redeploying unless the
production URL changes again.

### Post-deploy validation

- Open the `*.web.app` URL; confirm HTTPS is automatic (no manual cert step).
- Run through `teste_humano.md` §2 against the production URL instead of
  localhost.
- Expect a multi-second cold start on the first request after any idle
  period (`min-instances=0`); this is an accepted tradeoff for staying in the
  free tier, not a bug.
- Confirm `sessionStorage` tokens/audit events behave identically to local —
  nothing about the anonymous-token or audit mechanism changes with the
  deployment target.
- **Actually call `POST .../operator/conversations/{id}/drafts` end-to-end**
  (or "Buscar evidências") and confirm it returns `201`, not just that
  `/health`/`/ready` return `200`. Those two don't call `load_prompt()` — see
  the incident note above; this is exactly the check that would have caught
  it immediately instead of after a real user hit it.

### Known limitation carried over, not fixed by this deployment

The anonymous-token rate limiter (`anonymous_access/rate_limit.py`) is an
in-memory, per-process dict. On Cloud Run this state does not survive an
instance restart/scale-to-zero cycle, and would not be shared across
concurrent instances if traffic ever required `--max-instances` above 1. At
demo/pilot traffic this is not expected to matter (Constitution Article VIII:
don't add infrastructure ahead of a measured need) — noted here so it isn't
mistaken for an oversight later if traffic grows.

## Artifact retention (2026-11-27, from the gdados notice of 2026-11-18)

Applied after the Owner's approval (gdados session 2026-11-18, confirmed in
this project's session 2026-11-27):

- **Artifact Registry** `cloud-run-source-deploy`: keep the **2** most recent
  images, delete anything older than 30 days (`deploy/artifact-cleanup-policy.json`,
  applied with `gcloud artifacts repositories set-cleanup-policies`). Two, not
  one (the notice asked for one; the Owner chose two): with one, an image that
  fails to start would leave traffic on the previous revision while the
  cleanup deletes that revision's image, and the next cold start
  (`min-instances=0`) would fail. The gdados project was notified to change
  its rule.
- **Source bucket** `run-sources-customer-care-prod-us-east1`: delete objects
  older than 7 days (`deploy/run-sources-lifecycle.json`). The archives are
  only Cloud Build input; the running service never reads them.
- **Firebase Hosting**: `maxVersions: 2` on `plataforma-atendimento-prod` and
  `customer-care-prod` (Hosting API `sites.updateConfig`). The previous version
  allows an instant rollback; older ones are rebuilt from the commit — the
  build is reproducible (`npm ci` on the committed, in-sync
  `package-lock.json`; no external content fetched at build time).
- **Monthly check:** `gcloud artifacts docker images list
  us-east1-docker.pkg.dev/customer-care-prod/cloud-run-source-deploy` shows
  ≤ 2 images; `gcloud storage ls -l gs://run-sources-customer-care-prod-us-east1/services/customer-care-backend/`
  shows nothing older than 7 days; each Hosting site lists ≤ 2 versions.

**Leak found and fixed the same day:** `.gcloudignore` was a denylist that
excluded `app/.env` but not the repo-root `.env`, so every source archive since
2026-08-17 carried the local `.env`, and the 2026-11-27 one also the root
`.venv/` (81 MB). The image itself was never affected (the Dockerfile copies
only `app/` and `prompts/`). The leaked values were local ones only — compared
by hash, none matches a production secret. `.gcloudignore` is now an allowlist
(`Dockerfile`, `app/`, `prompts/`; 166 files, 1.3 MB); the 2026-11-27 archive
was deleted at once and the older ones expire under the 7-day rule.
