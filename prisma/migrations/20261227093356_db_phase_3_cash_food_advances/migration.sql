-- CreateEnum
CREATE TYPE "CashEntryDirection" AS ENUM ('INFLOW', 'OUTFLOW');

-- CreateEnum
CREATE TYPE "CashEntryType" AS ENUM ('CASH_RECEIVED', 'SITE_ADVANCE', 'FOOD_ALLOWANCE', 'SITE_EXPENSE', 'SUBCONTRACTOR_BILL_PAYMENT', 'OFFICE_EXPENSE', 'CUSTODIAN_TRANSFER_OUT', 'CUSTODIAN_TRANSFER_IN', 'ONLINE_TRANSFER', 'OTHER_OUTFLOW');

-- CreateEnum
CREATE TYPE "PaymentMethod" AS ENUM ('CASH', 'ONLINE_TRANSFER', 'BANK_TRANSFER', 'CHEQUE');

-- CreateEnum
CREATE TYPE "TransactionStatus" AS ENUM ('RECORDED', 'VOIDED');

-- CreateEnum
CREATE TYPE "SiteExpenseCategory" AS ENUM ('GENERAL_SITE_EXPENSE', 'SUPERVISOR_ALLOWANCE', 'TRANSPORT', 'TOOLS_CONSUMABLES', 'OFFICE_OVERHEAD', 'UTILITIES', 'OTHER');

-- CreateTable
CREATE TABLE "DailyCashLedger" (
    "id" TEXT NOT NULL,
    "custodianUserId" TEXT,
    "custodianPersonId" TEXT,
    "ledgerDate" DATE NOT NULL,
    "openingBalance" DECIMAL(19,4) NOT NULL DEFAULT 0,
    "totalInflows" DECIMAL(19,4) NOT NULL DEFAULT 0,
    "totalOutflows" DECIMAL(19,4) NOT NULL DEFAULT 0,
    "closingBalance" DECIMAL(19,4) NOT NULL DEFAULT 0,
    "isClosed" BOOLEAN NOT NULL DEFAULT false,
    "closedAt" TIMESTAMP(3),
    "closedByUserId" TEXT,
    "notes" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "DailyCashLedger_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "CashLedgerEntry" (
    "id" TEXT NOT NULL,
    "dailyCashLedgerId" TEXT NOT NULL,
    "idempotencyKey" TEXT NOT NULL,
    "entryDate" DATE NOT NULL,
    "direction" "CashEntryDirection" NOT NULL,
    "entryType" "CashEntryType" NOT NULL,
    "paymentMethod" "PaymentMethod" NOT NULL DEFAULT 'CASH',
    "affectsCashBalance" BOOLEAN NOT NULL DEFAULT true,
    "amount" DECIMAL(19,4) NOT NULL,
    "mainContractorId" TEXT,
    "siteId" TEXT,
    "personId" TEXT,
    "subContractorId" TEXT,
    "advanceId" TEXT,
    "dailyFoodAllowanceId" TEXT,
    "siteExpenseId" TEXT,
    "transferGroupId" TEXT,
    "referenceNo" TEXT,
    "description" TEXT NOT NULL,
    "status" "TransactionStatus" NOT NULL DEFAULT 'RECORDED',
    "voidReason" TEXT,
    "voidedAt" TIMESTAMP(3),
    "voidedByUserId" TEXT,
    "recordedByUserId" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "CashLedgerEntry_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "SiteExpense" (
    "id" TEXT NOT NULL,
    "idempotencyKey" TEXT NOT NULL,
    "expenseDate" DATE NOT NULL,
    "category" "SiteExpenseCategory" NOT NULL,
    "mainContractorId" TEXT,
    "siteId" TEXT,
    "amount" DECIMAL(19,4) NOT NULL,
    "paymentMethod" "PaymentMethod" NOT NULL DEFAULT 'CASH',
    "referenceNo" TEXT,
    "description" TEXT NOT NULL,
    "status" "TransactionStatus" NOT NULL DEFAULT 'RECORDED',
    "voidReason" TEXT,
    "voidedAt" TIMESTAMP(3),
    "voidedByUserId" TEXT,
    "recordedByUserId" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "SiteExpense_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "DailyFoodAllowance" (
    "id" TEXT NOT NULL,
    "idempotencyKey" TEXT NOT NULL,
    "allowanceDate" DATE NOT NULL,
    "targetPayrollMonth" DATE NOT NULL,
    "personId" TEXT NOT NULL,
    "mainContractorId" TEXT NOT NULL,
    "siteId" TEXT NOT NULL,
    "amount" DECIMAL(19,4) NOT NULL,
    "notes" TEXT,
    "status" "TransactionStatus" NOT NULL DEFAULT 'RECORDED',
    "voidReason" TEXT,
    "voidedAt" TIMESTAMP(3),
    "voidedByUserId" TEXT,
    "recordedByUserId" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "DailyFoodAllowance_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Advance" (
    "id" TEXT NOT NULL,
    "idempotencyKey" TEXT NOT NULL,
    "advanceDate" DATE NOT NULL,
    "targetPayrollMonth" DATE NOT NULL,
    "isCurrentMonthOverride" BOOLEAN NOT NULL DEFAULT false,
    "overrideReason" TEXT,
    "personId" TEXT,
    "subContractorId" TEXT,
    "mainContractorId" TEXT,
    "siteId" TEXT,
    "amount" DECIMAL(19,4) NOT NULL,
    "paymentMethod" "PaymentMethod" NOT NULL DEFAULT 'CASH',
    "referenceNo" TEXT,
    "notes" TEXT,
    "status" "TransactionStatus" NOT NULL DEFAULT 'RECORDED',
    "voidReason" TEXT,
    "voidedAt" TIMESTAMP(3),
    "voidedByUserId" TEXT,
    "recordedByUserId" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Advance_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "CashReceiptAttachment" (
    "id" TEXT NOT NULL,
    "storageBucket" TEXT NOT NULL,
    "storagePath" TEXT NOT NULL,
    "originalFileName" TEXT NOT NULL,
    "mimeType" TEXT NOT NULL,
    "fileSizeBytes" INTEGER NOT NULL,
    "sha256Checksum" TEXT,
    "notes" TEXT,
    "dailyCashEntryId" TEXT,
    "siteExpenseId" TEXT,
    "dailyFoodAllowanceId" TEXT,
    "advanceId" TEXT,
    "uploadedByUserId" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "CashReceiptAttachment_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "DailyCashLedger_ledgerDate_idx" ON "DailyCashLedger"("ledgerDate");

-- CreateIndex
CREATE INDEX "DailyCashLedger_custodianUserId_ledgerDate_idx" ON "DailyCashLedger"("custodianUserId", "ledgerDate");

-- CreateIndex
CREATE INDEX "DailyCashLedger_custodianPersonId_ledgerDate_idx" ON "DailyCashLedger"("custodianPersonId", "ledgerDate");

-- CreateIndex
CREATE INDEX "DailyCashLedger_closedByUserId_idx" ON "DailyCashLedger"("closedByUserId");

-- CreateIndex
CREATE INDEX "DailyCashLedger_isClosed_ledgerDate_idx" ON "DailyCashLedger"("isClosed", "ledgerDate");

-- CreateIndex
CREATE UNIQUE INDEX "CashLedgerEntry_idempotencyKey_key" ON "CashLedgerEntry"("idempotencyKey");

-- CreateIndex
CREATE UNIQUE INDEX "CashLedgerEntry_advanceId_key" ON "CashLedgerEntry"("advanceId");

-- CreateIndex
CREATE UNIQUE INDEX "CashLedgerEntry_dailyFoodAllowanceId_key" ON "CashLedgerEntry"("dailyFoodAllowanceId");

-- CreateIndex
CREATE UNIQUE INDEX "CashLedgerEntry_siteExpenseId_key" ON "CashLedgerEntry"("siteExpenseId");

-- CreateIndex
CREATE INDEX "CashLedgerEntry_dailyCashLedgerId_entryDate_idx" ON "CashLedgerEntry"("dailyCashLedgerId", "entryDate");

-- CreateIndex
CREATE INDEX "CashLedgerEntry_entryDate_entryType_idx" ON "CashLedgerEntry"("entryDate", "entryType");

-- CreateIndex
CREATE INDEX "CashLedgerEntry_mainContractorId_entryDate_idx" ON "CashLedgerEntry"("mainContractorId", "entryDate");

-- CreateIndex
CREATE INDEX "CashLedgerEntry_siteId_entryDate_idx" ON "CashLedgerEntry"("siteId", "entryDate");

-- CreateIndex
CREATE INDEX "CashLedgerEntry_personId_entryDate_idx" ON "CashLedgerEntry"("personId", "entryDate");

-- CreateIndex
CREATE INDEX "CashLedgerEntry_subContractorId_entryDate_idx" ON "CashLedgerEntry"("subContractorId", "entryDate");

-- CreateIndex
CREATE INDEX "CashLedgerEntry_transferGroupId_idx" ON "CashLedgerEntry"("transferGroupId");

-- CreateIndex
CREATE INDEX "CashLedgerEntry_status_idx" ON "CashLedgerEntry"("status");

-- CreateIndex
CREATE INDEX "CashLedgerEntry_recordedByUserId_idx" ON "CashLedgerEntry"("recordedByUserId");

-- CreateIndex
CREATE INDEX "CashLedgerEntry_voidedByUserId_idx" ON "CashLedgerEntry"("voidedByUserId");

-- CreateIndex
CREATE UNIQUE INDEX "SiteExpense_idempotencyKey_key" ON "SiteExpense"("idempotencyKey");

-- CreateIndex
CREATE INDEX "SiteExpense_expenseDate_category_idx" ON "SiteExpense"("expenseDate", "category");

-- CreateIndex
CREATE INDEX "SiteExpense_mainContractorId_expenseDate_idx" ON "SiteExpense"("mainContractorId", "expenseDate");

-- CreateIndex
CREATE INDEX "SiteExpense_siteId_expenseDate_idx" ON "SiteExpense"("siteId", "expenseDate");

-- CreateIndex
CREATE INDEX "SiteExpense_status_idx" ON "SiteExpense"("status");

-- CreateIndex
CREATE INDEX "SiteExpense_recordedByUserId_idx" ON "SiteExpense"("recordedByUserId");

-- CreateIndex
CREATE INDEX "SiteExpense_voidedByUserId_idx" ON "SiteExpense"("voidedByUserId");

-- CreateIndex
CREATE UNIQUE INDEX "DailyFoodAllowance_idempotencyKey_key" ON "DailyFoodAllowance"("idempotencyKey");

-- CreateIndex
CREATE INDEX "DailyFoodAllowance_personId_targetPayrollMonth_idx" ON "DailyFoodAllowance"("personId", "targetPayrollMonth");

-- CreateIndex
CREATE INDEX "DailyFoodAllowance_mainContractorId_allowanceDate_idx" ON "DailyFoodAllowance"("mainContractorId", "allowanceDate");

-- CreateIndex
CREATE INDEX "DailyFoodAllowance_siteId_allowanceDate_idx" ON "DailyFoodAllowance"("siteId", "allowanceDate");

-- CreateIndex
CREATE INDEX "DailyFoodAllowance_targetPayrollMonth_status_idx" ON "DailyFoodAllowance"("targetPayrollMonth", "status");

-- CreateIndex
CREATE INDEX "DailyFoodAllowance_status_idx" ON "DailyFoodAllowance"("status");

-- CreateIndex
CREATE INDEX "DailyFoodAllowance_recordedByUserId_idx" ON "DailyFoodAllowance"("recordedByUserId");

-- CreateIndex
CREATE INDEX "DailyFoodAllowance_voidedByUserId_idx" ON "DailyFoodAllowance"("voidedByUserId");

-- CreateIndex
CREATE UNIQUE INDEX "Advance_idempotencyKey_key" ON "Advance"("idempotencyKey");

-- CreateIndex
CREATE INDEX "Advance_personId_targetPayrollMonth_idx" ON "Advance"("personId", "targetPayrollMonth");

-- CreateIndex
CREATE INDEX "Advance_subContractorId_targetPayrollMonth_idx" ON "Advance"("subContractorId", "targetPayrollMonth");

-- CreateIndex
CREATE INDEX "Advance_mainContractorId_advanceDate_idx" ON "Advance"("mainContractorId", "advanceDate");

-- CreateIndex
CREATE INDEX "Advance_siteId_advanceDate_idx" ON "Advance"("siteId", "advanceDate");

-- CreateIndex
CREATE INDEX "Advance_targetPayrollMonth_status_idx" ON "Advance"("targetPayrollMonth", "status");

-- CreateIndex
CREATE INDEX "Advance_status_idx" ON "Advance"("status");

-- CreateIndex
CREATE INDEX "Advance_recordedByUserId_idx" ON "Advance"("recordedByUserId");

-- CreateIndex
CREATE INDEX "Advance_voidedByUserId_idx" ON "Advance"("voidedByUserId");

-- CreateIndex
CREATE UNIQUE INDEX "CashReceiptAttachment_storagePath_key" ON "CashReceiptAttachment"("storagePath");

-- CreateIndex
CREATE INDEX "CashReceiptAttachment_dailyCashEntryId_idx" ON "CashReceiptAttachment"("dailyCashEntryId");

-- CreateIndex
CREATE INDEX "CashReceiptAttachment_siteExpenseId_idx" ON "CashReceiptAttachment"("siteExpenseId");

-- CreateIndex
CREATE INDEX "CashReceiptAttachment_dailyFoodAllowanceId_idx" ON "CashReceiptAttachment"("dailyFoodAllowanceId");

-- CreateIndex
CREATE INDEX "CashReceiptAttachment_advanceId_idx" ON "CashReceiptAttachment"("advanceId");

-- CreateIndex
CREATE INDEX "CashReceiptAttachment_uploadedByUserId_idx" ON "CashReceiptAttachment"("uploadedByUserId");

-- AddForeignKey
ALTER TABLE "DailyCashLedger" ADD CONSTRAINT "DailyCashLedger_custodianUserId_fkey" FOREIGN KEY ("custodianUserId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "DailyCashLedger" ADD CONSTRAINT "DailyCashLedger_custodianPersonId_fkey" FOREIGN KEY ("custodianPersonId") REFERENCES "Person"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "DailyCashLedger" ADD CONSTRAINT "DailyCashLedger_closedByUserId_fkey" FOREIGN KEY ("closedByUserId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CashLedgerEntry" ADD CONSTRAINT "CashLedgerEntry_dailyCashLedgerId_fkey" FOREIGN KEY ("dailyCashLedgerId") REFERENCES "DailyCashLedger"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CashLedgerEntry" ADD CONSTRAINT "CashLedgerEntry_mainContractorId_fkey" FOREIGN KEY ("mainContractorId") REFERENCES "MainContractor"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CashLedgerEntry" ADD CONSTRAINT "CashLedgerEntry_siteId_fkey" FOREIGN KEY ("siteId") REFERENCES "Site"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CashLedgerEntry" ADD CONSTRAINT "CashLedgerEntry_personId_fkey" FOREIGN KEY ("personId") REFERENCES "Person"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CashLedgerEntry" ADD CONSTRAINT "CashLedgerEntry_subContractorId_fkey" FOREIGN KEY ("subContractorId") REFERENCES "SubContractor"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CashLedgerEntry" ADD CONSTRAINT "CashLedgerEntry_advanceId_fkey" FOREIGN KEY ("advanceId") REFERENCES "Advance"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CashLedgerEntry" ADD CONSTRAINT "CashLedgerEntry_dailyFoodAllowanceId_fkey" FOREIGN KEY ("dailyFoodAllowanceId") REFERENCES "DailyFoodAllowance"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CashLedgerEntry" ADD CONSTRAINT "CashLedgerEntry_siteExpenseId_fkey" FOREIGN KEY ("siteExpenseId") REFERENCES "SiteExpense"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CashLedgerEntry" ADD CONSTRAINT "CashLedgerEntry_voidedByUserId_fkey" FOREIGN KEY ("voidedByUserId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CashLedgerEntry" ADD CONSTRAINT "CashLedgerEntry_recordedByUserId_fkey" FOREIGN KEY ("recordedByUserId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "SiteExpense" ADD CONSTRAINT "SiteExpense_mainContractorId_fkey" FOREIGN KEY ("mainContractorId") REFERENCES "MainContractor"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "SiteExpense" ADD CONSTRAINT "SiteExpense_siteId_fkey" FOREIGN KEY ("siteId") REFERENCES "Site"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "SiteExpense" ADD CONSTRAINT "SiteExpense_voidedByUserId_fkey" FOREIGN KEY ("voidedByUserId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "SiteExpense" ADD CONSTRAINT "SiteExpense_recordedByUserId_fkey" FOREIGN KEY ("recordedByUserId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "DailyFoodAllowance" ADD CONSTRAINT "DailyFoodAllowance_personId_fkey" FOREIGN KEY ("personId") REFERENCES "Person"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "DailyFoodAllowance" ADD CONSTRAINT "DailyFoodAllowance_mainContractorId_fkey" FOREIGN KEY ("mainContractorId") REFERENCES "MainContractor"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "DailyFoodAllowance" ADD CONSTRAINT "DailyFoodAllowance_siteId_fkey" FOREIGN KEY ("siteId") REFERENCES "Site"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "DailyFoodAllowance" ADD CONSTRAINT "DailyFoodAllowance_voidedByUserId_fkey" FOREIGN KEY ("voidedByUserId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "DailyFoodAllowance" ADD CONSTRAINT "DailyFoodAllowance_recordedByUserId_fkey" FOREIGN KEY ("recordedByUserId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Advance" ADD CONSTRAINT "Advance_personId_fkey" FOREIGN KEY ("personId") REFERENCES "Person"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Advance" ADD CONSTRAINT "Advance_subContractorId_fkey" FOREIGN KEY ("subContractorId") REFERENCES "SubContractor"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Advance" ADD CONSTRAINT "Advance_mainContractorId_fkey" FOREIGN KEY ("mainContractorId") REFERENCES "MainContractor"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Advance" ADD CONSTRAINT "Advance_siteId_fkey" FOREIGN KEY ("siteId") REFERENCES "Site"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Advance" ADD CONSTRAINT "Advance_voidedByUserId_fkey" FOREIGN KEY ("voidedByUserId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Advance" ADD CONSTRAINT "Advance_recordedByUserId_fkey" FOREIGN KEY ("recordedByUserId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CashReceiptAttachment" ADD CONSTRAINT "CashReceiptAttachment_dailyCashEntryId_fkey" FOREIGN KEY ("dailyCashEntryId") REFERENCES "CashLedgerEntry"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CashReceiptAttachment" ADD CONSTRAINT "CashReceiptAttachment_siteExpenseId_fkey" FOREIGN KEY ("siteExpenseId") REFERENCES "SiteExpense"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CashReceiptAttachment" ADD CONSTRAINT "CashReceiptAttachment_dailyFoodAllowanceId_fkey" FOREIGN KEY ("dailyFoodAllowanceId") REFERENCES "DailyFoodAllowance"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CashReceiptAttachment" ADD CONSTRAINT "CashReceiptAttachment_advanceId_fkey" FOREIGN KEY ("advanceId") REFERENCES "Advance"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CashReceiptAttachment" ADD CONSTRAINT "CashReceiptAttachment_uploadedByUserId_fkey" FOREIGN KEY ("uploadedByUserId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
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
