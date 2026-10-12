package com.it_nomads.fluttersecurestorage;

import android.content.Context;
import com.it_nomads.fluttersecurestorage.ciphers.StorageCipher;
import com.it_nomads.fluttersecurestorage.ciphers.StorageCipherFactory;
import java.lang.reflect.Field;
import java.lang.reflect.Method;
import java.util.HashMap;
import java.util.Map;
import org.junit.Test;
import org.junit.runner.RunWith;
import org.robolectric.RobolectricTestRunner;
import org.robolectric.RuntimeEnvironment;
import org.robolectric.annotation.Config;
import static org.junit.Assert.*;

@RunWith(RobolectricTestRunner.class)
@Config(sdk = 28)
public class PerOperationCacheTest {
    private static final StorageCipher CACHED = new StorageCipher() {
        public byte[] encrypt(byte[] input) { return input; }
        public byte[] decrypt(byte[] input) { return input; }
        public void deleteKey(Context context) {}
    };

    private static void setField(Object target, String name, Object value) throws Exception {
        Field field = FlutterSecureStorage.class.getDeclaredField(name);
        field.setAccessible(true);
        field.set(target, value);
    }

    private void checkCache(boolean perOperation) throws Exception {
        FlutterSecureStorage storage = new FlutterSecureStorage(RuntimeEnvironment.getApplication());
        Map<String, Object> options = new HashMap<>();
        options.put("requireBiometricsPerOperation", Boolean.toString(perOperation));
        setField(storage, "config", new FlutterSecureStorageConfig(options));
        // Reproduce the state left by migration: a decrypted cipher is cached.
        setField(storage, "storageCipher", CACHED);
        boolean[] success = {false};
        boolean[] failure = {false};
        SecurePreferencesCallback<StorageCipher> callback = new SecurePreferencesCallback<>() {
            public void onSuccess(StorageCipher cipher) { success[0] = true; }
            public void onError(Exception error) { failure[0] = true; }
        };
        Method method = FlutterSecureStorage.class.getDeclaredMethod("withStorageCipher", SecurePreferencesCallback.class);
        method.setAccessible(true);
        method.invoke(storage, callback);
        // No fresh key factory is supplied. Protected access must fail closed,
        // rather than releasing the migration cache without authentication.
        assertEquals(!perOperation, success[0]);
        assertEquals(perOperation, failure[0]);
    }

    @Test public void protectedStoreCannotReleaseMigrationCache() throws Exception { checkCache(true); }
    @Test public void ordinaryStoreCanStillUseItsCache() throws Exception { checkCache(false); }

    @Test public void freshProtectedNamespaceDoesNotMigrateLegacyDefaults() {
        Context context = RuntimeEnvironment.getApplication();
        Map<String, Object> options = new HashMap<>();
        options.put("storageNamespace", "tokn.test.fresh");
        options.put("requireBiometricsPerOperation", "true");
        options.put("keyCipherAlgorithm", "AES_GCM_NoPadding");
        options.put("storageCipherAlgorithm", "AES_GCM_NoPadding");
        FlutterSecureStorageConfig config = new FlutterSecureStorageConfig(options);
        // A default ordinary store may already have global RSA markers.
        context.getSharedPreferences("FlutterSecureStorageConfiguration", Context.MODE_PRIVATE)
                .edit().putString("FlutterSecureSAlgorithmKey", "RSA_ECB_OAEPwithSHA_256andMGF1Padding")
                .putString("FlutterSecureSAlgorithmStorage", "AES_GCM_NoPadding").commit();
        NamespacedConfigSource source = new NamespacedConfigSource(context, config.getEffectiveDataPrefsName());
        AuthoraFreshBiometricStorage.prepare(context, config, source);
        StorageCipherFactory factory = new StorageCipherFactory(source,
                config.getPrefOptionKeyCipherAlgorithm(), config.getPrefOptionStorageCipherAlgorithm(), config);
        assertFalse(factory.requiresReEncryption());
    }

    @Test public void existingDataKeepsNormalMigration() {
        Context context = RuntimeEnvironment.getApplication();
        Map<String, Object> options = new HashMap<>();
        options.put("storageNamespace", "tokn.test.existing");
        options.put("requireBiometricsPerOperation", "true");
        options.put("keyCipherAlgorithm", "AES_GCM_NoPadding");
        FlutterSecureStorageConfig config = new FlutterSecureStorageConfig(options);
        context.getSharedPreferences(config.getEffectiveDataPrefsName(), Context.MODE_PRIVATE)
                .edit().putString("credential", "existing-encrypted-value").commit();
        NamespacedConfigSource source = new NamespacedConfigSource(context, config.getEffectiveDataPrefsName());
        AuthoraFreshBiometricStorage.prepare(context, config, source);
        assertTrue(source.getAll().isEmpty());
    }
}
