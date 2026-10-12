"use strict";

// Run before page styling to apply the saved appearance without a light flash.
(() => {
  const media = window.matchMedia("(prefers-color-scheme: dark)");
  const choices = ["light", "dark", "system"];
  let mode = "system";
  try {
    const saved = localStorage.getItem("authora-appearance");
    if (choices.includes(saved)) mode = saved;
  } catch (_) { /* Appearance still works when browser storage is unavailable. */ }
  const theme = {
    mode,
    resolved: "light",
    set(value) {
      if (!choices.includes(value)) return;
      this.mode = value;
      try { localStorage.setItem("authora-appearance", value); } catch (_) {}
      apply();
    },
  };
  function apply() {
    theme.resolved = theme.mode === "system" ? (media.matches ? "dark" : "light") : theme.mode;
    document.documentElement.dataset.theme = theme.resolved;
    document.documentElement.style.colorScheme = theme.resolved;
    window.dispatchEvent(new Event("authora-theme-change"));
  }
  window.authoraTheme = theme;
  media.addEventListener("change", () => { if (theme.mode === "system") apply(); });
  apply();
})();
