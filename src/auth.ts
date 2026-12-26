import "server-only";

import NextAuth from "next-auth";
import Credentials from "next-auth/providers/credentials";
import { z } from "zod";
import { getPrismaClient } from "@/lib/db";
import { requireAuthSecret } from "@/lib/env";
import { verifyPassword } from "@/lib/auth/password";

const credentialsSchema = z.object({
  email: z.string().trim().toLowerCase().email(),
  password: z.string().min(1),
});

export const { handlers, auth, signIn, signOut } = NextAuth({
  trustHost: true,
  secret: process.env.AUTH_SECRET?.trim() || undefined,
  session: { strategy: "jwt" },
  pages: { signIn: "/login" },
  providers: [
    Credentials({
      credentials: {
        email: { label: "Email", type: "email" },
        password: { label: "Password", type: "password" },
      },
      async authorize(rawCredentials) {
        try {
          requireAuthSecret();
        } catch {
          return null;
        }
        const parsed = credentialsSchema.safeParse(rawCredentials);
        if (!parsed.success) {
          return null;
        }

        try {
          const prisma = getPrismaClient();
          const user = await prisma.user.findUnique({
            where: { email: parsed.data.email },
            select: {
              id: true,
              email: true,
              name: true,
              passwordHash: true,
              role: true,
              isActive: true,
              tokenVersion: true,
            },
          });

          if (
            !user ||
            !user.isActive ||
            !user.passwordHash ||
            !(await verifyPassword(parsed.data.password, user.passwordHash))
          ) {
            return null;
          }

          void prisma.auditLog
            .create({
              data: {
                actorUserId: user.id,
                action: "LOGIN",
                entityType: "User",
                entityId: user.id,
                metadata: { method: "credentials" },
              },
            })
            .catch(() => undefined);

          return {
            id: user.id,
            name: user.name,
            role: user.role,
            tokenVersion: user.tokenVersion,
          };
        } catch {
          return null;
        }
      },
    }),
  ],
  callbacks: {
    async jwt({ token, user }) {
      if (user) {
        token.userId = user.id;
        token.role = user.role;
        token.tokenVersion = user.tokenVersion;
        token.name = user.name;
      }
      return token;
    },
    async session({ session, token }) {
      if (
        typeof token.userId !== "string" ||
        (token.role !== "ADMIN" && token.role !== "STAFF") ||
        typeof token.tokenVersion !== "number"
      ) {
        return session;
      }

      session.user.id = token.userId;
      session.user.name = typeof token.name === "string" ? token.name : null;
      session.user.role = token.role;
      session.user.tokenVersion = token.tokenVersion;
      return session;
    },
  },
});
