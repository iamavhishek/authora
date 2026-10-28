# Password-only vault load test

Measured on 2026-10-20 with Flutter host tests on macOS (debug/JIT), using
isolated temporary databases and synthetic account keys. This is a storage and
password-unlock benchmark, not an Android device or UI scrolling benchmark.

## Results

The benchmark ran separately from the full suite to avoid test-runner contention.
Unlock and read results are medians of three runs. Setup, initial bulk write,
and one-account update are single measurements. Each update submits the complete
account list through the production store API.

| Keys | Setup (ms) | Bulk write (ms) | Update one (ms) | Warm read (ms) | Password unlock (ms) | Read after unlock (ms) | Database bytes |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 1808.5 | 2.6 | 1.8 | 0.5 | 1260.4 | 0.7 | 20,480 |
| 10 | 1283.7 | 1.9 | 2.0 | 0.7 | 1244.8 | 0.8 | 20,480 |
| 100 | 1245.4 | 4.5 | 5.2 | 2.0 | 1298.7 | 2.1 | 65,536 |
| 1,000 | 1236.6 | 25.0 | 24.3 | 8.6 | 1218.7 | 7.8 | 454,656 |
| 10,000 | 1257.9 | 142.5 | 184.5 | 79.7 | 1241.1 | 79.9 | 4,317,184 |

Password unlock includes the production 600,000-iteration password derivation,
key unwrap, SQLCipher reopen and finalization; the following account read is
timed separately. Bulk write measures already-generated accounts, excluding QR
parsing and UI work. SQLCipher, filesystem I/O and cryptography are real;
secure-storage metadata and phone-lock detection use test doubles. Android
platform behavior is selected with no secure screen lock available.

## Verified at every size

- Password-only setup succeeds and stores no remembered unlock credential.
- All accounts, their ordering, tags, and an updated note survive three locks
  and explicit password unlocks.
- Automatic unlock fails and every manual unlock requests the password once.
- A wrong password fails and leaves the database closed.
- The database has no plaintext SQLite header, and sampled secrets and private
  account labels/notes are absent from its raw bytes.
- Temporary databases are removed after testing; the phone vault is untouched.

Full suite after updating the shared fixture: **430 tests passed**.

## Run again

```sh
flutter test --reporter expanded test/performance/vault_load_test.dart
flutter test --reporter expanded
```

Machine-readable measurements are emitted as `VAULT_LOAD_RESULT` JSON lines.
Timings are observations, not performance thresholds or phone latency guarantees.
