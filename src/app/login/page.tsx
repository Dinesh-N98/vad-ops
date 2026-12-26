import { redirect } from "next/navigation";
import { LoginForm } from "@/components/auth/login-form";
import { ThemeToggle } from "@/components/theme-toggle";
import { getVerifiedUser } from "@/lib/auth/session";

export default async function LoginPage() {
  const user = await getVerifiedUser();
  if (user) {
    redirect("/dashboard");
  }

  return (
    <main className="auth-page-shell">
      <header className="auth-header">
        <span>VAD Construction (PVT) Ltd</span>
        <ThemeToggle />
      </header>
      <section className="auth-card" aria-labelledby="login-title">
        <p className="eyebrow">Secure access</p>
        <h1 id="login-title">Sign in</h1>
        <LoginForm />
      </section>
    </main>
  );
}
