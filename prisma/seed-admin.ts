import "dotenv/config";

import { z } from "zod";
import { PrismaPg } from "@prisma/adapter-pg";
import { PrismaClient } from "../src/generated/prisma/client";
import { hashPassword } from "../src/lib/auth/password";

const bootstrapSchema = z.object({
  email: z.string().trim().toLowerCase().email(),
  name: z.string().trim().min(1),
  password: z.string().min(12),
});

async function main(): Promise<void> {
  const connectionString =
    process.env.DIRECT_URL?.trim() || process.env.DATABASE_URL?.trim();
  const parsed = bootstrapSchema.safeParse({
    email: process.env.BOOTSTRAP_ADMIN_EMAIL,
    name: process.env.BOOTSTRAP_ADMIN_NAME,
    password: process.env.BOOTSTRAP_ADMIN_PASSWORD,
  });

  if (!connectionString) {
    throw new Error("A database URL is required.");
  }
  if (!parsed.success) {
    throw new Error(
      "BOOTSTRAP_ADMIN_EMAIL, BOOTSTRAP_ADMIN_NAME, and BOOTSTRAP_ADMIN_PASSWORD must be valid; password must be at least 12 characters.",
    );
  }

  const prisma = new PrismaClient({
    adapter: new PrismaPg({ connectionString }),
  });

  try {
    const existing = await prisma.user.findUnique({
      where: { email: parsed.data.email },
      select: { id: true },
    });
    if (existing) {
      console.log("Admin user already exists; no changes made.");
      return;
    }

    const passwordHash = await hashPassword(parsed.data.password);
    const user = await prisma.user.create({
      data: {
        email: parsed.data.email,
        name: parsed.data.name,
        passwordHash,
        role: "ADMIN",
        isActive: true,
        tokenVersion: 0,
      },
    });

    await prisma.auditLog.create({
      data: {
        actorUserId: user.id,
        action: "CREATE",
        entityType: "User",
        entityId: user.id,
        metadata: { bootstrap: "env_admin", passwordStored: false },
      },
    });
  } finally {
    await prisma.$disconnect();
  }
}

void main().catch((error: unknown) => {
  console.error("Admin bootstrap failed.", error instanceof Error ? error.message : "Unknown error");
  process.exitCode = 1;
});
