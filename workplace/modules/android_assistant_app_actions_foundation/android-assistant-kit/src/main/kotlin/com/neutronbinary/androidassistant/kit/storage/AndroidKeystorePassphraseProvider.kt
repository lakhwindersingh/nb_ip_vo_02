package com.neutronbinary.androidassistant.kit.storage

import android.content.Context
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.AtomicFile
import java.io.ByteArrayInputStream
import java.io.ByteArrayOutputStream
import java.io.DataInputStream
import java.io.DataOutputStream
import java.io.File
import java.security.KeyStore
import java.security.SecureRandom
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

class AndroidKeystorePassphraseProvider(
    context: Context,
    private val alias: String = "android-assistant-sqlcipher-key-v1",
) {
    private val keyStoreFile = AtomicFile(File(context.noBackupFilesDir, "$alias.enc"))

    init {
        require(alias.matches(Regex("[A-Za-z0-9._-]{1,128}")))
    }

    @Synchronized
    fun loadOrCreate(): ByteArray {
        val key = loadOrCreateWrappingKey()
        if (keyStoreFile.baseFile.exists()) return decrypt(key, keyStoreFile.readFully())

        val passphrase = ByteArray(32).also(SecureRandom()::nextBytes)
        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
        cipher.init(Cipher.ENCRYPT_MODE, key)
        cipher.updateAAD(alias.toByteArray(Charsets.UTF_8))
        val encrypted = cipher.doFinal(passphrase)
        val encoded = ByteArrayOutputStream().use { output ->
            DataOutputStream(output).use { data ->
                data.writeInt(FORMAT_VERSION)
                data.writeInt(cipher.iv.size)
                data.write(cipher.iv)
                data.writeInt(encrypted.size)
                data.write(encrypted)
            }
            output.toByteArray()
        }

        val stream = keyStoreFile.startWrite()
        try {
            stream.write(encoded)
            keyStoreFile.finishWrite(stream)
        } catch (failure: Throwable) {
            keyStoreFile.failWrite(stream)
            passphrase.fill(0)
            throw failure
        }
        return passphrase
    }

    @Synchronized
    fun deleteForTesting() {
        keyStoreFile.delete()
        val keyStore = KeyStore.getInstance(ANDROID_KEYSTORE).apply { load(null) }
        if (keyStore.containsAlias(alias)) keyStore.deleteEntry(alias)
    }

    private fun loadOrCreateWrappingKey(): SecretKey {
        val keyStore = KeyStore.getInstance(ANDROID_KEYSTORE).apply { load(null) }
        (keyStore.getKey(alias, null) as? SecretKey)?.let { return it }

        val generator = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, ANDROID_KEYSTORE)
        generator.init(
            KeyGenParameterSpec.Builder(
                alias,
                KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT,
            )
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                .setRandomizedEncryptionRequired(true)
                .build(),
        )
        return generator.generateKey()
    }

    private fun decrypt(key: SecretKey, encoded: ByteArray): ByteArray {
        val payload = DataInputStream(ByteArrayInputStream(encoded))
        require(payload.readInt() == FORMAT_VERSION) { "Unsupported encrypted key file" }
        val ivLength = payload.readInt()
        require(ivLength == GCM_IV_LENGTH) { "Malformed encrypted key file" }
        val iv = ByteArray(ivLength).also(payload::readFully)
        val encryptedLength = payload.readInt()
        require(encryptedLength in MIN_ENCRYPTED_LENGTH..MAX_ENCRYPTED_LENGTH) {
            "Malformed encrypted key file"
        }
        val encrypted = ByteArray(encryptedLength).also(payload::readFully)
        require(payload.available() == 0) { "Malformed encrypted key file" }

        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
        cipher.init(Cipher.DECRYPT_MODE, key, GCMParameterSpec(GCM_TAG_LENGTH_BITS, iv))
        cipher.updateAAD(alias.toByteArray(Charsets.UTF_8))
        return cipher.doFinal(encrypted).also {
            require(it.size == PASSPHRASE_LENGTH) { "Malformed database passphrase" }
        }
    }

    private companion object {
        const val ANDROID_KEYSTORE = "AndroidKeyStore"
        const val FORMAT_VERSION = 1
        const val GCM_IV_LENGTH = 12
        const val GCM_TAG_LENGTH_BITS = 128
        const val PASSPHRASE_LENGTH = 32
        const val MIN_ENCRYPTED_LENGTH = PASSPHRASE_LENGTH + 16
        const val MAX_ENCRYPTED_LENGTH = PASSPHRASE_LENGTH + 16
    }
}