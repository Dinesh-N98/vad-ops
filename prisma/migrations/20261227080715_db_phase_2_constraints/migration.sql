-- DB Phase 2 companion constraints for PostgreSQL 15+ / Supabase.
-- Append after the generated --create-only migration SQL, then test on dev
-- before any production apply.
--
-- Rank enum: use native "rank" enum support with gist_enum_ops supplied by
-- btree_gist. The enum column is compared directly below and deliberately
-- avoids an enum-to-text cast and its possible STABLE-cast immutability issue.

CREATE EXTENSION IF NOT EXISTS btree_gist;

ALTER TABLE "Person"
  ADD CONSTRAINT "Person_nic_normalized_check"
  CHECK (
    "nic" <> ''
    AND "nic" = upper(btrim("nic"))
    AND "nic" !~ '[[:space:]]'
  ),
  ADD CONSTRAINT "Person_currentRank_personType_check"
  CHECK ("personType" = 'LABOR' OR "currentRank" IS NULL);

ALTER TABLE "Site"
  ADD CONSTRAINT "Site_code_normalized_check"
  CHECK ("code" <> '' AND "code" = upper("code") AND "code" !~ '[[:space:]]'),
  ADD CONSTRAINT "Site_date_range_check"
  CHECK ("endDate" IS NULL OR "startDate" IS NULL OR "endDate" >= "startDate");

ALTER TABLE "TradeSkill"
  ADD CONSTRAINT "TradeSkill_code_normalized_check"
  CHECK ("code" <> '' AND "code" = upper("code") AND "code" !~ '[[:space:]]');

ALTER TABLE "StaffCategory"
  ADD CONSTRAINT "StaffCategory_code_normalized_check"
  CHECK ("code" <> '' AND "code" = upper("code") AND "code" !~ '[[:space:]]');

ALTER TABLE "DeductionType"
  ADD CONSTRAINT "DeductionType_code_normalized_check"
  CHECK ("code" <> '' AND "code" = upper("code") AND "code" !~ '[[:space:]]'),
  ADD CONSTRAINT "DeductionType_defaultAmount_nonnegative_check"
  CHECK ("defaultAmount" IS NULL OR "defaultAmount" >= 0),
  ADD CONSTRAINT "DeductionType_defaultRatio_range_check"
  CHECK ("defaultRatio" IS NULL OR ("defaultRatio" >= 0 AND "defaultRatio" <= 1));

ALTER TABLE "SubContractor"
  ADD CONSTRAINT "SubContractor_code_normalized_check"
  CHECK ("code" <> '' AND "code" = upper("code") AND "code" !~ '[[:space:]]');

ALTER TABLE "LaborRankHistory"
  ADD CONSTRAINT "LaborRankHistory_effective_range_check"
  CHECK ("effectiveTo" IS NULL OR "effectiveTo" >= "effectiveFrom"),
  ADD CONSTRAINT "LaborRankHistory_no_overlap"
  EXCLUDE USING gist (
    "personId" WITH =,
    daterange("effectiveFrom", "effectiveTo", '[]') WITH &&
  );

ALTER TABLE "PersonCompensationRate"
  ADD CONSTRAINT "PersonCompensationRate_effective_range_check"
  CHECK ("effectiveTo" IS NULL OR "effectiveTo" >= "effectiveFrom"),
  ADD CONSTRAINT "PersonCompensationRate_monetary_nonnegative_check"
  CHECK (
    ("dailyRate" IS NULL OR "dailyRate" >= 0)
    AND ("otHourlyRate" IS NULL OR "otHourlyRate" >= 0)
    AND ("monthlyBaseSalary" IS NULL OR "monthlyBaseSalary" >= 0)
    AND ("dailyFoodAllowance" IS NULL OR "dailyFoodAllowance" >= 0)
  ),
  ADD CONSTRAINT "PersonCompensationRate_no_overlap"
  EXCLUDE USING gist (
    "personId" WITH =,
    daterange("effectiveFrom", "effectiveTo", '[]') WITH &&
  );

ALTER TABLE "LaborStandardRate"
  ADD CONSTRAINT "LaborStandardRate_effective_range_check"
  CHECK ("effectiveTo" IS NULL OR "effectiveTo" >= "effectiveFrom"),
  ADD CONSTRAINT "LaborStandardRate_monetary_nonnegative_check"
  CHECK ("dailyRate" >= 0 AND ("otHourlyRate" IS NULL OR "otHourlyRate" >= 0)),
  ADD CONSTRAINT "LaborStandardRate_no_overlap"
  EXCLUDE USING gist (
    "tradeSkillId" WITH =,
    "rank" WITH =,
    (COALESCE("mainContractorId", '')) WITH =,
    (COALESCE("siteId", '')) WITH =,
    daterange("effectiveFrom", "effectiveTo", '[]') WITH &&
  );

ALTER TABLE "ClientBillingRateRule"
  ADD CONSTRAINT "ClientBillingRateRule_effective_range_check"
  CHECK ("effectiveTo" IS NULL OR "effectiveTo" >= "effectiveFrom"),
  ADD CONSTRAINT "ClientBillingRateRule_ratios_range_check"
  CHECK (
    "commissionOverheadRatio" >= 0 AND "commissionOverheadRatio" <= 1
    AND ("supplyOverheadRatio" IS NULL OR ("supplyOverheadRatio" >= 0 AND "supplyOverheadRatio" <= 1))
    AND "retentionRatio" >= 0 AND "retentionRatio" <= 1
    AND "ssclRatio" >= 0 AND "ssclRatio" <= 1
    AND "vatRatio" >= 0 AND "vatRatio" <= 1
  ),
  ADD CONSTRAINT "ClientBillingRateRule_no_overlap"
  EXCLUDE USING gist (
    (COALESCE("mainContractorId", '')) WITH =,
    (COALESCE("siteId", '')) WITH =,
    daterange("effectiveFrom", "effectiveTo", '[]') WITH &&
  );

ALTER TABLE "SubContractorRateRule"
  ADD CONSTRAINT "SubContractorRateRule_effective_range_check"
  CHECK ("effectiveTo" IS NULL OR "effectiveTo" >= "effectiveFrom"),
  ADD CONSTRAINT "SubContractorRateRule_ratios_range_check"
  CHECK (
    "totalOverheadRatio" >= 0 AND "totalOverheadRatio" <= 1
    AND "retentionRatio" >= 0 AND "retentionRatio" <= 1
    AND "retentionRatio" <= "totalOverheadRatio"
  ),
  ADD CONSTRAINT "SubContractorRateRule_no_overlap"
  EXCLUDE USING gist (
    (COALESCE("subContractorId", '')) WITH =,
    (COALESCE("siteId", '')) WITH =,
    daterange("effectiveFrom", "effectiveTo", '[]') WITH &&
  );

ALTER TABLE "StatutoryRateConfig"
  ADD CONSTRAINT "StatutoryRateConfig_effective_range_check"
  CHECK ("effectiveTo" IS NULL OR "effectiveTo" >= "effectiveFrom"),
  ADD CONSTRAINT "StatutoryRateConfig_values_check"
  CHECK (
    "epfEmployeeRatio" >= 0 AND "epfEmployeeRatio" <= 1
    AND "epfEmployerRatio" >= 0 AND "epfEmployerRatio" <= 1
    AND "etfEmployerRatio" >= 0 AND "etfEmployerRatio" <= 1
    AND "welfareFlatAmount" >= 0
    AND "salaryPaydayDay" BETWEEN 1 AND 31
  ),
  ADD CONSTRAINT "StatutoryRateConfig_no_overlap"
  EXCLUDE USING gist (
    daterange("effectiveFrom", "effectiveTo", '[]') WITH &&
  );
