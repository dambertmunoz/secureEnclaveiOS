import Foundation
import Security
import LocalAuthentication

class SecureEnclaveManager {
    
    private let tag = "com.secureenclave.demo.key"
    private let context = LAContext()
    
    enum SecureEnclaveError: Error {
        case notSupported
        case keyGenerationFailed
        case keyNotFound
        case signatureFailed
        case encryptionFailed
        case decryptionFailed
        case authenticationFailed
        case biometricNotAvailable
        
        var localizedDescription: String {
            switch self {
            case .notSupported:
                return "Secure Enclave is not supported on this device"
            case .keyGenerationFailed:
                return "Failed to generate key in Secure Enclave"
            case .keyNotFound:
                return "Key not found in Secure Enclave"
            case .signatureFailed:
                return "Failed to create signature"
            case .encryptionFailed:
                return "Failed to encrypt data"
            case .decryptionFailed:
                return "Failed to decrypt data"
            case .authenticationFailed:
                return "Authentication failed"
            case .biometricNotAvailable:
                return "Biometric authentication is not available"
            }
        }
    }
    
    func isSecureEnclaveAvailable() -> Bool {
        return TARGET_OS_SIMULATOR == 0
    }
    
    func generateKey(requiresBiometry: Bool = false) throws {
        guard isSecureEnclaveAvailable() else {
            throw SecureEnclaveError.notSupported
        }
        
        deleteKey()
        
        var error: Unmanaged<CFError>?
        let accessControl: SecAccessControl
        
        if requiresBiometry {
            guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil) else {
                throw SecureEnclaveError.biometricNotAvailable
            }
            
            accessControl = SecAccessControlCreateWithFlags(
                kCFAllocatorDefault,
                kSecAttrAccessibleWhenUnlockedThisDeviceOnly,
                [.privateKeyUsage, .biometryCurrentSet],
                &error
            )!
        } else {
            accessControl = SecAccessControlCreateWithFlags(
                kCFAllocatorDefault,
                kSecAttrAccessibleWhenUnlockedThisDeviceOnly,
                .privateKeyUsage,
                &error
            )!
        }
        
        let attributes: [String: Any] = [
            kSecAttrKeyType as String: kSecAttrKeyTypeECSECPrimeRandom,
            kSecAttrKeySizeInBits as String: 256,
            kSecAttrTokenID as String: kSecAttrTokenIDSecureEnclave,
            kSecPrivateKeyAttrs as String: [
                kSecAttrIsPermanent as String: true,
                kSecAttrApplicationTag as String: tag.data(using: .utf8)!,
                kSecAttrAccessControl as String: accessControl
            ] as [String: Any]
        ]
        
        guard SecKeyCreateRandomKey(attributes as CFDictionary, &error) != nil else {
            throw SecureEnclaveError.keyGenerationFailed
        }
    }
    
    func getPrivateKey() throws -> SecKey {
        let query: [String: Any] = [
            kSecClass as String: kSecClassKey,
            kSecAttrApplicationTag as String: tag.data(using: .utf8)!,
            kSecAttrKeyType as String: kSecAttrKeyTypeECSECPrimeRandom,
            kSecReturnRef as String: true
        ]
        
        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        
        guard status == errSecSuccess else {
            throw SecureEnclaveError.keyNotFound
        }
        
        return item as! SecKey
    }
    
    func getPublicKey() throws -> SecKey {
        let privateKey = try getPrivateKey()
        guard let publicKey = SecKeyCopyPublicKey(privateKey) else {
            throw SecureEnclaveError.keyNotFound
        }
        return publicKey
    }
    
    func signData(_ data: Data, authenticationReason: String? = nil) throws -> Data {
        let privateKey = try getPrivateKey()
        
        if let reason = authenticationReason {
            context.localizedReason = reason
            context.localizedFallbackTitle = "Use Passcode"
        }
        
        var error: Unmanaged<CFError>?
        guard let signature = SecKeyCreateSignature(
            privateKey,
            .ecdsaSignatureMessageX962SHA256,
            data as CFData,
            &error
        ) else {
            throw SecureEnclaveError.signatureFailed
        }
        
        return signature as Data
    }
    
    func verifySignature(_ signature: Data, for data: Data) throws -> Bool {
        let publicKey = try getPublicKey()
        
        var error: Unmanaged<CFError>?
        let result = SecKeyVerifySignature(
            publicKey,
            .ecdsaSignatureMessageX962SHA256,
            data as CFData,
            signature as CFData,
            &error
        )
        
        return result
    }
    
    func encryptData(_ data: Data) throws -> Data {
        let publicKey = try getPublicKey()
        
        var error: Unmanaged<CFError>?
        guard let encryptedData = SecKeyCreateEncryptedData(
            publicKey,
            .eciesEncryptionCofactorX963SHA256AESGCM,
            data as CFData,
            &error
        ) else {
            throw SecureEnclaveError.encryptionFailed
        }
        
        return encryptedData as Data
    }
    
    func decryptData(_ encryptedData: Data, authenticationReason: String? = nil) throws -> Data {
        let privateKey = try getPrivateKey()
        
        if let reason = authenticationReason {
            context.localizedReason = reason
            context.localizedFallbackTitle = "Use Passcode"
        }
        
        var error: Unmanaged<CFError>?
        guard let decryptedData = SecKeyCreateDecryptedData(
            privateKey,
            .eciesEncryptionCofactorX963SHA256AESGCM,
            encryptedData as CFData,
            &error
        ) else {
            throw SecureEnclaveError.decryptionFailed
        }
        
        return decryptedData as Data
    }
    
    func deleteKey() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassKey,
            kSecAttrApplicationTag as String: tag.data(using: .utf8)!
        ]
        
        SecItemDelete(query as CFDictionary)
    }
    
    func exportPublicKey() throws -> Data {
        let publicKey = try getPublicKey()
        
        var error: Unmanaged<CFError>?
        guard let data = SecKeyCopyExternalRepresentation(publicKey, &error) else {
            throw SecureEnclaveError.keyNotFound
        }
        
        return data as Data
    }
}