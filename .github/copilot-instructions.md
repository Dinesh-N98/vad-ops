# VAD Construction Copilot Instructions

Build the actual production VAD Construction (PVT) Ltd business system. Before
working, read `../copilot_memory.md` (a local-only, gitignored reference file);
consult `../vad_construction_system_guide_sinhala.md` (a local-only, gitignored
reference file) for business context, `../private/techstack-guide.md` (a
local-only, gitignored reference file) for engineering guidance, and
`../theme.md` for visual tokens. Latest explicit user clarifications in
`../copilot_memory.md` (local-only, gitignored reference file) supersede
conflicting earlier documentation.

## Non-negotiable domain and engineering rules

- Use Next.js App Router, strict TypeScript, Tailwind CSS, Prisma ORM,
  PostgreSQL on Supabase, Auth.js server-side authentication, and Zod runtime
  validation. Model the real VAD business; generic task-tracker and permission
  samples in `../private/techstack-guide.md` (a local-only, gitignored
  reference file) are not the VAD domain model.
- Use fail-closed, expandable task-level RBAC with `OperationalTask` and
  `UserContractorTaskPermission`. Authenticate and authorize every Server
  Action, API/Route Handler, and protected data operation on the server.
  Missing or uncertain identity, scope, or permission means deny. Never trust
  client-side permission checks or client-supplied actor/scope.
- Use full domain names in schemas, APIs, formulas, reports, and UI. Do not
  introduce spreadsheet abbreviations. Keep dynamic Main Contractor entities;
  never hardcode a company name. Keep Supply Overhead and Sub-contractor
  Commission as separate effective-dated rates.
- Supply Billing:
  `Bill for the Main Contractor = Basic + Allowance + OT`;
  `Overhead = (Basic + Allowance) × rate` for both Labors and Site Staff,
  with no Overhead on OT;
  `Site Total Bill = Bill for the Main Contractor + Overhead`.
  Site Expenses are not included in the Main Contractor bill. Apply SSCL to
  Site Total Bill and VAT to Site Total Bill plus SSCL. Brought-forward
  underpayment dues are tax-exclusive and must never be taxed again.
- Contractor Billing: calculate Main Contractor retention, then SSCL, then
  VAT. Deduct only Commission/Overhead from the Sub-contractor share; never
  deduct retention or the Immediate VAD Commission Balance as extra
  deductions. Compute payout shares and commission balances from effective
  rates; never hardcode example percentages or resulting shares. Negative
  balances carry forward as Prior Bill Carry-Forward Balance.
- Reconciliation: underpayment may be notified or carried forward once.
  Overpayment Surplus is never refunded or deducted from a later bill; record
  it separately with due balance zero and exclude it from Operating Net Profit.
- Financial integrity: use Prisma `Decimal` or equivalent decimal-safe
  arithmetic, never binary floating-point for money, and round only for
  display/final currency boundaries. Preserve effective-dated rates, month-end
  locks, and audit history. Validate runtime inputs with Zod.
- Workforce: enforce unique NICs and preserve inactive people. Every Labor
  needs trade skill and Skilled/Unskilled rank. Site statuses are exactly
  `New`, `Ongoing`, `Paused`, `Done`; explicitly map any different database
  enum values. Welfare deduction uses an assignable task checkbox for selected
  Labors only and is disabled for Staff. Main Contractors never deduct EPF/ETF;
  only eligible employee EPF is deducted from wages, while Employer EPF/ETF
  are company expenses in a separate ledger.
- Payroll: pay 1st–month-end work on the following month's 10th; apply the
  1st–10th Advance rule without duplicate deductions; consolidate multi-site
  earnings before deducting allowances/advances once. Admin-approved
  over-advance payouts follow the full carry-forward formula in
  `../copilot_memory.md` (local-only, gitignored reference file).
- Profit: keep Operating Net Profit separate from Final Actual Profit and use
  the complete formulas in `../copilot_memory.md` (local-only, gitignored
  reference file). Site Expenses reduce profit
  and are never added to a Main Contractor bill.
- Visuals: dark theme default and light toggle using semantic tokens from
  `theme.md`. Use JetBrains Mono with tabular numerals for LKR amounts,
  deductions, taxes, NICs, and site codes. Pair status colors with explicit
  text and meet WCAG 2.2 AA/accessibility requirements.

After each meaningful implementation step, update `../copilot_memory.md` (the
local-only, gitignored reference file) with verified decisions, actual
implementation status, changed paths, and validation. Do not claim
unimplemented behavior is complete.

## Database status tracking (`database_status.md`)

- `prisma/schema.prisma` and `prisma/migrations/` are the single source of truth.
- Whenever a Prisma schema change, migration, or seed change is completed, update
  both `database_status.md` (tables, fields, constraints, row counts/lookup
  samples, migration log) and `copilot_memory.md` (high-level status and
  decisions).
- Never store real NICs, phone numbers, bank details, live salaries,
  credentials, or full production row dumps in `database_status.md`. Use row
  counts, lookup values, and anonymized examples only.
- Place any future-field or extra-table ideas strictly under
  `Copilot Recommendations & Suggestions` marked `Proposed`. Do not implement
  any suggestion until the user explicitly changes its status to `Approved`.
