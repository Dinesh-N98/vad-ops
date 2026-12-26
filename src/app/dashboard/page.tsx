import { signOut } from "@/auth";
import { ThemeToggle } from "@/components/theme-toggle";
import { getPrismaClient } from "@/lib/db";
import { requireAuthenticatedUserOrRedirect } from "@/lib/auth/session";

export const dynamic = "force-dynamic";

async function signOutAction() {
  "use server";
  await signOut({ redirectTo: "/login" });
}

export default async function DashboardPage() {
  const user = await requireAuthenticatedUserOrRedirect();
  const prisma = getPrismaClient();
  const [activeTasks, activeContractors] = await Promise.all([
    prisma.operationalTask.count({ where: { isActive: true } }),
    prisma.mainContractor.count({ where: { status: "ACTIVE" } }),
  ]);

  return (
    <main className="page-shell">
      <header className="site-header">
        <div>
          <span className="brand__name">VAD Construction (PVT) Ltd</span>
          <span className="brand__descriptor">Operations dashboard</span>
        </div>
        <div className="dashboard-header-actions">
          <ThemeToggle />
          <form action={signOutAction}>
            <button className="auth-secondary-button" type="submit">
              Sign Out
            </button>
          </form>
        </div>
      </header>

      <section className="dashboard-content" aria-labelledby="dashboard-title">
        <p className="eyebrow">Authenticated session</p>
        <h1 id="dashboard-title">Welcome, {user.name}</h1>
        <span className="role-badge">{user.role}</span>

        <section className="connectivity-panel" aria-labelledby="connectivity-title">
          <h2 id="connectivity-title">System Connectivity Check</h2>
          <dl className="connectivity-grid">
            <div>
              <dt>Active operational tasks</dt>
              <dd className="num-tabular text-right">{activeTasks}</dd>
            </div>
            <div>
              <dt>Active Main Contractors</dt>
              <dd className="num-tabular text-right">{activeContractors}</dd>
            </div>
          </dl>
        </section>
      </section>
    </main>
  );
}
