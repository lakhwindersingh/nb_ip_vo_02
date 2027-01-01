package com.neutronbinary.androidassistant.kit.storage

import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import android.content.Context
import kotlinx.coroutines.runBlocking
import org.junit.Assert.assertArrayEquals
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertThrows
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith

@RunWith(AndroidJUnit4::class)
class EncryptedAssistantDatabaseTest {
    private val context = ApplicationProvider.getApplicationContext<Context>()

    @Test
    fun passphraseIsStableAndEncryptedDatabaseSurvivesReopen() {
        runBlocking {
            val suffix = System.nanoTime().toString()
            val keyProvider = AndroidKeystorePassphraseProvider(context, "test-key-$suffix")
            val wrongKey = AndroidKeystorePassphraseProvider(context, "wrong-key-$suffix")
            val databaseName = "test-$suffix.db"

            try {
                assertThrows(IllegalArgumentException::class.java) {
                    EncryptedAssistantDatabase.open(
                        context,
                        keyProvider,
                        LocalDataConsent.NOT_GRANTED,
                        databaseName,
                    )
                }
                assertFalse(context.getDatabasePath(databaseName).exists())

                val firstPassphrase = keyProvider.loadOrCreate()
                val secondPassphrase = keyProvider.loadOrCreate()
                assertArrayEquals(firstPassphrase, secondPassphrase)
                firstPassphrase.fill(0)
                secondPassphrase.fill(0)

                val handle = EncryptedAssistantDatabase.open(
                    context,
                    keyProvider,
                    LocalDataConsent.USER_CONFIRMED,
                    databaseName,
                )
                try {
                    handle.database.assistantStoreDao().upsertProgress(
                        PuzzleProgressEntity("daily", "beginner", 2, 1_000),
                    )
                    val journal = LocalDeltaJournal(handle.database.assistantStoreDao())
                    assertTrue(journal.append(LocalDeltaEntity("delta-1", "daily", 1, 1, 1_000)))
                    assertFalse(journal.append(LocalDeltaEntity("delta-3", "daily", 3, 3, 1_100)))
                    assertTrue(journal.append(LocalDeltaEntity("delta-2", "daily", 2, 2, 1_050)))
                } finally {
                    handle.close()
                }

                val databaseFile = context.getDatabasePath(databaseName)
                val header = databaseFile.inputStream().use { it.readNBytes(SQLITE_HEADER.size) }
                assertFalse(header.contentEquals(SQLITE_HEADER))

                val reopened = EncryptedAssistantDatabase.open(
                    context,
                    keyProvider,
                    LocalDataConsent.USER_CONFIRMED,
                    databaseName,
                )
                try {
                    assertEquals("daily", reopened.database.assistantStoreDao().getProgress("daily")?.puzzleId)
                    assertEquals(
                        listOf(1L, 2L),
                        LocalDeltaJournal(reopened.database.assistantStoreDao())
                            .exportForPuzzle("daily")
                            .map { it.revision },
                    )
                } finally {
                    reopened.close()
                }

                val wrongDatabase = EncryptedAssistantDatabase.open(
                    context,
                    wrongKey,
                    LocalDataConsent.USER_CONFIRMED,
                    databaseName,
                )
                try {
                    assertThrows(Exception::class.java) {
                        runBlocking { wrongDatabase.database.assistantStoreDao().getProgress("daily") }
                    }
                } finally {
                    wrongDatabase.close()
                }
            } finally {
                context.deleteDatabase(databaseName)
                keyProvider.deleteForTesting()
                wrongKey.deleteForTesting()
            }
        }
    }

    private companion object {
        val SQLITE_HEADER = "SQLite format 3\u0000".toByteArray(Charsets.US_ASCII)
    }
}