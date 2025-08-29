import Foundation
import CryptoKit
import Security

class CryptographyExamples {
    
    private let secureEnclaveManager = SecureEnclaveManager()
    
    enum CryptoError: Error {
        case invalidInput
        case encryptionFailed
        case decryptionFailed
        case keyGenerationFailed
        case signatureFailed
        case hashingFailed
        
        var localizedDescription: String {
            switch self {
            case .invalidInput:
                return "Invalid input data"
            case .encryptionFailed:
                return "Encryption failed"
            case .decryptionFailed:
                return "Decryption failed"
            case .keyGenerationFailed:
                return "Key generation failed"
            case .signatureFailed:
                return "Signature operation failed"
            case .hashingFailed:
                return "Hashing operation failed"
            }
        }
    }
    
    func demonstrateSymmetricEncryption() throws -> (encrypted: Data, key: SymmetricKey) {
        let message = "This is a secret message that needs encryption"
        guard let messageData = message.data(using: .utf8) else {
            throw CryptoError.invalidInput
        }
        
        let key = SymmetricKey(size: .bits256)
        
        do {
            let sealedBox = try AES.GCM.seal(messageData, using: key)
            guard let encrypted = sealedBox.combined else {
                throw CryptoError.encryptionFailed
            }
            
            return (encrypted, key)
        } catch {
            throw CryptoError.encryptionFailed
        }
    }
    
    func decryptSymmetric(encrypted: Data, key: SymmetricKey) throws -> String {
        do {
            let sealedBox = try AES.GCM.SealedBox(combined: encrypted)
            let decryptedData = try AES.GCM.open(sealedBox, using: key)
            
            guard let message = String(data: decryptedData, encoding: .utf8) else {
                throw CryptoError.decryptionFailed
            }
            
            return message
        } catch {
            throw CryptoError.decryptionFailed
        }
    }
    
    func demonstrateHashing() throws -> [String: String] {
        let input = "Hello, Secure Enclave!"
        guard let inputData = input.data(using: .utf8) else {
            throw CryptoError.invalidInput
        }
        
        let sha256Hash = SHA256.hash(data: inputData)
        let sha384Hash = SHA384.hash(data: inputData)
        let sha512Hash = SHA512.hash(data: inputData)
        
        return [
            "original": input,
            "SHA256": sha256Hash.compactMap { String(format: "%02x", $0) }.joined(),
            "SHA384": sha384Hash.compactMap { String(format: "%02x", $0) }.joined(),
            "SHA512": sha512Hash.compactMap { String(format: "%02x", $0) }.joined()
        ]
    }
    
    func demonstrateHMAC() throws -> Data {
        let message = "Message to authenticate"
        guard let messageData = message.data(using: .utf8) else {
            throw CryptoError.invalidInput
        }
        
        let key = SymmetricKey(size: .bits256)
        let hmac = HMAC<SHA256>.authenticationCode(for: messageData, using: key)
        
        return Data(hmac)
    }
    
    func verifyHMAC(message: String, hmac: Data, key: SymmetricKey) throws -> Bool {
        guard let messageData = message.data(using: .utf8) else {
            throw CryptoError.invalidInput
        }
        
        let computedHMAC = HMAC<SHA256>.authenticationCode(for: messageData, using: key)
        return Data(computedHMAC) == hmac
    }
    
    func demonstrateSecureRandomGeneration() -> [String: Any] {
        var randomBytes = [UInt8](repeating: 0, count: 32)
        let result = SecRandomCopyBytes(kSecRandomDefault, randomBytes.count, &randomBytes)
        
        guard result == errSecSuccess else {
            return ["error": "Failed to generate secure random bytes"]
        }
        
        let randomData = Data(randomBytes)
        let randomHex = randomBytes.map { String(format: "%02x", $0) }.joined()
        
        let randomInt = UInt32.random(in: 0...UInt32.max)
        let randomDouble = Double.random(in: 0.0...1.0)
        
        return [
            "randomBytes": randomData,
            "randomHex": randomHex,
            "randomInt": randomInt,
            "randomDouble": randomDouble
        ]
    }
    
    func demonstratePasswordDerivation() throws -> (salt: Data, derivedKey: Data) {
        let password = "MySecurePassword123!"
        guard let passwordData = password.data(using: .utf8) else {
            throw CryptoError.invalidInput
        }
        
        var salt = Data(count: 16)
        let saltResult = salt.withUnsafeMutableBytes { bytes in
            SecRandomCopyBytes(kSecRandomDefault, 16, bytes.baseAddress!)
        }
        
        guard saltResult == errSecSuccess else {
            throw CryptoError.keyGenerationFailed
        }
        
        var derivedKey = Data(repeating: 0, count: 32)
        let derivationStatus = derivedKey.withUnsafeMutableBytes { derivedKeyBytes in
            salt.withUnsafeBytes { saltBytes in
                CCKeyDerivationPBKDF(
                    CCPBKDFAlgorithm(kCCPBKDF2),
                    password,
                    passwordData.count,
                    saltBytes.baseAddress!.assumingMemoryBound(to: UInt8.self),
                    salt.count,
                    CCPseudoRandomAlgorithm(kCCPRFHmacAlgSHA256),
                    10000,
                    derivedKeyBytes.baseAddress!.assumingMemoryBound(to: UInt8.self),
                    derivedKey.count
                )
            }
        }
        
        guard derivationStatus == kCCSuccess else {
            throw CryptoError.keyGenerationFailed
        }
        
        return (salt, derivedKey)
    }
    
    func demonstrateSecureEnclaveEncryption() async throws -> (encrypted: Data, original: String) {
        try secureEnclaveManager.generateKey()
        
        let message = "Secret data encrypted with Secure Enclave"
        guard let messageData = message.data(using: .utf8) else {
            throw CryptoError.invalidInput
        }
        
        let encrypted = try secureEnclaveManager.encryptData(messageData)
        
        return (encrypted, message)
    }
    
    func demonstrateSecureEnclaveDecryption(encrypted: Data) async throws -> String {
        let decrypted = try secureEnclaveManager.decryptData(
            encrypted,
            authenticationReason: "Authenticate to decrypt data"
        )
        
        guard let message = String(data: decrypted, encoding: .utf8) else {
            throw CryptoError.decryptionFailed
        }
        
        return message
    }
    
    func demonstrateDigitalSignature() async throws -> (signature: Data, message: String) {
        try secureEnclaveManager.generateKey()
        
        let message = "Document to be signed"
        guard let messageData = message.data(using: .utf8) else {
            throw CryptoError.invalidInput
        }
        
        let signature = try secureEnclaveManager.signData(
            messageData,
            authenticationReason: "Authenticate to sign document"
        )
        
        return (signature, message)
    }
    
    func verifyDigitalSignature(signature: Data, message: String) throws -> Bool {
        guard let messageData = message.data(using: .utf8) else {
            throw CryptoError.invalidInput
        }
        
        return try secureEnclaveManager.verifySignature(signature, for: messageData)
    }
    
    func demonstrateKeyExchange() throws {
        let alicePrivateKey = P256.KeyAgreement.PrivateKey()
        let alicePublicKey = alicePrivateKey.publicKey
        
        let bobPrivateKey = P256.KeyAgreement.PrivateKey()
        let bobPublicKey = bobPrivateKey.publicKey
        
        let aliceSharedSecret = try alicePrivateKey.sharedSecretFromKeyAgreement(with: bobPublicKey)
        let bobSharedSecret = try bobPrivateKey.sharedSecretFromKeyAgreement(with: alicePublicKey)
        
        let aliceSymmetricKey = aliceSharedSecret.hkdfDerivedSymmetricKey(
            using: SHA256.self,
            salt: "SecureEnclave Demo".data(using: .utf8)!,
            sharedInfo: Data(),
            outputByteCount: 32
        )
        
        let bobSymmetricKey = bobSharedSecret.hkdfDerivedSymmetricKey(
            using: SHA256.self,
            salt: "SecureEnclave Demo".data(using: .utf8)!,
            sharedInfo: Data(),
            outputByteCount: 32
        )
        
        print("Keys match: \(aliceSymmetricKey == bobSymmetricKey)")
    }
}

import CommonCrypto

extension CryptographyExamples {
    private func pbkdf2(password: String, salt: Data, keyByteCount: Int, rounds: Int) -> Data? {
        guard let passwordData = password.data(using: .utf8) else { return nil }
        
        var derivedKey = Data(repeating: 0, count: keyByteCount)
        let derivationStatus = derivedKey.withUnsafeMutableBytes { derivedKeyBytes in
            passwordData.withUnsafeBytes { passwordBytes in
                salt.withUnsafeBytes { saltBytes in
                    CCKeyDerivationPBKDF(
                        CCPBKDFAlgorithm(kCCPBKDF2),
                        passwordBytes.baseAddress!.assumingMemoryBound(to: Int8.self),
                        passwordData.count,
                        saltBytes.baseAddress!.assumingMemoryBound(to: UInt8.self),
                        salt.count,
                        CCPseudoRandomAlgorithm(kCCPRFHmacAlgSHA256),
                        UInt32(rounds),
                        derivedKeyBytes.baseAddress!.assumingMemoryBound(to: UInt8.self),
                        keyByteCount
                    )
                }
            }
        }
        
        return derivationStatus == kCCSuccess ? derivedKey : nil
    }
}