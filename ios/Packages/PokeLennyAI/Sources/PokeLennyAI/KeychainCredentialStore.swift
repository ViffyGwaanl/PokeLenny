import Foundation
import Security

public struct KeychainCredentialStore: CredentialStore, Sendable {
    public var service: String

    public init(service: String = "com.gwaanl.pokelenny.ai") {
        self.service = service
    }

    public func loadAPIKey(for provider: AIProvider) throws -> String? {
        let query: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: service,
            kSecAttrAccount: provider.rawValue,
            kSecReturnData: true,
            kSecMatchLimit: kSecMatchLimitOne
        ]

        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        guard status != errSecItemNotFound else {
            return nil
        }
        guard status == errSecSuccess else {
            throw KeychainCredentialStoreError.osStatus(status)
        }
        guard let data = item as? Data else {
            return nil
        }

        return String(data: data, encoding: .utf8)
    }

    public func saveAPIKey(_ apiKey: String, for provider: AIProvider) throws {
        let encoded = Data(apiKey.utf8)
        let deleteQuery: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: service,
            kSecAttrAccount: provider.rawValue
        ]
        SecItemDelete(deleteQuery as CFDictionary)

        let addQuery: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: service,
            kSecAttrAccount: provider.rawValue,
            kSecValueData: encoded
        ]

        let status = SecItemAdd(addQuery as CFDictionary, nil)
        guard status == errSecSuccess else {
            throw KeychainCredentialStoreError.osStatus(status)
        }
    }

    public func deleteAPIKey(for provider: AIProvider) throws {
        let query: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: service,
            kSecAttrAccount: provider.rawValue
        ]

        let status = SecItemDelete(query as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw KeychainCredentialStoreError.osStatus(status)
        }
    }
}

public enum KeychainCredentialStoreError: Error, Equatable, Sendable {
    case osStatus(OSStatus)
}
