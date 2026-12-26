import {
  CheckCircle2,
  CircleAlert,
  Info,
  TriangleAlert,
} from "lucide-react";
import Link from "next/link";
import { ThemeToggle } from "@/components/theme-toggle";
import { formatLKR } from "@/lib/decimal";

const semanticStates = [
  { label: "Success", className: "status-chip--success", Icon: CheckCircle2 },
  { label: "Warning", className: "status-chip--warning", Icon: TriangleAlert },
  { label: "Attention", className: "status-chip--danger", Icon: CircleAlert },
  { label: "Information", className: "status-chip--info", Icon: Info },
] as const;

export default function Home() {
  return (
    <main className="page-shell">
      <header className="site-header">
        <Link className="brand" href="/" aria-label="VAD Construction home">
          <span className="brand__mark" aria-hidden="true">
            V
          </span>
          <span>
            <span className="brand__name">VAD Construction</span>
            <span className="brand__descriptor">Operations System</span>
          </span>
        </Link>
        <ThemeToggle />
      </header>

      <Link className="root-sign-in-link" href="/login">
        Sign In
      </Link>

      <section className="welcome-panel" aria-labelledby="welcome-title">
        <p className="eyebrow">VAD Construction (PVT) Ltd</p>
        <h1 id="welcome-title">A clearer view of every operation.</h1>
        <p className="welcome-panel__description">
          The production operations system is under active setup. Core business
          workflows will be introduced in carefully verified stages.
        </p>
        <span className="setup-status">
          <span className="setup-status__indicator" aria-hidden="true" />
          Foundation setup in progress
        </span>
      </section>

      <section className="verification-panel" aria-labelledby="verification-title">
        <div className="verification-panel__heading">
          <div>
            <p className="eyebrow">Foundation checks</p>
            <h2 id="verification-title">Financial display and status tokens</h2>
          </div>
          <p className="verification-panel__note">
            Typography and semantic color preview
          </p>
        </div>

        <div className="verification-grid">
          <div className="number-check">
            <span className="number-check__label">Tabular amount sample</span>
            <span className="num-tabular text-right number-check__value">
              {formatLKR("1340126")}
            </span>
          </div>

          <div className="status-check">
            <span className="number-check__label">Accessible status tokens</span>
            <div className="status-list">
              {semanticStates.map(({ label, className, Icon }) => (
                <span className={`status-chip ${className}`} key={label}>
                  <Icon aria-hidden="true" size={16} strokeWidth={2} />
                  {label}
                </span>
              ))}
            </div>
          </div>
        </div>
      </section>

      <footer className="site-footer">
        <span>VAD Construction (PVT) Ltd</span>
        <span>Secure, auditable business operations</span>
      </footer>
    </main>
  );
}
