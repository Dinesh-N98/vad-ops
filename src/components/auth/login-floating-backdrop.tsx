import type { CSSProperties } from "react";
import type { LucideIcon } from "lucide-react";
import {
  BarChart3,
  Calculator,
  Divide,
  Equal,
  FileSpreadsheet,
  Grid3X3,
  Percent,
  Plus,
  Sigma,
  Table2,
  TrendingUp,
} from "lucide-react";

type FloatingItem = {
  Icon: LucideIcon;
  size: number;
  position: string;
  animation: "login-float-a" | "login-float-b";
  duration: string;
  delay: string;
  floatX: string;
  floatY: string;
  rotate: string;
  mobile: boolean;
};

const floatingItems: FloatingItem[] = [
  { Icon: FileSpreadsheet, size: 38, position: "login-position-a", animation: "login-float-a", duration: "18s", delay: "-4s", floatX: "12px", floatY: "-10px", rotate: "2deg", mobile: true },
  { Icon: Table2, size: 32, position: "login-position-b", animation: "login-float-b", duration: "22s", delay: "-8s", floatX: "-14px", floatY: "10px", rotate: "-3deg", mobile: true },
  { Icon: Grid3X3, size: 44, position: "login-position-c", animation: "login-float-a", duration: "24s", delay: "-12s", floatX: "10px", floatY: "14px", rotate: "3deg", mobile: false },
  { Icon: Calculator, size: 34, position: "login-position-d", animation: "login-float-b", duration: "20s", delay: "-3s", floatX: "-10px", floatY: "-12px", rotate: "-2deg", mobile: true },
  { Icon: Sigma, size: 36, position: "login-position-e", animation: "login-float-a", duration: "21s", delay: "-7s", floatX: "14px", floatY: "-8px", rotate: "2deg", mobile: false },
  { Icon: Percent, size: 28, position: "login-position-f", animation: "login-float-b", duration: "19s", delay: "-11s", floatX: "-8px", floatY: "12px", rotate: "-4deg", mobile: true },
  { Icon: Divide, size: 30, position: "login-position-g", animation: "login-float-a", duration: "23s", delay: "-6s", floatX: "11px", floatY: "9px", rotate: "3deg", mobile: false },
  { Icon: Plus, size: 26, position: "login-position-h", animation: "login-float-b", duration: "17s", delay: "-9s", floatX: "-12px", floatY: "-10px", rotate: "-2deg", mobile: true },
  { Icon: Equal, size: 28, position: "login-position-i", animation: "login-float-a", duration: "20s", delay: "-14s", floatX: "9px", floatY: "-13px", rotate: "2deg", mobile: false },
  { Icon: BarChart3, size: 42, position: "login-position-j", animation: "login-float-b", duration: "25s", delay: "-5s", floatX: "-15px", floatY: "11px", rotate: "-3deg", mobile: true },
  { Icon: TrendingUp, size: 36, position: "login-position-k", animation: "login-float-a", duration: "22s", delay: "-16s", floatX: "13px", floatY: "-11px", rotate: "4deg", mobile: false },
];

const chips = [
  { label: "fx", position: "login-chip-a", accent: false, mobile: true },
  { label: "=SUM()", position: "login-chip-b", accent: true, mobile: false },
  { label: "A1:D4", position: "login-chip-c", accent: false, mobile: true },
  { label: "Σ", position: "login-chip-d", accent: true, mobile: false },
] as const;

export function LoginFloatingBackdrop() {
  return (
    <div
      className="pointer-events-none absolute inset-0 z-0 overflow-hidden select-none"
      aria-hidden="true"
    >
      {/* Timings are deterministic and decorative; the layer has no keyboard,
          pointer, or screen-reader interaction. Reduced-motion CSS disables it. */}
      <div className="login-sheet-grid absolute inset-0 opacity-[0.30]" />

      {floatingItems.map(({ Icon, size, position, animation, duration, delay, floatX, floatY, rotate, mobile }) => {
        const style = {
          "--float-duration": duration,
          "--float-delay": delay,
          "--float-x": floatX,
          "--float-y": floatY,
          "--float-rotate": rotate,
        } as CSSProperties;

        return (
          <span
            key={position}
            className={`absolute ${position} ${animation} ${mobile ? "flex" : "hidden sm:flex"} items-center justify-center opacity-[0.20] text-[var(--text-secondary)]`}
            style={style}
          >
            <Icon size={size} strokeWidth={1.6} />
          </span>
        );
      })}

      {chips.map(({ label, position, accent, mobile }, index) => {
        const animation = index % 2 === 0 ? "login-float-a" : "login-float-b";
        const style = {
          "--float-duration": index % 2 === 0 ? "19s" : "23s",
          "--float-delay": `${-4 - index * 3}s`,
          "--float-x": index % 2 === 0 ? "7px" : "-8px",
          "--float-y": index % 2 === 0 ? "-8px" : "9px",
          "--float-rotate": index % 2 === 0 ? "1.5deg" : "-1.5deg",
        } as CSSProperties;

        return (
          <span
            key={position}
            className={`absolute ${position} ${animation} ${mobile ? "flex" : "hidden sm:flex"} login-math-chip num-tabular ${accent ? "text-[var(--accent-primary)]" : "text-[var(--text-secondary)]"}`}
            style={style}
          >
            {label}
          </span>
        );
      })}
    </div>
  );
}
