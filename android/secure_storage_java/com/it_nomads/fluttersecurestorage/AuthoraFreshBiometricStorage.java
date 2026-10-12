package com.it_nomads.fluttersecurestorage;

import android.content.Context;

/** Avoid migrating an empty protected namespace from legacy RSA defaults. */
public final class AuthoraFreshBiometricStorage {
    private AuthoraFreshBiometricStorage() {}

    public static void prepare(Context context, FlutterSecureStorageConfig config,
                               NamespacedConfigSource source) {
        if (!config.hasStorageNamespace() || !config.getRequireBiometricsPerOperation()
                || !source.getAll().isEmpty()
                || !context.getSharedPreferences(config.getEffectiveDataPrefsName(), Context.MODE_PRIVATE).getAll().isEmpty()
                || !context.getSharedPreferences(config.getEffectiveKeyStoragePrefsName(), Context.MODE_PRIVATE).getAll().isEmpty()) {
            return;
        }
        // Only entirely new namespaces qualify. Existing credentials always keep
        // the plugin's normal migration and recovery path.
        boolean saved = source.edit()
                .putString("FlutterSecureSAlgorithmKey", config.getPrefOptionKeyCipherAlgorithm())
                .putString("FlutterSecureSAlgorithmStorage", config.getPrefOptionStorageCipherAlgorithm())
                .commit();
        if (!saved) throw new IllegalStateException("Could not initialize biometric storage algorithms.");
    }
}
