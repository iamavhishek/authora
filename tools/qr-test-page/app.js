/*
 * Authora QR test page.
 *
 * TEST SECRETS ONLY. These are public RFC / published compatibility vectors.
 * Never use them for real accounts.
 */
(function () {
  'use strict';

  const C = window.QrCrypto;

  // ---------------------------------------------------------------------------
  // URI builders
  // ---------------------------------------------------------------------------

  function encodeQuery(params) {
    return Object.entries(params)
      .map(
        ([key, value]) =>
          `${encodeURIComponent(key)}=${encodeURIComponent(value)}`,
      )
      .join('&');
  }

  function otpUri(type, issuer, label, params) {
    const path = encodeURIComponent(`${issuer}:${label}`);
    return `otpauth://${type}/${path}?${encodeQuery(params)}`;
  }

  // ---------------------------------------------------------------------------
  // Test accounts
  // ---------------------------------------------------------------------------

  const ACCOUNTS = [
    {
      id: 'totp-sha1-6-30',
      group: 'TOTP',
      type: 'TOTP',
      issuer: 'Authora Test',
      label: 'TOTP SHA1 6/30',
      secret: 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ',
      algorithm: 'SHA1',
      digits: 6,
      period: 30,
      uri: otpUri('totp', 'Authora Test', 'TOTP SHA1 6/30', {
        secret: 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ',
        issuer: 'Authora Test',
        algorithm: 'SHA1',
        digits: '6',
        period: '30',
      }),
      vectors: [
        { at: 59, code: '287082' },
        { at: 1111111109, code: '081804' },
        { at: 1234567890, code: '005924' },
      ],
    },
    {
      id: 'totp-sha256-8-30',
      group: 'TOTP',
      type: 'TOTP',
      issuer: 'Authora Test',
      label: 'TOTP SHA256 8/30',
      secret: 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQGEZA',
      algorithm: 'SHA256',
      digits: 8,
      period: 30,
      uri: otpUri('totp', 'Authora Test', 'TOTP SHA256 8/30', {
        secret:
          'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQGEZA',
        issuer: 'Authora Test',
        algorithm: 'SHA256',
        digits: '8',
        period: '30',
      }),
      vectors: [
        { at: 59, code: '46119246' },
        { at: 1234567890, code: '91819424' },
      ],
    },
    {
      id: 'totp-sha512-8-30',
      group: 'TOTP',
      type: 'TOTP',
      issuer: 'Authora Test',
      label: 'TOTP SHA512 8/30',
      secret:
        'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQGEZDGNA',
      algorithm: 'SHA512',
      digits: 8,
      period: 30,
      uri: otpUri('totp', 'Authora Test', 'TOTP SHA512 8/30', {
        secret:
          'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQGEZDGNA',
        issuer: 'Authora Test',
        algorithm: 'SHA512',
        digits: '8',
        period: '30',
      }),
      vectors: [
        { at: 59, code: '90693936' },
        { at: 1234567890, code: '93441116' },
      ],
    },
    {
      id: 'totp-sha1-6-60',
      group: 'TOTP',
      type: 'TOTP',
      issuer: 'Authora Test',
      label: 'TOTP SHA1 6/60',
      secret: 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ',
      algorithm: 'SHA1',
      digits: 6,
      period: 60,
      uri: otpUri('totp', 'Authora Test', 'TOTP SHA1 6/60', {
        secret: 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ',
        issuer: 'Authora Test',
        algorithm: 'SHA1',
        digits: '6',
        period: '60',
      }),
      vectors: [
        { at: 60, code: '287082' },
        { at: 119, code: '287082' },
      ],
    },
    {
      id: 'hotp-sha1-6-counter-0',
      group: 'HOTP',
      type: 'HOTP',
      issuer: 'Authora Test',
      label: 'HOTP SHA1 6/30 · counter 0',
      secret: 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ',
      algorithm: 'SHA1',
      digits: 6,
      counter: 0,
      uri: otpUri('hotp', 'Authora Test', 'HOTP SHA1 counter 0', {
        secret: 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ',
        issuer: 'Authora Test',
        algorithm: 'SHA1',
        digits: '6',
        counter: '0',
      }),
      vectors: [
        { counter: 0, code: '755224' },
        { counter: 1, code: '287082' },
        { counter: 2, code: '359152' },
        { counter: 3, code: '969429' },
        { counter: 4, code: '338314' },
        { counter: 5, code: '254676' },
        { counter: 6, code: '287922' },
        { counter: 7, code: '162583' },
        { counter: 8, code: '399871' },
        { counter: 9, code: '520489' },
      ],
    },
    {
      id: 'hotp-sha1-6-counter-5',
      group: 'HOTP',
      type: 'HOTP',
      issuer: 'Authora Test',
      label: 'HOTP SHA1 6/30 · counter 5',
      secret: 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ',
      algorithm: 'SHA1',
      digits: 6,
      counter: 5,
      uri: otpUri('hotp', 'Authora Test', 'HOTP SHA1 counter 5', {
        secret: 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ',
        issuer: 'Authora Test',
        algorithm: 'SHA1',
        digits: '6',
        counter: '5',
      }),
      vectors: [
        { counter: 5, code: '254676' },
        { counter: 6, code: '287922' },
        { counter: 7, code: '162583' },
      ],
    },
    {
      id: 'steam-base64',
      group: 'Steam',
      type: 'Steam Guard',
      issuer: 'Steam',
      label: 'steam-base64',
      secret: 'MTIzNDU2Nzg5MDEyMzQ1Njc4OTA=',
      steamSecretBase64: 'MTIzNDU2Nzg5MDEyMzQ1Njc4OTA=',
      period: 30,
      uri: otpUri('steam', 'Steam', 'steam-base64', {
        secret: 'MTIzNDU2Nzg5MDEyMzQ1Njc4OTA=',
        issuer: 'Steam',
      }),
      vectors: [
        { at: 0, code: 'GG5F5' },
        { at: 30, code: 'PV9M4' },
        { at: 1234567890, code: 'VHHQY' },
      ],
    },
    {
      id: 'steam-base32',
      group: 'Steam',
      type: 'Steam Guard (Base32 import)',
      issuer: 'Steam',
      label: 'steam-base32',
      secret: 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ',
      steamSecretBase64: 'MTIzNDU2Nzg5MDEyMzQ1Njc4OTA=',
      period: 30,
      uri: otpUri('totp', 'Steam', 'steam-base32', {
        secret: 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ',
        issuer: 'Steam',
        encoder: 'steam',
      }),
      vectors: [
        { at: 0, code: 'GG5F5' },
        { at: 30, code: 'PV9M4' },
      ],
    },
  ];

  // ---------------------------------------------------------------------------
  // Rendering
  // ---------------------------------------------------------------------------

  const GROUPS = ['TOTP', 'HOTP', 'Steam'];

  function formatUtc(seconds) {
    return new Date(seconds * 1000).toISOString().replace('.000Z', 'Z');
  }

  function createQr(uri) {
    const qr = qrcode(0, 'M');
    qr.addData(uri);
    qr.make();
    return qr.createSvgTag({ cellSize: 5, margin: 4 });
  }

  function codeFor(account, nowSeconds) {
    switch (account.group) {
      case 'TOTP':
        return C.otpCode({
          secret: account.secret,
          algorithm: account.algorithm,
          digits: account.digits,
          counter: Math.floor(nowSeconds / account.period),
        });
      case 'HOTP':
        return C.otpCode({
          secret: account.secret,
          algorithm: account.algorithm,
          digits: account.digits,
          counter: account.counter,
        });
      case 'Steam':
        return C.steamCode(account.steamSecretBase64, nowSeconds);
      default:
        throw new Error('Unknown account group: ' + account.group);
    }
  }

  function periodFor(account) {
    if (account.group === 'HOTP') return 0;
    return account.period;
  }

  function renderCard(account) {
    const card = document.createElement('article');
    card.className = 'card';
    card.dataset.id = account.id;

    const period = periodFor(account);
    const isHotp = account.group === 'HOTP';
    const codeLabel = isHotp ? 'Current counter code' : 'Live code';

    card.innerHTML = `
      <div class="card-head">
        <span class="badge badge-${account.group.toLowerCase()}">${account.type}</span>
        <div class="title">
          <h3>${account.issuer}</h3>
          <p>${account.label}</p>
        </div>
      </div>
      <div class="qr">${createQr(account.uri)}</div>
      <div class="live">
        <div class="live-label">${codeLabel}</div>
        <div class="code" data-role="code">------</div>
        ${
          isHotp
            ? `<div class="hotp-controls">
                 <button type="button" data-role="counter-prev" aria-label="Previous counter">−</button>
                 <label>Counter <input type="number" min="0" step="1" data-role="counter" value="${account.counter}"></label>
                 <button type="button" data-role="counter-next" aria-label="Next counter">+</button>
                 <label class="auto"><input type="checkbox" data-role="auto-advance" checked> Auto-advance after success</label>
               </div>`
            : `<div class="countdown"><div class="bar" data-role="bar"></div><span data-role="remaining"></span></div>`
        }
      </div>
      <div class="verify">
        <label class="verify-label" for="verify-${account.id}">Enter the code shown in Authora</label>
        <div class="verify-row">
          <input id="verify-${account.id}" data-role="input" inputmode="${isHotp || account.group === 'TOTP' ? 'numeric' : 'text'}" autocomplete="off" spellcheck="false" placeholder="${isHotp || account.group === 'TOTP' ? '6–8 digits' : 'code'}">
          <button type="button" data-role="verify">Verify</button>
          <button type="button" class="secondary" data-role="use-live">Use live code</button>
        </div>
        <div class="result" data-role="result" role="status"></div>
      </div>
      <details class="test-data">
        <summary>Test data / URI</summary>
        <dl>
          <dt>Secret</dt><dd><code>${account.secret}</code></dd>
          ${account.group === 'Steam' ? `<dt>Base64 key</dt><dd><code>${account.steamSecretBase64}</code></dd>` : ''}
          <dt>URI</dt><dd class="uri"><code>${account.uri}</code></dd>
        </dl>
        <button type="button" class="copy" data-role="copy">Copy URI</button>
      </details>
      <details class="vectors">
        <summary>Known vectors</summary>
        <table>
          <thead><tr><th>${isHotp ? 'Counter' : 'UTC time'}</th><th>Expected</th></tr></thead>
          <tbody>
            ${account.vectors
              .map(
                (vector) =>
                  `<tr><td>${isHotp ? vector.counter : formatUtc(vector.at)}</td><td><code>${vector.code}</code></td></tr>`,
              )
              .join('')}
          </tbody>
        </table>
      </details>
    `;

    const input = card.querySelector('[data-role="input"]');
    const result = card.querySelector('[data-role="result"]');
    const codeEl = card.querySelector('[data-role="code"]');

    card.querySelector('[data-role="verify"]').addEventListener('click', () => {
      verify(account, input.value, result, codeEl);
    });
    card.querySelector('[data-role="use-live"]').addEventListener('click', () => {
      const code = codeEl.textContent.trim();
      input.value = code;
      verify(account, code, result, codeEl);
    });
    input.addEventListener('keydown', (event) => {
      if (event.key === 'Enter') {
        verify(account, input.value, result, codeEl);
      }
    });
    card.querySelector('[data-role="copy"]').addEventListener('click', async () => {
      try {
        await navigator.clipboard.writeText(account.uri);
        card.querySelector('[data-role="copy"]').textContent = 'Copied';
        setTimeout(() => {
          card.querySelector('[data-role="copy"]').textContent = 'Copy URI';
        }, 1200);
      } catch (_) {
        window.prompt('Copy the URI:', account.uri);
      }
    });

    if (isHotp) {
      const counterInput = card.querySelector('[data-role="counter"]');
      const setCounter = (value) => {
        account.counter = Math.max(0, Number(value) || 0);
        counterInput.value = String(account.counter);
        updateCard(account, card, Date.now() / 1000);
      };
      counterInput.addEventListener('change', () => setCounter(counterInput.value));
      card
        .querySelector('[data-role="counter-prev"]')
        .addEventListener('click', () => setCounter(account.counter - 1));
      card
        .querySelector('[data-role="counter-next"]')
        .addEventListener('click', () => setCounter(account.counter + 1));
    }

    return card;
  }

  function updateCard(account, card, nowSeconds) {
    const codeEl = card.querySelector('[data-role="code"]');
    try {
      const code = codeFor(account, nowSeconds);
      codeEl.textContent = code;
      codeEl.classList.remove('error');
      if (account.group !== 'HOTP') {
        const period = account.period;
        const elapsed = nowSeconds % period;
        const remaining = Math.ceil(period - elapsed);
        const bar = card.querySelector('[data-role="bar"]');
        const remainingEl = card.querySelector('[data-role="remaining"]');
        if (bar) bar.style.width = `${(elapsed / period) * 100}%`;
        if (remainingEl) remainingEl.textContent = `${remaining}s`;
      }
    } catch (error) {
      codeEl.textContent = 'ERROR';
      codeEl.classList.add('error');
      codeEl.title = error.message;
    }
  }

  function normalizeCode(account, value) {
    const trimmed = value.trim().replace(/\s+/g, '');
    if (account.group === 'TOTP' || account.group === 'HOTP') {
      return trimmed;
    }
    return trimmed.toLowerCase();
  }

  function verify(account, rawValue, result, codeEl) {
    const value = normalizeCode(account, rawValue);
    result.className = 'result';
    if (!value) {
      result.textContent = 'Enter a code first.';
      result.classList.add('warning');
      return;
    }

    const now = Date.now() / 1000;
    if (account.group === 'HOTP') {
      const expected = C.otpCode({
        secret: account.secret,
        algorithm: account.algorithm,
        digits: account.digits,
        counter: account.counter,
      });
      if (value === expected) {
        result.textContent = `PASS — counter ${account.counter}.`;
        result.classList.add('pass');
        account.lastResult = 'pass';
        if (document.querySelector(`[data-id="${account.id}"] [data-role="auto-advance"]`).checked) {
          account.counter += 1;
          const counterInput = document.querySelector(
            `[data-id="${account.id}"] [data-role="counter"]`,
          );
          if (counterInput) counterInput.value = String(account.counter);
          updateCard(account, document.querySelector(`[data-id="${account.id}"]`), now);
        }
        updateSummary();
        return;
      }
      result.textContent = `FAIL — expected ${expected} for counter ${account.counter}.`;
      result.classList.add('fail');
      account.lastResult = 'fail';
      updateSummary();
      return;
    }

    const period = account.period;
    const step = Math.floor(now / period);
    const skew = 1;
    const attempts = [];
    for (let offset = -skew; offset <= skew; offset++) {
      const candidateStep = step + offset;
      let candidate;
      switch (account.group) {
        case 'TOTP':
          candidate = C.otpCode({
            secret: account.secret,
            algorithm: account.algorithm,
            digits: account.digits,
            counter: candidateStep,
          });
          break;
        case 'Steam':
          candidate = C.steamCode(
            account.steamSecretBase64,
            candidateStep * period,
          );
          break;
        default:
          candidate = '';
      }
      attempts.push({ offset, code: candidate });
    }

    const match = attempts.find((attempt) =>
      account.group === 'TOTP'
        ? attempt.code === value
        : attempt.code.toLowerCase() === value,
    );
    if (match) {
      const label =
        match.offset === 0
          ? 'current step'
          : match.offset < 0
            ? `${-match.offset} step(s) behind`
            : `${match.offset} step(s) ahead`;
      result.textContent = `PASS — ${label}.`;
      result.classList.add('pass');
      account.lastResult = 'pass';
    } else {
      const current = attempts.find((attempt) => attempt.offset === 0);
      result.textContent = `FAIL — current code is ${current ? current.code : 'unavailable'}.`;
      result.classList.add('fail');
      account.lastResult = 'fail';
    }
    updateSummary();
  }

  // ---------------------------------------------------------------------------
  // Summary / self-test / live updates
  // ---------------------------------------------------------------------------

  function updateSummary() {
    const verified = ACCOUNTS.filter((account) => account.lastResult === 'pass').length;
    const failed = ACCOUNTS.filter((account) => account.lastResult === 'fail').length;
    const verifiedEl = document.getElementById('summary-verified');
    const failedEl = document.getElementById('summary-failed');
    if (verifiedEl) verifiedEl.textContent = `${verified} verified`;
    if (failedEl) failedEl.textContent = `${failed} failed`;
  }

  function renderSelfTest() {
    const container = document.getElementById('self-test');
    const results = C.runSelfTests();
    const failures = results.filter((result) => !result.pass);
    if (failures.length === 0) {
      container.className = 'self-test pass';
      container.innerHTML = `<strong>Page self-test: PASS</strong> — ${results.length}/${results.length} vectors matched.`;
      return;
    }
    container.className = 'self-test fail';
    container.innerHTML = `<strong>Page self-test: FAIL</strong> — ${failures.length} of ${results.length} vectors failed. Do not trust this page until fixed.`;
    const list = document.createElement('ul');
    for (const failure of failures) {
      const item = document.createElement('li');
      item.textContent = `${failure.name}: got ${failure.actual}, expected ${failure.expected}`;
      list.appendChild(item);
    }
    container.appendChild(list);
  }

  let updating = false;
  async function updateAll() {
    if (updating) return;
    updating = true;
    const now = Date.now() / 1000;
    for (const account of ACCOUNTS) {
      const card = document.querySelector(`[data-id="${account.id}"]`);
      if (card) updateCard(account, card, now);
    }
    updating = false;
  }

  function init() {
    renderSelfTest();

    for (const group of GROUPS) {
      const accounts = ACCOUNTS.filter((account) => account.group === group);
      if (accounts.length === 0) continue;
      const section = document.createElement('section');
      section.className = 'group';
      section.innerHTML = `<h2>${group} <span class="count">${accounts.length}</span></h2>`;
      const grid = document.createElement('div');
      grid.className = 'grid';
      for (const account of accounts) {
        grid.appendChild(renderCard(account));
      }
      section.appendChild(grid);
      document.getElementById('cards').appendChild(section);
    }

    document.getElementById('reset-results').addEventListener('click', () => {
      for (const account of ACCOUNTS) {
        account.lastResult = null;
        if (account.group === 'HOTP') {
          account.counter = account.initialCounter ?? account.counter;
        }
        const card = document.querySelector(`[data-id="${account.id}"]`);
        if (card) {
          const result = card.querySelector('[data-role="result"]');
          if (result) {
            result.textContent = '';
            result.className = 'result';
          }
          const input = card.querySelector('[data-role="input"]');
          if (input) input.value = '';
          if (account.group === 'HOTP') {
            const counterInput = card.querySelector('[data-role="counter"]');
            if (counterInput) counterInput.value = String(account.counter);
          }
          updateCard(account, card, Date.now() / 1000);
        }
      }
      updateSummary();
    });

    updateAll();
    setInterval(updateAll, 500);
  }

  // Remember the initial HOTP counters for the reset button.
  for (const account of ACCOUNTS) {
    if (account.group === 'HOTP') account.initialCounter = account.counter;
  }

  // Exposed for the local URI/vector check.
  window.__AUTHORA_TEST_ACCOUNTS = ACCOUNTS;

  document.addEventListener('DOMContentLoaded', init);
})();
