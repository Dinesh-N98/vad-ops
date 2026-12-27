-- DB Phase 3 companion constraints for PostgreSQL 15+ / Supabase.
-- Append after the generated --create-only migration SQL, then test on dev
-- before any production apply.

-- Per-custodian daily ledgers. Prisma does not create these partial unique
-- indexes from the schema, so future migrations must preserve this SQL.
CREATE UNIQUE INDEX "DailyCashLedger_custodianUser_date_uq"
  ON "DailyCashLedger" ("custodianUserId", "ledgerDate")
  WHERE "custodianUserId" IS NOT NULL;

CREATE UNIQUE INDEX "DailyCashLedger_custodianPerson_date_uq"
  ON "DailyCashLedger" ("custodianPersonId", "ledgerDate")
  WHERE "custodianPersonId" IS NOT NULL;

ALTER TABLE "DailyCashLedger"
  ADD CONSTRAINT "DailyCashLedger_exactly_one_custodian_check"
  CHECK (num_nonnulls("custodianUserId", "custodianPersonId") = 1),
  ADD CONSTRAINT "DailyCashLedger_totals_nonnegative_check"
  CHECK ("totalInflows" >= 0 AND "totalOutflows" >= 0),
  ADD CONSTRAINT "DailyCashLedger_closing_balance_check"
  CHECK ("closingBalance" = "openingBalance" + "totalInflows" - "totalOutflows"),
  ADD CONSTRAINT "DailyCashLedger_close_audit_check"
  CHECK ("isClosed" = false OR "closedAt" IS NOT NULL);

ALTER TABLE "CashLedgerEntry"
  ADD CONSTRAINT "CashLedgerEntry_amount_positive_check"
  CHECK ("amount" > 0),
  ADD CONSTRAINT "CashLedgerEntry_nonempty_fields_check"
  CHECK (btrim("description") <> '' AND btrim("idempotencyKey") <> ''),
  ADD CONSTRAINT "CashLedgerEntry_single_source_check"
  CHECK (num_nonnulls("advanceId", "dailyFoodAllowanceId", "siteExpenseId") <= 1),
  ADD CONSTRAINT "CashLedgerEntry_site_contractor_check"
  CHECK ("siteId" IS NULL OR "mainContractorId" IS NOT NULL),
  ADD CONSTRAINT "CashLedgerEntry_direction_type_check"
  CHECK (
    ("entryType" IN ('CASH_RECEIVED', 'CUSTODIAN_TRANSFER_IN') AND "direction" = 'INFLOW')
    OR ("entryType" NOT IN ('CASH_RECEIVED', 'CUSTODIAN_TRANSFER_IN') AND "direction" = 'OUTFLOW')
  ),
  ADD CONSTRAINT "CashLedgerEntry_void_audit_check"
  CHECK (
    ("status" = 'RECORDED' AND "voidedAt" IS NULL)
    OR ("status" = 'VOIDED' AND "voidedAt" IS NOT NULL AND btrim(COALESCE("voidReason", '')) <> '')
  );

ALTER TABLE "SiteExpense"
  ADD CONSTRAINT "SiteExpense_amount_positive_check"
  CHECK ("amount" > 0),
  ADD CONSTRAINT "SiteExpense_nonempty_fields_check"
  CHECK (btrim("description") <> '' AND btrim("idempotencyKey") <> ''),
  ADD CONSTRAINT "SiteExpense_site_contractor_check"
  CHECK ("siteId" IS NULL OR "mainContractorId" IS NOT NULL),
  ADD CONSTRAINT "SiteExpense_void_audit_check"
  CHECK (
    ("status" = 'RECORDED' AND "voidedAt" IS NULL)
    OR ("status" = 'VOIDED' AND "voidedAt" IS NOT NULL AND btrim(COALESCE("voidReason", '')) <> '')
  );

ALTER TABLE "DailyFoodAllowance"
  ADD CONSTRAINT "DailyFoodAllowance_amount_positive_check"
  CHECK ("amount" > 0),
  ADD CONSTRAINT "DailyFoodAllowance_idempotency_check"
  CHECK (btrim("idempotencyKey") <> ''),
  ADD CONSTRAINT "DailyFoodAllowance_payroll_month_check"
  CHECK (EXTRACT(DAY FROM "targetPayrollMonth") = 1),
  ADD CONSTRAINT "DailyFoodAllowance_void_audit_check"
  CHECK (
    ("status" = 'RECORDED' AND "voidedAt" IS NULL)
    OR ("status" = 'VOIDED' AND "voidedAt" IS NOT NULL AND btrim(COALESCE("voidReason", '')) <> '')
  );

ALTER TABLE "Advance"
  ADD CONSTRAINT "Advance_amount_positive_check"
  CHECK ("amount" > 0),
  ADD CONSTRAINT "Advance_idempotency_check"
  CHECK (btrim("idempotencyKey") <> ''),
  ADD CONSTRAINT "Advance_payroll_month_check"
  CHECK (EXTRACT(DAY FROM "targetPayrollMonth") = 1),
  ADD CONSTRAINT "Advance_override_reason_check"
  CHECK ("isCurrentMonthOverride" = false OR btrim(COALESCE("overrideReason", '')) <> ''),
  ADD CONSTRAINT "Advance_exactly_one_recipient_check"
  CHECK (num_nonnulls("personId", "subContractorId") = 1),
  ADD CONSTRAINT "Advance_site_contractor_check"
  CHECK ("siteId" IS NULL OR "mainContractorId" IS NOT NULL),
  ADD CONSTRAINT "Advance_void_audit_check"
  CHECK (
    ("status" = 'RECORDED' AND "voidedAt" IS NULL)
    OR ("status" = 'VOIDED' AND "voidedAt" IS NOT NULL AND btrim(COALESCE("voidReason", '')) <> '')
  );

ALTER TABLE "CashReceiptAttachment"
  ADD CONSTRAINT "CashReceiptAttachment_exactly_one_parent_check"
  CHECK (num_nonnulls("dailyCashEntryId", "siteExpenseId", "dailyFoodAllowanceId", "advanceId") = 1),
  ADD CONSTRAINT "CashReceiptAttachment_nonempty_fields_check"
  CHECK (
    btrim("storageBucket") <> ''
    AND btrim("storagePath") <> ''
    AND btrim("originalFileName") <> ''
    AND btrim("mimeType") <> ''
  ),
  ADD CONSTRAINT "CashReceiptAttachment_file_size_check"
  CHECK ("fileSizeBytes" > 0),
  ADD CONSTRAINT "CashReceiptAttachment_sha256_check"
  CHECK ("sha256Checksum" IS NULL OR "sha256Checksum" ~ '^[0-9a-f]{64}$');
