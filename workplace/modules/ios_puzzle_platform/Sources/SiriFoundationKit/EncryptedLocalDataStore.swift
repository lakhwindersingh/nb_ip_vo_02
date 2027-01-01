import CryptoKit
import Foundation
#if canImport(Security)
import Security
#endif

public enum EncryptedDataStoreError: Error, Equatable {
    case invalidKeyService
    case invalidKeyIdentifier
    case invalidKey
    case keychainFailure(Int32)
    case malformedCiphertext
}

public struct KeychainSymmetricKeyProvider: Sendable {
    private let service: String

    public init(service: String) {
        self.service = service
    }

    public func loadOrCreateKey(identifier: String) throws -> SymmetricKey {
        guard !service.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              service.count <= 128 else {
            throw EncryptedDataStoreError.invalidKeyService
        }
        guard !identifier.isEmpty, identifier.count <= 128 else {
            throw EncryptedDataStoreError.invalidKeyIdentifier
        }
        #if canImport(Security)
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: identifier,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne,
        ]
        var result: CFTypeRef?
        let readStatus = SecItemCopyMatching(query as CFDictionary, &result)
        if readStatus == errSecSuccess {
            guard let data = result as? Data, data.count == 32 else {
                throw EncryptedDataStoreError.invalidKey
            }
            return SymmetricKey(data: data)
        }
        guard readStatus == errSecItemNotFound else {
            throw EncryptedDataStoreError.keychainFailure(readStatus)
        }

        let key = SymmetricKey(size: .bits256)
        let keyData = key.withUnsafeBytes { Data($0) }
        var addQuery = query
        addQuery.removeValue(forKey: kSecReturnData as String)
        addQuery.removeValue(forKey: kSecMatchLimit as String)
        addQuery[kSecValueData as String] = keyData
        #if os(iOS) || os(tvOS) || os(watchOS)
        addQuery[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        #endif
        let addStatus = SecItemAdd(addQuery as CFDictionary, nil)
        if addStatus == errSecSuccess {
            return key
        }
        if addStatus == errSecDuplicateItem {
            return try loadOrCreateExistingKey(identifier: identifier, query: query)
        }
        throw EncryptedDataStoreError.keychainFailure(addStatus)
        #else
        throw EncryptedDataStoreError.keychainFailure(-1)
        #endif
    }

    #if canImport(Security)
    private func loadOrCreateExistingKey(identifier: String, query: [String: Any]) throws -> SymmetricKey {
        var result: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess, let data = result as? Data, data.count == 32 else {
            throw EncryptedDataStoreError.keychainFailure(status)
        }
        return SymmetricKey(data: data)
    }
    #endif
}

public enum EncryptedLocalDataStore {
    public static func encrypt(_ plaintext: Data, using key: SymmetricKey) throws -> Data {
        guard let combined = try AES.GCM.seal(plaintext, using: key).combined else {
            throw EncryptedDataStoreError.malformedCiphertext
        }
        return combined
    }

    public static func decrypt(_ ciphertext: Data, using key: SymmetricKey) throws -> Data {
        let sealedBox: AES.GCM.SealedBox
        do {
            sealedBox = try AES.GCM.SealedBox(combined: ciphertext)
        } catch {
            throw EncryptedDataStoreError.malformedCiphertext
        }
        return try AES.GCM.open(sealedBox, using: key)
    }

    public static func write(_ plaintext: Data, to url: URL, using key: SymmetricKey) throws {
        let ciphertext = try encrypt(plaintext, using: key)
        try ciphertext.write(to: url, options: .atomic)
        #if os(iOS) || os(tvOS) || os(watchOS)
        do {
            try FileManager.default.setAttributes(
                [.protectionKey: FileProtectionType.completeUntilFirstUserAuthentication],
                ofItemAtPath: url.path
            )
        } catch {
            try? FileManager.default.removeItem(at: url)
            throw error
        }
        #endif
    }

    public static func read(from url: URL, using key: SymmetricKey) throws -> Data {
        try decrypt(Data(contentsOf: url), using: key)
    }
}
