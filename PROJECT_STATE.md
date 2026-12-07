# Project State

Last updated: 2026-12-07

## Lifecycle and authority

- **Production RETIRED 2026-12-07 (D-048).** The platform is off the air;
  both Hosting sites redirect (`302`) to the successor chat
  `https://dfptbjfoo9gkv.cloudfront.net/` (`mvp_pa3`). GCP project
  `customer-care-prod` keeps only Firebase Hosting (free plan, billing
  unlinked, project-delete lien); Cloud Run, Artifact Registry, the source
  bucket and all secrets were deleted. The repo remains a local/portfolio
  baseline; `deploy/*.sh` are retired. See `DEPLOYMENT.md`.
- V1 (`specs/001-v1-assisted-customer-service`) is the completed executable
  baseline. Its original acceptance gates completed on 2026-08-10.
- V2 (`specs/002-v2-commercial-product-experience`) is DONE (2026-08-17).
- V3 (`specs/003-v3-measured-n2`) is DONE (2026-08-18).
- Dynamic appointment availability
  (`specs/004-dynamic-appointment-availability`) is DONE (2026-08-19), as
  a separate feature from V2/V3. Its real booking/identity/payment follow-on
  remains deferred.
- Dynamic pricing and guided booking selection
  (`specs/005-dynamic-pricing-and-guided-booking`) is DONE (2026-08-19,
  D-032), also separate from V2/V3. Implements `price_lookup` and
  corrects `preco`/`pagamento` Q&A content; adds N2-only, embedding-
  assisted guided booking selection. `insurance_lookup`/`convenio` and any
  extension of Constitution Amendment 1.1.0 remain deferred.
- Four specification cycles were authorized 2026-08-20 (D-036/D-037/D-038/
  D-039): `specs/006-specialty-scheduling-breadth`,
  `specs/007-completed-booking-visibility`,
  `specs/008-customer-facing-draft-status`, and
  `specs/009-two-phase-clinical-evidence`. **006/008/009 are DONE
  (2026-08-20)** — implementation plus a full credential-backed closure
  session (real Postgres, real embeddings, real LLM calls). **007 remains
  CONDITIONAL** — its own new `v7.spec.ts` has one unresolved intermittent
  failure; see "Immediate next action" below for the closure evidence
  summary.
- **Governed autonomous response (`specs/010-governed-autonomous-response`)
  is DONE (2026-08-20, D-041).** Merges V4 (N3 governed autonomy) and V9
  (N4 HOTL) as roadmapped into one package, ratifying Constitution
  Amendment 1.2.0 — the first-ever narrow, bounded exception letting an
  LLM-generated draft reach the customer without a per-message operator
  click, beyond AA-10's own pre-existing fixed-template exception
  (Amendment 1.1.0). Never immediate by default (a real, operator-
  configurable veto window — which may be set to 0 seconds), always
  gated to real `ANSWER` evidence from the existing automatic-draft
  trigger only, default-off at every level (per-category policy, global
  kill switch), fully audited. Implemented and closed with
  credential-backed evidence in one session, not deferred — see
  `specs/010-governed-autonomous-response/acceptance.md` for the full
  record, including two real Playwright regressions this cycle's own UI
  additions caused (found and fixed the same session) and one
  found-but-unrelated pre-existing `v3.spec.ts` fragility left
  undisturbed.
- **Ungoverned fictional-demo autonomy (`specs/011-ungoverned-fictional-demo-autonomy-n5`)
  is DONE (2026-08-21, D-042).** A second, independent autonomy
  exception, ratifying Constitution Amendment 1.3.0: when N5's own kill
  switch is on (default off, entirely separate from Amendment 1.2.0's
  switch), every AUTOMATIC-eligible customer message gets an autonomous
  reply with no evidence/category requirement — additive only, never
  overriding an already-grounded governed (010) answer. Justified solely
  by this project's nature as a technical-portfolio/interview-
  demonstration system, not a real clinical service; Amendment 1.3.0
  clause (e) makes the exception void without the customer-facing
  "fictional technical demonstration" disclaimer this cycle added as a
  prerequisite (`frontend/src/main.tsx`'s `.disclaimer-banner`, on both
  the customer landing page and the operator login screen). Also made
  the automatic-trigger idle debounce (`AUTOMATIC_TRIGGER_IDLE_SECONDS`,
  previously a fixed constant) operator-configurable
  (`system_settings.automatic_trigger_idle_seconds`), shared by both
  autonomy mechanisms. Implemented and closed with credential-backed
  evidence in one session, including a real live browser verification —
  see `specs/011-ungoverned-fictional-demo-autonomy-n5/acceptance.md` for
  the full record, including one real Playwright regression this cycle's
  own UI addition caused (found and fixed the same session) and one
  update to `v7.spec.ts`'s already-known pre-existing intermittency
  (found to also reproduce in isolation, not only full-suite context).

## V1 baseline

V1 provides anonymous per-tab web conversations, authenticated operator
service, manual queue/capacity, global N1/N2 modes, RAG ingestion/retrieval,
internal AI drafts, explicit operator send, clinical-only customer citation
exposure, and append-only audit events. The V1 hard safety boundaries remain in
force while V2 is designed: no direct AI send, no raw anonymous token at rest
or in URLs/logs, server-side authorization/exposure enforcement, and manual
service when AI/RAG fails.

The 2026-08-10 acceptance record covers PostgreSQL 17/pgvector migrations,
ingestion (57 clinical parents, 570 children, 86 Q&A records), N1/N2 API and
E2E paths, capacity, security negatives, real-provider smoke, and the normal
quality gates. Refer to `specs/001-v1-assisted-customer-service/acceptance.md`
and `analysis.md` §9 for details.

## V1 post-acceptance refinements (committed)

The post-acceptance refinements are committed at `c150e6c` (2026-08-11); the
working tree is clean. An earlier version of this section described them as
uncommitted — that was stale from the moment it was written, since it was
authored in the same commit that landed them. Corrected 2026-08-12 during the
independent closure review below.

They cover:

- preserved multiline rendering for customer and operator messages;
- renamed operator control `Assumir controle`;
- concise customer-ready draft prompt/provider behavior, without an artificial
  completion-token ceiling;
- retrieval-specific behavior: clinical rank-one result yields the complete
  parent document for explicit send; administrative Q&A is interpreted by the
  LLM; no-evidence replies stay general/clarifying and safe;
- manual evidence results now show full content and matching clinical child
  excerpt, but remain evidence-only in V1;
- V1 spec/plan/tasks/OpenAPI/acceptance/analysis updates and deterministic
  provider regression tests supporting those behaviors.

The refinements are recorded in V1 `analysis.md` §§11–15. Frontend lint,
TypeScript, Vitest, and production build passed; Python compilation and the
deterministic generation strategy tests passed; the Compose stack was healthy.

## Independent closure review — 2026-08-12

A read-only closure review (`PROMPT_REVIEW_V1_CLAUDE.md`) verified the above
refinements against the running code, then reran the previously-outstanding
gates with human authorization. Full detail in V1 `analysis.md` §16.

- Backend `ruff`, `mypy`, and `pytest` (13/13): pass.
- Frontend ESLint, TypeScript, Vitest (5/5), production build: pass.
- Credential-backed E2E against a rebuilt Compose stack with a real
  `OPENAI_API_KEY`: `smoke_core`, `smoke_n2`, `smoke_concurrent_capacity`,
  `smoke_ingestion_changed`, and `smoke_real_provider` all pass.
- `smoke_resilience` initially failed to exercise its intended assertion: the
  retrieval-specific refinement above (clinical rank-one → full parent
  document) never calls `configured_generation_provider()` for a triggering
  message whose top evidence is clinical, so the test's provider-failure
  monkeypatch had nothing to intercept. **Fixed 2026-08-13** (`analysis.md`
  §17): the test now also patches `full_parent_draft` to `None` so it reaches
  the provider call deterministically, independent of retrieval ranking.
  Reconfirmed passing, along with the rest of the smoke suite.
- The `dynamic_data_required=true` finding (administrative evidence with
  literal internal identifiers such as `scheduling.available_offers` reaching
  the LLM with only a prompt-level, not code-level, safeguard) is confirmed
  still present. The human decision on its correction is recorded in
  `DECISIONS.md` D-028 and `ROADMAP.md`: the correction is planned, not
  implemented in V1, and its execution enters V2 planning. This is authorized
  future scope, not an open V1 defect, so it does not block V1 closure.

**V1 closure verdict: GO** (`analysis.md` §17, 2026-08-13). Both items open at
the 2026-08-12 CONDITIONAL GO are resolved.

## V2 handoff

Read `CLAUDE_CODE_HANDOFF.md` after this file. The V2 draft specification
captures only decisions already made by the human:

- professional customer/operator experience;
- customer-safe display/copy of the conversation token;
- operator-selected evidence from manual search, with full clinical parent
  expansion for explicit send and Q&A evidence for LLM composition;
- operator-selected customer and operator message context for draft generation;
- durable traceability/audit of selections, expansions, generations, and final
  sends.

It also lists the product decisions that require clarification before a V2 plan
or code can be honestly produced.

## V2 implementation — DONE (2026-08-17)

All 11 phases of `specs/002-v2-commercial-product-experience/tasks.md`
(T000-T131) are complete, committed, and pushed to `main`:

- **Phase 1** — migrations (`conversations`/`ai_generations` new columns,
  `message_selections`, `content.qa_dynamic_bindings`,
  `content.knowledge_dynamic_fixture`).
- **Phase 2 (V2-2)** — 8-character ambiguity-free customer token; IP-keyed
  rate limiter with escalating lockout (default 30 failures/window, raised
  from an initial 5 per human instruction after Phase 2 landed).
- **Phase 3 (V2-4)** — operator-selected conversation-message context
  (`message_selections`), default trailing-customer-run selection,
  "desmarcar conversas".
- **Phase 4 (V2-7 manual)** — "Gerar rascunho" manual trigger; no
  "Regenerar" control (removed the V1 regenerate endpoint entirely).
- **Phase 5 (V2-3)** — "Buscar evidências" single-hit selection,
  deterministic clinical-full-parent / Q&A-LLM branches.
- **Phase 6 (V2-7 automatic)** — typing heartbeat + lazy 8-second
  automatic-draft debounce, no scheduler/WebSocket.
- **Phase 7 (V2-6)** — dynamic-evidence safety correction (D-028): the
  original V1 closure finding is now closed with deterministic,
  allowlist-only `{{variable}}` substitution and a unified audit-only
  fallback for every failure mode.
- **Phase 8 (V2-8)** — knowledge-base CRUD (Q&A + clinical parent/child),
  soft delete, idempotent re-embed, full audit coverage.
- **Phase 9 (V2-1)** — professional design-system redesign of both SPAs;
  the backend-authority audit this phase required found and fixed two
  real UI gaps where a control could be offered that the backend would
  reject.
- **Phase 10** — audit/observability convergence; found and fixed one
  real gap, a specified-but-unimplemented audit event
  (`anonymous_access.token_validation_rate_limited`).
- **Phase 11** — acceptance automation and final convergence; found and
  fixed one more real gap (write-time dynamic-binding allowlist
  validation, documented but unimplemented), added the 5 remaining E2E
  scenarios (T124-T128), and executed the full `acceptance.md` protocol.

`specs/002-v2-commercial-product-experience/acceptance.md`'s Execution
record (2026-08-17) covers all 11 `spec.md` §5 acceptance outcomes, all
passing. `analysis.md` §6 records the Phase 11 convergence review. All V1
safety invariants (explicit-send-only, append-only audit, no
chain-of-thought persistence, server-side citation/authorization
enforcement, manual fallback on AI/RAG failure) were re-verified intact
under every new V2 trigger path.

Three real implementation gaps were found across Phases 9-11 by
dedicated backend-authority/audit/data-model convergence checks rather
than by the phase-by-phase build gates (which all passed throughout) —
each is now closed with regression coverage. This is the expected shape
of a convergence pass: it catches drift between "what the spec/plan says
must exist" and "what got built," which passing build-time tests alone
cannot catch by construction.

## Production deployment — DONE (2026-08-17)

Decided (D-029) to prioritize deploying the completed V1+V2 system ahead of
starting V3. Live at:

- Frontend: `https://plataforma-atendimento-prod.web.app` (Firebase Hosting
  site `plataforma-atendimento-prod`, target `production`). Automatic TLS,
  `/api/**` rewrite to Cloud Run. The project's undeletable default site
  (`customer-care-prod.web.app`, Firebase disallows removing a default
  site) now serves only a static redirect page (target `legacy`) — see
  `DEPLOYMENT.md`.
- Backend: Cloud Run service `customer-care-backend`, region `us-east1`
  (GCP Always Free tier is region-restricted; chosen as the eligible region
  closest to the majority-Brazil target audience), `min-instances=0`.
- Database: Neon serverless Postgres, region `us-east-1` (N. Virginia),
  Postgres 17 (matched to local dev), pgvector enabled, migrated and fully
  ingested (713 records, 656 real embeddings).
- Data remains synthetic/demo only — infrastructure change, not a
  Constitution Article VI change.

Full runbook, cost expectations, and the real gotchas hit during this first
deploy (extra GCP APIs needed beyond the obvious three, a persistently-403ing
`firebase projects:addfirebase` CLI call worked around via the Firebase
Console) are in `DEPLOYMENT.md`'s "Production deployment" section — read that
before attempting a second deploy or tearing this one down.

## V3 implementation — DONE (2026-08-18)

All 13 phases of `specs/003-v3-measured-n2/tasks.md` (T000-T134) are
complete and committed to `main`:

- **Phase 1-2** — `content.categories` shared registry (backfilled from
  both `qa_entries.category` and `documents.cancer_type`, resolved
  2026-08-18 after human pushback on an earlier admin-Q&A-only draft),
  `ai_generations` new columns, `category_slug` derivation
  (`derive_category_slug()`).
- **Phase 3 (V3-1)** — `classify_generation()`'s eight-tag taxonomy,
  computed entirely from existing durable facts; `mark-incorrect`/
  `escalate` endpoints (retroactive, idempotent, tag-only — no queue).
- **Phase 4 (V3-2)** — quick-approve (no new endpoint — reuses the
  existing send path); the `STALE_GENERATION` guard added here caught a
  real, organic race during its own live verification (a manual draft
  legitimately superseded by an automatic one) and later required a
  matching fix to `smoke_n2.py` in Phase 12.
- **Phase 5 (V3-6)** — regenerate-with-instruction. Found and fixed a
  real pre-existing V2 bug while implementing this: `draft()` never
  actually computed/passed `prior_generation_id` despite V2's own
  spec/acceptance claiming it worked.
- **Phase 6 (V3-8 ×V3-1)** — guided category/dynamic-table/column
  selectors (live `information_schema` introspection via
  `sqlalchemy.inspect()`, scoped to the allowlist); "transformar em Q&A".
- **Phase 7 (V3-5)** — evaluation cases, structurally isolated (no FK
  to conversations/generations), no auto-rerun mechanism.
- **Phase 8 (V3-9)** — automatic-draft countdown
  (`automatic_draft_status()`, read-only mirror of the trigger guard).
- **Phase 9-10 (V3-7, V3-10, V3-11)** — clear/reset, scroll-to-top
  (scoped to evidence selection only), confirm-before-close on both
  surfaces.
- **Phase 11 (V3-3/V3-4)** — `docs/metrics/v3_queries.sql` (4
  documented, zero-write-route queries); found and fixed a real
  `GROUPING SETS`/`COALESCE` bug that conflated a trigger's "no
  category" subtotal with its "all categories" subtotal.
- **Phase 12** — audit-catalog/V1-V2 regression consolidation; the full
  pre-existing 9-script `smoke_*` suite passes (one script needed a
  narrow fix — see Phase 13 below).
- **Phase 13** — acceptance automation and final convergence. Found and
  fixed two more real gaps: **a genuine V2-era security defect** (the
  V2-2 rate limiter's client key collapsed every customer behind this
  project's one reverse-proxy hop onto one shared value, making its
  lockout global instead of per-customer — `DECISIONS.md` D-030, fixed
  as an approved V2 correction), and a `contracts/openapi.yaml` schema
  drift (`AIGeneration`'s two operator-id fields were documented but
  never returned).

`specs/003-v3-measured-n2/acceptance.md`'s Execution record (2026-08-18)
covers all 13 `spec.md` §5 acceptance outcomes (sections A-P), all
passing. `analysis.md` §6 records the Phase 13 convergence review. All
V1/V2 safety invariants (explicit-send-only, append-only audit, no
chain-of-thought persistence, server-side citation/authorization
enforcement, manual fallback on AI/RAG failure, N1/N2 mode boundaries)
were re-verified intact under every new V3 trigger/tag path — the full
`v1.spec.ts`/`v2.spec.ts`/`v3.spec.ts` Playwright suite (12 scenarios, 1
skipped by design) now passes together in a single bare `playwright test`
run, confirmed stable across repeated runs.

Six real implementation gaps were found across this cycle by dedicated
convergence/regression checks rather than by the phase-by-phase build
gates (which all passed throughout) — each is now closed with regression
coverage.

## Dynamic appointment availability — DONE (2026-08-19)

All 10 phases of `specs/004-dynamic-appointment-availability/tasks.md`
(T000-T082, plus AA-10's T090-T098) are complete and committed to `main`:

- a narrowly activated `scheduling` schema with 4 specialties/12
  professionals, real synthetic price/duration data, and a purely
  read-only allowlisted `appointment_availability` resolver;
- an authenticated, idempotent operator action that maintains exactly
  1 generalist slot at D+1 and 3 at D+7, bounded to business days/hours
  and serialized under concurrent clicks with a Postgres advisory lock;
- deterministic dynamic answers with no LLM rewrite, safe abstention for
  every other resolver name, append-only provenance, and an operator UI;
- AA-10's one Constitution Amendment 1.1.0 exception: a fixed simulated
  CPF/payment-confirmation script, no booking/payment/identity state,
  every autonomous message tagged/audited, and the exception structurally
  confined to one construction function and one trigger.

The Phase 10 convergence pass found one material AA-10 false-green:
ordinary customer-message persistence retained raw CPF/payment replies
before parsing even though the spec forbade it. The HTTP path now parses
only request-local input and stores fixed disclosure markers for those two
customer steps; the real HTTP smoke directly verifies `Message` and
`AuditEvent`. The independently rerun structural containment test passed
4/4, and the database `messages_check` provides a second containment
boundary.

Acceptance against rebuilt Compose containers and real Postgres:
backend ruff/mypy/pytest (119), frontend lint/typecheck/Vitest (17)/build,
all 16 actual `smoke_*.py` scripts, and Playwright (11 passed, 1
intentional maturity-mode skip) all pass. See `acceptance.md`'s Execution
record and `analysis.md` §18. D-031 is now implemented. Real appointment
booking/holds, identity persistence, payment processing, other resolver
names, and a scheduling CRUD remain deferred.

## Production deployment of V3+004 — DONE (2026-08-19)

Deployed the same day as 004's closure: migrations applied to Neon
(`scheduling` schema, AA-10 columns, `messages_check` widening), corpus
re-ingested, backend redeployed to Cloud Run
(`customer-care-backend`, ~89.4MB image), frontend redeployed to Firebase
Hosting. Verified with a real end-to-end draft generation (not just
`/health`/`/ready`, per this document's own standing incident lesson) and
the `ensure-availability` seed action (idempotency confirmed with a
second call). Validation-created conversations truncated afterward per
`DEPLOYMENT.md` step 5. Production now serves V1+V2+V3+004 together for
the first time. `teste_humano.md` was updated the same day with manual
test coverage for everything new in V3 and 004.

## Dynamic pricing and guided booking selection — DONE (2026-08-19, D-032, corrected D-033/D-034/D-035)

All 9 phases of `specs/005-dynamic-pricing-and-guided-booking/tasks.md`
(T001-T086) are complete and committed to `main`:

- **Phase 1** — two additive migrations:
  `customer_service.appointment_offer_presentations` (GB-1's persisted-
  offer table) and a widened `ai_generations.trigger` CHECK
  (`'GUIDED_SLOT_SELECTION'`/`'GUIDED_CONFIRMATION'`).
- **Phase 2 (PM)** — content correction: the 3 non-price-specific `preco`
  entries and all 4 `pagamento` entries rewritten as static, accurate
  text (the old `pagamento` content described a fictional payment link/
  timer that contradicted AA-10's real sim/não step); `convenio`
  untouched.
- **Phase 3 (PL)** — `resolve_price_lookup()`, a real named resolver
  reusing 004's `professional_specialties.fixed_price_cents` (no new data
  source), registered in `NAMED_RESOLVERS`.
- **Phase 4 (GB-1)** — `resolve_appointment_availability()` now also
  returns its offered rows; a new `scheduling/guided_booking.py` module
  persists them (specialty/professional/time description + embedding) per
  resolving generation.
- **Phase 5-6 (GB-2/GB-3/GB-4/GB-5)** — two new `generate_draft()`
  branches: slot-choice interpretation (embedding-similarity against the
  persisted offers) and confirmation-intent interpretation (embedding-
  similarity, margin-gated, against a fixed affirmative/negative reference
  set) — both produce an ordinary internal draft, never an autonomous
  send. A genuine mid-implementation finding: the first threshold design
  (a single guessed constant) failed against real embeddings — recalibrated
  from measured real-provider distances (`SLOT_CHOICE_DISTANCE_THRESHOLD=0.68`,
  `CONFIRMATION_MARGIN_THRESHOLD=0.08`), documented inline in
  `guided_booking.py` and `acceptance.md`.
- **Phase 7** — structural containment: `booking_script/*` verified
  byte-for-byte unmodified with zero import coupling
  (`test_005_booking_script_containment.py`), so Constitution Amendment
  1.1.0's AA-10 exception is unchanged and not extended, matching the
  human's explicit 2026-08-19 decision. Full regression suite reconfirmed
  green (139 backend tests, up from 129; all 17 `smoke_*.py` scripts,
  including the new `smoke_v5_guided_booking.py`).
- **Phase 8** — `acceptance.md`'s Execution record (9 areas, all PASS)
  and `analysis.md`'s convergence review (verdict GO). Two pre-existing
  regression tests were updated because this feature's own new capability
  (`price_lookup`) superseded their old "still abstains" assumption —
  documented inline, not silently changed.
- **Phase 9 — correction (D-033), same day.** Real use immediately
  surfaced two defects Phase 5-6's own design missed: embedding
  similarity cannot resolve ordinal replies ("segunda opção", "3") at
  all — not a threshold problem, a category mismatch — and the standalone
  confirmation step (original GB-4) led nowhere without the customer
  independently typing a booking-intent phrase, which felt broken in
  practice. Fixed with (a) a deterministic ordinal/positional parser tried
  before embedding similarity, and (b) removing the standalone confirm
  step entirely — GB now goes directly from a chosen slot through CPF and
  payment, reusing `booking_script.parsing`'s exact deterministic parsers
  (`extract_cpf`/`extract_payment_confirmation`, the one disclosed,
  narrow import from `booking_script/*` — `booking_script/service.py`
  itself remains untouched) — while staying entirely inside N2, one
  operator click per step, per the human's original D-032 decision. The
  now-dead embedding-based confirmation design
  (`CONFIRMATION_MARGIN_THRESHOLD`, reference-phrase classification) was
  removed rather than left unused. A second real finding, caught only by
  writing the actual end-to-end smoke test: raw CPF/payment replies can't
  be read from a persisted `Message` at draft-generation time, since
  they're already redacted by then — fixed by interpreting them
  synchronously at message-creation time instead (mirroring AA-10's own
  request-local-only principle) and staging only the safe result on two
  new transient `conversations` columns. 153 backend tests pass (was
  139); full smoke suite re-run green, including AA-10's own
  `smoke_v4_booking_script.py`, unaffected.
- **Correction (D-034), same day.** Further real use found (a) a
  completed booking never stopped being "the pending offer set" — the
  next customer message, even an unrelated clinical question, still
  matched the same stale offers — fixed by checking whether the flow has
  actually reached `GUIDED_BOOKING_COMPLETE`; (b) a genuinely uncovered
  clinical question could still surface a substantively wrong `ANSWER`
  draft — fixed with a reranking step (`GenerationProvider.rerank_clinical`)
  where the fixed clinical-deflection text competes, via one real LLM
  judgment call, against whatever the normal pipeline produced, scoped
  outside the GB flow and never applied against a matched clinical
  document. New audit event `ai.clinical_deflection_applied`. 159 backend
  tests pass.
- **Correction (D-035), same day, human-requested after using D-033's
  flow.** "Voltar"/"Cancelar"/"Alterar horário" (and variations) now step
  the customer back to a fresh slot choice, both at the CPF step and the
  payment step — re-presenting the same originally offered set, never a
  fresh query, via a new `trigger='GUIDED_SLOT_RESELECTION'`. The GB-2/
  GB-4 message texts were reformatted to multi-paragraph text ending with
  a "Digite Voltar para escolher outro horário." hint, matching the exact
  format specified. Implementation surfaced a real bug: the existing
  post-completion exclusion (D-034) checked whether `GUIDED_CPF_CONFIRMED`
  had *ever* occurred after the offer resolution — true by construction
  once the payment step is reached — which permanently blocked "voltar"
  there; revised to check only the *latest* GB-flow trigger, so a later
  "voltar" correctly un-excludes a set even after CPF was confirmed,
  while D-034's original post-completion fix (keyed on the terminal
  `GUIDED_BOOKING_COMPLETE` state) is unaffected. Also answered a related
  human question (logged in `ROADMAP.md`, not implemented): explicit
  calendar dates like "23/11/2026" are not currently parsed by
  `extract_parameters` — only relative keywords. 178 backend tests pass.

Not yet deployed to production as of this writing — batch with the next
scheduled deploy per this project's standing deploy-cadence practice, not
reactively.

## Immediate next action for Claude Code

V1 remains closed (GO, 2026-08-13); V2, V3, dynamic appointment
availability, and dynamic pricing/guided booking selection are all DONE.
V3+004 are live in production; 005 is committed but not yet deployed —
batch it with the next scheduled deploy.

**006/007/008/009 are all DONE (2026-08-20).** All four packages
authorized 2026-08-20 (D-036/D-037/D-038/D-039) — `specs/006-specialty-
scheduling-breadth`, `specs/007-completed-booking-visibility`,
`specs/008-customer-facing-draft-status`, and `specs/009-two-phase-
clinical-evidence` — completed implementation and then, per the human's
explicit "é melhor fechar a rodada primeiro? se sim, podemos iniciar?"
authorization, a full credential-backed closure session against a real
Compose stack (real Postgres/pgvector, real `text-embedding-3-small`
embeddings, real `gpt-5-mini` generation). **006/008/009 are DONE with a
GO verdict. 007 is CONDITIONAL, not yet DONE** — see below. Each
package's `spec.md`/`plan.md`/`data-model.md`/`tasks.md`/`acceptance.md`/
`analysis.md` is complete; see each package's own `acceptance.md` for its
outcome-by-outcome evidence table.

**009** — `EvidenceCandidate` (replacing `ManualEvidence`) two-phase
clinical-evidence reveal. **008** — `customer_draft_status()`/
`preparing_response` customer-facing draft cue. **007** — `scheduling.
appointment_bookings` + `guided_booking_selected_offer_id`, booking-
summary write triggers and read-side rendering on both operator/customer
pages. **006** — SC (6 new Q&A entries), SS (4 support specialties/12
professionals, zero resolver code change), SV (`ensure_wide_availability()`,
"Preencher agenda ampla" button, every specialty/business day through
2026-12-30), ND (`extract_date_intent`/`StructuredDateIntent`, opt-in
`allow_llm_date_fallback`).

**Credential-backed closure evidence (2026-08-20), covering all four
packages together:**

- Backend `pytest`: **217/217 pass** against a real seeded Postgres.
- Full `smoke_*.py` suite: **18/18 pass** (17 pre-existing +
  `smoke_v6_specialty_scheduling_breadth.py`), including real embedding
  retrieval and real LLM date-intent extraction.
- Frontend Playwright (`v1`-`v3`, `v7`-`v9`, one full-suite run):
  **16 passed, 1 skipped** (N1-only test, correctly skipped under this
  N2-configured stack), **1 remaining intermittent failure** in
  `v7.spec.ts` (package 007's own new file — see its `acceptance.md`).
- **D-040 (approved V1 correction):** `v1.spec.ts`'s acceptance test
  initially showed a consistent, deterministic failure (not a flake) —
  root-caused to a real V1-era bug in `frontend/src/main.tsx`'s queue
  item button: the id `<span>` and the conditional unread-count `<span>`
  had no whitespace between them in the JSX, so the button's raw
  `textContent()` (what the test captured) and its computed accessible
  name (what Playwright's `getByRole` actually matches against) diverged
  whenever `unread_customer_messages > 0` — which is always true for a
  freshly-claimed, unanswered conversation, making this deterministic in
  practice, not occasional. Predates this cycle by one commit (`78b959a`,
  the unread-badge feature); confirmed unrelated to 006-009 via
  `git diff HEAD`. Fixed with the human's explicit authorization: added
  `{" "}` between the two spans (`frontend/src/main.tsx`). Verified
  passing reliably afterward.
- Real defects found and fixed by actually running each suite against
  real data (not just written-but-unexecuted tests) — see each package's
  `acceptance.md` "Credential-backed closure" section for detail: **006**
  — two `TestPeriodFiltering`/`TestZeroMatchAbstain` tests whose fixture
  assumptions SV's own wide-seeding invalidated, plus a `zip(strict=True)`
  test-authoring bug; **007** — three real bugs in `v7.spec.ts` itself
  (a missing "Usar sugestão" click that silently no-op'd every send; a
  checkbox-selection race that could re-select the previous customer
  message instead of the latest one; a stale-draft-text race where a
  wait could be satisfied by leftover text from a prior step or a
  concurrent automatic-trigger draft) — all fixed, but **one further
  intermittent failure remains unresolved**, reproducing only in the
  full-suite context, not in isolation; see its own `acceptance.md` for
  the full investigation; **008** — two real-LLM-latency timing issues in
  `v8.spec.ts` (widened timeout, restructured one assertion to avoid a
  race with the automatic trigger); **009** — a CSS
  descendant-vs-direct-child locator regression in `v3.spec.ts` once
  `EvidenceCandidate` started nesting `.message-body` inside
  `.draft-panel`. Two content/test bugs found pre-closure in 006 (a
  `"hormonal"`/`"hormonais"` keyword-matching gap, a test-authoring
  calendar-fact error) remain fixed as previously recorded.
- **Operational note for future sessions**: `smoke_ingestion_changed.py`
  deliberately re-ingests the full catalog with
  `DeterministicTestEmbeddingProvider` to test the ingest job's
  re-embedding logic. Since this sandbox has one shared dev database, not
  an isolated test DB, running that script at any point silently reverts
  every catalog embedding to test hashes — breaking real-embedding
  retrieval for any Playwright/manual work done afterward, with no error
  or warning. If real-embedding retrieval starts producing seemingly
  random results, check `SELECT embedding_model, count(*) FROM
  content.qa_entries GROUP BY embedding_model` first, before assuming a
  product or test-authoring bug. Re-ingest via
  `OpenAIEmbeddingProvider`/`ingest(Path("/workspace/documents"), provider)`
  to restore it. This session's own v7.spec.ts investigation lost
  significant time to this exact trap before it was identified.

**Two pre-existing issues found during this closure session, neither
caused by 006/007/008/009 and neither fixed (both need an explicit human
decision before any correction, per this project's standing correction-
authorization discipline):**

1. **Fresh-DB migration bootstrap gap**: `20260818_0001`'s
   `content.categories` backfill (`INSERT ... SELECT DISTINCT category
   FROM content.qa_entries ...`) runs *before* the first knowledge
   ingestion on a genuinely fresh database (migrate-then-ingest is the
   documented `quickstart.md` order), so on that specific path it
   backfills nothing and ingestion then fails on
   `documents_cancer_type_fkey`/`qa_entries_category_fkey` violations.
   Worked around this session with a direct SQL insert of the needed
   category rows, never touching the migration itself. Pre-dates this
   cycle; needs its own authorized correction (likely a small forward-only
   migration or an ingest-time upsert) before the next genuinely-fresh-DB
   bootstrap (e.g. a new environment or CI run) hits it again.
2. **`v1.spec.ts`'s queue-button-label race** (see the Playwright bullet
   above) — reproduces consistently (3/3 runs this session) in
   `six independent customers, capacity, hidden N2 draft, explicit send
   and take-over`, pinning a click to a captured `Em atendimento …`
   button label that can go stale by click time. Predates this cycle by
   one commit (`78b959a`, the `unread_customer_messages` queue badge);
   confirmed unrelated to 006-009 via `git diff HEAD` showing no file
   this cycle touched is involved. V1-era test, out of this cycle's scope
   to fix without separate authorization.

Real appointment booking/holds/payment/identity, `insurance_lookup`/
`convenio`, and a scheduling CRUD remain separate future work.

**Everything through package 011 is committed, pushed, and deployed to
production** as of 2026-08-21 (005-011, D-040/D-041/D-042, migrations
through `20260821_0005`) — see "Production deployment" further below in
this file for the deploy record. 007 remains presented as **CONDITIONAL**,
not DONE, in every doc that references it — its `v7.spec.ts` intermittency
is still unresolved (see `analysis.md` update in package 011: it now also
reproduces in isolation, not only full-suite context).

Constitution Amendment 1.2.0 (010, N3/N4 governed autonomous response) and
Amendment 1.3.0 (011, N5 ungoverned fictional-demo autonomy) are both
implemented and closed — see their own packages' `acceptance.md`. Both
autonomy mechanisms are default-off at every level in production; no
behavior changes for a real visitor until an operator explicitly enables
a category/kill switch. `ROADMAP.md`'s priority ordering names Telegram as
the next open item, unless a new cycle is authorized first.

## D-043 correction — DONE (2026-08-21)

Human-reported from a real conversation run against this session's own
rebuilt local Docker stack (not production): N5 discarding an
already-grounded answer for a fresh evidence-free one, AA-10's
`booking_script` racing ahead of GB's own slot-choice step, the resulting
booking summary missing date/time, and a genuine follow-up question left
entirely unanswered. All four traced to root cause and fixed the same
session — full detail in `DECISIONS.md` D-043. Three files changed:
`ai/router.py` (`maybe_open_autonomous_window()`), `anonymous_access/router.py`
(gates `advance_booking_script()` on GB's own pending-offer check),
`scheduling/guided_booking.py` (`latest_unconfirmed_offer_generation_id()`
now also recognizes a `booking_script`-completed booking; `_parse_ordinal_choice()`
no longer misreads "primeira"/"segunda"/"terceira"/"quarta" embedded in an
unrelated sentence as a slot choice). Verified: full backend `pytest`
(238/238, excluding `test_appointment_seeding.py`'s own pre-existing,
unrelated collision with a real conversation left in this shared dev DB
by this session's own investigation — confirmed via `git diff` to predate
and be independent of these fixes), ruff/mypy clean, and three
credential-backed smoke scripts against the real rebuilt stack (real
Postgres, real embeddings, real `gpt-5-mini`): `smoke_v5_guided_booking.py`
(new regression: a generic booking phrase replying to GB's own offers no
longer reaches `booking_script`), `smoke_v11_ungoverned_n5.py` (new
regression: N5 delivers an existing grounded generation verbatim — same
`ai_generations.id`, same `draft_text` — never a fresh LLM call),
`smoke_v4_booking_script.py` (rewritten — see below).

**Accepted, human-confirmed consequence:** the booking_script fix, combined
with a pre-existing property of `has_recent_resolved_availability()`
(shadowed by GB's own later generations once GB's flow starts), makes
AA-10's `booking_script` standalone HTTP entry point structurally
unreachable now, in every real scenario — confirmed by direct testing,
including an attempt to reach it via a legitimate "second booking after
an already-completed one" scenario, which still doesn't reach it. GB is
now the only real path to a completed booking. `booking_script/service.py`
itself is unmodified; Constitution Amendment 1.1.0's exception remains
exactly as narrow as authorized, its scripted-message/redaction/audit
logic still fully proven correct at the unit level
(`test_booking_script_flow.py`, unaffected — calls it directly). Human
explicitly chose to accept this rather than revisit AA-10's design.
`smoke_v4_booking_script.py` was rewritten accordingly: it now proves
non-reachability (the D-043 regression itself) and AA-10's still-empty
dormant tables, rather than the no-longer-reachable full scripted flow via
real HTTP.

One session-specific incident during this correction, disclosed to the
human as it happened: an over-broad SQL cleanup of orphaned test-fixture
`ai_generations` rows (filtered by `provider IN ('test','ungoverned-n5')`)
also deleted one real message/generation from the `74f84ad5` conversation
under investigation, since that conversation's own N5 send happened to
share the same `provider` value as the test fixtures being cleaned up.
The diagnosis itself was unaffected (already fully recorded before the
cleanup ran); no other real data was touched. Lesson recorded for future
sessions: never scope a cleanup query by a column value alone when real
and synthetic rows can share it — scope by conversation id / a dedicated
fixture-only marker instead.

## D-043-2 correction — DONE (2026-08-21)

Human-reported from a second real conversation
(`c5215b3c-5569-452c-bc95-e615b5e901bb`), run against D-043's own rebuilt
stack immediately after that fix shipped. Two further gaps, both the same
root theme as D-043 itself: generation-composition logic written under an
unconditional "a human reviews before send" assumption, never reconciled
with autonomous send. Full detail in `DECISIONS.md` D-043-2.

- A bare "Oi" autosent an entire, unrelated clinical parent document —
  `full_parent_draft()`'s clinical-rank-one shortcut has no relevance
  threshold at all (safe under N1/N2 because an operator judged
  relevance; never revisited for N3/N4/N5). Calibrated against real
  `text-embedding-3-small` scores: noise (~0.31-0.36) vs. genuine
  on-topic matches (0.42-0.63). Gated with
  `_AUTONOMOUS_CLINICAL_MIN_SCORE=0.40` — **autonomous send only**;
  N1/N2 manual drafting is completely unaffected.
- Three customer replies GB correctly interpreted ("Opção 3", "Terceira
  opção", "Dra. Renata" — all three resolved to the same real slot) got
  no reply at all: GB's own generations never carry `trigger=="AUTOMATIC"`
  (D-032's own decision, made before N5 existed), so
  `maybe_open_autonomous_window()`'s eligibility guard excluded every one
  of them. Once D-043 made `booking_script` unreachable, GB became the
  only real booking path, and an unattended conversation now dead-ended
  at GB's first step. Human decision: extend **N5 only** (never N3/N4) to
  also cover GB's own trigger values — GB's output is always a fixed,
  deterministic template, at least as safe as AA-10's own
  Amendment-1.1.0-covered autonomous messages.

Verified: full backend `pytest` (247/247, 9 new tests — 3
`TestGuidedBookingEligibility`, 3 `TestClinicalRelevanceGate`, excluding
`test_appointment_seeding.py`'s pre-existing unrelated collision),
ruff/mypy clean, and `smoke_v11_ungoverned_n5.py` extended with two new
real end-to-end scenarios against the rebuilt stack (real Postgres, real
embeddings, real `gpt-5-mini`): a full GB pick-then-CPF-prompt exchange
autonomously delivered with no operator send, and a bare "Oi" confirmed
to no longer autosend a raw clinical document.

**Operational note confirmed again this session:** `test_governed_autonomy.py`
and `test_ungoverned_n5.py` both assume `system_settings.n5_kill_switch_enabled`
starts `false` — this shared dev DB's own live/demo state has it `true`
(intentional — N5 is meant to be on for demo purposes). Running either
file's full suite while that's the live value produces spurious
`ERROR`s/`FAILED`s unrelated to any code change (confirmed by running
clean with the switch forced `false` — 247/247 pass — then confirming the
exact same pre-existing pattern reproduces with it `true`, both before
and independent of this session's own fixes). Not fixed as part of this
correction — a pre-existing test-isolation gap orthogonal to the 6 real
defects (4 from D-043, 2 from D-043-2) this session closed. Before
running either file's full suite, check/temporarily clear
`n5_kill_switch_enabled` and restore it afterward, matching the exact
value found (`autonomy_kill_switch_enabled=false`, `n5_kill_switch_enabled=true`
as of 2026-08-21).

## Appointment-availability continuity + operator booking-offer action (`specs/012-…`) — implemented 2026-08-27 (D-044), closure CONDITIONAL

Human-reported from a real conversation ("Olá" → "Quero agendar uma
consulta") against a freshly rebuilt local Docker stack: the customer got
an autonomous free-form "Claro, me informe nome/telefone/convênio…" reply
that never books. Root cause confirmed by direct inspection: retrieval
correctly ranks `QA-011` (`dynamic_resolver=appointment_availability`)
rank-1, but `resolve_appointment_availability()` raised
`DynamicResolutionError` → `ABSTAIN`/`DYNAMIC_DATA_UNAVAILABLE` because a
fresh stack has **zero** seeded `schedule_slots` (AA-9 seeding is an
operator button that was never clicked), and N5 — correctly, per
Amendment 1.3.0 clause (b) — masked the abstention with
`generate_ungoverned_reply()`. **N5 is left unchanged.**

Two changes:

- **AC (Availability Continuity):** keep the simulated agenda populated
  via a **query-independent** reseed only. A bootstrap fill
  (`run_bootstrap_seed()` = `ensure_wide_availability()` +
  `ensure_seed_availability()`, both unchanged) runs from an env-gated
  (`RUN_BOOTSTRAP_SEED`) FastAPI startup hook and a `python -m
  customer_care.scheduling.bootstrap_seed` admin command. A low-water-mark
  top-up (`ensure_generalist_floor()`) is evaluated lazily from
  `list_conversations()` — the operator queue poll, the same non-query
  lazy hook feature 010 already uses — topping generalist D+1/D+7 back to
  8 available future slots when at/below 2 (advisory lock + 60 s
  timestamp debounce, never raises into the caller). No resolver / draft /
  anonymous-endpoint path gains a write; `specs/004` clarification item 6
  is preserved and re-proven by a negative test.
- **OB (Operator Booking-Offer action):** `POST
  /operator/conversations/{id}/booking-offer-draft` + a "Gerar oferta de
  agendamento" button between "Enviar" and "Encerrar conversa" in the
  operator conversation panel. Runs the `appointment_availability`
  resolver directly (bypassing RAG rank order) into an ordinary N2 draft
  (`trigger='MANUAL_BOOKING_OFFER'` — never in
  `maybe_open_autonomous_window()`'s eligible set, so it can never be
  autonomously sent, Amendment 1.2.0 clause (b)); offered rows are
  persisted so the customer's next slot-choice reply resolves through the
  existing guided-booking path.

**Authority-order note:** narrowly supersedes one clause of `specs/004`
AA-9 ("the only place `schedule_slots` is written to … never
automatically") — two additional write entry points now exist, both
query-independent; a forward pointer was added at `specs/004/spec.md`
AA-9 item 5. No Constitution Article or Amendment is affected;
`booking_script/` is byte-unchanged.

Verdict **GO for the code; closure CONDITIONAL** on a credential-backed
Playwright (`frontend/e2e/v12.spec.ts` authored, not run) + smoke run +
live browser check. This session: backend `pytest` 290 pass / 0 fail (21
new tests; the 26 first-pass ERRORs were pre-existing 2026-08-21
shared-DB fixture residue — orphan `ai_generations`/autonomous `messages`
rows referencing `t010-*`/`t011-*` fixture categories — root-caused,
cleared, both `test_governed_autonomy.py` and `test_ungoverned_n5.py`
then 27/27), `ruff`/`mypy` clean; frontend `eslint`/`tsc`/`vitest`
(25)/`build` clean; app boots with the new route live and the startup
hook a safe no-op without the env flag. Full record in
`specs/012-appointment-availability-continuity-and-booking-action/acceptance.md`
and `analysis.md` §7.

**Operational note:** in addition to the `n5_kill_switch_enabled` trap
above, prior interrupted runs can leave `t010-*`/`t011-*` fixture
categories with dangling `ai_generations`/autonomously-sent `messages`
rows, which makes those two files' fixture teardown FK-fail (reported as
`ERROR`, not `FAIL`). Clear that residue before a full-suite run.

### 012 post-deploy corrections (2026-08-27, same session)

Deployed to prod (Cloud Run `-00011-zvc`, Neon migrated, Firebase
frontend). Two corrections shipped after deploy — see `DECISIONS.md`
D-044 for full detail:

1. **Prod pool-exhaustion incident (fixed, commit `ef64d23`).** A stray
   ~50-min-open `bootstrap_seed` transaction against Neon made every
   concurrent `list_conversations()` poll block on AC-2's *blocking*
   advisory lock, one held DB connection each, until the SQLAlchemy pool
   was exhausted and the whole backend 500'd for ~20 min. A real
   customer's N5 reply sat `PENDING` throughout, then delivered **6×**
   when the pileup released. `ensure_generalist_floor()` hardened
   (non-blocking `pg_try_advisory_xact_lock`, debounce-checkpoint commit
   before any write, `lock_timeout`/`statement_timeout` caps);
   `resolve_elapsed_autonomous_sends()` given `FOR UPDATE SKIP LOCKED`.
   Also in `DEPLOYMENT.md`'s incident log.
2. **Autonomous delivery no longer needs an operator (commit `197f985`).**
   Human requirement: N4/N5 replies must deliver with no operator
   watching the queue. `_drive_unclaimed_autonomy()` runs the same
   `evaluate_unclaimed_autonomous_trigger()` + `resolve_elapsed_autonomous_sends()`
   from the customer's own `POST /messages`, `POST /typing`, and
   `GET /{id}` poll. No scheduler, no new infra, no new send site.
   Verified end-to-end on prod: an unclaimed "quero agendar uma consulta"
   gets its real-slot-offer reply on the first 2 s poll, exactly once.

**Residual (needs a prod DB write, blocked in the implementation
session):** conversation `d92869e0` has 5 duplicate N5 messages from the
incident; test residue conversations (`cc419438`, `9274f9c3`, `55f8682b`,
`e658eece`, …) and operator `verify012-*@example.invalid`; Neon agenda is
shallow (AC-2 tops up generalist D+1/D+7 on demand). `TRUNCATE` the
conversation tables per `DEPLOYMENT.md` step 5 when convenient.

## D-045 correction — GB CPF before offers — implemented locally (2026-11-27)

Human-reported from production: booking went straight to the offered
times; the expected flow asks for the CPF first. Not a defect (D-043 left
GB as the only booking path, ordered offers → CPF); the human chose to
reorder GB itself. New order: booking intent → CPF request → numbered
offers → slot choice → payment → completion; "cancelar" at the CPF step
ends the flow. CPF only (no name). See `DECISIONS.md` D-045 and
`specs/005-dynamic-pricing-and-guided-booking/spec.md` §13. One new
migration (`20261127_0001`, trigger CHECK). Verified locally: backend
`pytest` 330 pass, `ruff`/`mypy` clean, `smoke_v5_guided_booking.py` and
`smoke_v11_ungoverned_n5.py` pass. **Deployed to production 2026-11-27 (rev `-00013-sl6`); not committed.** `frontend/e2e/v7.spec.ts` reordered but not run. Local dev DB
note: `automatic_trigger_idle_seconds=0` (demo state) makes
`smoke_v5_guided_booking.py` race the automatic trigger — raise it while
running that smoke, then restore.

## D-046 correction — next-business-day offers + rolling 60-day horizon — implemented locally (2026-11-27)

Human-requested after testing D-045: a slot 30 minutes away was offered,
and the agenda occasionally ran out. (NB) the AA-2 resolver now offers
only slots from 00:00 of `scheduling.next_business_day(today + 1)`
(Saturday counts; Sunday and non-business holidays do not).
(RH) `scheduling/seeding.py::ensure_rolling_availability()` keeps every
specialty filled for every business day through max(today + 60 days, 2027-12-31) (006's
grid, one bulk `INSERT … SELECT`, at most 7 days per run, non-blocking
lock, hard timeouts, 10-minute debounce, failures swallowed), evaluated
from `POST /public/conversations` and the operator queue poll — no
operator needed, no new infrastructure. See `DECISIONS.md` D-046,
`specs/004-…/spec.md` §8, `specs/012-…/spec.md` §11. Verified locally:
backend `pytest` 339 pass (9 new in `test_availability_horizon.py`),
`ruff`/`mypy` clean. **Deployed to production 2026-11-27 (Cloud Run rev `customer-care-backend-00013-sl6`, Neon migrated to `20261127_0002`, QA-095 ingested); not committed.**

## D-047 correction — greeting/capability question no longer opens the booking flow — implemented locally (2026-11-27)

"olá, o que consigo fazer neste chat?" opened the booking flow (weak
rank-1 match 0.450 to an `appointment_availability` entry). Added static
`QA-095` ("O que consigo fazer neste chat?", now rank-1 at 0.644) and an
availability-intent gate on AA-1 dispatch (score ≥ 0.55 or a booking
keyword), calibrated with real embeddings. Operator booking-offer button
not gated. See `DECISIONS.md` D-047, `specs/004-…/spec.md` §9. Ingested locally and in
production (`embedded: 1`). **Deployed to production 2026-11-27 (rev
`-00013-sl6`); not committed.**

Content follow-up (2026-11-27): `QA-014` ("Quantos horários o chatbot
oferece?") still described the retired D+1/D+7 windows; its answer now
matches D-046 (up to four times per reply, from the next business day,
filterable by specialty/day/period). Re-ingested locally and in production.
