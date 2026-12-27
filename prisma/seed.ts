import "dotenv/config";

import { PrismaPg } from "@prisma/adapter-pg";
import { PrismaClient } from "../src/generated/prisma/client";

const baseOperationalTasks = [
  {
    code: "DASHBOARD_VIEW",
    name: "View Dashboard",
    description: "View assigned operational dashboard information.",
  },
  {
    code: "MAIN_CONTRACTOR_MANAGE",
    name: "Manage Main Contractors",
    description: "Manage Main Contractor records and contractor scope.",
  },
  {
    code: "USER_MANAGE",
    name: "Manage Users",
    description: "Manage users, active status, and role assignments.",
  },
  {
    code: "PERMISSION_MANAGE",
    name: "Manage Contractor Task Permissions",
    description: "Manage fail-closed contractor and task permissions.",
  },
  {
    code: "AUDIT_LOG_VIEW",
    name: "View Audit Logs",
    description: "View append-only audit history where authorized.",
  },
] as const;

async function main(): Promise<void> {
  const connectionString =
    process.env.DIRECT_URL?.trim() || process.env.DATABASE_URL?.trim();
  if (!connectionString) {
    throw new Error("DIRECT_URL or DATABASE_URL is required to run the seed.");
  }

  const adapter = new PrismaPg({ connectionString });
  const prisma = new PrismaClient({ adapter });

  try {
    for (const task of baseOperationalTasks) {
      await prisma.operationalTask.upsert({
        where: { code: task.code },
        update: {
          name: task.name,
          description: task.description,
          isActive: true,
        },
        create: task,
      });
    }

    const tradeSkills = [
      ["PAINTER", "Painter"],
      ["MASON", "Mason"],
      ["ELECTRICIAN", "Electrician"],
      ["PLUMBER", "Plumber"],
      ["TILE_CUTTER", "Tile Cutter"],
      ["SCAFFOLDER", "Scaffolder"],
      ["HELPER", "Helper"],
    ] as const;
    for (const [code, name] of tradeSkills) {
      await prisma.tradeSkill.upsert({
        where: { code },
        update: {},
        create: { code, name },
      });
    }

    const staffCategories = [
      ["SUPERVISOR", "Supervisor"],
      ["COORDINATOR", "Coordinator"],
      ["CLERK", "Clerk"],
      ["OFFICE_ADMIN", "Office Administrator"],
    ] as const;
    for (const [code, name] of staffCategories) {
      await prisma.staffCategory.upsert({
        where: { code },
        update: {},
        create: { code, name },
      });
    }

    const deductionTypes = [
      { code: "FOOD", name: "Food", calcMode: "MANUAL_ENTRY" as const, defaultAmount: null, defaultRatio: null },
      { code: "ADVANCE", name: "Advance", calcMode: "MANUAL_ENTRY" as const, defaultAmount: null, defaultRatio: null },
      { code: "WELFARE", name: "Welfare", calcMode: "FIXED_AMOUNT" as const, defaultAmount: "100.0000", defaultRatio: null },
      { code: "MATERIAL", name: "Material", calcMode: "MANUAL_ENTRY" as const, defaultAmount: null, defaultRatio: null },
      { code: "EPF_EMPLOYEE", name: "Employee EPF", calcMode: "RATE_RATIO" as const, defaultAmount: null, defaultRatio: "0.080000" },
      { code: "FINE", name: "Fine", calcMode: "MANUAL_ENTRY" as const, defaultAmount: null, defaultRatio: null },
      { code: "LOAN", name: "Loan", calcMode: "MANUAL_ENTRY" as const, defaultAmount: null, defaultRatio: null },
    ] as const;
    for (const deduction of deductionTypes) {
      await prisma.deductionType.upsert({
        where: { code: deduction.code },
        update: {},
        create: {
          code: deduction.code,
          name: deduction.name,
          calcMode: deduction.calcMode,
          defaultAmount: deduction.defaultAmount,
          defaultRatio: deduction.defaultRatio,
          isSystem: true,
        },
      });
    }

    const statutoryCount = await prisma.statutoryRateConfig.count();
    if (statutoryCount === 0) {
      await prisma.statutoryRateConfig.create({
        data: {
          effectiveFrom: new Date("2026-01-01T00:00:00.000Z"),
          notes: "Initial pending-confirmation defaults.",
        },
      });
    }
  } finally {
    await prisma.$disconnect();
  }
}

main().catch((error: unknown) => {
  console.error("Operational task seed failed.", error);
  process.exitCode = 1;
});
