# Invoice CSV export

## 1. Context & Target State

**Objective:** Admins download one month of invoices as a CSV file from `GET /billing/invoices.csv?month=YYYY-MM`, so finance stops copying rows out of the dashboard by hand.

**Decision Heuristic:** Prefer the simplest code that writes a correct file over streaming or performance work; a month holds at most a few thousand invoices. Use only dependencies already in `package.json`.

**Codebase Anchors:**

- Add the route to `src/routes/billing.ts`, mirroring the handler/validator split in `src/routes/users.ts`.
- Load invoices with `listByMonth` in `src/services/invoiceService.ts`.
- Guard the route with `requireAdmin` from `src/middleware/auth.ts`.
- Validate `month` with a Zod schema beside `src/schemas/invoice.ts`.
- Write tests in `tests/billing/` using the fixtures in `tests/fixtures/db.ts`.

## 2. Functional Requirements

**Core Behavior:**

- **core-csv-download:** Given an admin and `month=2026-11`, returns 200 with `Content-Type: text/csv`, the header row `invoice_id,customer,amount_cents,issued_at`, then one row per invoice issued that month, ordered by `issued_at`.
- **core-filename:** Sets `Content-Disposition: attachment; filename="invoices-2026-11.csv"`.

**Edge Cases:**

- **edge-empty-month:** A month with no invoices → handled: 200 with the header row only.
- **edge-quoted-fields:** A customer name containing a comma or double quote → handled: the field is quoted and inner quotes doubled (RFC 4180).
- **edge-bad-month:** `month` missing or not `YYYY-MM` → rejected: 400 `{"error":"month must be YYYY-MM"}`.
- **edge-non-admin:** A non-admin caller → rejected: 403 from `requireAdmin`.

Anything not listed above: fail fast with a clear error.

## 3. Guardrails & Boundaries

- Modify only `src/routes/billing.ts`, `src/schemas/`, and `tests/billing/`.
- Leave `invoiceService.ts` and the database schema unchanged.
- Build CSV rows with a small local escape function; `package.json` stays unchanged.

## 4. Definition of Done

- [ ] **done-csv-builder:** The CSV builder emits the header, ordered rows, header-only output for no invoices, and RFC 4180 quoting — verify: cmd: `npm test -- tests/billing/csv.test.ts` (unit) — covers: core-csv-download, edge-empty-month, edge-quoted-fields
- [ ] **done-route:** The route, called in-process, returns 200 with both headers for an admin, 400 for `month=2026-13`, and 403 for a non-admin — verify: cmd: `npm test -- tests/billing/invoices-csv.test.ts` (unit) — covers: core-csv-download, core-filename, edge-bad-month, edge-non-admin
- [ ] **done-tests-can-fail:** With quoting removed, `done-csv-builder` fails; with `requireAdmin` removed, `done-route` fails — verify: cmd: run each test file once with that behavior removed — covers: edge-quoted-fields, edge-non-admin
- [ ] **done-existing-tests:** All existing tests pass — verify: cmd: `npm test`
- [ ] **done-typecheck:** `npm run typecheck` exits 0 — verify: cmd: `npm run typecheck`
