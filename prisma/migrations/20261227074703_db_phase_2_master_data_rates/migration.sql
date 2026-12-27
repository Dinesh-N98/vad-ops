-- CreateEnum
CREATE TYPE "SiteStatus" AS ENUM ('NEW', 'ONGOING', 'PAUSED', 'DONE');

-- CreateEnum
CREATE TYPE "PersonType" AS ENUM ('LABOR', 'OFFICE_STAFF');

-- CreateEnum
CREATE TYPE "LaborRank" AS ENUM ('SKILLED', 'UNSKILLED');

-- CreateEnum
CREATE TYPE "RankChangeType" AS ENUM ('INITIAL', 'PROMOTE', 'DEMOTE');

-- CreateEnum
CREATE TYPE "DeductionCalcMode" AS ENUM ('FIXED_AMOUNT', 'RATE_RATIO', 'MANUAL_ENTRY');

-- AlterTable
ALTER TABLE "MainContractor" ADD COLUMN     "address" TEXT,
ADD COLUMN     "contactName" TEXT,
ADD COLUMN     "contactPhone" TEXT,
ADD COLUMN     "notes" TEXT,
ADD COLUMN     "taxRegNo" TEXT,
ADD COLUMN     "vatRegNo" TEXT;

-- CreateTable
CREATE TABLE "Site" (
    "id" TEXT NOT NULL,
    "mainContractorId" TEXT NOT NULL,
    "code" VARCHAR(64) NOT NULL,
    "name" VARCHAR(255) NOT NULL,
    "location" TEXT,
    "status" "SiteStatus" NOT NULL DEFAULT 'NEW',
    "startDate" DATE,
    "endDate" DATE,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "notes" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Site_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "TradeSkill" (
    "id" TEXT NOT NULL,
    "code" VARCHAR(64) NOT NULL,
    "name" VARCHAR(255) NOT NULL,
    "description" TEXT,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "TradeSkill_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "StaffCategory" (
    "id" TEXT NOT NULL,
    "code" VARCHAR(64) NOT NULL,
    "name" VARCHAR(255) NOT NULL,
    "description" TEXT,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "StaffCategory_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "DeductionType" (
    "id" TEXT NOT NULL,
    "code" VARCHAR(64) NOT NULL,
    "name" VARCHAR(255) NOT NULL,
    "description" TEXT,
    "calcMode" "DeductionCalcMode" NOT NULL,
    "defaultAmount" DECIMAL(19,4),
    "defaultRatio" DECIMAL(9,6),
    "appliesToLabor" BOOLEAN NOT NULL DEFAULT true,
    "appliesToOfficeStaff" BOOLEAN NOT NULL DEFAULT true,
    "isSystem" BOOLEAN NOT NULL DEFAULT false,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "DeductionType_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Person" (
    "id" TEXT NOT NULL,
    "employeeCode" VARCHAR(64),
    "nic" VARCHAR(64) NOT NULL,
    "fullName" VARCHAR(255) NOT NULL,
    "phone" TEXT,
    "personType" "PersonType" NOT NULL,
    "staffCategoryId" TEXT,
    "currentRank" "LaborRank",
    "status" "RecordStatus" NOT NULL DEFAULT 'ACTIVE',
    "joinedDate" DATE,
    "hasPaySheet" BOOLEAN NOT NULL DEFAULT false,
    "isWelfareEligible" BOOLEAN NOT NULL DEFAULT false,
    "isEpfEligible" BOOLEAN NOT NULL DEFAULT false,
    "defaultSiteId" TEXT,
    "notes" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Person_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PersonTradeSkill" (
    "id" TEXT NOT NULL,
    "personId" TEXT NOT NULL,
    "tradeSkillId" TEXT NOT NULL,
    "isPrimary" BOOLEAN NOT NULL DEFAULT false,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "PersonTradeSkill_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "LaborRankHistory" (
    "id" TEXT NOT NULL,
    "personId" TEXT NOT NULL,
    "rank" "LaborRank" NOT NULL,
    "changeType" "RankChangeType" NOT NULL,
    "effectiveFrom" DATE NOT NULL,
    "effectiveTo" DATE,
    "reason" TEXT,
    "changedByUserId" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "LaborRankHistory_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "SubContractor" (
    "id" TEXT NOT NULL,
    "code" VARCHAR(64) NOT NULL,
    "name" VARCHAR(255) NOT NULL,
    "contactName" TEXT,
    "phone" TEXT,
    "nicOrBrNo" TEXT,
    "primaryTradeSkillId" TEXT,
    "status" "RecordStatus" NOT NULL DEFAULT 'ACTIVE',
    "notes" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "SubContractor_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PersonCompensationRate" (
    "id" TEXT NOT NULL,
    "personId" TEXT NOT NULL,
    "dailyRate" DECIMAL(19,4),
    "otHourlyRate" DECIMAL(19,4),
    "monthlyBaseSalary" DECIMAL(19,4),
    "dailyFoodAllowance" DECIMAL(19,4),
    "effectiveFrom" DATE NOT NULL,
    "effectiveTo" DATE,
    "reason" TEXT,
    "changedByUserId" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "PersonCompensationRate_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "LaborStandardRate" (
    "id" TEXT NOT NULL,
    "tradeSkillId" TEXT NOT NULL,
    "rank" "LaborRank" NOT NULL,
    "mainContractorId" TEXT,
    "siteId" TEXT,
    "dailyRate" DECIMAL(19,4) NOT NULL,
    "otHourlyRate" DECIMAL(19,4),
    "effectiveFrom" DATE NOT NULL,
    "effectiveTo" DATE,
    "notes" TEXT,
    "changedByUserId" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "LaborStandardRate_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ClientBillingRateRule" (
    "id" TEXT NOT NULL,
    "mainContractorId" TEXT,
    "siteId" TEXT,
    "commissionOverheadRatio" DECIMAL(9,6) NOT NULL DEFAULT 0.120000,
    "commissionAppliesToOt" BOOLEAN NOT NULL DEFAULT false,
    "supplyOverheadRatio" DECIMAL(9,6),
    "retentionRatio" DECIMAL(9,6) NOT NULL DEFAULT 0.000000,
    "ssclRatio" DECIMAL(9,6) NOT NULL DEFAULT 0.025000,
    "vatRatio" DECIMAL(9,6) NOT NULL DEFAULT 0.180000,
    "retentionReducesTaxBase" BOOLEAN NOT NULL DEFAULT true,
    "vatIncludesSscl" BOOLEAN NOT NULL DEFAULT true,
    "effectiveFrom" DATE NOT NULL,
    "effectiveTo" DATE,
    "notes" TEXT,
    "changedByUserId" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "ClientBillingRateRule_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "SubContractorRateRule" (
    "id" TEXT NOT NULL,
    "subContractorId" TEXT,
    "siteId" TEXT,
    "totalOverheadRatio" DECIMAL(9,6) NOT NULL DEFAULT 0.120000,
    "retentionRatio" DECIMAL(9,6) NOT NULL DEFAULT 0.050000,
    "effectiveFrom" DATE NOT NULL,
    "effectiveTo" DATE,
    "notes" TEXT,
    "changedByUserId" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "SubContractorRateRule_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "StatutoryRateConfig" (
    "id" TEXT NOT NULL,
    "epfEmployeeRatio" DECIMAL(9,6) NOT NULL DEFAULT 0.080000,
    "epfEmployerRatio" DECIMAL(9,6) NOT NULL DEFAULT 0.120000,
    "etfEmployerRatio" DECIMAL(9,6) NOT NULL DEFAULT 0.030000,
    "welfareFlatAmount" DECIMAL(19,4) NOT NULL DEFAULT 100.0000,
    "salaryPaydayDay" INTEGER NOT NULL DEFAULT 10,
    "effectiveFrom" DATE NOT NULL,
    "effectiveTo" DATE,
    "notes" TEXT,
    "changedByUserId" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "StatutoryRateConfig_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "Site_code_key" ON "Site"("code");

-- CreateIndex
CREATE INDEX "Site_mainContractorId_status_idx" ON "Site"("mainContractorId", "status");

-- CreateIndex
CREATE INDEX "Site_status_idx" ON "Site"("status");

-- CreateIndex
CREATE INDEX "Site_isActive_idx" ON "Site"("isActive");

-- CreateIndex
CREATE UNIQUE INDEX "TradeSkill_code_key" ON "TradeSkill"("code");

-- CreateIndex
CREATE INDEX "TradeSkill_isActive_idx" ON "TradeSkill"("isActive");

-- CreateIndex
CREATE UNIQUE INDEX "StaffCategory_code_key" ON "StaffCategory"("code");

-- CreateIndex
CREATE INDEX "StaffCategory_isActive_idx" ON "StaffCategory"("isActive");

-- CreateIndex
CREATE UNIQUE INDEX "DeductionType_code_key" ON "DeductionType"("code");

-- CreateIndex
CREATE INDEX "DeductionType_calcMode_idx" ON "DeductionType"("calcMode");

-- CreateIndex
CREATE INDEX "DeductionType_isActive_idx" ON "DeductionType"("isActive");

-- CreateIndex
CREATE UNIQUE INDEX "Person_employeeCode_key" ON "Person"("employeeCode");

-- CreateIndex
CREATE UNIQUE INDEX "Person_nic_key" ON "Person"("nic");

-- CreateIndex
CREATE INDEX "Person_personType_status_idx" ON "Person"("personType", "status");

-- CreateIndex
CREATE INDEX "Person_staffCategoryId_idx" ON "Person"("staffCategoryId");

-- CreateIndex
CREATE INDEX "Person_defaultSiteId_idx" ON "Person"("defaultSiteId");

-- CreateIndex
CREATE INDEX "Person_currentRank_status_idx" ON "Person"("currentRank", "status");

-- CreateIndex
CREATE INDEX "Person_fullName_idx" ON "Person"("fullName");

-- CreateIndex
CREATE INDEX "PersonTradeSkill_tradeSkillId_idx" ON "PersonTradeSkill"("tradeSkillId");

-- CreateIndex
CREATE INDEX "PersonTradeSkill_isActive_idx" ON "PersonTradeSkill"("isActive");

-- CreateIndex
CREATE UNIQUE INDEX "PersonTradeSkill_personId_tradeSkillId_key" ON "PersonTradeSkill"("personId", "tradeSkillId");

-- CreateIndex
CREATE INDEX "LaborRankHistory_personId_effectiveFrom_idx" ON "LaborRankHistory"("personId", "effectiveFrom");

-- CreateIndex
CREATE INDEX "LaborRankHistory_changedByUserId_idx" ON "LaborRankHistory"("changedByUserId");

-- CreateIndex
CREATE INDEX "LaborRankHistory_effectiveFrom_idx" ON "LaborRankHistory"("effectiveFrom");

-- CreateIndex
CREATE INDEX "LaborRankHistory_effectiveTo_idx" ON "LaborRankHistory"("effectiveTo");

-- CreateIndex
CREATE UNIQUE INDEX "SubContractor_code_key" ON "SubContractor"("code");

-- CreateIndex
CREATE INDEX "SubContractor_status_idx" ON "SubContractor"("status");

-- CreateIndex
CREATE INDEX "SubContractor_primaryTradeSkillId_idx" ON "SubContractor"("primaryTradeSkillId");

-- CreateIndex
CREATE INDEX "PersonCompensationRate_personId_effectiveFrom_idx" ON "PersonCompensationRate"("personId", "effectiveFrom");

-- CreateIndex
CREATE INDEX "PersonCompensationRate_changedByUserId_idx" ON "PersonCompensationRate"("changedByUserId");

-- CreateIndex
CREATE INDEX "PersonCompensationRate_effectiveFrom_idx" ON "PersonCompensationRate"("effectiveFrom");

-- CreateIndex
CREATE INDEX "PersonCompensationRate_effectiveTo_idx" ON "PersonCompensationRate"("effectiveTo");

-- CreateIndex
CREATE INDEX "LaborStandardRate_tradeSkillId_rank_effectiveFrom_idx" ON "LaborStandardRate"("tradeSkillId", "rank", "effectiveFrom");

-- CreateIndex
CREATE INDEX "LaborStandardRate_mainContractorId_idx" ON "LaborStandardRate"("mainContractorId");

-- CreateIndex
CREATE INDEX "LaborStandardRate_siteId_idx" ON "LaborStandardRate"("siteId");

-- CreateIndex
CREATE INDEX "LaborStandardRate_changedByUserId_idx" ON "LaborStandardRate"("changedByUserId");

-- CreateIndex
CREATE INDEX "LaborStandardRate_effectiveFrom_idx" ON "LaborStandardRate"("effectiveFrom");

-- CreateIndex
CREATE INDEX "LaborStandardRate_effectiveTo_idx" ON "LaborStandardRate"("effectiveTo");

-- CreateIndex
CREATE INDEX "ClientBillingRateRule_mainContractorId_effectiveFrom_idx" ON "ClientBillingRateRule"("mainContractorId", "effectiveFrom");

-- CreateIndex
CREATE INDEX "ClientBillingRateRule_siteId_effectiveFrom_idx" ON "ClientBillingRateRule"("siteId", "effectiveFrom");

-- CreateIndex
CREATE INDEX "ClientBillingRateRule_changedByUserId_idx" ON "ClientBillingRateRule"("changedByUserId");

-- CreateIndex
CREATE INDEX "ClientBillingRateRule_effectiveFrom_idx" ON "ClientBillingRateRule"("effectiveFrom");

-- CreateIndex
CREATE INDEX "ClientBillingRateRule_effectiveTo_idx" ON "ClientBillingRateRule"("effectiveTo");

-- CreateIndex
CREATE INDEX "SubContractorRateRule_subContractorId_effectiveFrom_idx" ON "SubContractorRateRule"("subContractorId", "effectiveFrom");

-- CreateIndex
CREATE INDEX "SubContractorRateRule_siteId_effectiveFrom_idx" ON "SubContractorRateRule"("siteId", "effectiveFrom");

-- CreateIndex
CREATE INDEX "SubContractorRateRule_changedByUserId_idx" ON "SubContractorRateRule"("changedByUserId");

-- CreateIndex
CREATE INDEX "SubContractorRateRule_effectiveFrom_idx" ON "SubContractorRateRule"("effectiveFrom");

-- CreateIndex
CREATE INDEX "SubContractorRateRule_effectiveTo_idx" ON "SubContractorRateRule"("effectiveTo");

-- CreateIndex
CREATE INDEX "StatutoryRateConfig_effectiveFrom_idx" ON "StatutoryRateConfig"("effectiveFrom");

-- CreateIndex
CREATE INDEX "StatutoryRateConfig_effectiveTo_idx" ON "StatutoryRateConfig"("effectiveTo");

-- CreateIndex
CREATE INDEX "StatutoryRateConfig_changedByUserId_idx" ON "StatutoryRateConfig"("changedByUserId");

-- AddForeignKey
ALTER TABLE "Site" ADD CONSTRAINT "Site_mainContractorId_fkey" FOREIGN KEY ("mainContractorId") REFERENCES "MainContractor"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Person" ADD CONSTRAINT "Person_staffCategoryId_fkey" FOREIGN KEY ("staffCategoryId") REFERENCES "StaffCategory"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Person" ADD CONSTRAINT "Person_defaultSiteId_fkey" FOREIGN KEY ("defaultSiteId") REFERENCES "Site"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PersonTradeSkill" ADD CONSTRAINT "PersonTradeSkill_personId_fkey" FOREIGN KEY ("personId") REFERENCES "Person"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PersonTradeSkill" ADD CONSTRAINT "PersonTradeSkill_tradeSkillId_fkey" FOREIGN KEY ("tradeSkillId") REFERENCES "TradeSkill"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "LaborRankHistory" ADD CONSTRAINT "LaborRankHistory_personId_fkey" FOREIGN KEY ("personId") REFERENCES "Person"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "LaborRankHistory" ADD CONSTRAINT "LaborRankHistory_changedByUserId_fkey" FOREIGN KEY ("changedByUserId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "SubContractor" ADD CONSTRAINT "SubContractor_primaryTradeSkillId_fkey" FOREIGN KEY ("primaryTradeSkillId") REFERENCES "TradeSkill"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PersonCompensationRate" ADD CONSTRAINT "PersonCompensationRate_personId_fkey" FOREIGN KEY ("personId") REFERENCES "Person"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PersonCompensationRate" ADD CONSTRAINT "PersonCompensationRate_changedByUserId_fkey" FOREIGN KEY ("changedByUserId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "LaborStandardRate" ADD CONSTRAINT "LaborStandardRate_tradeSkillId_fkey" FOREIGN KEY ("tradeSkillId") REFERENCES "TradeSkill"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "LaborStandardRate" ADD CONSTRAINT "LaborStandardRate_mainContractorId_fkey" FOREIGN KEY ("mainContractorId") REFERENCES "MainContractor"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "LaborStandardRate" ADD CONSTRAINT "LaborStandardRate_siteId_fkey" FOREIGN KEY ("siteId") REFERENCES "Site"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "LaborStandardRate" ADD CONSTRAINT "LaborStandardRate_changedByUserId_fkey" FOREIGN KEY ("changedByUserId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ClientBillingRateRule" ADD CONSTRAINT "ClientBillingRateRule_mainContractorId_fkey" FOREIGN KEY ("mainContractorId") REFERENCES "MainContractor"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ClientBillingRateRule" ADD CONSTRAINT "ClientBillingRateRule_siteId_fkey" FOREIGN KEY ("siteId") REFERENCES "Site"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ClientBillingRateRule" ADD CONSTRAINT "ClientBillingRateRule_changedByUserId_fkey" FOREIGN KEY ("changedByUserId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "SubContractorRateRule" ADD CONSTRAINT "SubContractorRateRule_subContractorId_fkey" FOREIGN KEY ("subContractorId") REFERENCES "SubContractor"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "SubContractorRateRule" ADD CONSTRAINT "SubContractorRateRule_siteId_fkey" FOREIGN KEY ("siteId") REFERENCES "Site"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "SubContractorRateRule" ADD CONSTRAINT "SubContractorRateRule_changedByUserId_fkey" FOREIGN KEY ("changedByUserId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "StatutoryRateConfig" ADD CONSTRAINT "StatutoryRateConfig_changedByUserId_fkey" FOREIGN KEY ("changedByUserId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
