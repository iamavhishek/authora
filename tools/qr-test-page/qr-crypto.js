/*
 * Authora QR test-vector crypto.
 *
 * Pure functions used by the test page and by the Node self-test.
 * Uses CryptoJS for SHA-1/SHA-256/SHA-512/HMAC/MD5.
 *
 * TEST VECTORS ONLY — the secrets in app.js are public test data.
 */
(function (root, factory) {
  if (typeof module === 'object' && module.exports) {
    module.exports = factory(require('./crypto-js.min.js'));
  } else {
    root.QrCrypto = factory(root.CryptoJS);
  }
})(typeof self !== 'undefined' ? self : this, function (CryptoJS) {
  'use strict';

  const BASE32_ALPHABET = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';
  const STEAM_ALPHABET = '23456789BCDFGHJKMNPQRTVWXY';

  function base32Decode(input) {
    const clean = String(input).toUpperCase().replace(/[=\s]/g, '');
    let bits = 0;
    let value = 0;
    const out = [];
    for (const char of clean) {
      const index = BASE32_ALPHABET.indexOf(char);
      if (index < 0) throw new Error('Invalid Base32 character: ' + char);
      value = (value << 5) | index;
      bits += 5;
      if (bits >= 8) {
        out.push((value >>> (bits - 8)) & 0xff);
        bits -= 8;
      }
    }
    return new Uint8Array(out);
  }

  function base64Decode(input) {
    const normalized = String(input)
      .trim()
      .replace(/\s+/g, '')
      .replace(/-/g, '+')
      .replace(/_/g, '/');
    const padded = normalized.padEnd(
      normalized.length + ((4 - (normalized.length % 4)) % 4),
      '=',
    );
    return wordArrayToBytes(CryptoJS.enc.Base64.parse(padded));
  }

  function asciiBytes(value) {
    const out = new Uint8Array(value.length);
    for (let i = 0; i < value.length; i++) {
      out[i] = value.charCodeAt(i) & 0xff;
    }
    return out;
  }

  function bytesToWordArray(bytes) {
    return CryptoJS.enc.Hex.parse(hex(bytes));
  }

  function wordArrayToBytes(wordArray) {
    const words = wordArray.words;
    const length = wordArray.sigBytes;
    const out = new Uint8Array(length);
    for (let i = 0; i < length; i++) {
      out[i] = (words[i >>> 2] >>> (24 - (i % 4) * 8)) & 0xff;
    }
    return out;
  }

  function hex(bytes) {
    return Array.from(bytes)
      .map((byte) => byte.toString(16).padStart(2, '0'))
      .join('');
  }

  function counterBytes(counter) {
    let value = BigInt(counter);
    const out = new Uint8Array(8);
    for (let i = 7; i >= 0; i--) {
      out[i] = Number(value & 0xffn);
      value >>= 8n;
    }
    return out;
  }

  function hmac(algorithm, keyBytes, messageBytes) {
    const key = bytesToWordArray(keyBytes);
    const message = bytesToWordArray(messageBytes);
    let digest;
    switch (algorithm) {
      case 'SHA1':
        digest = CryptoJS.HmacSHA1(message, key);
        break;
      case 'SHA256':
        digest = CryptoJS.HmacSHA256(message, key);
        break;
      case 'SHA512':
        digest = CryptoJS.HmacSHA512(message, key);
        break;
      default:
        throw new Error('Unsupported HMAC algorithm: ' + algorithm);
    }
    return wordArrayToBytes(digest);
  }

  function dynamicTruncate(digest) {
    const offset = digest[digest.length - 1] & 0x0f;
    return (
      ((digest[offset] & 0x7f) << 24) |
      ((digest[offset + 1] & 0xff) << 16) |
      ((digest[offset + 2] & 0xff) << 8) |
      (digest[offset + 3] & 0xff)
    );
  }

  function otpCode({ secret, algorithm = 'SHA1', digits = 6, counter }) {
    const key = base32Decode(secret);
    const digest = hmac(algorithm, key, counterBytes(counter));
    const code = dynamicTruncate(digest) % 10 ** digits;
    return String(code).padStart(digits, '0');
  }

  function steamCode(secretBase64, nowSeconds) {
    const key = base64Decode(secretBase64);
    const counter = Math.floor(nowSeconds / 30);
    const digest = hmac('SHA1', key, counterBytes(counter));
    let codeInt = dynamicTruncate(digest);
    let code = '';
    for (let i = 0; i < 5; i++) {
      code += STEAM_ALPHABET[codeInt % STEAM_ALPHABET.length];
      codeInt = Math.floor(codeInt / STEAM_ALPHABET.length);
    }
    return code;
  }

  const selfTests = [
    {
      name: 'TOTP SHA1 6 digits @ t=59',
      run: () => otpCode({
        secret: 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ',
        algorithm: 'SHA1',
        digits: 6,
        counter: Math.floor(59 / 30),
      }),
      expected: '287082',
    },
    {
      name: 'TOTP SHA1 6 digits @ t=1111111109 (leading zero)',
      run: () => otpCode({
        secret: 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ',
        algorithm: 'SHA1',
        digits: 6,
        counter: Math.floor(1111111109 / 30),
      }),
      expected: '081804',
    },
    {
      name: 'TOTP SHA256 8 digits @ t=59',
      run: () => otpCode({
        secret: 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQGEZA',
        algorithm: 'SHA256',
        digits: 8,
        counter: Math.floor(59 / 30),
      }),
      expected: '46119246',
    },
    {
      name: 'TOTP SHA512 8 digits @ t=59',
      run: () => otpCode({
        secret:
          'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQGEZDGNA',
        algorithm: 'SHA512',
        digits: 8,
        counter: Math.floor(59 / 30),
      }),
      expected: '90693936',
    },
    {
      name: 'HOTP SHA1 counter 0',
      run: () => otpCode({
        secret: 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ',
        algorithm: 'SHA1',
        digits: 6,
        counter: 0,
      }),
      expected: '755224',
    },
    {
      name: 'HOTP SHA1 counter 9',
      run: () => otpCode({
        secret: 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ',
        algorithm: 'SHA1',
        digits: 6,
        counter: 9,
      }),
      expected: '520489',
    },
    {
      name: 'Steam @ t=0',
      run: () => steamCode('MTIzNDU2Nzg5MDEyMzQ1Njc4OTA=', 0),
      expected: 'GG5F5',
    },
    {
      name: 'Steam @ t=30',
      run: () => steamCode('MTIzNDU2Nzg5MDEyMzQ1Njc4OTA=', 30),
      expected: 'PV9M4',
    },
  ];

  function runSelfTests() {
    return selfTests.map((test) => {
      try {
        const actual = test.run();
        return {
          name: test.name,
          expected: test.expected,
          actual,
          pass: actual === test.expected,
        };
      } catch (error) {
        return {
          name: test.name,
          expected: test.expected,
          actual: 'ERROR: ' + error.message,
          pass: false,
        };
      }
    });
  }

  return {
    base32Decode,
    base64Decode,
    otpCode,
    steamCode,
    runSelfTests,
    selfTests,
  };
});
