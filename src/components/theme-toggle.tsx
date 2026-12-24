"use client";

import { Moon, Sun } from "lucide-react";
import { useSyncExternalStore } from "react";

type Theme = "dark" | "light";

const THEME_STORAGE_KEY = "vad-ops-theme";
const THEME_CHANGE_EVENT = "vad-ops-theme-change";

function subscribeToThemeChanges(onStoreChange: () => void) {
  window.addEventListener(THEME_CHANGE_EVENT, onStoreChange);
  return () => window.removeEventListener(THEME_CHANGE_EVENT, onStoreChange);
}

function getThemeSnapshot(): Theme {
  return document.documentElement.dataset.theme === "light" ? "light" : "dark";
}

function getServerThemeSnapshot(): Theme {
  return "dark";
}

export function ThemeToggle() {
  const theme = useSyncExternalStore(
    subscribeToThemeChanges,
    getThemeSnapshot,
    getServerThemeSnapshot,
  );

  function toggleTheme() {
    const nextTheme = theme === "dark" ? "light" : "dark";
    document.documentElement.dataset.theme = nextTheme;
    window.dispatchEvent(new Event(THEME_CHANGE_EVENT));

    try {
      window.localStorage.setItem(THEME_STORAGE_KEY, nextTheme);
    } catch (error) {
      console.error("Unable to save the theme preference.", error);
    }
  }

  const CurrentThemeIcon = theme === "dark" ? Moon : Sun;

  return (
    <button
      type="button"
      className="theme-toggle"
      role="switch"
      aria-label={`${theme === "dark" ? "Dark" : "Light"} theme`}
      aria-checked={theme === "dark"}
      data-theme-selected={theme}
      onClick={toggleTheme}
    >
      <span className="theme-toggle__track" aria-hidden="true">
        <span className="theme-toggle__thumb">
          <CurrentThemeIcon size={16} strokeWidth={2} />
        </span>
      </span>
      <span className="theme-toggle__label">
        {theme === "dark" ? "Dark" : "Light"}
      </span>
    </button>
  );
}
