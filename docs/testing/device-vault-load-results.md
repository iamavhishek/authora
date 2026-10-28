# Connected Android device: password-only vault load test

Date: 2026-10-20. Device: M2010J19SI, Android 12, physical device over USB.
Build: Flutter profile mode (AOT). All five load cases passed, plus suite teardown.
Total device test time: approximately 5 minutes 24 seconds.

The native screen-lock check confirmed no secure device lock was available.
The tests used real Android secure storage, the production password KDF and vault
services, and SQLCipher on device storage. No authentication or storage mocks
were used. Tests used a separate package (`np.com.abhishekd.authora.integrationtest`)
and did not open the production vault. Keys were synthetic, and databases
and namespaced secure-storage records were removed after each case.

## Measurements

Unlock and read values are medians of three runs per size. Setup, bulk write,
and single-account update are single measurements. Update submits the full list
through the production account store, so its cost grows with list size.

| Keys | Setup (ms) | Bulk write (ms) | Update one (ms) | Warm read (ms) | Password unlock (ms) | Read after unlock (ms) | Database bytes |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 15,695.8 | 15.9 | 10.6 | 3.8 | 12,241.8 | 3.5 | 20,480 |
| 10 | 13,988.9 | 29.7 | 21.5 | 5.0 | 12,015.8 | 3.5 | 20,480 |
| 100 | 14,369.7 | 46.2 | 21.6 | 7.6 | 12,000.0 | 8.2 | 61,440 |
| 1,000 | 14,081.2 | 141.5 | 92.7 | 43.0 | 12,011.0 | 55.7 | 450,560 |
| 10,000 | 14,845.9 | 832.4 | 996.8 | 476.5 | 12,012.8 | 490.0 | 4,317,184 |

Password unlock includes production password derivation (600,000 iterations),
key unwrap, SQLCipher reopen and finalization. Account reading is timed separately.
The nearly constant 12-second unlock is consistent with password derivation
dominating that path; these measurements do not time the KDF in isolation.
At 10,000 keys, full-list reads and one-account updates also become noticeable.

This is a storage benchmark, not a list-rendering or scrolling benchmark. Results
are observations for this phone and build, not performance thresholds.

## Checks at every size

- Password setup succeeds without a phone lock and stores no unlock shortcut.
- Automatic unlock fails; each manual unlock requests the password once.
- All keys, order, tags and the edited note survive three lock/unlock cycles.
- A wrong password fails and leaves SQLCipher closed.
- Database bytes have no plaintext SQLite header and contain neither sampled
  secrets nor private labels/notes.

The initial host driver attached to a short-lived startup isolate and disconnected.
The device tests continued; reconnecting to the live app collected the complete
five-case result and a successful final suite status. No test restart was needed.

The temporary test package was uninstalled after saving the results. An attempt
to reopen the production package failed because Android reported it was not
installed, including in the second space. Package events record removal of
`np.com.abhishekd.authora` at approximately 20:54 during the run; the source of
that uninstall was not identified. The explicit cleanup command removed only
`np.com.abhishekd.authora.integrationtest` at 21:00. The tests did not open the
production vault.

## Run again

```sh
flutter drive --profile \
  --driver=test_driver/integration_test.dart \
  --target=integration_test/vault_load_test.dart \
  -d 403c94950321 \
  --android-project-arg=authoraIntegrationTest=true
```

The test expects an Android phone without a secure screen lock. Always include
the separate-package flag when running beside an installed app.

Raw data: [device-vault-load-results.json](device-vault-load-results.json).
