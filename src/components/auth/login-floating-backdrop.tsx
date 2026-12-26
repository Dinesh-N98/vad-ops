"use client";

import { useEffect, useRef } from "react";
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

type PhysicsBody = {
  ref: HTMLElement;
  kind: "icon" | "chip";
  mobile: boolean;
  x: number;
  y: number;
  vx: number;
  vy: number;
  width: number;
  height: number;
  mass: number;
  angle: number;
  bumpUntil: number;
};

const MIN_SPEED = 75;
const MAX_SPEED = 155;
const RESTITUTION = 1;

const iconItems: Array<{
  Icon: LucideIcon;
  size: number;
  mobile: boolean;
  accent?: boolean;
}> = [
  { Icon: FileSpreadsheet, size: 38, mobile: true },
  { Icon: Table2, size: 32, mobile: true },
  { Icon: Grid3X3, size: 44, mobile: false },
  { Icon: Calculator, size: 34, mobile: true },
  { Icon: Sigma, size: 36, mobile: false },
  { Icon: Percent, size: 28, mobile: true },
  { Icon: Divide, size: 30, mobile: false },
  { Icon: Plus, size: 26, mobile: true },
  { Icon: Equal, size: 28, mobile: false },
  { Icon: BarChart3, size: 42, mobile: true, accent: true },
  { Icon: TrendingUp, size: 36, mobile: false, accent: true },
];

const chipItems = [
  { label: "fx", mobile: true, accent: false },
  { label: "=SUM()", mobile: false, accent: true },
  { label: "A1:D4", mobile: true, accent: false },
  { label: "Σ", mobile: false, accent: true },
] as const;

const normalizedPositions = [
  [0.04, 0.14],
  [0.08, 0.68],
  [0.02, 0.38],
  [0.90, 0.10],
  [0.92, 0.30],
  [0.86, 0.74],
  [0.22, 0.84],
  [0.16, 0.46],
  [0.74, 0.80],
  [0.36, 0.10],
  [0.44, 0.86],
  [0.22, 0.22],
  [0.70, 0.18],
  [0.07, 0.76],
  [0.62, 0.84],
] as const;

const initialVelocities = [
  [92, 68],
  [-88, 74],
  [82, -77],
  [-96, -72],
  [76, 81],
  [-84, 70],
  [105, -78],
  [-78, -92],
  [88, 75],
  [-101, 69],
  [82, -84],
  [-75, 88],
  [98, 72],
  [-91, -82],
  [86, 96],
] as const;

function clampSpeed(body: PhysicsBody) {
  const speed = Math.hypot(body.vx, body.vy);
  if (speed < MIN_SPEED) {
    const scale = speed === 0 ? MIN_SPEED : MIN_SPEED / speed;
    body.vx *= scale;
    body.vy *= scale;
  } else if (speed > MAX_SPEED) {
    const scale = MAX_SPEED / speed;
    body.vx *= scale;
    body.vy *= scale;
  }
}

export function LoginFloatingBackdrop() {
  const rootRef = useRef<HTMLDivElement>(null);
  const bodyElementsRef = useRef<Array<HTMLElement | null>>([]);
  const bodiesRef = useRef<PhysicsBody[]>([]);
  const frameRef = useRef<number | null>(null);
  const reducedMotionRef = useRef(false);
  const lastTimeRef = useRef<number | null>(null);

  useEffect(() => {
    const root = rootRef.current;
    if (!root) return;

    const media = window.matchMedia("(prefers-reduced-motion: reduce)");
    // Start actively on desktop; live media-query changes can pause the loop,
    // while cleanup/re-mount guarantees Strict Mode always leaves one RAF loop.
    reducedMotionRef.current = false;
    let isMobile = window.innerWidth < 640;

    const measureViewport = () => {
      return {
        width: document.documentElement.clientWidth,
        height: document.documentElement.clientHeight,
      };
    };

    const measureAndClamp = () => {
      const viewport = measureViewport();
      isMobile = window.innerWidth < 640;

      for (const body of bodiesRef.current) {
        body.width = body.ref.offsetWidth || body.width;
        body.height = body.ref.offsetHeight || body.height;
        if (isMobile && !body.mobile) {
          body.ref.dataset.physicsVisible = "false";
          continue;
        }
        body.ref.dataset.physicsVisible = "true";
        body.mass = Math.max(1, body.width * body.height);
        body.x = Math.min(Math.max(0, body.x), Math.max(0, viewport.width - body.width));
        body.y = Math.min(Math.max(0, body.y), Math.max(0, viewport.height - body.height));
      }
    };

    const applyTransform = (body: PhysicsBody, scale: number) => {
      if (body.ref.dataset.physicsVisible === "false") return;
      const angle = body.kind === "chip"
        ? Math.max(-8, Math.min(8, body.angle))
        : body.angle;
      body.ref.style.transform =
        `translate3d(${body.x.toFixed(2)}px, ${body.y.toFixed(2)}px, 0) rotate(${angle.toFixed(2)}deg) scale(${scale.toFixed(3)})`;
    };

    const createBodies = () => {
      const viewport = measureViewport();
      isMobile = window.innerWidth < 640;

      bodiesRef.current = bodyElementsRef.current.flatMap((ref, index) => {
        if (!ref) return [];
        const mobile = index < iconItems.length
          ? iconItems[index].mobile
          : chipItems[index - iconItems.length].mobile;
        if (isMobile && !mobile) {
          ref.dataset.physicsVisible = "false";
          return [];
        }

        ref.dataset.physicsVisible = "true";
        const width = ref.offsetWidth || 32;
        const height = ref.offsetHeight || 32;
        const position = normalizedPositions[index];
        const velocity = initialVelocities[index];
        const x = Math.max(0, Math.min(viewport.width - width, position[0] * (viewport.width - width)));
        const y = Math.max(0, Math.min(viewport.height - height, position[1] * (viewport.height - height)));
        const angle = index < iconItems.length
          ? ((index % 5) - 2) * 2
          : ((index % 3) - 1) * 7;

        return [{
          ref,
          kind: index < iconItems.length ? "icon" as const : "chip" as const,
          mobile,
          x,
          y,
          vx: velocity[0],
          vy: velocity[1],
          width,
          height,
          mass: Math.max(1, width * height),
          angle,
          bumpUntil: 0,
        }];
      });

      for (const body of bodiesRef.current) {
        clampSpeed(body);
        body.ref.dataset.bumped = "false";
        applyTransform(body, 1);
      }
    };

    const resolveWallCollisions = (body: PhysicsBody) => {
      const viewport = measureViewport();
      if (body.x <= 0) {
        body.x = 0;
        body.vx = Math.abs(body.vx);
      } else if (body.x + body.width >= viewport.width) {
        body.x = Math.max(0, viewport.width - body.width);
        body.vx = -Math.abs(body.vx);
      }
      if (body.y <= 0) {
        body.y = 0;
        body.vy = Math.abs(body.vy);
      } else if (body.y + body.height >= viewport.height) {
        body.y = Math.max(0, viewport.height - body.height);
        body.vy = -Math.abs(body.vy);
      }
      clampSpeed(body);
    };

    const resolvePairCollision = (a: PhysicsBody, b: PhysicsBody, now: number) => {
      const dx = (b.x + b.width / 2) - (a.x + a.width / 2);
      const dy = (b.y + b.height / 2) - (a.y + a.height / 2);
      const overlapX = (a.width + b.width) / 2 - Math.abs(dx);
      const overlapY = (a.height + b.height) / 2 - Math.abs(dy);
      if (overlapX <= 0 || overlapY <= 0) return;

      let normalX = 0;
      let normalY = 0;
      let penetration = 0;
      if (overlapX < overlapY) {
        normalX = dx >= 0 ? 1 : -1;
        penetration = overlapX;
      } else {
        normalY = dy >= 0 ? 1 : -1;
        penetration = overlapY;
      }

      const inverseA = 1 / a.mass;
      const inverseB = 1 / b.mass;
      const inverseSum = inverseA + inverseB;
      const separationA = penetration * (inverseA / inverseSum);
      const separationB = penetration * (inverseB / inverseSum);

      a.x -= normalX * separationA;
      a.y -= normalY * separationA;
      b.x += normalX * separationB;
      b.y += normalY * separationB;

      const relativeVelocity =
        (b.vx - a.vx) * normalX + (b.vy - a.vy) * normalY;

      if (relativeVelocity < 0) {
        const impulse = -(1 + RESTITUTION) * relativeVelocity / inverseSum;
        a.vx -= impulse * inverseA * normalX;
        a.vy -= impulse * inverseA * normalY;
        b.vx += impulse * inverseB * normalX;
        b.vy += impulse * inverseB * normalY;

        // Deterministic directional scatter keeps collisions visibly changing
        // direction instead of allowing bodies to settle on a shared axis.
        const scatterA = 11 + (a.kind === "chip" ? 4 : 7);
        const scatterB = -11 - (b.kind === "chip" ? 4 : 7);
        a.vx += normalY * scatterA;
        a.vy += normalX * scatterA;
        b.vx += normalY * scatterB;
        b.vy += normalX * scatterB;
      }

      clampSpeed(a);
      clampSpeed(b);

      const bump = a.kind === "icon" ? a : b;
      bump.bumpUntil = now + 300;
      bump.ref.dataset.bumped = "true";
    };

    const animate = (now: number) => {
      if (reducedMotionRef.current) {
        frameRef.current = null;
        return;
      }
      if (lastTimeRef.current === null) lastTimeRef.current = now;
      const dt = Math.min(0.05, Math.max(0, (now - lastTimeRef.current) / 1000));
      lastTimeRef.current = now;

      for (const body of bodiesRef.current) {
        if (body.ref.dataset.physicsVisible === "false") continue;
        body.x += body.vx * dt;
        body.y += body.vy * dt;
        resolveWallCollisions(body);
      }

      for (let i = 0; i < bodiesRef.current.length; i += 1) {
        if (bodiesRef.current[i].ref.dataset.physicsVisible === "false") continue;
        for (let j = i + 1; j < bodiesRef.current.length; j += 1) {
          if (bodiesRef.current[j].ref.dataset.physicsVisible === "false") continue;
          resolvePairCollision(bodiesRef.current[i], bodiesRef.current[j], now);
        }
      }

      for (const body of bodiesRef.current) {
        if (body.ref.dataset.physicsVisible === "false") continue;
        resolveWallCollisions(body);
        if (body.bumpUntil > now) {
          const remaining = Math.max(0, body.bumpUntil - now);
          const scale = 1 + 0.18 * (remaining / 300);
          body.ref.dataset.bumped = "true";
          applyTransform(body, scale);
        } else {
          body.ref.dataset.bumped = "false";
          applyTransform(body, 1);
        }
      }

      frameRef.current = window.requestAnimationFrame(animate);
    };

    const stopAnimation = () => {
      if (frameRef.current !== null) {
        window.cancelAnimationFrame(frameRef.current);
        frameRef.current = null;
      }
      lastTimeRef.current = null;
      measureAndClamp();
      for (const body of bodiesRef.current) {
        body.ref.dataset.bumped = "false";
        applyTransform(body, 1);
      }
    };

    const startAnimation = () => {
      if (frameRef.current !== null) return;
      lastTimeRef.current = null;
      frameRef.current = window.requestAnimationFrame(animate);
    };

    const handleMotionPreference = (event: MediaQueryListEvent) => {
      reducedMotionRef.current = event.matches;
      if (reducedMotionRef.current) {
        stopAnimation();
      } else {
        startAnimation();
      }
    };

    const handleResize = () => {
      createBodies();
      if (!reducedMotionRef.current) startAnimation();
    };

    createBodies();
    if (!reducedMotionRef.current) startAnimation();

    const observer = new ResizeObserver(handleResize);
    observer.observe(root);
    media.addEventListener("change", handleMotionPreference);

    return () => {
      if (frameRef.current !== null) {
        window.cancelAnimationFrame(frameRef.current);
        frameRef.current = null;
      }
      lastTimeRef.current = null;
      observer.disconnect();
      media.removeEventListener("change", handleMotionPreference);
    };
  }, []);

  return (
    <div
      ref={rootRef}
      className="pointer-events-none fixed inset-0 z-0 overflow-hidden select-none"
      aria-hidden="true"
    >
      <div className="login-sheet-grid absolute inset-0 opacity-[0.30]" />

      {iconItems.map(({ Icon, size, mobile, accent }, index) => (
        <span
          key={`icon-${index}`}
          ref={(element) => {
            bodyElementsRef.current[index] = element;
          }}
          data-accent={accent ? "true" : "false"}
          data-bumped="false"
          className={`login-float-item absolute ${mobile ? "flex" : "hidden sm:flex"} items-center justify-center opacity-[0.20] text-[var(--text-secondary)]`}
        >
          <Icon size={size} strokeWidth={1.6} />
        </span>
      ))}

      {chipItems.map(({ label, mobile, accent }, index) => (
        <span
          key={`chip-${index}`}
          ref={(element) => {
            bodyElementsRef.current[iconItems.length + index] = element;
          }}
          data-accent={accent ? "true" : "false"}
          data-bumped="false"
          className={`login-math-chip login-float-item num-tabular absolute ${mobile ? "flex" : "hidden sm:flex"} ${accent ? "text-[var(--accent-primary)]" : "text-[var(--text-secondary)]"}`}
        >
          {label}
        </span>
      ))}
    </div>
  );
}
