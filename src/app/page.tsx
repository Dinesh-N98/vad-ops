import { redirect } from "next/navigation";
import Link from "next/link";
import { LoginForm } from "@/components/auth/login-form";
import { LoginFloatingBackdrop } from "@/components/auth/login-floating-backdrop";
import { ThemeToggle } from "@/components/theme-toggle";
import { getVerifiedUser } from "@/lib/auth/session";

export const dynamic = "force-dynamic";

export default async function SignInPage() {
  const user = await getVerifiedUser();
  if (user) {
    redirect("/dashboard");
  }

  return (
    <div className="relative min-h-screen w-full overflow-hidden">
      <LoginFloatingBackdrop />

      <main className="auth-page-shell relative z-10">
        <header className="auth-header">
          <span>VAD Construction (PVT) Ltd</span>
          <ThemeToggle />
        </header>

        <div className="auth-layout">
          <section className="auth-brand-panel" aria-label="VAD Construction overview">
            <p className="eyebrow">VAD Construction (PVT) Ltd</p>
            <h1>A clearer view of every operation.</h1>
            <p>
              Secure access to the production operations system.
            </p>
          </section>

          <section className="auth-card" aria-labelledby="login-title">
            <p className="eyebrow">Secure access</p>
            <h2 id="login-title">Sign in</h2>
            <LoginForm />
          </section>
        </div>

        <footer className="auth-footer">
          <Link href="/foundation">System design preview</Link>
        </footer>
      </main>
    </div>
  );
}
