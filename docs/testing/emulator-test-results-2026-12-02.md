# Emulator test results, 2 December 2026

Device: Pixel_4_API_35 (Android 15, arm64 emulator). App: the final debug build,
installed as `np.com.abhishekd.authora.integrationtest` so no real install was touched.
The app was driven with adb and read through the accessibility tree.

Not covered here (needs real hardware or a second OS version): iOS and the Keychain
(see `ios-device-checklist.md`), Android 9/10, weak face unlock, camera QR scanning,
saving an export through the system save dialog, Steam Guard codes.

# Emulator results (Pixel_4_API_35, Android 15, final build of all 9 tasks)
## No screen lock
PASS A1a onboarding shows "no screen lock" notice + app-lock explanation
PASS A1b enabling App lock with no lock/PIN refused with new message
PASS A1c onboarding Back from vault password screen stays in app
PASS A1d vault password created, reaches Home
PASS A2  manual TOTP code matches independent computation (682746); notes limit counter shown
PASS A3a cold start auto-asks vault password
PASS A3b Back closes the password dialog -> lock screen (no error, no use-password button)
PASS A3d correct password unlocks
FINDING F1 wrong password at unlock: dialog closes, lock screen shows NO message (pre-existing)
PASS A4  grace: 8s away no prompt; 40s away locks + prompts
PASS A5  hide-codes OFF with no lock/PIN asks vault password (was a dead end); wrong password -> inline error; right password accepted
PASS PIN set, restart -> PIN dialog -> unlocks
PASS lockout after 5 wrong: countdown only (no "Incorrect"), digits disabled, reopen shows countdown at once, correct PIN not accepted while locked, unlocks after expiry
PASS App PIN removal on no-lock phone: confirm dialog warns, restart asks password
## Phone screen lock (PIN 1234)
PASS B1 enable "Screen lock or biometrics": ONE system prompt (device credential accepted)
PASS B2 cold start: one system prompt then Home, no password dialog
PASS B3 cancel system prompt -> lock screen with "Use vault password"
PASS B4 recover with vault password, credential repaired, restart unlocks with phone PIN
PASS B5 remove phone lock while app lock on: lock screen + "Use vault password" (was permanent lockout); recovery works
FINDING F2 lock screen after phone lock removal only says "Authentication was not completed." (no hint why / no way to turn off app lock from there)
NOTE one ANR on a cold start while emulator was memory-starved (swap in use, load avg 10); did not reproduce after freeing memory
BUG FOUND+FIXED B6 phone lock removed then re-added: Android deleted the Keystore key but the plugin kept the old wrapped key; with resetOnError:false + migrateOnAlgorithmChange:true the plugin started an endless biometric "migration" (prompt loop, MAC verification failed). Fix: convenience-credential stores now wipe+recreate (resetOnError default, migrate false). Re-test: heals once, then ONE prompt per restart.
PASS B6 (after fix) phone lock back -> heal -> restart needs one prompt
PASS C1 new fingerprint enrolled while v3 credential stored: unlock with fingerprint works (v3 key not invalidated)
PASS B7 App PIN + screen lock: set PIN (auth + protected write), turn off screen-lock unlock, remove PIN -> dialog "App lock stays on ... unlock with your phone's screen lock"; after removal restart still prompts with phone lock
PASS Trash: move to Trash (confirm), listed with Restore/Delete permanently, permanent delete asks confirmation, Trash empty afterwards
NOTE emulator process crashed once (host memory) during testing; restarted headless with software rendering (-no-window); data survived
FINDING F3 export password dialog titled "Unlock"
PASS clipboard: control paste worked ('425300'); after 31s while app was backgrounded the clipboard is empty (Android 10+ background-read case fixed)
PASS orphaned vault: db file deleted -> "Saved accounts not found" screen (no impossible unlock prompt); Reset asks confirmation; Cancel does nothing; confirm -> onboarding
## Upgrade from the ORIGINAL release (commit 40f3459 -> final build), data kept
PASS D1 old fingerprint lock (legacy v2 store) still unlocks after upgrade; old account intact
PASS D2 old plain-text app PIN still verifies after upgrade
PASS D3 enroll a 2nd fingerprint (invalidates old strong key): no lockout - lock screen offers "Use PIN" and "Use vault password"; password recovery heals; later fingerprint 2 unlocks; account intact
## Emulator findings after fix (rebuilt)
PASS F1 wrong vault password at unlock now shows "Password does not match. Try your vault password again."
PASS F2 lock screen after phone lock removed (no PIN): "This phone no longer has a screen lock. Use your vault password, then set a screen lock or an app PIN."
PASS F3 export password dialog titled "Confirm vault password" with "Confirm" button
PASS Nepali: new security wording and app-lock explanation render in Nepali; English restored
PASS HOTP: counter 5 -> 254676 (RFC 4226 test vector), card shows "Counter 5"
BUG FOUND+FIXED F4 HOTP form showed counter field text "30" (stale TOTP period) while saving 0 -> wrong codes. Fix: distinct keys on period/counter fields + regression test (fails without fix)
PASS tags: create in Manage tags, appears in Home filter chips
PASS import JSON via system picker: preview without auth, vault-password confirmation on a phone with no lock, account + tag imported

## Real device run (Xiaomi M2010J19SI, Android 12 / MIUI, no screen lock, no fingerprints)

Test package `np.com.abhishekd.authora.integrationtest` (separate from the installed app).

| Check | Result |
|---|---|
| Onboarding shows no-lock behaviour; enabling App lock refused with explanation | PASS |
| Vault password creation | PASS |
| App PIN create + confirm | PASS |
| Cold start shows PIN lock; wrong PIN -> "Incorrect PIN"; correct PIN unlocks | PASS |
| TOTP account (weak-key warning shown, import allowed); code matches independent computation | PASS |
| Grace period: 8s away no lock, 42s away locks | PASS |
| Not run: screen lock, fingerprint, face unlock, camera QR (phone has none set; not changed on the user's device) | OPEN |

Notes: `adb input text` into password fields on this phone is unreliable if the
keyboard moves the fields; PIN keypad coordinates differ from the emulator.
Log shows the deprecated Impeller opt-out warning (manifest still opts out).

## UI refresh + lock-mode check (same day)

- Cause of the changed look: `reactive_forms` fields use the legacy Material theme; after the
  `material_ui` migration they ignored the app's input theme. `LegacyMaterialBridge` now supplies a
  matching input theme (rounded, filled, same borders); hard-coded outlines removed.
- PIN dialog: round icon badge, larger high-contrast keys, animated dots, error/lockout banner.
- Real phone (no lock): new PIN dialog, error banner and add-account form checked on screen.
- Emulator with phone PIN set: enabling App lock asks the phone PIN once; vault password creation
  stores the credential behind the phone PIN; restart asks once; Cancel shows Unlock / Use PIN /
  Use vault password; app PIN unlocks; changing the app PIN asks the phone PIN first. PASS.
- Fingerprint scenarios: run earlier on the emulator (see above); not re-run after the UI change.

## Design language pass (real phone, no screen lock)

Spec: `docs/design-language.md`. Material 3 theme, shared components in `lib/ui/core/design/`.
Walked on the Xiaomi: onboarding 1-4, vault password creation, empty home, home with 3 accounts,
add-account menu, manual form, review step, account action sheet, sort sheet, Settings (all
sections), Tags, Export & import, Trash. Screen-lock row is hidden when the phone has no lock.
Not re-walked after the theme change: lock screen / PIN dialog, confirm dialogs, QR sheet, edit form,
Trash with items. Full suite 591 passing, analyze clean.

## Full pass (real phone, Android 12, no screen lock) + emulator (phone PIN, fingerprint)

Real phone, all PASS: onboarding 1-4 (no-lock hides App lock switch), vault password creation, home
(empty, 3 accounts), search, tag create + filter, edit (rename keeps code), QR (wrong then right
password), trash -> restore -> delete forever, re-add trashed account -> "Already in Trash / Restore",
re-add live account -> "Already added", backup import restores a trashed account, light theme + accent,
Nepali, app PIN (set, wrong x5 -> lockout countdown, correct, 8s/42s grace, remove -> password unlock),
encrypted export -> pick -> decrypt -> preview round trip, hide codes.
Emulator, all PASS: screen-lock-only (one prompt per start, cancel -> Unlock / Use vault password,
recovery repairs credential), screen lock + app PIN (Unlock / Use PIN / Use vault password), fingerprint
unlock, enrolling a fingerprint does not break the credential.

Bugs found and fixed in this pass:
- Re-adding an account that is in Trash left a stuck spinner (preview discarded before the save was
  refused). Now offers Restore from Trash; a refused save keeps the review screen.
- Backup import silently skipped accounts that were in Trash; they are now restored untouched.
- The file picker greyed out `.authora` files (Android has no MIME type for them); picker is unfiltered.
- (Regression I introduced and fixed before release) native PBKDF2 returned a read-only buffer, so wiping
  it threw and every correct vault password looked wrong. Regression test added.
- Key derivation ran on Android's main thread (~2.7 s, risks the 5 s ANR limit on slow phones):
  now on its own thread. Encode/decode of exports/imports moved to a worker isolate.

Not covered: iOS, Android 9/10, camera QR scan, HOTP re-sync, tap-to-copy + clipboard clear after the
theme change, dark theme walk of every screen.
