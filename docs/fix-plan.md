# Audit fix plan

Item numbers refer to the audit of 2026-12-01 (39 findings).

## Decisions

| Topic | Decision |
| --- | --- |
| Lost or broken biometric key | The lock screen always offers the vault password as a fallback, then repairs the saved unlock credential. |
| Phone with only a PIN or pattern | The phone screen lock unlocks Authora and confirms sensitive actions. |
| App PIN storage | Salted PBKDF2 hash. Plain-text records migrate after the next correct PIN. |
| Leaving the app | 30 second grace period. The UI is hidden, keys stay in memory, form state survives. |

## Tasks (run in order, each reviewed before the next)

| Task | Scope | Audit items |
| --- | --- | --- |
| 1 | Vault password recovery and repair of the broken biometric credential | 1 |
| 2 | One authentication capability model: screen lock, biometrics, app PIN, vault password as last resort for sensitive actions | 2–6 |
| 3 | PIN hashing, migration, lockout and countdown | 9, 13, 14 |
| 4 | Unlock flow: one automatic prompt per lock, password fallback, back button, stale dialogs, lock screen wording | 8, 10, 12, 15, 18 |
| 5 | All-or-nothing lock method changes, fewer prompts, onboarding | 7, 11, 16, 17, 25, 26 |
| 6 | Grace period and a limit on picker suspension | 23, 24 |
| 7 | Settings state: no unhide flash, no stale reload, no stuck controls | 19–22 |
| 8 | Backups, clipboard, error handling, small issues, SDK pin | 29–39 |
| 9 | iOS: orphaned vault after reinstall; Keychain options | 27, 28 |

## Rules for every task

- Add tests that fail before the fix and pass after it.
- `flutter analyze` is clean and the whole `flutter test` suite passes.
- Never delete or rewrite account keys or the account database as a repair. Only the convenience unlock credential may be reset, and only after the vault password has been verified.
- Existing installs must keep unlocking. Every storage format change needs a migration.
- User-visible text goes in both `app_en.arb` and `app_ne.arb`.

## Known limits

- Item 14: a forward clock change made while the app is closed cannot be detected from Dart.
- Item 27: changing iOS Keychain options can make existing items unreadable, so it needs a real device before any change.
- Item 31: Android blocks clipboard reads in the background, so clearing may have to wait until Authora is focused again.
- Item 36: removing `application/octet-stream` would stop some file managers from opening backups.

## Device testing before release

Not covered by unit tests: Android with no lock, PIN only, weak face unlock and strong fingerprint; Android 9/10 and 11+; enrolling a new fingerprint and removing the screen lock while biometric unlock is on; Android back and predictive back on the PIN and password dialogs; iOS Face ID cancel, reinstall, and a device without a passcode.
