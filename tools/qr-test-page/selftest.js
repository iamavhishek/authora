#!/usr/bin/env node
/*
 * Run the QR test page's known-vector self-tests from the command line.
 *
 *   node selftest.js
 *
 * Exits non-zero if any vector fails.
 */
'use strict';

const crypto = require('./qr-crypto.js');

const results = crypto.runSelfTests();
let failures = 0;

for (const result of results) {
  const status = result.pass ? 'PASS' : 'FAIL';
  if (!result.pass) failures++;
  console.log(
    `${status}  ${result.name}\n      got ${result.actual}  expected ${result.expected}`,
  );
}

console.log(`\n${results.length - failures}/${results.length} vectors passed`);
process.exit(failures === 0 ? 0 : 1);
