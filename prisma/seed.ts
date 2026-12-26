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
  } finally {
    await prisma.$disconnect();
  }
}

main().catch((error: unknown) => {
  console.error("Operational task seed failed.", error);
  process.exitCode = 1;
});
