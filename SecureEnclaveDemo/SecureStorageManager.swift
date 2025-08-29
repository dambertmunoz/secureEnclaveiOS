import Foundation
import Security

class SecureStorageManager {
    
    enum SecureStorageError: Error {
        case itemNotFound
        case duplicateItem
        case invalidItemFormat
        case authenticationFailed
        case unexpectedError(status: OSStatus)
        
        var localizedDescription: String {
            switch self {
            case .itemNotFound:
                return "Item not found in keychain"
            case .duplicateItem:
                return "Item already exists in keychain"
            case .invalidItemFormat:
                return "Invalid item format"
            case .authenticationFailed:
                return "Authentication failed"
            case .unexpectedError(let status):
                return "Unexpected error occurred: \(status)"
            }
        }
    }
    
    enum ItemClass {
        case genericPassword
        case internetPassword
        case certificate
        case key
        case identity
        
        var value: CFString {
            switch self {
            case .genericPassword:
                return kSecClassGenericPassword
            case .internetPassword:
                return kSecClassInternetPassword
            case .certificate:
                return kSecClassCertificate
            case .key:
                return kSecClassKey
            case .identity:
                return kSecClassIdentity
            }
        }
    }
    
    func savePassword(_ password: String, for account: String, service: String, requiresBiometry: Bool = false) throws {
        guard let passwordData = password.data(using: .utf8) else {
            throw SecureStorageError.invalidItemFormat
        }
        
        var query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: account,
            kSecAttrService as String: service,
            kSecValueData as String: passwordData
        ]
        
        if requiresBiometry {
            let access = SecAccessControlCreateWithFlags(
                nil,
                kSecAttrAccessibleWhenUnlockedThisDeviceOnly,
                .biometryCurrentSet,
                nil
            )
            query[kSecAttrAccessControl as String] = access
        } else {
            query[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        }
        
        try? deletePassword(for: account, service: service)
        
        let status = SecItemAdd(query as CFDictionary, nil)
        
        guard status == errSecSuccess else {
            if status == errSecDuplicateItem {
                throw SecureStorageError.duplicateItem
            }
            throw SecureStorageError.unexpectedError(status: status)
        }
    }
    
    func getPassword(for account: String, service: String, authenticationPrompt: String? = nil) throws -> String {
        var query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: account,
            kSecAttrService as String: service,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        if let prompt = authenticationPrompt {
            query[kSecUseOperationPrompt as String] = prompt
        }
        
        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        
        guard status == errSecSuccess else {
            if status == errSecItemNotFound {
                throw SecureStorageError.itemNotFound
            } else if status == errSecAuthFailed {
                throw SecureStorageError.authenticationFailed
            }
            throw SecureStorageError.unexpectedError(status: status)
        }
        
        guard let data = item as? Data,
              let password = String(data: data, encoding: .utf8) else {
            throw SecureStorageError.invalidItemFormat
        }
        
        return password
    }
    
    func updatePassword(_ password: String, for account: String, service: String) throws {
        guard let passwordData = password.data(using: .utf8) else {
            throw SecureStorageError.invalidItemFormat
        }
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: account,
            kSecAttrService as String: service
        ]
        
        let attributesToUpdate: [String: Any] = [
            kSecValueData as String: passwordData
        ]
        
        let status = SecItemUpdate(query as CFDictionary, attributesToUpdate as CFDictionary)
        
        guard status == errSecSuccess else {
            if status == errSecItemNotFound {
                throw SecureStorageError.itemNotFound
            }
            throw SecureStorageError.unexpectedError(status: status)
        }
    }
    
    func deletePassword(for account: String, service: String) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: account,
            kSecAttrService as String: service
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw SecureStorageError.unexpectedError(status: status)
        }
    }
    
    func saveData(_ data: Data, for key: String, requiresBiometry: Bool = false) throws {
        var query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecValueData as String: data
        ]
        
        if requiresBiometry {
            let access = SecAccessControlCreateWithFlags(
                nil,
                kSecAttrAccessibleWhenUnlockedThisDeviceOnly,
                .biometryCurrentSet,
                nil
            )
            query[kSecAttrAccessControl as String] = access
        } else {
            query[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        }
        
        try? deleteData(for: key)
        
        let status = SecItemAdd(query as CFDictionary, nil)
        
        guard status == errSecSuccess else {
            throw SecureStorageError.unexpectedError(status: status)
        }
    }
    
    func getData(for key: String, authenticationPrompt: String? = nil) throws -> Data {
        var query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        if let prompt = authenticationPrompt {
            query[kSecUseOperationPrompt as String] = prompt
        }
        
        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        
        guard status == errSecSuccess else {
            if status == errSecItemNotFound {
                throw SecureStorageError.itemNotFound
            }
            throw SecureStorageError.unexpectedError(status: status)
        }
        
        guard let data = item as? Data else {
            throw SecureStorageError.invalidItemFormat
        }
        
        return data
    }
    
    func deleteData(for key: String) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw SecureStorageError.unexpectedError(status: status)
        }
    }
    
    func getAllItems(of itemClass: ItemClass) throws -> [[String: Any]] {
        let query: [String: Any] = [
            kSecClass as String: itemClass.value,
            kSecReturnAttributes as String: true,
            kSecMatchLimit as String: kSecMatchLimitAll
        ]
        
        var items: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &items)
        
        guard status == errSecSuccess else {
            if status == errSecItemNotFound {
                return []
            }
            throw SecureStorageError.unexpectedError(status: status)
        }
        
        guard let itemsArray = items as? [[String: Any]] else {
            return []
        }
        
        return itemsArray
    }
    
    func deleteAll() throws {
        let secClasses = [
            kSecClassGenericPassword,
            kSecClassInternetPassword,
            kSecClassCertificate,
            kSecClassKey,
            kSecClassIdentity
        ]
        
        for secClass in secClasses {
            let query: [String: Any] = [kSecClass as String: secClass]
            SecItemDelete(query as CFDictionary)
        }
    }
}