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

- Modify only `src/routes/billing.ts`, `src/schemas/`, `tests/billing/`, and `tests/e2e/billing-export.spec.ts`.
- Leave `invoiceService.ts` and the database schema unchanged.
- Build CSV rows with a small local escape function; `package.json` stays unchanged.

## 4. Estimated Change

| File | Estimated +/- LOC |
|---|---:|
| `src/routes/billing.ts` | `+32 / -0` |
| `src/schemas/invoice.ts` | `+8 / -0` |
| `tests/billing/csv.test.ts` | `+45 / -0` |
| `tests/billing/invoices-csv.test.ts` | `+38 / -0` |
| `tests/e2e/billing-export.spec.ts` | `+24 / -0` |
| **Total** | **`+147 / -0`** |

## 5. Tasks

**Order:** task-csv-builder → task-route.

Every Task: `npm run typecheck` and `npm test` pass, and each new test fails with its behavior removed.

- [ ] **task-csv-builder:** CSV builder — implements: core-csv-download, edge-empty-month, edge-quoted-fields — touches: `src/routes/billing.ts`, `tests/billing/csv.test.ts` — verify: `npm test -- tests/billing/csv.test.ts` (unit) — live: n/a: no endpoint serves the CSV until task-route
- [ ] **task-route:** Admin route and validator — implements: core-filename, edge-bad-month, edge-non-admin — touches: `src/routes/billing.ts`, `src/schemas/`, `tests/billing/invoices-csv.test.ts`, `tests/e2e/billing-export.spec.ts` — verify: `npm test -- tests/billing/invoices-csv.test.ts` (unit), `npm run test:e2e -- tests/e2e/billing-export.spec.ts` (wiring) — live: with `npm run dev` running, `curl -si -b admin.cookie 'localhost:3000/billing/invoices.csv?month=2026-11'` → 200, `text/csv`, the header row then one row per seeded November invoice — after: task-csv-builder
