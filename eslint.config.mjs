import { defineConfig, globalIgnores } from "eslint/config";
import nextVitals from "eslint-config-next/core-web-vitals";
import nextTs from "eslint-config-next/typescript";

export default defineConfig([
  ...nextVitals,
  ...nextTs,
  globalIgnores([
    ".github/**",
    ".next/**",
    "src/generated/prisma/**",
    "out/**",
    "build/**",
    "next-env.d.ts",
  ]),
]);
