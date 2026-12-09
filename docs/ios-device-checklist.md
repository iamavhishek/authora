# iOS Keychain options: device checklist

This checklist covers audit item 27. It does **not** propose changing any
Keychain option in this release. Changing options can make existing items
unreadable, and iOS behaviour cannot be verified from a non-Apple host, so the
options stay as they are until they are tested on a physical iPhone.

## What is suspicious

`lib/data/services/secure_account_store.dart` defines `legacyStorage` with:

```dart
iOptions: IOSOptions(
  accessibility: KeychainAccessibility.unlocked_this_device,
  useSecureEnclave: true,
),
```

No `accessControlFlags` are supplied. In the bundled
`flutter_secure_storage_darwin` plugin, `FlutterSecureStorage.swift`'s
`baseQuery` applies this rule:

```swift
if (params.useSecureEnclave ?? false) &&
   (params.accessControlFlags == nil || params.accessControlFlags?.isEmpty == true) {
    effectiveParams.accessControlFlags = "userPresence"
}
```

So a legacy write asks for Secure Enclave protection with the default
`userPresence` access control, on top of `kSecAttrAccessibleWhenUnlockedThisDeviceOnly`.

`lib/data/services/security_service.dart` constructs its default
`FlutterSecureStorage` without iOS options. That store reads the **same keys**,
notably:

- `SecureAccountStore.sqlRootStorageKey` = `tokn.sqlcipher.key-envelope.v1`
- `SecureAccountStore.passwordProtectionKey` = `tokn.vault.password_protected`

Keychain uniqueness is account + service, while `kSecAttrAccessible` is a strict
read filter. The plugin has fallbacks for plain items written under a different
accessibility level, and for the pre-0.3.0 `kSecAttrAccessControl` envelope, but
Secure-Enclave items have their own wrapped-key layout and are excluded from
those fallbacks. A value written by `legacyStorage` can therefore be invisible
to a default store read, or can trigger an unexpected user-presence check.

The same applies in reverse: a value written by the default store can be
invisible to `legacyStorage`. This matters most for the SQLCipher key envelope
and password-protection marker, because they decide whether the app thinks a
vault exists and whether it is password-protected.

## Expected symptoms to look for

- Extra Face ID or passcode prompts when reading/writing a key that should be a
  silent keychain access, including during startup.
- A failed write on an iPhone with **no passcode**, because `userPresence`
  access control cannot be satisfied.
- A read that returns `null` (a "miss") although the key was written moments
  earlier, so onboarding, password protection, or vault unlock behaves as if the
  item never existed.
- After deleting and reinstalling the app, Keychain items may still exist while
  the sandbox SQLCipher file is gone. That is the orphaned-vault state handled
  by `SecureAccountStore.isOrphaned()` and the reset action on the lock screen.

## Manual test matrix (physical iPhone)

Use a release/debug build with the same bundle ID as production
(`np.com.abhishekd.authora`) and record the result for every row. Note the iOS
version and the device model.

For each scenario, perform the steps in order and record:

1. Whether any Face ID/passcode sheet appeared, and at which step.
2. How long each keychain read/write took (a sudden multi-second pause usually
   means a prompt).
3. Whether the expected key was actually present afterwards (the app should not
   fall back to onboarding when the vault actually exists).
4. Any console error such as `errSecAuthFailed`, `errSecInteractionNotAllowed`,
   `errSecItemNotFound`, or `-25293`/`-25308`.

### 1. iPhone with no passcode

1. Erase passcode in Settings (or use a spare device), keep Face ID unavailable.
2. Fresh-install the app.
3. Complete onboarding and create a vault password.
4. Force-quit and reopen; unlock normally.
5. Change a security setting that writes a protected value, then reopen.

Expected: setup and unlock work; no passcode prompt is possible, so any write
that needs `userPresence` must fail gracefully rather than crash. Record any
failure to save the password-protection marker or key envelope.

### 2. iPhone with passcode only (no Face ID/Touch ID enrolled)

1. Set a passcode, disable biometrics for the app.
2. Fresh-install and complete onboarding.
3. Force-quit and reopen; unlock with the screen lock/biometrics or vault password.
4. Toggle app lock off and on.
5. Background the app past the grace period and return.

Expected: no Face ID sheet; at most the normal passcode/password challenge.
Record whether the SQLCipher key envelope is still readable after each restart.

### 3. iPhone with Face ID enrolled

1. Enrol Face ID, fresh-install, complete onboarding.
2. Enable app lock with Face ID/biometrics.
3. Lock and unlock several times.
4. Disable and re-enable biometrics.
5. Recover with the vault password after cancelling a Face ID prompt.

Expected: exactly one Face ID prompt per intended unlock, never a surprise
prompt when reading the password-protection marker or SQLCipher envelope. Record
cancelled prompts separately from successful ones.

### 4. Fresh install

1. Delete the app if present (this should also remove the sandbox).
2. Install the current build.
3. Complete onboarding and add one account.
4. Force-quit and reopen three times.

Expected: the account survives, onboarding does not reappear, and no orphaned
vault screen is shown.

### 5. Upgrade from the previous build

1. Install the previous production build.
2. Complete onboarding and add an account.
3. Install the current build over it **without deleting the app**.
4. Unlock and read the account.
5. Toggle a security setting and restart.

Expected: the existing install keeps unlocking. This is the most important
regression check for "existing installs must keep unlocking".

### 6. Reinstall (iOS Keychain survives, sandbox does not)

1. On the current build, complete onboarding, add an account, enable app lock.
2. Delete the app from the Home Screen (not "Offload App").
3. Reinstall the same build.
4. Observe the first screen and try to unlock.

Expected: either the app starts cleanly (keychain was also removed) or it shows
the orphaned-vault reset screen. It must **not** get stuck on an unlock that
always fails. If the reset screen appears, confirm the reset, complete
onboarding again, then restore the account from a `.authora` backup and verify
the restored account.

### 7. Cancel every prompt

1. With Face ID/passcode protection enabled, trigger an unlock.
2. Cancel the system prompt.
3. Trigger a sensitive action (export, show hidden codes, disable screen
   privacy) and cancel again.
4. Return to the lock screen and unlock successfully.

Expected: cancelling never exposes secrets, never deletes the vault, and a later
successful unlock still works. Record any read that becomes permanently missing
after a cancel.

## Decision rule

If any read miss or unexpected prompt appears, record it here and do not change
storage options as part of this task. A future fix must migrate existing items
explicitly (read with the old options, write with the new options, verify, then
delete the old item) rather than simply changing `IOSOptions`.
