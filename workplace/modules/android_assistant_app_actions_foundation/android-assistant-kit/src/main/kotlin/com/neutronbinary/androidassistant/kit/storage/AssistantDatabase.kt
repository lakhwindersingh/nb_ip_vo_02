package com.neutronbinary.androidassistant.kit.storage

import android.content.Context
import androidx.room.Dao
import androidx.room.Database
import androidx.room.Entity
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.PrimaryKey
import androidx.room.Query
import androidx.room.Room
import androidx.room.RoomDatabase
import net.zetetic.database.sqlcipher.SupportOpenHelperFactory
import java.io.Closeable

@Entity(tableName = "puzzle_progress")
data class PuzzleProgressEntity(
    @PrimaryKey val puzzleId: String,
    val difficulty: String,
    val completedStage: Int,
    val updatedAtEpochMillis: Long,
)

@Entity(tableName = "local_delta_journal")
data class LocalDeltaEntity(
    @PrimaryKey val recordId: String,
    val puzzleId: String,
    val revision: Long,
    val completedStage: Int,
    val createdAtEpochMillis: Long,
)

@Dao
abstract class AssistantStoreDao {
    @Insert(onConflict = OnConflictStrategy.REPLACE)
    abstract suspend fun upsertProgress(progress: PuzzleProgressEntity)

    @Query("SELECT * FROM puzzle_progress WHERE puzzleId = :puzzleId LIMIT 1")
    abstract suspend fun getProgress(puzzleId: String): PuzzleProgressEntity?

    @Insert(onConflict = OnConflictStrategy.IGNORE)
    abstract suspend fun appendDelta(delta: LocalDeltaEntity): Long

    @Query("SELECT * FROM local_delta_journal WHERE puzzleId = :puzzleId ORDER BY revision ASC")
    abstract suspend fun exportDeltas(puzzleId: String): List<LocalDeltaEntity>

    @Query("SELECT COALESCE(MAX(revision), 0) FROM local_delta_journal WHERE puzzleId = :puzzleId")
    protected abstract suspend fun latestRevision(puzzleId: String): Long

    @androidx.room.Transaction
    open suspend fun appendNextDelta(delta: LocalDeltaEntity): Boolean {
        val latestRevision = latestRevision(delta.puzzleId)
        if (latestRevision == Long.MAX_VALUE || delta.revision != latestRevision + 1) return false
        return appendDelta(delta) != -1L
    }
}

@Database(
    entities = [PuzzleProgressEntity::class, LocalDeltaEntity::class],
    version = 1,
    exportSchema = false,
)
abstract class AssistantDatabase : RoomDatabase() {
    abstract fun assistantStoreDao(): AssistantStoreDao
}

enum class LocalDataConsent {
    NOT_GRANTED,
    USER_CONFIRMED,
}

class EncryptedAssistantDatabase private constructor(
    val database: AssistantDatabase,
    private val passphrase: ByteArray,
) : Closeable {
    override fun close() {
        database.close()
        passphrase.fill(0)
    }

    companion object {
        fun open(
            context: Context,
            passphraseProvider: AndroidKeystorePassphraseProvider,
            consent: LocalDataConsent,
            databaseName: String = DATABASE_NAME,
        ): EncryptedAssistantDatabase {
            require(consent == LocalDataConsent.USER_CONFIRMED) {
                "Local storage requires explicit user confirmation"
            }
            require(databaseName.matches(Regex("[A-Za-z0-9._-]{1,128}\\.db")))
            System.loadLibrary("sqlcipher")
            val passphrase = passphraseProvider.loadOrCreate()
            try {
                val database = Room.databaseBuilder(context, AssistantDatabase::class.java, databaseName)
                    .openHelperFactory(SupportOpenHelperFactory(passphrase))
                    .build()
                return EncryptedAssistantDatabase(database, passphrase)
            } catch (failure: Throwable) {
                passphrase.fill(0)
                throw failure
            }
        }

        private const val DATABASE_NAME = "assistant-foundation.db"
    }
}

class LocalDeltaJournal(private val dao: AssistantStoreDao) {
    suspend fun append(record: LocalDeltaEntity): Boolean {
        require(record.recordId.isNotBlank() && record.recordId.length <= 128)
        require(record.puzzleId.isNotBlank() && record.puzzleId.length <= 128)
        require(record.revision > 0)
        require(record.completedStage in 0..10_000)
        require(record.createdAtEpochMillis >= 0)
        return dao.appendNextDelta(record)
    }

    suspend fun exportForPuzzle(puzzleId: String): List<LocalDeltaEntity> {
        require(puzzleId.isNotBlank() && puzzleId.length <= 128)
        return dao.exportDeltas(puzzleId)
    }
}