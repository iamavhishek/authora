"use strict";

(() => {
  const demo = document.querySelector("#live-demo");
  if (!demo) return;

  const PERIOD = 30;
  const RING_CIRCUMFERENCE = 2 * Math.PI * 6;
  const STEAM_ALPHABET = "23456789BCDFGHJKMNPQRTVWXY";

  // Demonstration secrets only. These are public example keys, not real accounts.
  const ACCOUNTS = {
    google: { name: "Google", kind: "totp", secret: "GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ" },
    github: { name: "GitHub", kind: "totp", secret: "JBSWY3DPEHPK3PXP" },
    steam: { name: "Steam", kind: "steam", secret: "KRSXG5CTMVRXEZLUKN2XAZLSKNSWG4TFOQ" },
  };

  const cards = [...demo.querySelectorAll(".code-card")].map((card) => {
    const account = ACCOUNTS[card.dataset.account];
    if (!account) return null;
    return {
      account,
      copyButton: card.querySelector(".code-card-main"),
      codeEl: card.querySelector("[data-code]"),
      hiddenEl: card.querySelector("[data-code-hidden]"),
      copiedEl: card.querySelector("[data-copied]"),
      countdown: card.querySelector("[data-countdown]"),
      ring: card.querySelector(".countdown-value"),
      secondsEl: card.querySelector("[data-seconds]"),
      nextButton: card.querySelector("[data-next-button]"),
      nextEl: card.querySelector("[data-next-code]"),
      nextHiddenEl: card.querySelector("[data-next-hidden]"),
      nextCopiedEl: card.querySelector("[data-next-copied]"),
      code: "",
      nextCode: "",
    };
  }).filter(Boolean);

  const hideSwitch = demo.querySelector("[data-hide-codes]");
  const nextSwitch = demo.querySelector("[data-show-next]");
  const note = demo.querySelector("[data-demo-note]");
  const noteText = note ? note.textContent : "";
  const status = demo.querySelector("[data-demo-status]");
  const state = { hide: false, showNext: false };

  const copiedTimers = new WeakMap();
  let noteTimer = null;
  let currentStep = -1;
  let tickHandle = null;

  function base32Decode(input) {
    const alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567";
    let bits = 0;
    let value = 0;
    const bytes = [];
    for (const character of input.replace(/=+$/, "").toUpperCase()) {
      const index = alphabet.indexOf(character);
      if (index < 0) continue;
      value = (value << 5) | index;
      bits += 5;
      if (bits >= 8) {
        bytes.push((value >>> (bits - 8)) & 0xff);
        bits -= 8;
      }
    }
    return new Uint8Array(bytes);
  }

  function counterBytes(step) {
    const buffer = new ArrayBuffer(8);
    const view = new DataView(buffer);
    view.setUint32(0, Math.floor(step / 0x100000000));
    view.setUint32(4, step >>> 0);
    return new Uint8Array(buffer);
  }

  async function generateCode(account, step) {
    const key = await crypto.subtle.importKey(
      "raw",
      base32Decode(account.secret),
      { name: "HMAC", hash: "SHA-1" },
      false,
      ["sign"],
    );
    const signature = new Uint8Array(
      await crypto.subtle.sign("HMAC", key, counterBytes(step)),
    );
    const offset = signature[signature.length - 1] & 0x0f;
    const binary =
      ((signature[offset] & 0x7f) << 24) |
      ((signature[offset + 1] & 0xff) << 16) |
      ((signature[offset + 2] & 0xff) << 8) |
      (signature[offset + 3] & 0xff);

    if (account.kind === "steam") {
      let value = binary;
      let code = "";
      for (let index = 0; index < 5; index += 1) {
        code += STEAM_ALPHABET[value % 26];
        value = Math.floor(value / 26);
      }
      return code;
    }

    return String(binary % 1000000).padStart(6, "0");
  }

  function formatCode(account, raw) {
    if (!raw) return "";
    return account.kind === "steam" ? raw : `${raw.slice(0, 3)} ${raw.slice(3)}`;
  }

  function maskedCode(account) {
    return account.kind === "steam" ? "•••••" : "••• •••";
  }

  function renderCard(card) {
    const hidden = state.hide;
    if (card.copyButton) {
      card.copyButton.setAttribute(
        "aria-label",
        hidden
          ? `Copy ${card.account.name} code. Code hidden`
          : `Copy ${card.account.name} code`,
      );
    }
    if (card.codeEl && card.code) {
      card.codeEl.textContent = hidden
        ? maskedCode(card.account)
        : formatCode(card.account, card.code);
      if (hidden) card.codeEl.setAttribute("aria-hidden", "true");
      else card.codeEl.removeAttribute("aria-hidden");
    }
    if (card.hiddenEl) card.hiddenEl.hidden = !hidden;

    if (card.nextButton) {
      card.nextButton.hidden = !state.showNext;
      card.nextButton.setAttribute(
        "aria-label",
        hidden
          ? `Copy next ${card.account.name} code. Code hidden`
          : `Copy next ${card.account.name} code`,
      );
      if (card.nextEl) {
        const nextShown = hidden
          ? maskedCode(card.account)
          : formatCode(card.account, card.nextCode);
        if (card.nextCode) card.nextEl.textContent = nextShown;
        if (hidden) card.nextEl.setAttribute("aria-hidden", "true");
        else card.nextEl.removeAttribute("aria-hidden");
      }
      if (card.nextHiddenEl) card.nextHiddenEl.hidden = !hidden;
    }
  }

  function renderCards() {
    cards.forEach(renderCard);
  }

  async function refreshCodes(step) {
    currentStep = step;
    const results = await Promise.all(
      cards.map(async (card) => ({
        card,
        code: await generateCode(card.account, step),
        nextCode: card.nextButton
          ? await generateCode(card.account, step + 1)
          : "",
      })),
    );
    if (currentStep !== step) return;
    results.forEach(({ card, code, nextCode }) => {
      card.code = code;
      card.nextCode = nextCode;
    });
    renderCards();
  }

  function updateCountdown(now) {
    const remaining = PERIOD - (Math.floor(now / 1000) % PERIOD);
    const offset = RING_CIRCUMFERENCE * (1 - remaining / PERIOD);
    cards.forEach((card) => {
      if (card.secondsEl) card.secondsEl.textContent = `${remaining}s`;
      if (card.ring) card.ring.style.strokeDashoffset = String(offset);
      if (card.countdown) card.countdown.classList.toggle("is-ending", remaining <= 5);
    });
  }

  function tick() {
    const now = Date.now();
    const step = Math.floor(now / 1000 / PERIOD);
    if (step !== currentStep) refreshCodes(step).catch(() => {});
    updateCountdown(now);
  }

  function scheduleTick() {
    if (tickHandle) clearTimeout(tickHandle);
    const delay = 1000 - (Date.now() % 1000) + 10;
    tickHandle = setTimeout(() => {
      tick();
      scheduleTick();
    }, delay);
  }

  function showCopied(element) {
    if (!element) return;
    clearTimeout(copiedTimers.get(element));
    element.hidden = false;
    copiedTimers.set(
      element,
      setTimeout(() => {
        element.hidden = true;
      }, 4000),
    );
  }

  function showCopyFailure() {
    if (!note) return;
    note.textContent = "Could not copy";
    clearTimeout(noteTimer);
    noteTimer = setTimeout(() => {
      note.textContent = noteText;
    }, 4000);
  }

  async function copyCode(value, card, target, copiedElement) {
    if (!value) return;
    try {
      if (!navigator.clipboard || typeof navigator.clipboard.writeText !== "function") {
        throw new Error("Clipboard unavailable");
      }
      await navigator.clipboard.writeText(value);
      showCopied(copiedElement);
      if (note) {
        clearTimeout(noteTimer);
        note.textContent = noteText;
      }
      if (status) {
        status.textContent = target === "next"
          ? `${card.account.name} next code copied`
          : `${card.account.name} code copied`;
      }
    } catch (_) {
      showCopyFailure();
    }
  }

  function bindControls() {
    cards.forEach((card) => {
      card.copyButton?.addEventListener("click", () => {
        copyCode(card.code, card, "current", card.copiedEl);
      });
      card.nextButton?.addEventListener("click", () => {
        copyCode(card.nextCode, card, "next", card.nextCopiedEl);
      });
    });

    function bindSwitch(button, key) {
      if (!button) return;
      button.addEventListener("click", () => {
        state[key] = !state[key];
        button.setAttribute("aria-checked", String(state[key]));
        renderCards();
      });
    }
    bindSwitch(hideSwitch, "hide");
    bindSwitch(nextSwitch, "showNext");
  }

  async function start() {
    const step = Math.floor(Date.now() / 1000 / PERIOD);
    await refreshCodes(step);

    if (hideSwitch) hideSwitch.disabled = false;
    if (nextSwitch) nextSwitch.disabled = false;
    cards.forEach((card) => {
      if (card.countdown) card.countdown.hidden = false;
    });

    updateCountdown(Date.now());
    bindControls();
    scheduleTick();

    document.addEventListener("visibilitychange", () => {
      if (document.visibilityState === "visible") {
        tick();
        scheduleTick();
      }
    });
  }

  const hasSubtleCrypto = Boolean(
    window.crypto &&
    window.crypto.subtle &&
    typeof window.crypto.subtle.sign === "function" &&
    typeof window.crypto.subtle.importKey === "function",
  );
  if (!hasSubtleCrypto) return;
  start().catch(() => {});
})();
