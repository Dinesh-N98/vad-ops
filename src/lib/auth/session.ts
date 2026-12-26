import "server-only";

import { redirect } from "next/navigation";
import { auth } from "@/auth";
import { getPrismaClient } from "@/lib/db";

export interface VerifiedUser {
  readonly id: string;
  readonly email: string;
  readonly name: string;
  readonly role: "ADMIN" | "STAFF";
  readonly isActive: boolean;
  readonly tokenVersion: number;
}

export async function getVerifiedUser(): Promise<VerifiedUser | null> {
  try {
    const session = await auth();
    if (!session?.user?.id) {
      return null;
    }

    const prisma = getPrismaClient();
    const user = await prisma.user.findUnique({
      where: { id: session.user.id },
      select: {
        id: true,
        email: true,
        name: true,
        role: true,
        isActive: true,
        tokenVersion: true,
      },
    });

    if (
      !user ||
      !user.isActive ||
      user.tokenVersion !== session.user.tokenVersion
    ) {
      return null;
    }

    return user;
  } catch {
    return null;
  }
}

export async function requireAuthenticatedUserOrRedirect(): Promise<VerifiedUser> {
  const user = await getVerifiedUser();
  if (!user) {
    redirect("/login");
  }
  return user;
}
