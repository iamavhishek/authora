"use strict";

// Public release information. Add verified links/contact details before publishing.
const release = Object.freeze({
  supportEmail: "ping@abhishekd.com.np",
  developerName: "",
  androidUrl: "",
  iosUrl: "",
  macosUrl: "",
  donationUrl: "",
});

const menuButton = document.querySelector(".menu-toggle");
const navigation = document.querySelector(".site-nav");
const menuBackdrop = document.querySelector(".menu-backdrop");
menuBackdrop?.addEventListener("click", closeMenu);
function closeMenu() {
  if (menuBackdrop) menuBackdrop.hidden = true;
  document.body.classList.remove("navigation-open");
  menuButton?.setAttribute("aria-expanded", "false");
  navigation?.classList.remove("is-open");
  menuButton?.setAttribute("aria-label", "Open navigation");
  menuButton?.querySelector("use")?.setAttribute("href", "assets/icons.svg#menu");
}
menuButton?.addEventListener("click", () => {
  const open = menuButton.getAttribute("aria-expanded") !== "true";
  menuButton.setAttribute("aria-expanded", String(open));
  menuButton.setAttribute("aria-label", open ? "Close navigation" : "Open navigation");
  navigation.classList.toggle("is-open", open);
  menuBackdrop.hidden = !open;
  document.body.classList.toggle("navigation-open", open);
  menuButton.querySelector("use")?.setAttribute("href", `assets/icons.svg#${open ? "close" : "menu"}`);
});
navigation?.addEventListener("click", (event) => {
  if (event.target.closest("a")) closeMenu();
});
document.addEventListener("keydown", (event) => {
  if (event.key === "Escape" && menuButton?.getAttribute("aria-expanded") === "true") {
    closeMenu();
    menuButton.focus();
  }
});

document.addEventListener("click", (event) => {
  if (navigation?.classList.contains("is-open") && !event.target.closest(".site-header")) closeMenu();
});
window.matchMedia("(min-width: 851px)").addEventListener("change", closeMenu);

// Keep real app captures in step with the website's resolved appearance.
function updateAppearance() {
  const { mode, resolved } = window.authoraTheme;
  document.querySelectorAll('[data-theme-toggle]').forEach((button) => {
    const modes = ['system', 'light', 'dark'];
    const next = modes[(modes.indexOf(mode) + 1) % modes.length];
    const label = `Appearance: ${mode}. Switch to ${next}`;
    button.setAttribute('aria-label', label);
    button.title = label;
    button.querySelector('use').setAttribute('href', `assets/icons.svg#${mode === 'system' ? 'monitor' : mode === 'light' ? 'sun' : 'moon'}`);
  });
  document.querySelectorAll('img[src*="assets/app-"]').forEach((image) => {
    image.src = image.getAttribute('src').replace(/-(light|dark)\.png$/, `-${resolved}.png`);
  });
  document.querySelectorAll('[data-zoom-src]').forEach((button) => {
    button.dataset.zoomSrc = button.dataset.zoomSrc.replace(/-(light|dark)\.png$/, `-${resolved}.png`);
  });
  const hero = document.querySelector('#hero-app-screen');
  if (hero) hero.alt = `Authora on iOS in ${resolved} mode, with fictitious demonstration accounts`;
  const caption = document.querySelector('[data-preview-appearance]');
  if (caption) caption.textContent = mode === 'system' ? `System appearance · ${resolved} mode` : `${resolved === 'light' ? 'Light' : 'Dark'} appearance`;
}
document.querySelectorAll('[data-theme-toggle]').forEach((button) => {
  button.addEventListener('click', () => {
    const modes = ['system', 'light', 'dark'];
    window.authoraTheme.set(modes[(modes.indexOf(window.authoraTheme.mode) + 1) % modes.length]);
  });
});
window.addEventListener('authora-theme-change', updateAppearance);
updateAppearance();

// Follow the section passing below the sticky header, including deep links.
const contentsLinks = [...document.querySelectorAll('.legal-sidebar nav > a')];
const contentsSections = contentsLinks.map((link) => document.getElementById(link.hash.slice(1)));
if (contentsLinks.length && contentsSections.every(Boolean)) {
  let activeLink = null;
  let scrollScheduled = false;
  function updateContents() {
    scrollScheduled = false;
    const readingLine = (document.querySelector('.site-header')?.getBoundingClientRect().bottom || 0) + 40;
    let current = 0;
    contentsSections.forEach((section, index) => {
      if (section.getBoundingClientRect().top <= readingLine) current = index;
    });
    if (window.scrollY + window.innerHeight >= document.documentElement.scrollHeight - 2) {
      current = contentsSections.length - 1;
    }
    const link = contentsLinks[current];
    if (link === activeLink) return;
    activeLink?.removeAttribute('aria-current');
    link.setAttribute('aria-current', 'location');
    activeLink = link;
    // Keep the selected item visible within a tall desktop contents panel.
    const sidebar = link.closest('.legal-sidebar');
    if (getComputedStyle(sidebar).position === 'sticky') {
      const panel = sidebar.getBoundingClientRect();
      const item = link.getBoundingClientRect();
      if (item.top < panel.top + 20) sidebar.scrollTop -= panel.top + 20 - item.top;
      else if (item.bottom > panel.bottom - 20) sidebar.scrollTop += item.bottom - panel.bottom + 20;
    }
  }
  function scheduleContentsUpdate() {
    if (scrollScheduled) return;
    scrollScheduled = true;
    requestAnimationFrame(updateContents);
  }
  window.addEventListener('scroll', scheduleContentsUpdate, { passive: true });
  window.addEventListener('resize', scheduleContentsUpdate);
  window.addEventListener('load', scheduleContentsUpdate);
  document.fonts?.ready.then(scheduleContentsUpdate);
  updateContents();
}

if (release.supportEmail) {
  document.querySelectorAll(".support-contact").forEach((element) => {
    element.replaceChildren(document.createTextNode("Contact "));
    const link = document.createElement("a");
    link.href = `mailto:${release.supportEmail}`;
    link.textContent = release.supportEmail;
    element.append(link, document.createTextNode(" for privacy or support questions."));
  });
}
if (release.developerName) {
  document.querySelectorAll(".legal-section").forEach((section) => {
    const paragraph = section.querySelector("p");
    if (paragraph && paragraph.textContent.includes('“We”')) {
      paragraph.append(document.createTextNode(` Authora is provided by ${release.developerName}.`));
    }
  });
}
const donateButton = document.querySelector('[data-donate-button]');
if (donateButton && release.donationUrl.startsWith('https://')) {
  const link = document.createElement('a');
  link.className = donateButton.className;
  link.href = release.donationUrl;
  link.target = '_blank';
  link.rel = 'noopener noreferrer';
  link.append(...donateButton.childNodes);
  donateButton.replaceWith(link);
  document.querySelector('[data-donate-status]').textContent = 'Thank you for supporting independent development.';
}
const storeLinks = document.querySelector("[data-store-links]");
if (storeLinks) {
  const links = [["Android", release.androidUrl]];
  links.forEach(([platform, url]) => {
    if (!url || !url.startsWith("https://")) return;
    const link = document.createElement("a");
    link.className = "button button-store";
    link.href = url;
    link.rel = "noopener noreferrer";
    link.textContent = `Get Authora for ${platform}`;
    storeLinks.append(link);
  });
  if (storeLinks.childElementCount) document.querySelector("[data-release-copy]").textContent = "Download Authora from an official distribution link.";
}

// Native dialog supplies modal focus handling and Escape-to-close behavior.
const screenshotDialog = document.querySelector('.screenshot-dialog');
let screenshotTrigger = null;
document.querySelectorAll('[data-zoom-src]').forEach((button) => {
  button.addEventListener('click', () => {
    screenshotTrigger = button;
    const image = screenshotDialog.querySelector('img');
    image.src = button.dataset.zoomSrc;
    image.alt = button.dataset.zoomTitle + ': real Authora iOS screenshot';
    document.querySelector('#screenshot-dialog-title').textContent = button.dataset.zoomTitle;
    screenshotDialog.querySelector('.dialog-image-wrap').scrollTop = 0;
    screenshotDialog.showModal();
    document.body.classList.add('dialog-open');
  });
});
screenshotDialog?.querySelector('.dialog-close').addEventListener('click', () => screenshotDialog.close());
screenshotDialog?.addEventListener('click', (event) => {
  const rect = screenshotDialog.getBoundingClientRect();
  if (event.target === screenshotDialog && (event.clientX < rect.left || event.clientX > rect.right || event.clientY < rect.top || event.clientY > rect.bottom)) screenshotDialog.close();
});
screenshotDialog?.addEventListener('close', () => {
  document.body.classList.remove('dialog-open');
  screenshotTrigger?.focus({preventScroll: true});
});

const gallery = document.querySelector('.screenshot-gallery');
if (gallery) {
  const cards = [...gallery.querySelectorAll('.screenshot-card')];
  const previous = document.querySelector('[data-gallery-prev]');
  const next = document.querySelector('[data-gallery-next]');
  let current = 0;
  function updateGallery() {
    current = cards.reduce((nearest, card, index) =>
      Math.abs(card.getBoundingClientRect().left - gallery.getBoundingClientRect().left) <
      Math.abs(cards[nearest].getBoundingClientRect().left - gallery.getBoundingClientRect().left) ? index : nearest, 0);
    document.querySelector('[data-gallery-position]').textContent = `${current + 1} / ${cards.length}`;
    previous.disabled = current === 0;
    next.disabled = current === cards.length - 1;
  }
  function moveGallery(delta) {
    const target = cards[Math.max(0, Math.min(cards.length - 1, current + delta))];
    gallery.scrollBy({left: target.getBoundingClientRect().left - gallery.getBoundingClientRect().left,
      behavior: window.matchMedia('(prefers-reduced-motion: reduce)').matches ? 'instant' : 'smooth'});
  }
  previous.addEventListener('click', () => moveGallery(-1));
  next.addEventListener('click', () => moveGallery(1));
  gallery.addEventListener('scroll', updateGallery, {passive: true});
  window.addEventListener('resize', updateGallery);
  updateGallery();
}
