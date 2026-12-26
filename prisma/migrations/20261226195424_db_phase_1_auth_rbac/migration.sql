-- CreateEnum
CREATE TYPE "UserRole" AS ENUM ('ADMIN', 'STAFF');

-- CreateEnum
CREATE TYPE "RecordStatus" AS ENUM ('ACTIVE', 'INACTIVE');

-- CreateEnum
CREATE TYPE "AuditAction" AS ENUM ('CREATE', 'UPDATE', 'DEACTIVATE', 'LOCK', 'UNLOCK', 'PERMISSION_CHANGE', 'LOGIN', 'APPROVE');

-- CreateTable
CREATE TABLE "User" (
    "id" TEXT NOT NULL,
    "email" VARCHAR(320) NOT NULL,
    "name" VARCHAR(255) NOT NULL,
    "passwordHash" TEXT,
    "role" "UserRole" NOT NULL DEFAULT 'STAFF',
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "tokenVersion" INTEGER NOT NULL DEFAULT 0,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "User_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "MainContractor" (
    "id" TEXT NOT NULL,
    "code" VARCHAR(64) NOT NULL,
    "name" VARCHAR(255) NOT NULL,
    "status" "RecordStatus" NOT NULL DEFAULT 'ACTIVE',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "MainContractor_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "OperationalTask" (
    "id" TEXT NOT NULL,
    "code" VARCHAR(100) NOT NULL,
    "name" VARCHAR(255) NOT NULL,
    "description" TEXT,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "OperationalTask_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "UserContractorTaskPermission" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "mainContractorId" TEXT NOT NULL,
    "operationalTaskId" TEXT NOT NULL,
    "canView" BOOLEAN NOT NULL DEFAULT false,
    "canCreate" BOOLEAN NOT NULL DEFAULT false,
    "canEdit" BOOLEAN NOT NULL DEFAULT false,
    "canApprove" BOOLEAN NOT NULL DEFAULT false,
    "canExport" BOOLEAN NOT NULL DEFAULT false,
    "grantedByUserId" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "UserContractorTaskPermission_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "AuditLog" (
    "id" TEXT NOT NULL,
    "actorUserId" TEXT,
    "mainContractorId" TEXT,
    "action" "AuditAction" NOT NULL,
    "entityType" VARCHAR(100) NOT NULL,
    "entityId" TEXT NOT NULL,
    "beforeState" JSONB,
    "afterState" JSONB,
    "metadata" JSONB,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "AuditLog_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "User_email_key" ON "User"("email");

-- CreateIndex
CREATE UNIQUE INDEX "MainContractor_code_key" ON "MainContractor"("code");

-- CreateIndex
CREATE INDEX "MainContractor_status_idx" ON "MainContractor"("status");

-- CreateIndex
CREATE UNIQUE INDEX "OperationalTask_code_key" ON "OperationalTask"("code");

-- CreateIndex
CREATE INDEX "OperationalTask_isActive_idx" ON "OperationalTask"("isActive");

-- CreateIndex
CREATE INDEX "UserContractorTaskPermission_mainContractorId_idx" ON "UserContractorTaskPermission"("mainContractorId");

-- CreateIndex
CREATE INDEX "UserContractorTaskPermission_operationalTaskId_idx" ON "UserContractorTaskPermission"("operationalTaskId");

-- CreateIndex
CREATE INDEX "UserContractorTaskPermission_grantedByUserId_idx" ON "UserContractorTaskPermission"("grantedByUserId");

-- CreateIndex
CREATE INDEX "UserContractorTaskPermission_userId_canView_idx" ON "UserContractorTaskPermission"("userId", "canView");

-- CreateIndex
CREATE INDEX "UserContractorTaskPermission_mainContractorId_operationalTa_idx" ON "UserContractorTaskPermission"("mainContractorId", "operationalTaskId");

-- CreateIndex
CREATE UNIQUE INDEX "UserContractorTaskPermission_userId_mainContractorId_operat_key" ON "UserContractorTaskPermission"("userId", "mainContractorId", "operationalTaskId");

-- CreateIndex
CREATE INDEX "AuditLog_entityType_entityId_createdAt_idx" ON "AuditLog"("entityType", "entityId", "createdAt");

-- CreateIndex
CREATE INDEX "AuditLog_actorUserId_createdAt_idx" ON "AuditLog"("actorUserId", "createdAt");

-- CreateIndex
CREATE INDEX "AuditLog_mainContractorId_createdAt_idx" ON "AuditLog"("mainContractorId", "createdAt");

-- AddForeignKey
ALTER TABLE "UserContractorTaskPermission" ADD CONSTRAINT "UserContractorTaskPermission_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "UserContractorTaskPermission" ADD CONSTRAINT "UserContractorTaskPermission_mainContractorId_fkey" FOREIGN KEY ("mainContractorId") REFERENCES "MainContractor"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "UserContractorTaskPermission" ADD CONSTRAINT "UserContractorTaskPermission_operationalTaskId_fkey" FOREIGN KEY ("operationalTaskId") REFERENCES "OperationalTask"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "UserContractorTaskPermission" ADD CONSTRAINT "UserContractorTaskPermission_grantedByUserId_fkey" FOREIGN KEY ("grantedByUserId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "AuditLog" ADD CONSTRAINT "AuditLog_actorUserId_fkey" FOREIGN KEY ("actorUserId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "AuditLog" ADD CONSTRAINT "AuditLog_mainContractorId_fkey" FOREIGN KEY ("mainContractorId") REFERENCES "MainContractor"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
