# Authora QR test vectors

A local, self-contained page for exercising every credential type Authora
imports:

- TOTP (SHA-1 / SHA-256 / SHA-512, 6/8 digits, 30/60 s)
- HOTP (multiple counters)
- Steam Guard (Base64 and Base32 import paths)

Each card contains:

- a QR code with the exact enrollment URI,
- the live expected code (or the HOTP code for the current counter),
- an input that verifies the code shown in Authora,
- the test secret and the URI,
- the known RFC / published compatibility vectors.

> **These are public test secrets.** Never use them for real accounts.

## Run it

Open `index.html` directly, or serve the folder:

```bash
cd tools/qr-test-page
python3 -m http.server 8000
# open http://localhost:8000
```

No network requests are made. QR generation and code calculation run locally.

You can also run the page's known-vector self-tests from a terminal:

```bash
cd tools/qr-test-page
node selftest.js
# 13/13 vectors passed
```

The same 8 vectors run automatically when the page loads; the banner must say
**PASS** before you trust the expected codes.

## Verify

1. Confirm the page self-test says **PASS**. It checks the page’s JavaScript
   against RFC 6238, RFC 4226, and Steam vectors.
2. In Authora, add an account by scanning the QR. If you are viewing the page
   on the same phone, take a screenshot and use **Add account → Gallery**.
3. Enter the code shown in Authora into the card’s verification input and press
   **Verify**.
4. For TOTP and Steam, the verifier accepts the current step plus one step of
   clock skew.
5. For HOTP, tap **Generate** in Authora, enter the code, and let the page
   auto-advance the counter. Use the counter controls if you need to resync.

**Steam troubleshooting:** Steam codes are uppercase; the verifier compares
case-insensitively. If a code fails unexpectedly, hard-refresh the page
(<kbd>Cmd/Ctrl+Shift+R</kbd>) and press **Use live code** on the card. That
checks the page's own QR/code pipeline without involving Authora. Both Steam
cards use the same underlying key, so they intentionally show the same code;
one is imported as Base64 and the other as Base32.

Steam may show a compatibility warning in Authora. That is expected; confirm it
to import.

## Test matrix

| Type | Account | Test data | Known vectors |
|---|---|---|---|
| TOTP | SHA-1, 6 digits, 30 s | `GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ` | t=59 → `287082`; t=1111111109 → `081804`; t=1234567890 → `005924` |
| TOTP | SHA-256, 8 digits, 30 s | RFC 6238 32-byte key | t=59 → `46119246`; t=1234567890 → `91819424` |
| TOTP | SHA-512, 8 digits, 30 s | RFC 6238 64-byte key | t=59 → `90693936`; t=1234567890 → `93441116` |
| TOTP | SHA-1, 6 digits, 60 s | same SHA-1 key | t=60 → `287082`; t=119 → `287082` |
| HOTP | SHA-1, 6 digits, counter 0 | same SHA-1 key | counters 0–9: `755224 287082 359152 969429 338314 254676 287922 162583 399871 520489` |
| HOTP | SHA-1, 6 digits, counter 5 | same SHA-1 key | counter 5 → `254676`; 6 → `287922`; 7 → `162583` |
| Steam | Base64 key | `MTIzNDU2Nzg5MDEyMzQ1Njc4OTA=` | t=0 → `GG5F5`; t=30 → `PV9M4`; t=1234567890 → `VHHQY` |
| Steam | Base32 import (`encoder=steam`) | same key in Base32 | same vectors |

## Files

- `index.html` — page structure
- `styles.css` — layout and print styles
- `app.js` — cards, QR rendering, live codes, verification
- `qr-crypto.js` — Base32, HMAC, TOTP/HOTP, Steam, self-tests
- `qrcode.min.js` — vendored QR generator (MIT, Kazuhiko Arase)
- `crypto-js.min.js` — vendored SHA/HMAC implementation (MIT)
